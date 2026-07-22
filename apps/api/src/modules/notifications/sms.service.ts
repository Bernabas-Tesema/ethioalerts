import { Injectable, Logger, ServiceUnavailableException } from '@nestjs/common';
import { ConfigService } from '@nestjs/config';

@Injectable()
export class SmsService {
  private readonly logger = new Logger(SmsService.name);

  constructor(private readonly config: ConfigService) {}

  /** Normalize Ethiopian mobile numbers to E.164 (+2519XXXXXXXX). */
  toE164(raw: string): string {
    const digits = raw.replace(/\D/g, '');
    if (digits.startsWith('251') && digits.length === 12) return `+${digits}`;
    if (digits.startsWith('0') && digits.length === 10) return `+251${digits.slice(1)}`;
    if (digits.length === 9 && digits.startsWith('9')) return `+251${digits}`;
    if (raw.trim().startsWith('+') && digits.length >= 10) return `+${digits}`;
    return raw.trim().startsWith('+') ? raw.trim() : `+${digits}`;
  }

  async sendOtp(destination: string, code: string): Promise<void> {
    if (destination.includes('@')) {
      this.logger.warn(`Email OTP delivery is not configured; code for ${destination}: ${code}`);
      return;
    }

    const to = this.toE164(destination);
    const body = `EthioAlert verification code: ${code}. Valid for 10 minutes. Do not share this code.`;

    const twilioSid = this.config.get<string>('sms.twilioAccountSid');
    const twilioToken = this.config.get<string>('sms.twilioAuthToken');
    const twilioFrom = this.config.get<string>('sms.twilioFrom');

    if (twilioSid && twilioToken && twilioFrom) {
      await this.sendViaTwilio(to, body, twilioSid, twilioToken, twilioFrom);
      return;
    }

    const atUsername = this.config.get<string>('sms.africasTalkingUsername');
    const atApiKey = this.config.get<string>('sms.africasTalkingApiKey');
    const atFrom = this.config.get<string>('sms.africasTalkingFrom');

    if (atUsername && atApiKey) {
      await this.sendViaAfricasTalking(to, body, atUsername, atApiKey, atFrom);
      return;
    }

    throw new ServiceUnavailableException(
      'SMS provider is not configured. Set TWILIO_* or AFRICASTALKING_* in .env to send real OTPs.',
    );
  }

  private async sendViaTwilio(
    to: string,
    body: string,
    accountSid: string,
    authToken: string,
    from: string,
  ): Promise<void> {
    const url = `https://api.twilio.com/2010-04-01/Accounts/${accountSid}/Messages.json`;
    const auth = Buffer.from(`${accountSid}:${authToken}`).toString('base64');
    const form = new URLSearchParams({ To: to, From: from, Body: body });

    const response = await fetch(url, {
      method: 'POST',
      headers: {
        Authorization: `Basic ${auth}`,
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: form.toString(),
    });

    const text = await response.text();
    if (!response.ok) {
      this.logger.error(`Twilio SMS failed (${response.status}): ${text}`);
      throw new ServiceUnavailableException('Failed to send SMS verification code. Please try again.');
    }
    this.logger.log(`Twilio SMS sent to ${to}`);
  }

  private async sendViaAfricasTalking(
    to: string,
    body: string,
    username: string,
    apiKey: string,
    from?: string,
  ): Promise<void> {
    const form = new URLSearchParams({
      username,
      to,
      message: body,
      ...(from ? { from } : {}),
    });

    const response = await fetch('https://api.africastalking.com/version1/messaging', {
      method: 'POST',
      headers: {
        apiKey,
        Accept: 'application/json',
        'Content-Type': 'application/x-www-form-urlencoded',
      },
      body: form.toString(),
    });

    const text = await response.text();
    if (!response.ok) {
      this.logger.error(`Africa's Talking SMS failed (${response.status}): ${text}`);
      throw new ServiceUnavailableException('Failed to send SMS verification code. Please try again.');
    }
    this.logger.log(`Africa's Talking SMS sent to ${to}`);
  }
}
