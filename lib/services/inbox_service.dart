import 'package:flutter/services.dart';

import 'email_triage_service.dart';

/// Inbox reading is disabled in this privacy-focused build.
class InboxService {
  static const MethodChannel _channel = MethodChannel('private_agent/inbox');
  InboxService._();
  static final InboxService instance = InboxService._();

  /// Opens overlay settings.
  Future<void> openOverlaySettings() async {
    try {
      await _channel.invokeMethod<void>('openOverlaySettings');
    } catch (_) {}
  }

  /// Opens battery optimization settings.
  Future<void> openBatteryOptimizationSettings() async {
    try {
      await _channel.invokeMethod<void>('openBatteryOptimizationSettings');
    } catch (_) {}
  }
}
