abstract final class ApiEndpoints {
  static const otpRequest = '/auth/otp/request';
  static const otpVerify = '/auth/otp/verify';
  static const register = '/auth/register';
  static const logout = '/auth/logout';
  static const refresh = '/auth/refresh';
  static const alerts = '/alerts';
  static String alert(String id) => '/alerts/$id';
  static const reports = '/reports';
  static const sos = '/sos';
  static String cancelSos(String id) => '/sos/$id/cancel';
  static const safeCheckIn = '/sos/safe-checkin';
  static const nearbyResources = '/resources/nearby';
  static const dangerZones = '/gis/danger-zones';
  static const notifications = '/notifications';
  static String notificationRead(String id) => '/notifications/$id/read';
  static const me = '/users/me';
}
