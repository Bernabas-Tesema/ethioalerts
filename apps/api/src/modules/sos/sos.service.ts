import {
  Body,
  Controller,
  Get,
  Injectable,
  Param,
  Patch,
  Post,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { IsNumber, IsOptional, IsString } from 'class-validator';
import { PrismaService } from '../../prisma/prisma.service';
import { CurrentUser, JwtAuthGuard } from '../../common/auth';
import { RealtimeGateway } from '../realtime/realtime.gateway';

class SosDto {
  @IsNumber() lat!: number;
  @IsNumber() lng!: number;
  @IsOptional() @IsString() message?: string;
}

class SafeCheckInDto {
  @IsOptional() @IsNumber() lat?: number;
  @IsOptional() @IsNumber() lng?: number;
  @IsOptional() @IsString() message?: string;
}

@Injectable()
export class SosService {
  constructor(
    private readonly prisma: PrismaService,
    private readonly realtime: RealtimeGateway,
  ) {}

  async create(dto: SosDto, user: { sub: string }) {
    const sos = await this.prisma.sosEvent.create({ data: { ...dto, userId: user.sub } });
    const contacts = await this.prisma.emergencyContact.findMany({ where: { userId: user.sub } });
    if (contacts.length) {
      await this.prisma.notification.createMany({
        data: contacts.map((c) => ({
          userId: user.sub,
          title: 'SOS contacts notified',
          body: `Emergency alert prepared for ${c.name} (${c.phone})`,
          priority: 'CRITICAL' as const,
          data: { sosId: sos.id, contactPhone: c.phone },
        })),
      });
    }
    this.realtime.emitSos(sos);
    return sos;
  }

  update(id: string, user: { sub: string }, status: 'CANCELLED' | 'RESOLVED') {
    return this.prisma.sosEvent.updateMany({
      where: { id, userId: user.sub, status: 'ACTIVE' },
      data: {
        status,
        cancelledAt: status === 'CANCELLED' ? new Date() : undefined,
        resolvedAt: status === 'RESOLVED' ? new Date() : undefined,
      },
    });
  }

  async safeCheckIn(user: { sub: string }, dto: SafeCheckInDto) {
    const checkIn = await this.prisma.safeCheckIn.create({
      data: {
        userId: user.sub,
        lat: dto.lat,
        lng: dto.lng,
        message: dto.message || 'I am safe',
        notifiedContacts: true,
      },
    });
    const contacts = await this.prisma.emergencyContact.findMany({ where: { userId: user.sub } });
    if (contacts.length) {
      await this.prisma.notification.createMany({
        data: contacts.map((c) => ({
          userId: user.sub,
          title: 'Safe check-in',
          body: `Safe confirmation prepared for ${c.name}`,
          priority: 'HIGH' as const,
          data: { checkInId: checkIn.id, contactPhone: c.phone },
        })),
      });
    }
    return checkIn;
  }

  listMine(userId: string) {
    return this.prisma.sosEvent.findMany({
      where: { userId },
      orderBy: { createdAt: 'desc' },
      take: 20,
    });
  }
}

@ApiTags('sos')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('sos')
export class SosController {
  constructor(private readonly sos: SosService) {}

  @Get('mine') mine(@CurrentUser() user: any) {
    return this.sos.listMine(user.sub);
  }

  @Post() create(@Body() dto: SosDto, @CurrentUser() user: any) {
    return this.sos.create(dto, user);
  }

  @Post('safe-checkin') safe(@Body() dto: SafeCheckInDto, @CurrentUser() user: any) {
    return this.sos.safeCheckIn(user, dto);
  }

  @Patch(':id/cancel') cancel(@Param('id') id: string, @CurrentUser() user: any) {
    return this.sos.update(id, user, 'CANCELLED');
  }

  @Patch(':id/resolve') resolve(@Param('id') id: string, @CurrentUser() user: any) {
    return this.sos.update(id, user, 'RESOLVED');
  }
}
