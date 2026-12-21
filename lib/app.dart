import 'package:flutter/material.dart';
import 'services/confirmation_gate.dart';


import 'screens/home/home_screen.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'services/charging_telemetry_service.dart';
import 'services/settings_service.dart';
import 'theme/app_theme.dart';
import 'widgets/arc_reactor_charging_dialog.dart';

/// Root application widget with theme + onboarding routing.
class Meldur AI (DURMUŞ)App extends StatefulWidget {
  const Meldur AI (DURMUŞ)App({super.key});

  /// Global key for overlay dialogs and system-level screen pushes.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  State<Meldur AI (DURMUŞ)App> createState() => _Meldur AI (DURMUŞ)AppState();
}

class _Meldur AI (DURMUŞ)AppState extends State<Meldur AI (DURMUŞ)App> {
  final _settings = SettingsService.instance;
  bool _chargingHudModalOpen = false;

  @override
  void initState() {
    super.initState();
    ConfirmationGate.instance.registerPrompt(({required action, required details}) async {
      final ctx = Meldur AI (DURMUŞ)App.navigatorKey.currentContext;
      if (ctx == null) return false;
      final result = await showDialog<bool>(
        context: ctx,
        barrierDismissible: false,
        builder: (dialogCtx) => AlertDialog(
          backgroundColor: const Color(0xFF14161A),
          title: Text(
            action,
            style: const TextStyle(color: Color(0xFFD4AF37)),
          ),
          content: Text(
            details,
            style: const TextStyle(color: Colors.white),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogCtx).pop(false),
              child: const Text('İptal'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogCtx).pop(true),
              child: const Text('Onayla'),
            ),
          ],
        ),
      );
      return result ?? false;
    });
    _settings.addListener(_onSettingsChanged);
    ChargingTelemetryService.instance.showCinematicHud
        .addListener(_onChargingHudTriggered);
  }

  @override
  void dispose() {
    ChargingTelemetryService.instance.showCinematicHud
        .removeListener(_onChargingHudTriggered);
    _settings.removeListener(_onSettingsChanged);
    ConfirmationGate.instance.clearPrompt();
    super.dispose();
  }

  void _onChargingHudTriggered() {
    if (ChargingTelemetryService.instance.showCinematicHud.value &&
        !_chargingHudModalOpen) {
      ChargingTelemetryService.instance.showCinematicHud.value = false;
      final nav = Meldur AI (DURMUŞ)App.navigatorKey.currentState;
      if (nav != null) {
        _chargingHudModalOpen = true;
        showDialog(
          context: nav.context,
          barrierColor: Colors.black.withValues(alpha: 0.7),
          builder: (_) => const ArcReactorChargingDialog(),
        ).whenComplete(() {
          _chargingHudModalOpen = false;
        });
      }
    }
  }

  void _onSettingsChanged() {
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: Meldur AI (DURMUŞ)App.navigatorKey,
      title: 'Meldur AI',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: _settings.themeMode,
      home: _settings.onboardingComplete
          ? const HomeScreen()
          : OnboardingScreen(onFinished: () => setState(() {})),
    );
  }
}
