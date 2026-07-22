import '../storage/local_storage.dart';

abstract final class Session {
  static const _accessToken = 'accessToken';
  static const _refreshToken = 'refreshToken';
  static const _user = 'user';

  static String? get accessToken => LocalStorage.session.get(_accessToken) as String?;
  static String? get refreshToken => LocalStorage.session.get(_refreshToken) as String?;
  static Map<String, dynamic>? get user {
    final value = LocalStorage.session.get(_user);
    return value is Map ? Map<String, dynamic>.from(value) : null;
  }

  static Future<void> save({
    required String accessToken,
    required String refreshToken,
    required Map<String, dynamic> user,
  }) =>
      LocalStorage.session.putAll({
        _accessToken: accessToken,
        _refreshToken: refreshToken,
        _user: user,
      });

  static Future<void> clear() => LocalStorage.session.clear();
}
