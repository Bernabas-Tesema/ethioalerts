import { BullModule } from '@nestjs/bullmq';
import { Module } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';
import { ThrottlerModule } from '@nestjs/throttler';
import { AdminModule } from './modules/admin/admin.module';
import { AlertsModule } from './modules/alerts/alerts.module';
import { AnalyticsModule } from './modules/analytics/analytics.module';
import { AuthModule } from './modules/auth/auth.module';
import { GisModule } from './modules/gis/gis.module';
import { HealthModule } from './modules/health/health.module';
import { HospitalsModule } from './modules/hospitals/hospitals.module';
import { MissingPersonsModule } from './modules/missing-persons/missing-persons.module';
import { NotificationsModule } from './modules/notifications/notifications.module';
import { RealtimeModule } from './modules/realtime/realtime.module';
import { ReportsModule } from './modules/reports/reports.module';
import { ResourcesModule } from './modules/resources/resources.module';
import { SosModule } from './modules/sos/sos.module';
import { UsersModule } from './modules/users/users.module';
import { VerificationModule } from './modules/verification/verification.module';
import { AppConfigModule } from './config/config.module';
import { RolesGuard } from './common/guards/roles.guard';
import { PrismaModule } from './prisma/prisma.module';
import { RedisModule } from './redis/redis.module';

@Module({
  imports: [
    AppConfigModule, PrismaModule, RedisModule,
    ThrottlerModule.forRoot([{ ttl: 60_000, limit: 100 }]),
    BullModule.forRootAsync({ inject: [ConfigService], useFactory: (config: ConfigService) => ({ connection: { url: config.get<string>('redis.url') } }) }),
    AuthModule, UsersModule, AlertsModule, NotificationsModule, SosModule, ReportsModule, ResourcesModule, HealthModule,
    GisModule, HospitalsModule, MissingPersonsModule, VerificationModule, AdminModule, AnalyticsModule, RealtimeModule,
  ],
  providers: [RolesGuard],
})
export class AppModule {}
