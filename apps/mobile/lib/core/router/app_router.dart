import 'package:go_router/go_router.dart';
import 'package:flutter/material.dart';

import '../../features/feature_screens.dart';
import '../theme/app_theme.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  errorBuilder: (context, state) => Scaffold(
    backgroundColor: AppColors.canvas,
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.warning_amber_rounded, color: AppColors.alert, size: 48),
            const SizedBox(height: 12),
            Text('Navigation error', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 8),
            Text('${state.error}', textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => GoRouter.of(context).go('/'),
              child: const Text('Back to start'),
            ),
          ],
        ),
      ),
    ),
  ),
  routes: [
    GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
    GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
    GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
    GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
    GoRoute(path: '/otp', builder: (_, __) => const OtpScreen()),
    GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),
    GoRoute(path: '/map', builder: (_, __) => const LiveMapScreen()),
    GoRoute(path: '/alerts/:id', builder: (_, state) => AlertDetailsScreen(id: state.pathParameters['id']!)),
    GoRoute(path: '/reports/new', builder: (_, __) => const ReportIncidentScreen()),
    GoRoute(path: '/nearby', builder: (_, __) => const NearbyHelpScreen()),
    GoRoute(path: '/sos', builder: (_, __) => const SosScreen()),
    GoRoute(path: '/tips', builder: (_, __) => const EmergencyTipsScreen()),
    GoRoute(path: '/notifications', builder: (_, __) => const NotificationsScreen()),
    GoRoute(path: '/profile', builder: (_, __) => const ProfileScreen()),
    GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
    GoRoute(path: '/language', builder: (_, __) => const LanguageScreen()),
    GoRoute(path: '/about', builder: (_, __) => const AboutScreen()),
  ],
);
