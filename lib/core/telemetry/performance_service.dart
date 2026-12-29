
import 'package:firebase_performance/firebase_performance.dart';
import 'package:flutter/foundation.dart';
import 'package:task_vibe_hub/core/telemetry/telemetry_service.dart';

class PerformanceService {
  PerformanceService(
      this._performance, {
        TelemetryService? telemetry,
      }) : _telemetry = telemetry;

  final FirebasePerformance _performance;
  final TelemetryService? _telemetry;

  Future<void> init() async {
    try {
      await _performance.setPerformanceCollectionEnabled(!kDebugMode);
    } catch (e, stack) {
      debugPrint('Performance init failed: $e');
      await _telemetry?.recordError(e, stack, reason: 'performance_init');
    }
  }

  Future<T> traceAction<T>({
    required String name,
    required Future<T> Function() action,
    Map<String, String>? attributes,
  }) async {
    final trace = _performance.newTrace(name);
    if (attributes != null) {
      for (final entry in attributes.entries) {
        trace.putAttribute(entry.key, entry.value);
      }
    }

    await trace.start();
    try {
      return await action();
    } catch (e, stack) {
      trace.putAttribute('status', 'error');
      await _telemetry?.recordError(e, stack, reason: 'perf_$name');
      rethrow;
    } finally {
      await trace.stop();
    }
  }

  HttpMetric newHttpMetric(String url, HttpMethod method) {
    return _performance.newHttpMetric(url, method);
  }
}