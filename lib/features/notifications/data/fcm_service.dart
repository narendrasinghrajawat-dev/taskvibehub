import 'dart:async';
import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:firebase_auth/firebase_auth.dart';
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
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;
  final DeviceInfoPlugin _deviceInfo;

  StreamSubscription<String>? _tokenRefreshSub;
  StreamSubscription<RemoteMessage>? _foregroundMessageSub;

  FcmService(
      this._messaging,
      this._secureStorage,
      this._localNotifications, {
        TelemetryService? telemetry,
        FirebaseFirestore? firestore,
        FirebaseAuth? auth,
        DeviceInfoPlugin? deviceInfo,
      })  : _telemetry = telemetry,
        _firestore = firestore ?? FirebaseFirestore.instance,
        _auth = auth ?? FirebaseAuth.instance,
        _deviceInfo = deviceInfo ?? DeviceInfoPlugin();

  Future<String> _getDeviceId() async {
    try {
      if (kIsWeb) return 'web_device';
      if (Platform.isAndroid) {
        final info = await _deviceInfo.androidInfo;
        return info.id.isNotEmpty ? info.id : 'android_device';
      }
      if (Platform.isIOS) {
        final info = await _deviceInfo.iosInfo;
        final id = info.identifierForVendor;
        return (id != null && id.isNotEmpty) ? id : 'ios_device';
      }
    } catch (e, stack) {
      await _telemetry?.recordError(e, stack, reason: 'fcm_device_id');
    }
    return 'unknown_device';
  }

  String _platformName() {
    if (kIsWeb) return 'web';
    if (Platform.isAndroid) return 'android';
    if (Platform.isIOS) return 'ios';
    return 'other';
  }

  Future<void> syncTokenToFirestore([String? explicitToken]) async {
    final user = _auth.currentUser;

    if (user == null) return;

    final token = explicitToken ?? await _messaging.getToken();

    if (token == null || token.isEmpty) return;

    final deviceId = await _getDeviceId();

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('devices')
          .doc(deviceId)
          .set({
        'fcmToken': token,
        'platform': _platformName(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } catch (e, stack) {
      debugPrint('FCM Firestore sync failed: $e');
      await _telemetry?.recordError(e, stack, reason: 'fcm_firestore_sync');
    }
  }

  Future<void> removeCurrentDeviceToken() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final deviceId = await _getDeviceId();

    try {
      await _firestore
          .collection('users')
          .doc(user.uid)
          .collection('devices')
          .doc(deviceId)
          .delete();
    } catch (e, stack) {
      debugPrint('FCM device delete failed: $e');
      await _telemetry?.recordError(e, stack, reason: 'fcm_device_delete');
    }
  }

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
        await syncTokenToFirestore(token);
      }

      await _tokenRefreshSub?.cancel();
      _tokenRefreshSub = _messaging.onTokenRefresh.listen(
            (newToken) async {
          if (newToken.isNotEmpty) {
            debugPrint('FCM Token refreshed');
            await _secureStorage.saveFcmToken(newToken);
            await syncTokenToFirestore(newToken);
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
