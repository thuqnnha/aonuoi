import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';
import 'package:nuoitrongthuysan/core/constants/app_constants.dart';

enum MqttConnectionState { disconnected, connecting, connected, error }

class MqttService {
  final _connectionStateController = StreamController<MqttConnectionState>.broadcast();
  final _messageController = StreamController<MqttMessage_>.broadcast();
  final _logController = StreamController<String>.broadcast();

  Stream<MqttConnectionState> get connectionState => _connectionStateController.stream;
  Stream<MqttMessage_> get messages => _messageController.stream;
  Stream<String> get logs => _logController.stream;

  MqttConnectionState _currentState = MqttConnectionState.disconnected;
  MqttConnectionState get currentState => _currentState;

  late MqttServerClient _client;
  final List<String> _subscribedTopics = [];

  // ── Helpers ───────────────────────────────────────────────────────────────

  String _generateClientId() {
    const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
    final rand = Random.secure();
    final suffix =
    List.generate(8, (_) => chars[rand.nextInt(chars.length)]).join();
    return 'flutter_aqua_$suffix';
  }

  void _log(String message) {
    final ts = DateTime.now().toIso8601String().substring(11, 19);
    _logController.add('[$ts] $message');
  }

  void _setState(MqttConnectionState state) {
    _currentState = state;
    _connectionStateController.add(state);
  }

  // ── Connect ───────────────────────────────────────────────────────────────

  Future<void> connect() async {
    if (_currentState == MqttConnectionState.connecting ||
        _currentState == MqttConnectionState.connected) return;

    final clientId = _generateClientId();
    _client = MqttServerClient.withPort(
        AppConstants.mqttBroker, clientId, AppConstants.mqttPort);

    _client.secure = true;
    _client.securityContext = SecurityContext.defaultContext;
    _client.keepAlivePeriod = 30;
    _client.connectTimeoutPeriod = 10000;
    _client.autoReconnect = true;
    _client.logging(on: false);

    _client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .authenticateAs(AppConstants.mqttUsername, AppConstants.mqttPassword)
        .withProtocolVersion(5)
        .withWillTopic('aqua/flutter_client/will')
        .withWillMessage('Flutter client disconnected')
        .withWillQos(MqttQos.atLeastOnce)
        .startClean();

    _client.onConnected = _onConnected;
    _client.onDisconnected = _onDisconnected;
    _client.onAutoReconnect = () {
      _log('Auto-reconnecting...');
      _setState(MqttConnectionState.connecting);
    };
    _client.onAutoReconnected = () {
      _log('Auto-reconnected.');
      _setState(MqttConnectionState.connected);
      _resubscribeAll();
    };

    _setState(MqttConnectionState.connecting);
    _log('Connecting to ${AppConstants.mqttBroker}:${AppConstants.mqttPort}...');

    try {
      await _client.connect();
    } on HandshakeException catch (e) {
      _log('TLS handshake failed: $e');
      _setState(MqttConnectionState.error);
      _client.disconnect();
    } on NoConnectionException catch (e) {
      _log('Connection refused: $e');
      _setState(MqttConnectionState.error);
      _client.disconnect();
    } on SocketException catch (e) {
      _log('Socket error: $e');
      _setState(MqttConnectionState.error);
    } on Exception catch (e) {
      _log('Unexpected error: $e');
      _setState(MqttConnectionState.error);
      _client.disconnect();
    }
  }

  // ── Subscribe / Unsubscribe ───────────────────────────────────────────────

  void subscribeToTopics(List<String> topics) {
    for (final t in topics) {
      if (!_subscribedTopics.contains(t)) {
        _subscribedTopics.add(t);
        if (_currentState == MqttConnectionState.connected) {
          _client.subscribe(t, MqttQos.atLeastOnce);
          _log('Subscribed: $t');
        }
      }
    }
  }

  void unsubscribeFromTopics(List<String> topics) {
    for (final t in topics) {
      _subscribedTopics.remove(t);
      if (_currentState == MqttConnectionState.connected) {
        _client.unsubscribe(t);
        _log('Unsubscribed: $t');
      }
    }
  }

  void _resubscribeAll() {
    for (final t in _subscribedTopics) {
      _client.subscribe(t, MqttQos.atLeastOnce);
      _log('Re-subscribed: $t');
    }
  }

  // ── Publish ───────────────────────────────────────────────────────────────

  void publish(String topic, String message) {
    if (_currentState != MqttConnectionState.connected) {
      _log('Cannot publish — not connected.');
      return;
    }
    final builder = MqttClientPayloadBuilder()..addString(message);
    _client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
    _log('Published "$message" → $topic');
  }

  // ── Callbacks ─────────────────────────────────────────────────────────────

  void _onConnected() {
    _log('Connected!');
    _setState(MqttConnectionState.connected);
    _resubscribeAll();

    _client.updates?.listen((List<MqttReceivedMessage<MqttMessage>> msgs) {
      for (final msg in msgs) {
        final pub = msg.payload as MqttPublishMessage;
        final payload = MqttPublishPayload.bytesToStringAsString(
          pub.payload.message,
        );
        _log('Received [${msg.topic}]: $payload');
        _messageController.add(MqttMessage_(topic: msg.topic, payload: payload));
      }
    });
  }

  void _onDisconnected() {
    _log('Disconnected.');
    if (_currentState != MqttConnectionState.error) {
      _setState(MqttConnectionState.disconnected);
    }
  }

  // ── Lifecycle ─────────────────────────────────────────────────────────────

  void disconnect() {
    _log('Disconnecting...');
    _client.disconnect();
    _setState(MqttConnectionState.disconnected);
  }

  void dispose() {
    disconnect();
    _connectionStateController.close();
    _messageController.close();
    _logController.close();
  }
}

/// Simple wrapper for a raw MQTT message.
class MqttMessage_ {
  final String topic;
  final String payload;
  const MqttMessage_({required this.topic, required this.payload});
}