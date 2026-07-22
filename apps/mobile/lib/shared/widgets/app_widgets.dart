import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../l10n/app_localizations.dart';

abstract final class AppAssets {
  static const mapIcon = 'assets/icons/map.png';
  static const profileIcon = 'assets/icons/profile.png';
  static const helpIcon = 'assets/icons/help.png';
  static const alertsIcon = 'assets/icons/alerts.png';
}

class _SafeAssetImage extends StatelessWidget {
  const _SafeAssetImage({
    required this.asset,
    required this.fallback,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
  });

  final String asset;
  final IconData fallback;
  final double? width;
  final double? height;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      width: width,
      height: height,
      fit: fit,
      filterQuality: FilterQuality.high,
      errorBuilder: (_, __, ___) => Icon(fallback, size: (width ?? 24) * 0.9, color: AppColors.primary),
    );
  }
}

class AlertSeverityChip extends StatelessWidget {
  const AlertSeverityChip({required this.severity, super.key});
  final String severity;

  @override
  Widget build(BuildContext context) {
    final color = switch (severity.toLowerCase()) {
      'critical' => AppColors.alert,
      'warning' => AppColors.warning,
      'caution' => AppColors.caution,
      _ => AppColors.safe,
    };
    return Chip(
      label: Text(severity.toUpperCase()),
      labelStyle: TextStyle(color: color.computeLuminance() < .45 ? Colors.white : AppColors.ink),
      backgroundColor: color,
      side: BorderSide.none,
    );
  }
}

class EthioBottomNav extends StatelessWidget {
  const EthioBottomNav({required this.currentIndex, required this.onTap, super.key});
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return NavigationBar(
      selectedIndex: currentIndex,
      onDestinationSelected: onTap,
      height: 76,
      backgroundColor: Colors.white,
      indicatorColor: AppColors.primary.withValues(alpha: 0.10),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: [
        NavigationDestination(
          icon: _NavAssetIcon(asset: AppAssets.alertsIcon, selected: false, fallback: Icons.campaign_outlined),
          selectedIcon: _NavAssetIcon(asset: AppAssets.alertsIcon, selected: true, fallback: Icons.campaign_rounded),
          label: l10n.navAlerts,
        ),
        NavigationDestination(
          icon: _NavAssetIcon(asset: AppAssets.mapIcon, selected: false, fallback: Icons.map_outlined),
          selectedIcon: _NavAssetIcon(asset: AppAssets.mapIcon, selected: true, fallback: Icons.map_rounded),
          label: l10n.navMap,
        ),
        NavigationDestination(
          icon: _NavAssetIcon(asset: AppAssets.helpIcon, selected: false, fallback: Icons.health_and_safety_outlined),
          selectedIcon: _NavAssetIcon(asset: AppAssets.helpIcon, selected: true, fallback: Icons.health_and_safety_rounded),
          label: l10n.navHelp,
        ),
        NavigationDestination(
          icon: _NavAssetIcon(
            asset: AppAssets.profileIcon,
            selected: false,
            circular: true,
            fallback: Icons.person_outline,
          ),
          selectedIcon: _NavAssetIcon(
            asset: AppAssets.profileIcon,
            selected: true,
            fallback: Icons.person,
            circular: true,
          ),
          label: l10n.navProfile,
        ),
      ],
    );
  }
}

class _NavAssetIcon extends StatelessWidget {
  const _NavAssetIcon({
    required this.asset,
    required this.selected,
    required this.fallback,
    this.circular = false,
  });

  final String asset;
  final bool selected;
  final bool circular;
  final IconData fallback;

  @override
  Widget build(BuildContext context) {
    final image = _SafeAssetImage(
      asset: asset,
      fallback: fallback,
      width: circular ? 26 : 30,
      height: circular ? 26 : 30,
    );

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      curve: Curves.easeOutCubic,
      width: 44,
      height: 44,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: selected ? Colors.white : const Color(0xFFF3F6F8),
        borderRadius: BorderRadius.circular(circular ? 22 : 14),
        border: Border.all(
          color: selected ? AppColors.primary.withValues(alpha: 0.22) : const Color(0xFFE4EBEF),
        ),
        boxShadow: selected
            ? [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.14),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ]
            : const [],
      ),
      child: circular
          ? ClipOval(child: ColoredBox(color: Colors.white, child: image))
          : image,
    );
  }
}

class ProfileAvatarBadge extends StatelessWidget {
  const ProfileAvatarBadge({this.radius = 40, super.key});
  final double radius;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: radius * 2,
      height: radius * 2,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        border: Border.all(color: AppColors.alert.withValues(alpha: 0.18), width: 2),
        boxShadow: [
          BoxShadow(
            color: AppColors.alert.withValues(alpha: 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(10),
      child: _SafeAssetImage(
        asset: AppAssets.profileIcon,
        fallback: Icons.person,
        fit: BoxFit.contain,
      ),
    );
  }
}

class MapHeroBadge extends StatelessWidget {
  const MapHeroBadge({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 56,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE4EBEF)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(8),
      child: const _SafeAssetImage(
        asset: AppAssets.mapIcon,
        fallback: Icons.map_rounded,
        fit: BoxFit.contain,
      ),
    );
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});
  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

class EmptyState extends StatelessWidget {
  const EmptyState({required this.message, super.key});
  final String message;
  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Text(message, textAlign: TextAlign.center),
        ),
      );
}
