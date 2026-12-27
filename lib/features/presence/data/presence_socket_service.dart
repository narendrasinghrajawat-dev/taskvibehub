import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:web_socket_channel/web_socket_channel.dart';

enum PresenceStatus { offline, connecting, online }

class PresenceSocketService {
  WebSocketChannel? _channel;
  StreamSubscription? _sub;
  Timer? _pingTimer;

  final _statusController = StreamController<PresenceStatus>.broadcast();
  final _lastEventController = StreamController<String>.broadcast();

  Stream<PresenceStatus> get statusStream => _statusController.stream;
  Stream<String> get lastEventStream => _lastEventController.stream;

  Future<void> connect({
    required String userId,
    // String url = 'wss://echo.websocket.events',
    String url = 'wss://ws.postman-echo.com/raw',
  }) async {
    debugPrint('[WS 1] connect() start | userId=$userId | url=$url');
    await disconnect();

    debugPrint('[WS 2] status -> connecting');
    _statusController.add(PresenceStatus.connecting);

    try {
      final uri = Uri.parse(url);
      debugPrint('[WS 3] creating WebSocketChannel for host=${uri.host}');
      final channel = WebSocketChannel.connect(uri);

      debugPrint('[WS 4] waiting for channel.ready...');
      await channel.ready;
      debugPrint('[WS 5] channel.ready succeeded!');

      _channel = channel;
      _statusController.add(PresenceStatus.online);

      _sub = channel.stream.listen(
            (message) {
          debugPrint('[WS ECHO] received: $message');
          _lastEventController.add(message.toString());
        },
        onError: (Object error, StackTrace stack) {
          debugPrint('[WS ERR-STREAM] error=$error');
          debugPrint('[WS ERR-STREAM] stack=$stack');
          _statusController.add(PresenceStatus.offline);
        },
        onDone: () {
          debugPrint(
            '[WS DONE] closed | code=${channel.closeCode} | reason=${channel.closeReason}',
          );
          _statusController.add(PresenceStatus.offline);
        },
        cancelOnError: true,
      );

      sendPing(userId);
      _pingTimer = Timer.periodic(const Duration(seconds: 30), (_) {
        debugPrint('[WS TIMER] periodic ping tick');
        sendPing(userId);
      });
    } catch (e, stack) {
      debugPrint('[WS FAIL] connect() caught error: $e');
      debugPrint('[WS FAIL] stack: $stack');
      _channel = null;
      _statusController.add(PresenceStatus.offline);
    }
  }

  void sendPing(String userId) {
    final channel = _channel;
    if (channel == null) {
      debugPrint('[WS PING SKIP] _channel is null (not connected)');
      return;
    }

    final payload = jsonEncode({
      'type': 'ping',
      'userId': userId,
      'ts': DateTime.now().toIso8601String(),
    });
    debugPrint('[WS PING SEND] $payload');
    channel.sink.add(payload);
  }

  Future<void> disconnect() async {
    debugPrint('[WS 6] disconnect() start');
    _pingTimer?.cancel();
    _pingTimer = null;

    await _sub?.cancel();
    _sub = null;

    await _channel?.sink.close();
    _channel = null;

    _statusController.add(PresenceStatus.offline);
    debugPrint('[WS 7] disconnect() complete');
  }

  Future<void> dispose() async {
    debugPrint('[WS DISPOSE] cleaning up controllers');
    await disconnect();
    await _statusController.close();
    await _lastEventController.close();
  }
}