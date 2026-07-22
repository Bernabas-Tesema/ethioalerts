import { Module } from '@nestjs/common';
import { BullModule } from '@nestjs/bullmq';
import { AlertFanoutProcessor } from './alert-fanout.processor';
import { FcmService } from './fcm.service';
import { NotificationsController, NotificationProcessor, NotificationsService } from './notifications.service';

@Module({
  imports: [BullModule.registerQueue({ name: 'notifications' }, { name: 'alert-fanout' })],
  controllers: [NotificationsController],
  providers: [NotificationsService, NotificationProcessor, AlertFanoutProcessor, FcmService],
  exports: [NotificationsService, FcmService],
})
export class NotificationsModule {}
