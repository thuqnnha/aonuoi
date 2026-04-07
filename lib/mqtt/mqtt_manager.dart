import 'dart:async';
import 'package:nuoitrongthuysan/core/constants/app_constants.dart';
import 'package:nuoitrongthuysan/domain/entities/sensor_reading.dart';
import 'package:nuoitrongthuysan/mqtt/mqtt_service.dart';

/// Bridges [MqttService] with domain-level [SensorReading] streams.
/// Handles topic subscription per selected pond.
class MqttManager {
  final MqttService mqttService;

  final _readingController = StreamController<SensorReading>.broadcast();
  Stream<SensorReading> get readings => _readingController.stream;

  StreamSubscription? _msgSub;
  String? _currentPondId;

  MqttManager({required this.mqttService}) {
    _msgSub = mqttService.messages.listen(_onMessage);
  }

  // Build topics for a given pond
  List<String> _topicsFor(String pondId) => [
    '$pondId/oxy',
    '$pondId/ph',
    '$pondId/salt',
    '$pondId/nh3',
  ];

  void selectPond(String pondId) {
    if (_currentPondId != null) {
      mqttService.unsubscribeFromTopics(_topicsFor(_currentPondId!));
    }
    _currentPondId = pondId;
    mqttService.subscribeToTopics(_topicsFor(pondId));
  }

  void _onMessage(MqttMessage_ msg) {
    if (_currentPondId == null) return;

    final parts = msg.topic.split('/');
    if (parts.length < 2) return;
    final sensorKey = parts.last;

    SensorType? type;
    for (final t in SensorType.values) {
      if (t.topicKey == sensorKey) {
        type = t;
        break;
      }
    }
    if (type == null) return;

    final value = double.tryParse(msg.payload.trim());
    if (value == null) return;

    _readingController.add(SensorReading(
      type: type,
      value: value,
      timestamp: DateTime.now(),
    ));
  }

  void dispose() {
    _msgSub?.cancel();
    _readingController.close();
  }
}