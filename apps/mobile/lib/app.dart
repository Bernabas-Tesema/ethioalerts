import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/l10n/locale_provider.dart';
import 'core/router/app_router.dart';
import 'core/services/alert_voice_service.dart';
import 'core/theme/app_theme.dart';
import 'l10n/app_localizations.dart';

class EthioAlertApp extends ConsumerWidget {
  const EthioAlertApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'EthioAlert',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: appRouter,
      locale: locale,
      supportedLocales: AppLocales.supported,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) {
            AlertVoiceService.instance.unlockAudio();
          },
          child: ColoredBox(
            color: AppColors.canvas,
            child: child ??
                const Center(
                  child: Text('Loading EthioAlert…'),
                ),
          ),
        );
      },
    );
  }
}
