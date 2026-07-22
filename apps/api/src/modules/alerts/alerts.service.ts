import {
  BadRequestException,
  Body,
  Controller,
  Get,
  Injectable,
  NotFoundException,
  Param,
  Post,
  Query,
  UseGuards,
} from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { InjectQueue } from '@nestjs/bullmq';
import { Queue } from 'bullmq';
import {
  AlertCategory,
  AlertSeverity,
  AlertStatus,
  AlertTargetType,
  Role,
} from '@prisma/client';
import { IsBoolean, IsEnum, IsNumber, IsOptional, IsString } from 'class-validator';
import { CurrentUser, JwtAuthGuard, Roles, RolesGuard } from '../../common/auth';
import { PrismaService } from '../../prisma/prisma.service';
import { RealtimeGateway } from '../realtime/realtime.gateway';

class AlertDto {
  @IsString() title!: string;
  @IsString() body!: string;
  @IsEnum(AlertCategory) category!: AlertCategory;
  @IsEnum(AlertSeverity) severity!: AlertSeverity;
  @IsEnum(AlertTargetType) targetType!: AlertTargetType;
  @IsOptional() @IsString() region?: string;
  @IsOptional() @IsString() zone?: string;
  @IsOptional() @IsString() woreda?: string;
  @IsOptional() @IsString() kebele?: string;
  @IsOptional() @IsNumber() centerLat?: number;
  @IsOptional() @IsNumber() centerLng?: number;
  @IsOptional() @IsNumber() radiusKm?: number;
  @IsOptional() @IsBoolean() isNational?: boolean;
}

@Injectable()
export class AlertsService {
  constructor(
    private readonly prisma: PrismaService,
    @InjectQueue('alert-fanout') private readonly queue: Queue,
    private readonly realtime: RealtimeGateway,
  ) {}

  create(dto: AlertDto, user: { sub: string }) {
    const isNational = dto.isNational === true || dto.targetType === AlertTargetType.NATIONAL;
    if (!isNational) {
      if (!dto.region?.trim()) {
        throw new BadRequestException(
          'Region is required for location-specific alerts so people in that place can be notified.',
        );
      }
      if (
        dto.targetType === AlertTargetType.RADIUS &&
        (dto.centerLat == null || dto.centerLng == null || dto.radiusKm == null)
      ) {
        throw new BadRequestException('Radius alerts require center latitude, longitude, and radiusKm.');
      }
    }

    return this.prisma.alert.create({
      data: {
        title: dto.title,
        body: dto.body,
        category: dto.category,
        severity: dto.severity,
        targetType: isNational ? AlertTargetType.NATIONAL : dto.targetType,
        region: isNational ? null : dto.region?.trim(),
        zone: isNational ? null : dto.zone?.trim() || null,
        woreda: isNational ? null : dto.woreda?.trim() || null,
        kebele: isNational ? null : dto.kebele?.trim() || null,
        centerLat: dto.centerLat,
        centerLng: dto.centerLng,
        radiusKm: dto.radiusKm,
        isNational,
        createdById: user.sub,
        status: AlertStatus.DRAFT,
      },
    });
  }

  list(query: {
    region?: string;
    zone?: string;
    woreda?: string;
    kebele?: string;
    lat?: string;
    lng?: string;
  }) {
    return this.prisma.alert
      .findMany({
        where: {
          status: AlertStatus.PUBLISHED,
          OR: [{ expiresAt: null }, { expiresAt: { gt: new Date() } }],
        },
        orderBy: { publishedAt: 'desc' },
      })
      .then((alerts) =>
        alerts.filter((alert) => this.matchesAudience(alert, query)),
      );
  }

  private matchesAudience(
    alert: {
      isNational: boolean;
      region: string | null;
      zone: string | null;
      woreda: string | null;
      kebele: string | null;
      centerLat: number | null;
      centerLng: number | null;
      radiusKm: number | null;
      targetType: AlertTargetType;
    },
    query: {
      region?: string;
      zone?: string;
      woreda?: string;
      kebele?: string;
      lat?: string;
      lng?: string;
    },
  ) {
    if (alert.isNational || alert.targetType === AlertTargetType.NATIONAL) return true;

    const eq = (a?: string | null, b?: string) =>
      !a || !b || a.trim().toLowerCase() === b.trim().toLowerCase();

    if (query.region || query.zone || query.woreda || query.kebele) {
      return (
        eq(alert.region, query.region) &&
        eq(alert.zone, query.zone) &&
        eq(alert.woreda, query.woreda) &&
        eq(alert.kebele, query.kebele)
      );
    }

    if (
      alert.radiusKm != null &&
      alert.centerLat != null &&
      alert.centerLng != null &&
      query.lat &&
      query.lng
    ) {
      return (
        this.distance(alert.centerLat, alert.centerLng, Number(query.lat), Number(query.lng)) <=
        alert.radiusKm
      );
    }

    // Without audience context, still return location alerts (admin/public feed).
    return true;
  }

  private distance(a: number, b: number, c: number, d: number) {
    const r = Math.PI / 180;
    return (
      12742 *
      Math.asin(
        Math.sqrt(
          Math.sin(((c - a) * r) / 2) ** 2 +
            Math.cos(a * r) * Math.cos(c * r) * Math.sin(((d - b) * r) / 2) ** 2,
        ),
      )
    );
  }

  async getById(id: string) {
    const alert = await this.prisma.alert.findFirst({
      where: { id, status: AlertStatus.PUBLISHED },
    });
    if (!alert) throw new NotFoundException('Alert not found');
    return alert;
  }

  async submit(id: string, user: { sub: string }) {
    const alert = await this.owned(id, user);
    if (alert.status !== AlertStatus.DRAFT) {
      throw new BadRequestException('Only draft alerts can be submitted for verification.');
    }
    return this.prisma.alert.update({
      where: { id },
      data: { status: AlertStatus.PENDING_VERIFICATION },
    });
  }

  async publish(id: string, user: { sub: string }) {
    const alert = await this.prisma.alert.findUnique({ where: { id } });
    if (!alert) throw new NotFoundException();

    if (alert.status !== AlertStatus.VERIFIED) {
      throw new BadRequestException(
        'Alert must be verified before publish. Flow: Draft → Submit → Verify → Publish.',
      );
    }

    if (!alert.isNational && !alert.region?.trim()) {
      throw new BadRequestException('Cannot publish a location alert without a target region/place.');
    }

    const published = await this.prisma.alert.update({
      where: { id },
      data: {
        status: AlertStatus.PUBLISHED,
        publishedAt: new Date(),
        verificationBadge: 'Verified',
      },
    });

    await this.queue.add('fanout', { alertId: id }, { removeOnComplete: 100, removeOnFail: 100 });
    this.realtime.emitAlert(published);
    return published;
  }

  private async owned(id: string, user: { sub: string }) {
    const alert = await this.prisma.alert.findUnique({ where: { id } });
    if (!alert || alert.createdById !== user.sub) throw new NotFoundException();
    return alert;
  }
}

@ApiTags('alerts')
@Controller('alerts')
export class AlertsController {
  constructor(private readonly alerts: AlertsService) {}

  @Get()
  list(
    @Query('region') region?: string,
    @Query('zone') zone?: string,
    @Query('woreda') woreda?: string,
    @Query('kebele') kebele?: string,
    @Query('lat') lat?: string,
    @Query('lng') lng?: string,
  ) {
    return this.alerts.list({ region, zone, woreda, kebele, lat, lng });
  }

  @Get(':id')
  get(@Param('id') id: string) {
    return this.alerts.getById(id);
  }

  @Post()
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.GOVERNMENT_AUTHORITY, Role.REGIONAL_ADMINISTRATOR, Role.SUPER_ADMINISTRATOR)
  create(@Body() dto: AlertDto, @CurrentUser() user: any) {
    return this.alerts.create(dto, user);
  }

  @Post(':id/submit')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard)
  submit(@Param('id') id: string, @CurrentUser() user: any) {
    return this.alerts.submit(id, user);
  }

  @Post(':id/publish')
  @ApiBearerAuth()
  @UseGuards(JwtAuthGuard, RolesGuard)
  @Roles(Role.GOVERNMENT_AUTHORITY, Role.REGIONAL_ADMINISTRATOR, Role.SUPER_ADMINISTRATOR)
  publish(@Param('id') id: string, @CurrentUser() user: any) {
    return this.alerts.publish(id, user);
  }
}
