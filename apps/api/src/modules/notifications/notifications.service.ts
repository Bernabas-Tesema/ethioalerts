import { Body, Controller, Get, Injectable, Param, Patch, UseGuards } from '@nestjs/common';
import { ApiBearerAuth, ApiTags } from '@nestjs/swagger';
import { Processor, WorkerHost } from '@nestjs/bullmq';
import { Job } from 'bullmq';
import { Prisma } from '@prisma/client';
import { PrismaService } from '../../prisma/prisma.service';
import { CurrentUser, JwtAuthGuard } from '../../common/auth';
import { FcmService } from './fcm.service';

@Injectable()
export class NotificationsService {
  constructor(
    private p: PrismaService,
    private fcm: FcmService,
  ) {}

  list(user: string) {
    return this.p.notification.findMany({
      where: { userId: user },
      orderBy: { createdAt: 'desc' },
    });
  }

  read(id: string, user: string) {
    return this.p.notification.updateMany({
      where: { id, userId: user },
      data: { readAt: new Date() },
    });
  }

  async fanout(alertId: string) {
    const a = await this.p.alert.findUniqueOrThrow({ where: { id: alertId } });

    const where: Prisma.UserWhereInput = {
      accountStatus: 'ACTIVE',
    };

    if (!a.isNational) {
      // Target Ethiopian citizens linked by National ID FIN + residence matching the alert place.
      where.nationalIdHash = { not: null };
      where.AND = [
        ...(a.region ? [{ region: { equals: a.region, mode: 'insensitive' as const } }] : []),
        ...(a.zone ? [{ zone: { equals: a.zone, mode: 'insensitive' as const } }] : []),
        ...(a.woreda ? [{ woreda: { equals: a.woreda, mode: 'insensitive' as const } }] : []),
        ...(a.kebele ? [{ kebele: { equals: a.kebele, mode: 'insensitive' as const } }] : []),
      ];
    }

    const candidates = await this.p.user.findMany({
      where,
      select: {
        id: true,
        lastKnownLat: true,
        lastKnownLng: true,
        fcmTokens: true,
        region: true,
        nationalIdHash: true,
      },
    });

    const users = candidates.filter((u) => {
      if (a.radiusKm == null || a.centerLat == null || a.centerLng == null) return true;
      if (u.lastKnownLat == null || u.lastKnownLng == null) {
        // Still notify FIN-linked residents when GPS is unknown but place matches.
        return Boolean(u.nationalIdHash);
      }
      return this.distance(a.centerLat, a.centerLng, u.lastKnownLat, u.lastKnownLng) <= a.radiusKm;
    });

    if (users.length) {
      const place = [a.kebele, a.woreda, a.zone, a.region].filter(Boolean).join(', ');
      const voiceBody = a.isNational
        ? a.body
        : `${a.body} Location: ${place || 'targeted area'}.`;

      await this.p.notification.createMany({
        data: users.map((u) => ({
          userId: u.id,
          title: a.title,
          body: voiceBody,
          alertId: a.id,
          priority:
            a.severity === 'CRITICAL' ? 'CRITICAL' : a.severity === 'HIGH' ? 'HIGH' : 'NORMAL',
          data: {
            category: a.category,
            severity: a.severity,
            region: a.region,
            zone: a.zone,
            woreda: a.woreda,
            kebele: a.kebele,
            voice: true,
            place,
          } as Prisma.InputJsonValue,
        })),
      });

      await this.p.alertTarget.createMany({
        data: users.map((u) => ({
          alertId: a.id,
          userId: u.id,
          region: a.region,
          deliveredAt: new Date(),
        })),
        skipDuplicates: true,
      });

      await this.fcm.send(
        users.flatMap((u) => u.fcmTokens),
        a.title,
        voiceBody,
        {
          alertId: a.id,
          category: a.category,
          severity: a.severity,
          voice: 'true',
          place: place || '',
        },
      );
    }

    return { count: users.length };
  }

  private distance(a: number, b: number, c: number, d: number) {
    const r = Math.PI / 180;
    const x =
      Math.sin(((c - a) * r) / 2) ** 2 +
      Math.cos(a * r) * Math.cos(c * r) * Math.sin(((d - b) * r) / 2) ** 2;
    return 12742 * Math.asin(Math.sqrt(x));
  }
}

@Processor('notifications')
export class NotificationProcessor extends WorkerHost {
  constructor(private s: NotificationsService) {
    super();
  }
  async process(j: Job) {
    if (j.name === 'fanout') return this.s.fanout(j.data.alertId);
  }
}

@ApiTags('notifications')
@ApiBearerAuth()
@UseGuards(JwtAuthGuard)
@Controller('notifications')
export class NotificationsController {
  constructor(private s: NotificationsService) {}
  @Get() list(@CurrentUser() u: any) {
    return this.s.list(u.sub);
  }
  @Patch(':id/read') read(@Param('id') id: string, @CurrentUser() u: any) {
    return this.s.read(id, u.sub);
  }
}
