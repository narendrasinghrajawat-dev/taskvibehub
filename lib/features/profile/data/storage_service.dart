

import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/foundation.dart';
import 'package:task_vibe_hub/core/telemetry/telemetry_service.dart';

class StorageService {
  StorageService(
      this._storage,
      this._auth, {
        TelemetryService? telemetry,
      }) : _telemetry = telemetry;

  final FirebaseStorage _storage;
  final FirebaseAuth _auth;
  final TelemetryService? _telemetry;

  static const int maxAvatarBytes = 5 * 1024 * 1024; // 5 MB

  Future<String?> uploadAvatar(File file) async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final size = await file.length();
    if (size > maxAvatarBytes) {
      throw Exception('Avatar size must be 5 MB or less.');
    }

    final ref = _storage
        .ref()
        .child('users')
        .child(user.uid)
        .child('avatar.jpg');

    try {
      final metadata = SettableMetadata(contentType: 'image/jpeg');
      await ref.putFile(file, metadata);
      return await ref.getDownloadURL();
    } catch (e, stack) {
      debugPrint('Avatar upload failed: $e');
      await _telemetry?.recordError(e, stack, reason: 'storage_avatar_upload');
      rethrow;
    }
  }
}