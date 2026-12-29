
import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';
import 'package:task_vibe_hub/core/telemetry/telemetry_service.dart';

class RemoteConfigKeys {
  static const String maintenanceMode = 'maintenance_mode';
  static const String enableAiHints = 'enable_ai_hints';
  static const String welcomeBannerText = 'welcome_banner_text';
}

class RemoteConfigService {
  RemoteConfigService(
      this._remoteConfig, {
        TelemetryService? telemetry,
      }) : _telemetry = telemetry;

  final FirebaseRemoteConfig _remoteConfig;
  final TelemetryService? _telemetry;

  static const Map<String, Object> _defaults = {
    RemoteConfigKeys.maintenanceMode: false,
    RemoteConfigKeys.enableAiHints: false,
    RemoteConfigKeys.welcomeBannerText: 'Stay focused with TaskVibeHub',
  };

  Future<void> init() async {

    try {
      await _remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 10),
          minimumFetchInterval: kDebugMode
              ? const Duration(minutes: 1)
              : const Duration(hours: 12),
        ),
      );

      await _remoteConfig.setDefaults(_defaults);
      await _remoteConfig.fetchAndActivate();
    } catch (e, stack) {
      debugPrint('RemoteConfig init failed: $e');
      await _telemetry?.recordError(e, stack, reason: 'remote_config_init');
    }
  }

  bool get maintenanceMode =>
      _remoteConfig.getBool(RemoteConfigKeys.maintenanceMode);

  bool get enableAiHints =>
      _remoteConfig.getBool(RemoteConfigKeys.enableAiHints);

  String get welcomeBannerText =>
      _remoteConfig.getString(RemoteConfigKeys.welcomeBannerText);
}