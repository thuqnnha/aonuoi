class AppConstants {
  AppConstants._();

  // MQTT Broker
  static const String mqttBroker =
      'c32e31d58fb94fc6894f0a836fa250d2.s1.eu.hivemq.cloud';
  static const int mqttPort = 8883;
  static const String mqttUsername = 'thuann';
  static const String mqttPassword = 'thuann66A';

  // MQTT Topics — {pondId} will be replaced at runtime
  static const String topicOxy = '{pondId}/oxy';
  static const String topicPh = '{pondId}/ph';
  static const String topicSalt = '{pondId}/salt';
  static const String topicNh3 = '{pondId}/nh3';
  static const String topicCallback = '{pondId}/callback';

  // Chart
  static const int chartMaxPoints = 60; // 30 min @ 30s interval
  static const int dataIntervalSeconds = 30;

  // Ponds
  static const List<String> ponds = ['ao1', 'ao2', 'ao3'];
  static const Map<String, String> pondLabels = {
    'ao1': 'Ao 1',
    'ao2': 'Ao 2',
    'ao3': 'Ao 3',
  };
}