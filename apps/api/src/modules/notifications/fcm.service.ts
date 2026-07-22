import { Injectable, Logger } from '@nestjs/common';
import * as admin from 'firebase-admin';
import { existsSync, readFileSync } from 'fs';

@Injectable()
export class FcmService {
  private readonly logger = new Logger(FcmService.name);
  private readonly enabled: boolean;

  constructor() {
    this.enabled = this.initialize();
  }

  private initialize(): boolean {
    try {
      if (admin.apps.length) return true;

      const inline = process.env.FIREBASE_SERVICE_ACCOUNT;
      if (inline) {
        admin.initializeApp({ credential: admin.credential.cert(JSON.parse(inline)) });
        return true;
      }

      const path = process.env.GOOGLE_APPLICATION_CREDENTIALS;
      if (path && existsSync(path)) {
        const parsed = JSON.parse(readFileSync(path, 'utf8'));
        admin.initializeApp({ credential: admin.credential.cert(parsed) });
        return true;
      }

      if (process.env.FCM_PROJECT_ID && process.env.FCM_CLIENT_EMAIL && process.env.FCM_PRIVATE_KEY) {
        admin.initializeApp({
          credential: admin.credential.cert({
            projectId: process.env.FCM_PROJECT_ID,
            clientEmail: process.env.FCM_CLIENT_EMAIL,
            privateKey: process.env.FCM_PRIVATE_KEY.replace(/\\n/g, '\n'),
          }),
        });
        return true;
      }

      this.logger.warn('FCM disabled — no Firebase credentials configured');
      return false;
    } catch (error) {
      this.logger.warn(`FCM disabled: ${(error as Error).message}`);
      return false;
    }
  }

  async send(tokens: string[], title: string, body: string, data: Record<string, string> = {}) {
    const unique = Array.from(new Set(tokens.filter(Boolean)));
    if (!this.enabled || !unique.length) return { sent: 0, skipped: true };
    const result = await admin.messaging().sendEachForMulticast({
      tokens: unique,
      notification: { title, body },
      data,
      android: { priority: 'high' },
      apns: { headers: { 'apns-priority': '10' } },
    });
    return { sent: result.successCount, failed: result.failureCount };
  }
}
