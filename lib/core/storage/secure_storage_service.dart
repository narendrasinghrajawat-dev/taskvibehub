
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class SecureStorageService {
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(),
  );

  static const _fcmTokenKey = 'fcm_token';
  static const _lastWsUrlKey = 'last_ws_url';


  Future<void> saveFcmToken(String token) =>
      _storage.write(key: _fcmTokenKey, value: token);

  Future<String?> readFcmToken() => _storage.read(key: _fcmTokenKey);

  Future<void> saveWsUrl(String url) =>
      _storage.write(key: _lastWsUrlKey, value: url);

  Future<String?> readWsUrl() => _storage.read(key: _lastWsUrlKey);

  Future<void> clearSessionCache() async {
    await _storage.delete(key: _fcmTokenKey);
  }
}