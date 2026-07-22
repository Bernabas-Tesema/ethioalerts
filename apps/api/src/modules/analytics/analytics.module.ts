import { Controller, Get, Module, UseGuards } from '@nestjs/common';
import { Role } from '@prisma/client';
import { Roles } from '../../common/decorators/roles.decorator';
import { JwtAuthGuard } from '../../common/guards/jwt-auth.guard';
import { RolesGuard } from '../../common/guards/roles.guard';
import { PrismaService } from '../../prisma/prisma.service';

@Controller('analytics')
@UseGuards(JwtAuthGuard, RolesGuard)
@Roles(Role.GOVERNMENT_AUTHORITY, Role.REGIONAL_ADMINISTRATOR, Role.SUPER_ADMINISTRATOR)
class AnalyticsController {
  constructor(private readonly prisma: PrismaService) {}

  @Get('summary')
  async summary() {
    const [users, activeAlerts, pendingReports, activeSos] = await Promise.all([
      this.prisma.user.count(),
      this.prisma.alert.count({ where: { status: 'PUBLISHED' } }),
      this.prisma.report.count({ where: { status: { in: ['SUBMITTED', 'UNDER_REVIEW'] } } }),
      this.prisma.sosEvent.count({ where: { status: 'ACTIVE' } }),
    ]);
    return { users, activeAlerts, pendingReports, openSos: activeSos, activeSos };
  }

  @Get('regions')
  async regions() {
    const [alerts, users] = await Promise.all([
      this.prisma.alert.groupBy({ by: ['region'], _count: { _all: true } }),
      this.prisma.user.groupBy({ by: ['region'], _count: { _all: true } }),
    ]);

    const map = new Map<string, { name: string; alerts: number; reports: number }>();
    for (const row of alerts) {
      const name = row.region || 'National / Unspecified';
      map.set(name, { name, alerts: row._count._all, reports: 0 });
    }
    // Use citizen density by region as a proxy activity signal when reports lack region.
    for (const row of users) {
      const name = row.region || 'National / Unspecified';
      const existing = map.get(name) || { name, alerts: 0, reports: 0 };
      existing.reports = row._count._all;
      map.set(name, existing);
    }

    const result = [...map.values()].sort((a, b) => b.alerts + b.reports - (a.alerts + a.reports));
    return result.length
      ? result
      : [
          { name: 'Addis Ababa', alerts: 0, reports: 0 },
          { name: 'Oromia', alerts: 0, reports: 0 },
          { name: 'Amhara', alerts: 0, reports: 0 },
          { name: 'Tigray', alerts: 0, reports: 0 },
        ];
  }
}

@Module({ controllers: [AnalyticsController] })
export class AnalyticsModule {}
