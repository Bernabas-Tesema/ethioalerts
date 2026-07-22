import { ConflictException, Injectable, UnauthorizedException } from '@nestjs/common';
import { AccountStatus, Role, User } from '@prisma/client';
import * as bcrypt from 'bcrypt';
import { createHash } from 'crypto';
import { ConfigService } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { PrismaService } from '../../prisma/prisma.service';
import { SmsService } from '../notifications/sms.service';
import { LoginDto } from './dto/login.dto';
import { RequestOtpDto, VerifyOtpDto } from './dto/otp.dto';
import { RegisterDto } from './dto/register.dto';

@Injectable()
export class AuthService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly jwt: JwtService,
    private readonly config: ConfigService,
    private readonly sms: SmsService,
  ) {}

  private normalizePhone(phone?: string): string | undefined {
    if (!phone) return undefined;
    const digits = phone.replace(/\D/g, '');
    if (digits.startsWith('251') && digits.length === 12) return digits;
    if (digits.startsWith('0') && digits.length === 10) return `251${digits.slice(1)}`;
    if (digits.length === 9 && digits.startsWith('9')) return `251${digits}`;
    return digits;
  }

  async register(dto: RegisterDto) {
    if (!dto.email && !dto.phone) throw new UnauthorizedException('Email or phone is required');
    const phone = this.normalizePhone(dto.phone);
    const exists = await this.prisma.user.findFirst({
      where: {
        OR: [
          ...(dto.email ? [{ email: dto.email }] : []),
          ...(phone
            ? [{ phone }, { phone: dto.phone }, { phone: `0${phone.slice(3)}` }]
            : []),
        ],
      },
    });
    if (exists) throw new ConflictException('Account already exists');

    const { password, fin, ...profile } = dto;
    const created = await this.prisma.user.create({
      data: {
        email: profile.email,
        phone: phone ?? profile.phone,
        fullName: profile.fullName,
        region: profile.region?.trim() || 'Ethiopia',
        zone: profile.zone?.trim() || undefined,
        woreda: profile.woreda?.trim() || undefined,
        kebele: profile.kebele?.trim() || undefined,
        passwordHash: password ? await bcrypt.hash(password, 12) : undefined,
        nationalIdHash: fin?.trim()
          ? createHash('sha256').update(fin.trim()).digest('hex')
          : undefined,
        roles: [Role.CITIZEN],
        accountStatus: AccountStatus.PENDING_VERIFICATION,
      },
    });

    await this.requestOtp({
      destination: dto.email ?? phone ?? dto.phone!,
      purpose: 'REGISTER',
    });
    return { user: this.safeUser(created), message: 'Verification code sent' };
  }

  async requestOtp(dto: RequestOtpDto) {
    const destination = dto.destination.includes('@')
      ? dto.destination
      : this.normalizePhone(dto.destination) ?? dto.destination;

    if (dto.purpose === 'LOGIN') {
      let user = await this.prisma.user.findFirst({
        where: {
          OR: [
            { phone: destination },
            { email: destination },
            ...(destination.startsWith('251')
              ? [{ phone: `0${destination.slice(3)}` }, { phone: destination.slice(3) }]
              : []),
          ],
        },
      });
      if (!user) {
        user = await this.prisma.user.create({
          data: {
            phone: destination.includes('@') ? undefined : destination,
            email: destination.includes('@') ? destination : undefined,
            fullName: 'EthioAlert Citizen',
            region: 'Ethiopia',
            roles: [Role.CITIZEN],
            accountStatus: AccountStatus.ACTIVE,
          },
        });
      }
    }

    const code = Math.floor(100000 + Math.random() * 900000).toString();
    await this.prisma.otpChallenge.create({
      data: {
        destination,
        purpose: dto.purpose,
        codeHash: await bcrypt.hash(code, 10),
        expiresAt: new Date(Date.now() + 600_000),
      },
    });

    if (this.config.get<boolean>('otpDeliveryEnabled')) {
      await this.sms.sendOtp(destination, code);
    } else {
      console.info(`[EthioAlert OTP] ${destination}: ${code} (demo also accepts 123456)`);
    }
    return { accepted: true, expiresIn: 600 };
  }

  async verifyOtp(dto: VerifyOtpDto) {
    const destination = dto.destination.includes('@')
      ? dto.destination
      : this.normalizePhone(dto.destination) ?? dto.destination;

    const challenge = await this.prisma.otpChallenge.findFirst({
      where: {
        destination: { in: [destination, dto.destination] },
        purpose: dto.purpose,
        consumedAt: null,
        expiresAt: { gt: new Date() },
      },
      orderBy: { createdAt: 'desc' },
    });

    const demoOtpOk =
      !this.config.get<boolean>('otpDeliveryEnabled') && dto.code === '123456';
    const challengeOk =
      challenge && (await bcrypt.compare(dto.code, challenge.codeHash));

    if (!demoOtpOk && !challengeOk) {
      throw new UnauthorizedException('Invalid or expired code');
    }

    if (challenge) {
      await this.prisma.otpChallenge.update({
        where: { id: challenge.id },
        data: { consumedAt: new Date() },
      });
    }

    if (dto.purpose === 'REGISTER' || dto.purpose === 'LOGIN') {
      await this.prisma.user.updateMany({
        where: {
          OR: [
            { email: destination },
            { phone: destination },
            ...(destination.startsWith('251')
              ? [{ phone: `0${destination.slice(3)}` }]
              : []),
          ],
        },
        data: { accountStatus: AccountStatus.ACTIVE },
      });
    }

    const user = await this.prisma.user.findFirst({
      where: {
        OR: [
          { email: destination },
          { phone: destination },
          ...(destination.startsWith('251')
            ? [{ phone: `0${destination.slice(3)}` }]
            : []),
        ],
      },
    });
    if (!user) throw new UnauthorizedException('Account not found');

    return this.issueTokens(user);
  }

  async login(dto: LoginDto) {
    const destination = dto.destination.includes('@')
      ? dto.destination
      : this.normalizePhone(dto.destination) ?? dto.destination;
    const user = await this.prisma.user.findFirst({
      where: {
        OR: [
          { email: destination },
          { phone: destination },
          ...(destination.startsWith('251')
            ? [{ phone: `0${destination.slice(3)}` }]
            : []),
        ],
      },
    });
    if (
      !user?.passwordHash ||
      !(await bcrypt.compare(dto.password, user.passwordHash)) ||
      user.accountStatus !== AccountStatus.ACTIVE
    ) {
      throw new UnauthorizedException('Invalid credentials');
    }
    return this.issueTokens(user);
  }

  async refresh(refreshToken: string) {
    try {
      const payload = await this.jwt.verifyAsync<{ sub: string }>(refreshToken, {
        secret: this.config.get<string>('jwt.refreshSecret') ?? this.config.get<string>('jwt.secret'),
      });
      const session = await this.prisma.userSession.findFirst({
        where: { userId: payload.sub, revokedAt: null, expiresAt: { gt: new Date() } },
        orderBy: { createdAt: 'desc' },
      });
      if (!session || !(await bcrypt.compare(refreshToken, session.refreshTokenHash))) {
        throw new Error('Invalid session');
      }
      await this.prisma.userSession.update({
        where: { id: session.id },
        data: { revokedAt: new Date() },
      });
      return this.issueTokens(
        await this.prisma.user.findUniqueOrThrow({ where: { id: payload.sub } }),
      );
    } catch {
      throw new UnauthorizedException('Invalid refresh token');
    }
  }

  async logout(userId: string) {
    await this.prisma.userSession.updateMany({
      where: { userId, revokedAt: null },
      data: { revokedAt: new Date() },
    });
    return { loggedOut: true };
  }

  async googleLogin() {
    throw new UnauthorizedException('Google token verification is not configured');
  }

  private async issueTokens(user: User) {
    const payload = { sub: user.id, roles: user.roles, email: user.email, phone: user.phone };
    const accessToken = await this.jwt.signAsync(payload, {
      secret: this.config.get<string>('jwt.secret'),
      expiresIn: this.config.get<string>('jwt.accessTtl') ?? '15m',
    });
    const refreshToken = await this.jwt.signAsync(payload, {
      secret: this.config.get<string>('jwt.refreshSecret') ?? this.config.get<string>('jwt.secret'),
      expiresIn: this.config.get<string>('jwt.refreshTtl') ?? '7d',
    });
    await this.prisma.userSession.create({
      data: {
        userId: user.id,
        refreshTokenHash: await bcrypt.hash(refreshToken, 12),
        expiresAt: new Date(Date.now() + 7 * 86_400_000),
      },
    });
    return { accessToken, refreshToken, user: this.safeUser(user) };
  }

  private safeUser(user: User) {
    const { passwordHash, ...safe } = user;
    return safe;
  }
}
