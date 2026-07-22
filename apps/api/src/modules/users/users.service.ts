import {
  Body,
  Controller,
  Delete,
  Get,
  Injectable,
  Param,
  Patch,
  Post,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { IsOptional, IsString, MinLength } from 'class-validator';
import { createHash } from 'crypto';
import { ConfigService } from '@nestjs/config';
import { PrismaService } from '../../prisma/prisma.service';
import { CurrentUser } from '../../common/auth';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';

class UpdateProfileDto {
  @IsOptional() @IsString() fullName?: string;
  @IsOptional() @IsString() region?: string;
  @IsOptional() @IsString() zone?: string;
  @IsOptional() @IsString() woreda?: string;
  @IsOptional() @IsString() kebele?: string;
  @IsOptional() @IsString() language?: string;
  @IsOptional() @IsString() profilePhotoUrl?: string;
  @IsOptional() lastKnownLat?: number;
  @IsOptional() lastKnownLng?: number;
}

class EmergencyContactDto {
  @IsString() name!: string;
  @IsString() phone!: string;
  @IsOptional() @IsString() relationship?: string;
}

class FcmTokenDto {
  @IsString() token!: string;
}

class NationalIdLinkDto {
  @IsString() @MinLength(8) nationalId!: string;
  @IsString() consentStatement!: string;
}

@Injectable()
export class UsersService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly config: ConfigService,
  ) {}

  profile(id: string) {
    return this.prisma.user.findUnique({
      where: { id },
      select: {
        id: true,
        email: true,
        phone: true,
        fullName: true,
        region: true,
        zone: true,
        woreda: true,
        kebele: true,
        language: true,
        roles: true,
        accountStatus: true,
        verificationStatus: true,
        profilePhotoUrl: true,
        nationalIdHash: true,
        lastKnownLat: true,
        lastKnownLng: true,
        createdAt: true,
      },
    });
  }

  update(id: string, dto: UpdateProfileDto) {
    const data: Record<string, unknown> = { ...dto };
    if (typeof dto.language === 'string') {
      data.language = dto.language.trim().toUpperCase();
    }
    return this.prisma.user.update({ where: { id }, data: data as any });
  }

  contacts(id: string) {
    return this.prisma.emergencyContact.findMany({ where: { userId: id } });
  }

  addContact(id: string, dto: EmergencyContactDto) {
    return this.prisma.emergencyContact.create({ data: { ...dto, userId: id } });
  }

  deleteContact(userId: string, contactId: string) {
    return this.prisma.emergencyContact.deleteMany({ where: { id: contactId, userId } });
  }

  async registerFcmToken(userId: string, token: string) {
    const user = await this.prisma.user.findUniqueOrThrow({ where: { id: userId } });
    const tokens = Array.from(new Set([...(user.fcmTokens || []), token]));
    return this.prisma.user.update({ where: { id: userId }, data: { fcmTokens: tokens } });
  }

  async linkNationalId(userId: string, dto: NationalIdLinkDto) {
    if (!this.config.get<boolean>('nationalIdEnabled')) {
      return {
        linked: false,
        message:
          'National ID linking is reserved for a future authorized government API. Consent recorded only when the feature flag is enabled.',
      };
    }
    if (!dto.consentStatement?.trim()) {
      return { linked: false, message: 'Explicit consent is required.' };
    }
    const nationalIdHash = createHash('sha256').update(dto.nationalId.trim()).digest('hex');
    await this.prisma.user.update({ where: { id: userId }, data: { nationalIdHash } });
    await this.prisma.auditLog.create({
      data: {
        actorId: userId,
        action: 'NATIONAL_ID_LINK_CONSENT',
        resource: 'user',
        resourceId: userId,
        meta: { consent: true },
      },
    });
    return { linked: true, message: 'National ID linked with consent (hashed only).' };
  }
}

@ApiTags('users')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('users')
export class UsersController {
  constructor(private readonly users: UsersService) {}

  @Get('me') me(@CurrentUser() user: any) {
    return this.users.profile(user.sub);
  }

  @Patch('me') update(@CurrentUser() user: any, @Body() dto: UpdateProfileDto) {
    return this.users.update(user.sub, dto);
  }

  @Get('me/emergency-contacts') contacts(@CurrentUser() user: any) {
    return this.users.contacts(user.sub);
  }

  @Post('me/emergency-contacts') addContact(@CurrentUser() user: any, @Body() dto: EmergencyContactDto) {
    return this.users.addContact(user.sub, dto);
  }

  @Delete('me/emergency-contacts/:id') deleteContact(@CurrentUser() user: any, @Param('id') id: string) {
    return this.users.deleteContact(user.sub, id);
  }

  @Post('me/fcm-token') fcm(@CurrentUser() user: any, @Body() dto: FcmTokenDto) {
    return this.users.registerFcmToken(user.sub, dto.token);
  }

  @Post('me/national-id/link') nationalId(@CurrentUser() user: any, @Body() dto: NationalIdLinkDto) {
    return this.users.linkNationalId(user.sub, dto);
  }
}
