import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:task_vibe_hub/core/notifications/local_notification_service.dart';
import 'package:task_vibe_hub/core/storage/secure_storage_service.dart';
import 'package:task_vibe_hub/core/telemetry/telemetry_service.dart';

class FcmService {
  final FirebaseMessaging _messaging;
  final SecureStorageService _secureStorage;
  final LocalNotificationService _localNotifications;
  final TelemetryService? _telemetry;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundMessageSub;

  FcmService(
      this._messaging,
      this._secureStorage,
      this._localNotifications, {
        TelemetryService? telemetry,
      }) : _telemetry = telemetry;

  Future<String?> init({
    void Function(RemoteMessage message)? onForegroundMessage,
  }) async {
    await _localNotifications.init();

    try {
      await _messaging.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );

      final token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) {
        debugPrint('FCM Token: $token');
        await _secureStorage.saveFcmToken(token);
      }

      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = _messaging.onTokenRefresh.listen(
            (newToken) async {
          if (newToken.isNotEmpty) {
            debugPrint('FCM Token refreshed');
            await _secureStorage.saveFcmToken(newToken);
          }
        },
        onError: (Object error, StackTrace stack) {
          _telemetry?.recordError(error, stack, reason: 'fcm_token_refresh');
        },
      );

      await _foregroundMessageSub?.cancel();
      _foregroundMessageSub = FirebaseMessaging.onMessage.listen(
            (RemoteMessage message) async {
          final title = message.notification?.title ??
              message.data['title']?.toString() ??
              'TaskVibeHub';
          final body = message.notification?.body ??
              message.data['body']?.toString() ??
              'New notification received';

          await _localNotifications.show(title: title, body: body);
          onForegroundMessage?.call(message);
        },
      );

      return token;
    } catch (e, stack) {
      debugPrint('FCM init failed: $e');
      await _telemetry?.recordError(e, stack, reason: 'fcm_init');
      return null;
    }
  }

  Future<void> dispose() async {
    await _tokenRefreshSub?.cancel();
    _tokenRefreshSub = null;
    await _foregroundMessageSub?.cancel();
    _foregroundMessageSub = null;
  }
}
