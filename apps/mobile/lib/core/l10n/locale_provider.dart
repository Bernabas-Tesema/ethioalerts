import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../network/api_endpoints.dart';
import '../network/dio_client.dart';
import '../network/session.dart';
import '../services/alert_voice_service.dart';
import '../storage/local_storage.dart';

/// Supported Ethiopian + English locales for EthioAlert.
abstract final class AppLocales {
  static const en = Locale('en');
  static const am = Locale('am');
  static const om = Locale('om');
  static const ti = Locale('ti');
  static const so = Locale('so');

  static const supported = <Locale>[en, am, om, ti, so];

  /// API / Prisma Language enum value.
  static String toApi(String code) => code.toUpperCase();

  static String fromApi(String? api) {
    final v = (api ?? 'EN').toLowerCase();
    return supported.any((l) => l.languageCode == v) ? v : 'en';
  }

  static String ttsLanguage(String code) => switch (code) {
        'am' => 'am-ET',
        'om' => 'om-ET',
        'ti' => 'ti-ET',
        'so' => 'so-SO',
        _ => 'en-US',
      };
}

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(_readStored());

  static Locale _readStored() {
    try {
      final code = LocalStorage.settings.get('languageCode', defaultValue: 'en') as String;
      return Locale(AppLocales.fromApi(code));
    } catch (_) {
      return AppLocales.en;
    }
  }

  Future<void> setLocale(String languageCode) async {
    final code = AppLocales.fromApi(languageCode);
    state = Locale(code);
    try {
      await LocalStorage.settings.put('languageCode', code);
    } catch (_) {}

    await AlertVoiceService.instance.setLanguageCode(code);

    try {
      if (Session.accessToken != null) {
        await createDio().patch(ApiEndpoints.me, data: {'language': AppLocales.toApi(code)});
      }
    } catch (_) {}
  }
}

final localeProvider = StateNotifierProvider<LocaleNotifier, Locale>((_) => LocaleNotifier());
