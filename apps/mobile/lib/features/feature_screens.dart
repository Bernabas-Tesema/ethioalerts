import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../core/l10n/locale_provider.dart';
import '../core/theme/app_theme.dart';
import '../core/config/env.dart';
import '../core/services/alert_voice_service.dart';
import '../l10n/app_localizations.dart';
import '../shared/widgets/app_widgets.dart';
import 'alerts/alerts_provider.dart';
import 'auth/auth_provider.dart';
import 'location/location_service.dart';
import 'notifications/notifications_provider.dart';
import 'profile/profile_provider.dart';
import 'reports/reports_provider.dart';
import 'resources/resources_provider.dart';
import 'sos/sos_provider.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Future<void>(() async {
      await ref.read(authProvider.notifier).restoreSession();
      await Future<void>.delayed(const Duration(milliseconds: 1200));
      if (!mounted) return;
      context.go(ref.read(authProvider).isAuthenticated ? '/home' : '/login');
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.shield, size: 88, color: Colors.white),
                const SizedBox(height: 20),
                Text(
                  l10n.appName,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 40,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  l10n.tagline,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.white70, fontSize: 16),
                ),
                const SizedBox(height: 28),
                const SizedBox(
                  width: 28,
                  height: 28,
                  child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2.5),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InfoPage(
      title: l10n.onboardingTitle,
      message: l10n.onboardingMessage,
      action: l10n.continueAction,
      onAction: () => context.go('/login'),
      icon: Icons.volunteer_activism,
    );
  }
}

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> with SingleTickerProviderStateMixin {
  static const demoPhone = '0979858938';
  late final TextEditingController _phone;
  late final AnimationController _enter;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _phone = TextEditingController(text: demoPhone);
    _enter = AnimationController(vsync: this, duration: const Duration(milliseconds: 700))..forward();
  }

  @override
  void dispose() {
    _phone.dispose();
    _enter.dispose();
    super.dispose();
  }

  String _digits(String value) => value.replaceAll(RegExp(r'\D'), '');

  Future<void> _continue() async {
    final phone = _digits(_phone.text);
    if (phone.isEmpty) {
      setState(() => _error = 'Enter your phone number.');
      return;
    }
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      await ref.read(authProvider.notifier).requestOtp(phone, purpose: 'LOGIN');
    } catch (_) {
      if (mounted) setState(() => _error = 'Could not send the verification code. Check your connection.');
      return;
    }
    if (!mounted) return;
    ref.read(demoPhoneProvider.notifier).state = phone;
    context.go('/otp');
  }

  @override
  Widget build(BuildContext context) {
    final slide = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(CurvedAnimation(parent: _enter, curve: Curves.easeOutCubic));
    final fade = CurvedAnimation(parent: _enter, curve: Curves.easeOut);

    return _AuthScaffold(
      eyebrow: 'WELCOME BACK',
      title: 'Your safety,\nwithin reach.',
      message: 'Sign in with your phone to receive trusted emergency alerts.',
      form: [
        FadeTransition(
          opacity: fade,
          child: SlideTransition(
            position: slide,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _AuthTextField(
                  label: 'Phone number',
                  hint: '0979858938',
                  icon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                  controller: _phone,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 10),
                  Text(_error!, style: const TextStyle(color: AppColors.alert, fontWeight: FontWeight.w600)),
                ],
                const SizedBox(height: 20),
                SizedBox(
                  height: 54,
                  child: FilledButton.icon(
                    onPressed: _busy ? null : _continue,
                    icon: _busy
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Icon(Icons.arrow_forward_rounded),
                    label: Text(_busy ? 'Connecting…' : 'Continue securely'),
                  ),
                ),
                const SizedBox(height: 14),
                TextButton(
                  onPressed: () => context.go('/register'),
                  child: const Text('New to EthioAlert? Create an account'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});
  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}
class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController(), _phone = TextEditingController(), _fin = TextEditingController();
  final _region = TextEditingController(text: 'Addis Ababa');
  final _zone = TextEditingController();
  final _woreda = TextEditingController();
  final _kebele = TextEditingController();
  String? _error;
  bool _busy = false;
  @override void dispose() {
    _name.dispose(); _phone.dispose(); _fin.dispose();
    _region.dispose(); _zone.dispose(); _woreda.dispose(); _kebele.dispose();
    super.dispose();
  }
  String _normalizePhone(String value) => value.replaceAll(RegExp(r'\D'), '');
  Future<void> _register() async {
    final phone = _normalizePhone(_phone.text);
    if (_name.text.trim().isEmpty || phone.isEmpty) { setState(() => _error = 'Name and phone number are required.'); return; }
    if (_fin.text.trim().isEmpty) { setState(() => _error = 'FIN (National ID) is required to receive place-based alerts.'); return; }
    if (_region.text.trim().isEmpty) { setState(() => _error = 'Your registered region/place is required.'); return; }
    setState(() { _busy = true; _error = null; });
    try {
      await ref.read(authProvider.notifier).register(
        fullName: _name.text.trim(),
        phone: phone,
        fin: _fin.text.trim(),
        region: _region.text.trim(),
        zone: _zone.text.trim(),
        woreda: _woreda.text.trim(),
        kebele: _kebele.text.trim(),
      );
      if (mounted) context.go('/otp');
    } catch (error) {
      if (!mounted) return;
      final message = error.toString();
      if (message.contains('Account already exists')) {
        setState(() => _error = 'This phone already has an account. Use Sign in instead.');
      } else if (message.contains('connection') ||
          message.contains('SocketException') ||
          message.contains('Connection refused') ||
          message.contains('Failed host lookup') ||
          message.contains('Network is unreachable') ||
          message.contains('timed out') ||
          message.contains('XMLHttpRequest')) {
        setState(() => _error = kIsWeb
            ? 'Could not reach API at ${Env.apiBaseUrl}. Make sure the API is running on this PC (port 3000).'
            : 'Could not reach the server at ${Env.apiBaseUrl}. Phone and PC must be on the same Wi‑Fi.');
      } else {
        setState(() => _error = 'Unable to create account. $message');
      }
    }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    return _AuthScaffold(
      eyebrow: 'JOIN ETHIOALERT',
      title: 'Prepared starts\nwith one step.',
      message: 'Register with National ID FIN and your place so you receive local warnings and voice alerts.',
      form: [
        _AuthTextField(
          label: 'Full name',
          icon: Icons.person_outline_rounded,
          textCapitalization: TextCapitalization.words,
          controller: _name,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          label: 'Phone number',
          hint: '+251 9…',
          icon: Icons.phone_outlined,
          keyboardType: TextInputType.phone,
          controller: _phone,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          label: 'FIN number (National ID)',
          helperText: 'Required — links you to Ethiopian National ID residence for local alerts.',
          icon: Icons.badge_outlined,
          textCapitalization: TextCapitalization.characters,
          controller: _fin,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          label: 'Region',
          hint: 'Addis Ababa',
          icon: Icons.map_outlined,
          controller: _region,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          label: 'Zone (optional)',
          icon: Icons.location_city_outlined,
          controller: _zone,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          label: 'Woreda (optional)',
          icon: Icons.holiday_village_outlined,
          controller: _woreda,
        ),
        const SizedBox(height: 14),
        _AuthTextField(
          label: 'Kebele / specific place (optional)',
          icon: Icons.place_outlined,
          controller: _kebele,
        ),
        if (_error != null) Padding(padding: const EdgeInsets.only(top: 10), child: Text(_error!, style: const TextStyle(color: AppColors.alert))),
        Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(
            'API: ${Env.apiBaseUrl}',
            style: TextStyle(fontSize: 11, color: Colors.black.withValues(alpha: 0.45)),
          ),
        ),
        const SizedBox(height: 20),
        SizedBox(
          height: 54,
          child: FilledButton.icon(
            onPressed: _busy ? null : _register,
            icon: const Icon(Icons.verified_user_outlined),
            label: Text(_busy ? 'Creating…' : 'Create account'),
          ),
        ),
        const SizedBox(height: 14),
        TextButton(
          onPressed: () => context.go('/login'),
          child: const Text('Already have an account? Sign in'),
        ),
      ],
    );
  }
}

class _AuthScaffold extends StatelessWidget {
  const _AuthScaffold({
    required this.eyebrow,
    required this.title,
    required this.message,
    required this.form,
  });

  final String eyebrow;
  final String title;
  final String message;
  final List<Widget> form;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Stack(
        children: [
          const Positioned.fill(child: _AuthAtmosphere()),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) => SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 28),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight - 48),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const _AuthBrand(),
                      const SizedBox(height: 42),
                      Text(
                        eyebrow,
                        style: const TextStyle(
                          color: Color(0xFFA8DADC),
                          fontWeight: FontWeight.w800,
                          fontSize: 12,
                          letterSpacing: 1.5,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        title,
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              height: 1.04,
                              letterSpacing: -0.8,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        message,
                        style: const TextStyle(color: Color(0xFFD4E8EC), fontSize: 15, height: 1.45),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: const [BoxShadow(color: Color(0x33001520), blurRadius: 24, offset: Offset(0, 12))],
                        ),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: form),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AuthAtmosphere extends StatefulWidget {
  const _AuthAtmosphere();

  @override
  State<_AuthAtmosphere> createState() => _AuthAtmosphereState();
}

class _AuthAtmosphereState extends State<_AuthAtmosphere> with SingleTickerProviderStateMixin {
  late final AnimationController _radar;

  @override
  void initState() {
    super.initState();
    _radar = AnimationController(vsync: this, duration: const Duration(milliseconds: 2800))..repeat();
  }

  @override
  void dispose() {
    _radar.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF063B52), AppColors.primary, Color(0xFF13706D)],
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: 40,
            right: -20,
            child: AnimatedBuilder(
              animation: _radar,
              builder: (context, _) => CustomPaint(
                size: const Size(220, 220),
                painter: _RadarPainter(progress: _radar.value),
              ),
            ),
          ),
          const Positioned(top: -70, right: -35, child: _Glow(size: 200, color: Color(0x332A9D8F))),
          const Positioned(top: 260, left: -80, child: _Glow(size: 170, color: Color(0x22FFFFFF))),
        ],
      ),
    );
  }
}

class _RadarPainter extends CustomPainter {
  _RadarPainter({required this.progress});
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width * 0.55, size.height * 0.45);
    for (var i = 0; i < 3; i++) {
      final t = (progress + i / 3) % 1.0;
      final radius = 28 + t * 90;
      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = Colors.white.withValues(alpha: (1 - t) * 0.28);
      canvas.drawCircle(center, radius, paint);
    }
    canvas.drawCircle(center, 8, Paint()..color = AppColors.safe.withValues(alpha: 0.85));
  }

  @override
  bool shouldRepaint(covariant _RadarPainter oldDelegate) => oldDelegate.progress != progress;
}

class _Glow extends StatelessWidget {
  const _Glow({required this.size, required this.color});
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      );
}

class _AuthBrand extends StatefulWidget {
  const _AuthBrand();

  @override
  State<_AuthBrand> createState() => _AuthBrandState();
}

class _AuthBrandState extends State<_AuthBrand> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ScaleTransition(
          scale: Tween(begin: 0.94, end: 1.06).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
          child: const DecoratedBox(
            decoration: BoxDecoration(color: Colors.white, shape: BoxShape.circle),
            child: Padding(
              padding: EdgeInsets.all(8),
              child: Icon(Icons.shield_outlined, color: AppColors.primary, size: 25),
            ),
          ),
        ),
        const SizedBox(width: 10),
        const Text(
          'EthioAlert',
          style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.w800, letterSpacing: -0.5),
        ),
      ],
    );
  }
}

class _AuthTextField extends StatelessWidget {
  const _AuthTextField({
    required this.label,
    required this.icon,
    this.hint,
    this.helperText,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.controller,
  });

  final String label;
  final IconData icon;
  final String? hint;
  final String? helperText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final TextEditingController? controller;

  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        keyboardType: keyboardType,
        textCapitalization: textCapitalization,
        decoration: InputDecoration(
          labelText: label,
          hintText: hint,
          helperText: helperText,
          helperMaxLines: 2,
          prefixIcon: Icon(icon, color: AppColors.primary),
        ),
      );
}

class OtpScreen extends ConsumerStatefulWidget {
  const OtpScreen({super.key});

  @override
  ConsumerState<OtpScreen> createState() => _OtpScreenState();
}

class _OtpScreenState extends ConsumerState<OtpScreen> with SingleTickerProviderStateMixin {
  final _code = TextEditingController();
  late final AnimationController _pulse;
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(vsync: this, duration: const Duration(milliseconds: 1100))..repeat(reverse: true);
  }

  @override
  void dispose() {
    _code.dispose();
    _pulse.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final code = _code.text.trim();
    if (code.isEmpty) { setState(() => _error = 'Enter the verification code.'); return; }
    setState(() {
      _error = null;
      _busy = true;
    });
    try {
      await ref.read(authProvider.notifier).verifyOtp(code);
    } catch (_) {
      if (mounted) setState(() => _error = 'Verification failed. Please check the code and try again.');
      return;
    }
    if (!mounted) return;
    ref.read(authStateProvider.notifier).state = true;
    context.go('/home');
  }

  @override
  Widget build(BuildContext context) {
    final phone = ref.watch(authProvider).phone ?? ref.watch(demoPhoneProvider);
    return _AuthScaffold(
      eyebrow: 'VERIFY',
      title: 'Confirm it is you.',
      message: 'We sent a code to $phone. For this demo use 123456.',
      form: [
        ScaleTransition(
          scale: Tween(begin: 0.97, end: 1.03).animate(CurvedAnimation(parent: _pulse, curve: Curves.easeInOut)),
          child: const Icon(Icons.sms_outlined, size: 42, color: AppColors.primary),
        ),
        const SizedBox(height: 16),
        _AuthTextField(
          label: 'Verification code',
          hint: '123456',
          icon: Icons.lock_outline_rounded,
          keyboardType: TextInputType.number,
          controller: _code,
        ),
        if (_error != null) ...[
          const SizedBox(height: 8),
          Text(_error!, style: const TextStyle(color: AppColors.alert, fontWeight: FontWeight.w600)),
        ],
        const SizedBox(height: 20),
        SizedBox(
          height: 54,
          child: FilledButton(
            onPressed: _busy ? null : _verify,
            child: Text(_busy ? 'Verifying…' : 'Verify and continue'),
          ),
        ),
      ],
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final alerts = ref.watch(alertsProvider);
    final phone = ref.watch(demoPhoneProvider);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.appName),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Text(phone, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
            ),
          ),
          IconButton(onPressed: () => context.push('/notifications'), icon: const Icon(Icons.notifications_none)),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.alert,
        foregroundColor: Colors.white,
        onPressed: () => context.push('/sos'),
        icon: const Icon(Icons.sos),
        label: Text(l10n.sos),
      ),
      bottomNavigationBar: EthioBottomNav(currentIndex: 0, onTap: (i) => _navigate(context, i)),
      body: RefreshIndicator(
        onRefresh: () async => ref.invalidate(alertsProvider),
        child: alerts.when(
          loading: () => const LoadingView(),
          error: (_, __) => EmptyState(message: l10n.unableToLoadAlerts),
          data: (items) => ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(l10n.currentAlerts, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 6),
              Text(l10n.alertsSubtitle),
              const SizedBox(height: 16),
              ...items.map(
                (alert) => Card(
                  child: ListTile(
                    onTap: () => context.push('/alerts/${alert.id}'),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(alert.title, style: const TextStyle(fontWeight: FontWeight.bold)),
                        ),
                        const SizedBox(width: 8),
                        AlertSeverityChip(severity: alert.severity),
                      ],
                    ),
                    subtitle: Text('${alert.placeLabel}\n${alert.message}'),
                    isThreeLine: true,
                    trailing: IconButton(
                      tooltip: l10n.playVoiceWarning,
                      icon: const Icon(Icons.volume_up_rounded),
                      onPressed: () async {
                        await AlertVoiceService.instance.unlockAudio();
                        await AlertVoiceService.instance.speakAlert(
                          id: alert.id,
                          title: alert.title,
                          message: alert.message,
                          severity: alert.severity,
                          place: alert.isNational ? null : alert.placeLabel,
                          force: true,
                          playSiren: !alert.isNational ||
                              alert.severity.toUpperCase() == 'CRITICAL',
                        );
                      },
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 80),
            ],
          ),
        ),
      ),
    );
  }
}

class LiveMapScreen extends ConsumerWidget {
  const LiveMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final lowData = ref.watch(lowDataModeProvider);
    final position = ref.watch(currentPositionProvider).valueOrNull ?? LocationService.fallback;
    final resources = ref.watch(nearbyResourcesProvider((lat: position.latitude, lng: position.longitude))).valueOrNull ?? const <Map<String, dynamic>>[];
    final zones = ref.watch(dangerZonesProvider(null)).valueOrNull ?? const <Map<String, dynamic>>[];
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            const MapHeroBadge(),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Live safety map',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  Text(
                    'Resources & danger zones near you',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.ink.withValues(alpha: 0.55),
                        ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: EthioBottomNav(currentIndex: 1, onTap: (i) => _navigate(context, i)),
      body: Column(
        children: [
          if (lowData)
            MaterialBanner(
              content: const Text('Low data mode is on. Map tiles are paused.'),
              actions: [
                TextButton(
                  onPressed: () => ref.read(lowDataModeProvider.notifier).setEnabled(false),
                  child: const Text('Turn off'),
                ),
              ],
            ),
          Expanded(
            child: lowData
                ? const EmptyState(message: 'Map imagery is paused in low data mode.')
                : FlutterMap(
                    options: MapOptions(
                      initialCenter: LatLng(position.latitude, position.longitude),
                      initialZoom: 12,
                    ),
                    children: [
                      TileLayer(
                        urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                        userAgentPackageName: 'com.example.ethio_alert',
                      ),
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: LatLng(position.latitude, position.longitude),
                            width: 48,
                            height: 48,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(color: AppColors.alert.withValues(alpha: 0.25), width: 2),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.18),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(8),
                              child: Image.asset(
                                AppAssets.profileIcon,
                                fit: BoxFit.contain,
                                errorBuilder: (_, __, ___) =>
                                    const Icon(Icons.person, color: AppColors.alert),
                              ),
                            ),
                          ),
                          ...resources.map((r) => _mapMarker(r, Icons.local_hospital, AppColors.safe)),
                          ...zones.map((z) => _mapMarker(z, Icons.warning_rounded, AppColors.alert)),
                        ],
                      ),
                    ],
                  ),
          ),
          const _Legend(),
        ],
      ),
    );
  }
}

class AlertDetailsScreen extends ConsumerWidget {
  const AlertDetailsScreen({required this.id, super.key});
  final String id;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alert = ref.watch(alertDetailsProvider(id));
    return Scaffold(appBar: AppBar(title: const Text('Alert details')), body: alert.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (_, __) => const EmptyState(message: 'Unable to load this alert.'),
      data: (item) => ListView(padding: const EdgeInsets.all(24), children: [
        AlertSeverityChip(severity: item.severity), const SizedBox(height: 16),
        Text(item.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
        const SizedBox(height: 14), Text(item.message, style: const TextStyle(fontSize: 16, height: 1.5)),
        const SizedBox(height: 24), FilledButton(onPressed: () => context.push('/tips'), child: const Text('View emergency tips')),
      ]),
    ));
  }
}

class ReportIncidentScreen extends ConsumerStatefulWidget {
  const ReportIncidentScreen({super.key});
  @override ConsumerState<ReportIncidentScreen> createState() => _ReportIncidentScreenState();
}
class _ReportIncidentScreenState extends ConsumerState<ReportIncidentScreen> {
  final _description = TextEditingController();
  String _category = 'OTHER', _severity = 'WARNING';
  bool _anonymous = false;
  @override void dispose() { _description.dispose(); super.dispose(); }
  Future<void> _submit() async {
    if (_description.text.trim().isEmpty) { _message(context, 'Describe the incident first.'); return; }
    final p = await LocationService().getCurrentPosition();
    try {
      await ref.read(reportsProvider.notifier).submitReport({'description': _description.text.trim(), 'category': _category, 'severity': _severity, 'lat': p.latitude, 'lng': p.longitude, 'anonymous': _anonymous});
      if (mounted) { _message(context, 'Report sent. Thank you for helping keep your community safe.'); context.pop(); }
    } catch (_) { if (mounted) _message(context, 'Could not submit your report.'); }
  }
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Report an incident')), body: ListView(padding: const EdgeInsets.all(24), children: [
    const Text('Your report helps responders understand what is happening.'),
    const SizedBox(height: 18),
    DropdownButtonFormField(value: _category, items: const ['CONFLICT','FLOOD','FIRE','DISEASE','ACCIDENT','OTHER'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => _category = v!)),
    const SizedBox(height: 14),
    DropdownButtonFormField(value: _severity, items: const ['INFORMATION','CAUTION','WARNING','CRITICAL'].map((v) => DropdownMenuItem(value: v, child: Text(v))).toList(), onChanged: (v) => setState(() => _severity = v!)),
    const SizedBox(height: 14),
    TextField(controller: _description, minLines: 4, maxLines: 6, decoration: const InputDecoration(labelText: 'What happened?')),
    SwitchListTile(contentPadding: EdgeInsets.zero, title: const Text('Submit anonymously'), value: _anonymous, onChanged: (v) => setState(() => _anonymous = v)),
    FilledButton(onPressed: ref.watch(reportsProvider) ? null : _submit, child: Text(ref.watch(reportsProvider) ? 'Submitting…' : 'Submit report')),
  ]));
}

class NearbyHelpScreen extends ConsumerWidget {
  const NearbyHelpScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final position = ref.watch(currentPositionProvider);
    return Scaffold(appBar: AppBar(title: const Text('Nearby help')), bottomNavigationBar: EthioBottomNav(currentIndex: 2, onTap: (i) => _navigate(context, i)), body: position.when(
      loading: () => const LoadingView(),
      error: (_, __) => const EmptyState(message: 'Unable to get your location.'),
      data: (p) => ref.watch(nearbyResourcesProvider((lat: p.latitude, lng: p.longitude))).when(
        loading: () => const LoadingView(),
        error: (_, __) => const EmptyState(message: 'Unable to load nearby help.'),
        data: (items) => ListView(padding: const EdgeInsets.all(16), children: [
          Text('Using ${p.latitude.toStringAsFixed(3)}, ${p.longitude.toStringAsFixed(3)}', style: Theme.of(context).textTheme.bodySmall),
          ...items.map((item) => _HelpTile(icon: Icons.health_and_safety, title: (item['name'] ?? item['title'] ?? 'Emergency resource').toString(), detail: '${item['type'] ?? 'Help'}${item['distance'] != null ? ' • ${item['distance']} km' : ''}')),
          if (items.isEmpty) const EmptyState(message: 'No nearby resources were returned.'),
        ]),
      ),
    ));
  }
}

class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key});
  @override ConsumerState<SosScreen> createState() => _SosScreenState();
}
class _SosScreenState extends ConsumerState<SosScreen> {
  final _messageController = TextEditingController();
  bool _busy = false;
  @override void dispose() { _messageController.dispose(); super.dispose(); }
  Future<void> _send() async {
    setState(() => _busy = true);
    try { final p = await LocationService().getCurrentPosition(); await ref.read(sosProvider.notifier).createSos(lat: p.latitude, lng: p.longitude, message: _messageController.text); }
    catch (_) { if (mounted) _message(context, 'Unable to send SOS.'); }
    finally { if (mounted) setState(() => _busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    final sent = ref.watch(sosProvider) != null;
    return Scaffold(appBar: AppBar(title: const Text('Emergency SOS')), body: Center(child: Padding(padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
    Text(sent ? 'Help request sent' : 'Need urgent help?', style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
    const SizedBox(height: 16), Text(sent ? 'Responders have been notified.' : 'Tap SOS to share your approximate location and request assistance.', textAlign: TextAlign.center),
    if (!sent) ...[const SizedBox(height: 16), TextField(controller: _messageController, decoration: const InputDecoration(labelText: 'Message (optional)'))],
    const SizedBox(height: 36),
    SizedBox(width: 190, height: 190, child: FilledButton(style: FilledButton.styleFrom(shape: const CircleBorder(), backgroundColor: AppColors.alert), onPressed: _busy || sent ? null : _send, child: Text(_busy ? 'SENDING' : 'SOS', style: const TextStyle(fontSize: 32, fontWeight: FontWeight.w900)))),
    const SizedBox(height: 24),
    if (sent) OutlinedButton.icon(onPressed: () async { final p = await LocationService().getCurrentPosition(); await ref.read(sosProvider.notifier).safeCheckIn(lat: p.latitude, lng: p.longitude); if (mounted) _message(context, 'You are marked safe.'); }, icon: const Icon(Icons.check_circle), label: const Text('I am safe — check in')),
    TextButton(onPressed: () async { if (sent) await ref.read(sosProvider.notifier).cancelSos(); if (mounted) context.pop(); }, child: Text(sent ? 'Cancel request' : 'Cancel')),
  ]))));
  }
}

class EmergencyTipsScreen extends StatelessWidget {
  const EmergencyTipsScreen({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('Offline emergency guide')), body: ListView(padding: const EdgeInsets.all(16), children: const [
    _HelpTile(icon: Icons.groups, title: 'Conflict safety', detail: 'Move away from violence, avoid crowds and follow official instructions.'),
    _HelpTile(icon: Icons.water_drop, title: 'Flood safety', detail: 'Move to higher ground. Do not walk or drive through floodwater.'),
    _HelpTile(icon: Icons.local_fire_department, title: 'Fire safety', detail: 'Leave immediately, stay low under smoke and call emergency services.'),
    _HelpTile(icon: Icons.medical_services, title: 'Disease prevention', detail: 'Wash hands, use safe water and seek care for severe symptoms.'),
    _HelpTile(icon: Icons.health_and_safety, title: 'First aid basics', detail: 'Call emergency services and avoid moving seriously injured people.'),
  ]));
}

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});
  @override Widget build(BuildContext context, WidgetRef ref) {
    final notifications = ref.watch(notificationsProvider);
    return Scaffold(appBar: AppBar(title: const Text('Notifications')), body: notifications.when(
      loading: () => const LoadingView(), error: (_, __) => const EmptyState(message: 'Unable to load notifications.'),
      data: (items) => items.isEmpty ? const EmptyState(message: 'You are up to date. New official alerts will appear here.') : ListView(children: items.map((item) => ListTile(
        leading: Icon(Icons.notifications, color: item['read'] == true ? Colors.grey : AppColors.primary),
        title: Text((item['title'] ?? 'Notification').toString()), subtitle: Text((item['body'] ?? item['message'] ?? '').toString()),
        onTap: () => ref.read(notificationsProvider.notifier).markRead(item['id'].toString()),
      )).toList()),
    ));
  }
}

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final profile = ref.watch(profileProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profile)),
      bottomNavigationBar: EthioBottomNav(currentIndex: 3, onTap: (i) => _navigate(context, i)),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          Center(
            child: Column(
              children: [
                const ProfileAvatarBadge(radius: 44),
                const SizedBox(height: 14),
                profile.when(
                  loading: () => Text(l10n.loading),
                  error: (_, __) => Text(
                    l10n.memberFallback,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  data: (u) => Column(
                    children: [
                      Text(
                        (u['fullName'] ?? u['name'] ?? l10n.memberFallback).toString(),
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        (u['phone'] ?? '').toString(),
                        style: TextStyle(color: AppColors.ink.withValues(alpha: 0.6)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.settings_outlined),
                  title: Text(l10n.settings),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/settings'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.language),
                  title: Text(l10n.language),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/language'),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.info_outline),
                  title: Text(l10n.about),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => context.push('/about'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: ListTile(
              leading: const Icon(Icons.logout, color: AppColors.alert),
              title: Text(l10n.logOut, style: const TextStyle(color: AppColors.alert, fontWeight: FontWeight.w600)),
              onTap: () async {
                await ref.read(authProvider.notifier).logout();
                if (context.mounted) context.go('/login');
              },
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final lowData = ref.watch(lowDataModeProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.settings)),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text(l10n.lowDataMode),
            subtitle: Text(l10n.lowDataModeSubtitle),
            value: lowData,
            onChanged: ref.read(lowDataModeProvider.notifier).setEnabled,
          ),
          ListTile(
            title: Text(l10n.emergencyAlerts),
            subtitle: Text(l10n.emergencyAlertsSubtitle),
          ),
        ],
      ),
    );
  }
}

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final selected = ref.watch(localeProvider).languageCode;

    Future<void> choose(String code) async {
      await ref.read(localeProvider.notifier).setLocale(code);
    }

    Widget tile(String code, String title) {
      final active = selected == code;
      return ListTile(
        onTap: () => choose(code),
        leading: Icon(
          active ? Icons.check_circle : Icons.circle_outlined,
          color: active ? AppColors.primary : null,
        ),
        title: Text(title),
        subtitle: active ? Text(l10n.languageSelected) : null,
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.language)),
      body: ListView(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text(l10n.languagePackNote, style: TextStyle(color: AppColors.ink.withValues(alpha: 0.7))),
          ),
          tile('en', l10n.langEnglish),
          tile('am', l10n.langAmharic),
          tile('om', l10n.langOromo),
          tile('ti', l10n.langTigrinya),
          tile('so', l10n.langSomali),
        ],
      ),
    );
  }
}

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return _InfoPage(
      title: l10n.about,
      message: l10n.aboutMessage,
      action: l10n.emergencyTips,
      onAction: () => context.push('/tips'),
      icon: Icons.shield_outlined,
    );
  }
}

class _InfoPage extends StatelessWidget {
  const _InfoPage({
    required this.title,
    required this.message,
    required this.action,
    required this.onAction,
    required this.icon,
  });

  final String title;
  final String message;
  final String action;
  final VoidCallback onAction;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(28),
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, size: 72, color: AppColors.primary),
                const SizedBox(height: 24),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: AppColors.ink,
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, height: 1.4, color: AppColors.ink),
                ),
                const SizedBox(height: 28),
                FilledButton(onPressed: onAction, child: Text(action)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
class _FormPage extends StatelessWidget {
  const _FormPage({required this.title, this.subtitle, required this.fields, required this.action, required this.onAction});
  final String title, action; final String? subtitle; final List<String> fields; final VoidCallback onAction;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Text(title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          if (subtitle != null) ...[
            const SizedBox(height: 8),
            Text(subtitle!),
          ],
          const SizedBox(height: 28),
          ...fields.map(
            (field) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: TextField(
                maxLines: field.contains('details') ? 3 : 1,
                decoration: InputDecoration(labelText: field),
              ),
            ),
          ),
          FilledButton(onPressed: onAction, child: Text(action)),
        ],
      ),
    );
  }
}
class _HelpTile extends StatelessWidget {
  const _HelpTile({required this.icon, required this.title, required this.detail}); final IconData icon; final String title, detail;
  @override Widget build(BuildContext context) => Card(child: ListTile(leading: Icon(icon, color: AppColors.primary), title: Text(title), subtitle: Text(detail), trailing: const Icon(Icons.chevron_right)));
}
class _Legend extends StatelessWidget {
  const _Legend();
  @override Widget build(BuildContext context) => const Padding(padding: EdgeInsets.all(12), child: Wrap(spacing: 12, children: [_LegendItem(color: AppColors.safe, text: 'Safe'), _LegendItem(color: AppColors.caution, text: 'Caution'), _LegendItem(color: AppColors.warning, text: 'Warning'), _LegendItem(color: AppColors.alert, text: 'Critical')]));
}
class _LegendItem extends StatelessWidget {
  const _LegendItem({required this.color, required this.text}); final Color color; final String text;
  @override Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [CircleAvatar(radius: 6, backgroundColor: color), const SizedBox(width: 4), Text(text)]);
}
Marker _mapMarker(Map<String, dynamic> value, IconData icon, Color color) {
  final lat = double.tryParse((value['lat'] ?? value['latitude'] ?? 9.03).toString()) ?? 9.03;
  final lng = double.tryParse((value['lng'] ?? value['longitude'] ?? 38.74).toString()) ?? 38.74;
  return Marker(point: LatLng(lat, lng), child: Icon(icon, color: color, size: 32));
}
void _navigate(BuildContext context, int index) => context.go(switch (index) { 0 => '/home', 1 => '/map', 2 => '/nearby', _ => '/profile' });
void _message(BuildContext context, String text) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
