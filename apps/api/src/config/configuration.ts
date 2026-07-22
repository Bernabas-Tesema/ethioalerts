export default () => ({
  port: parseInt(process.env.API_PORT || process.env.PORT || '3000', 10),
  jwt: {
    secret: process.env.JWT_ACCESS_SECRET || process.env.JWT_SECRET || 'change_me_access_secret_min_32_chars!!',
    refreshSecret: process.env.JWT_REFRESH_SECRET || process.env.JWT_SECRET || 'change_me_refresh_secret_min_32_chars!',
    accessTtl: process.env.JWT_ACCESS_EXPIRES_IN || process.env.JWT_ACCESS_TTL || '15m',
    refreshTtl: process.env.JWT_REFRESH_EXPIRES_IN || process.env.JWT_REFRESH_TTL || '7d',
  },
  redis: {
    url: process.env.REDIS_URL || `redis://${process.env.REDIS_HOST || 'localhost'}:${process.env.REDIS_PORT || '6379'}`,
  },
  otpDeliveryEnabled: process.env.OTP_DELIVERY_ENABLED === 'true',
  nationalIdEnabled: process.env.NATIONAL_ID_ENABLED === 'true',
  corsOrigins: process.env.CORS_ORIGINS?.split(',') ?? true,
  uploadDir: process.env.UPLOAD_DIR || './uploads',
  sms: {
    twilioAccountSid: process.env.TWILIO_ACCOUNT_SID || '',
    twilioAuthToken: process.env.TWILIO_AUTH_TOKEN || '',
    twilioFrom: process.env.TWILIO_FROM_NUMBER || '',
    africasTalkingUsername: process.env.AFRICASTALKING_USERNAME || '',
    africasTalkingApiKey: process.env.AFRICASTALKING_API_KEY || '',
    africasTalkingFrom: process.env.AFRICASTALKING_FROM || '',
  },
});
