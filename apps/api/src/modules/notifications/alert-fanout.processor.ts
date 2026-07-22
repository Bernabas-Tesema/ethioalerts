import { Processor, WorkerHost } from '@nestjs/bullmq';
import { Job } from 'bullmq';
import { NotificationsService } from './notifications.service';

@Processor('alert-fanout')
export class AlertFanoutProcessor extends WorkerHost {
  constructor(private readonly notifications: NotificationsService) { super(); }
  process(job: Job<{ alertId: string }>) { return this.notifications.fanout(job.data.alertId); }
}
