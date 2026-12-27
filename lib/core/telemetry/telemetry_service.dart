
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';

class TelemetryService {
  final FirebaseAnalytics _analytics;
  final FirebaseCrashlytics _crashlytics;

  TelemetryService(this._analytics, this._crashlytics);

  FirebaseAnalyticsObserver get observer =>
      FirebaseAnalyticsObserver(analytics: _analytics);

  Future<void> setUser(String? uid) async {
    await _analytics.setUserId(id: uid);
    await _crashlytics.setUserIdentifier(uid ?? '');
  }

  Future<void> logEvent(String name, Map<String, Object>? params) async {
    await _analytics.logEvent(name: name, parameters: params);
  }

  Future<void> recordError(Object error, StackTrace stack, {String? reason}) {
    return _crashlytics.recordError(error, stack, reason: reason, fatal: false);
  }
}