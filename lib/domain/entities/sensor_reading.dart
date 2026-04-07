enum SensorType { oxy, ph, salt, nh3 }

extension SensorTypeExt on SensorType {
  String get label {
    switch (this) {
      case SensorType.oxy:
        return 'Oxy';
      case SensorType.ph:
        return 'pH';
      case SensorType.salt:
        return 'Độ mặn';
      case SensorType.nh3:
        return 'NH₃';
    }
  }

  String get unit {
    switch (this) {
      case SensorType.oxy:
        return 'mg/L';
      case SensorType.ph:
        return '';
      case SensorType.salt:
        return 'ppt';
      case SensorType.nh3:
        return 'mg/L';
    }
  }

  String get topicKey {
    switch (this) {
      case SensorType.oxy:
        return 'oxy';
      case SensorType.ph:
        return 'ph';
      case SensorType.salt:
        return 'salt';
      case SensorType.nh3:
        return 'nh3';
    }
  }

  // Safe ranges for visual indicator
  double get safeMin {
    switch (this) {
      case SensorType.oxy:
        return 5.0;
      case SensorType.ph:
        return 6.5;
      case SensorType.salt:
        return 0.5;
      case SensorType.nh3:
        return 0.0;
    }
  }

  double get safeMax {
    switch (this) {
      case SensorType.oxy:
        return 12.0;
      case SensorType.ph:
        return 8.5;
      case SensorType.salt:
        return 5.0;
      case SensorType.nh3:
        return 0.5;
    }
  }
}

class SensorReading {
  final SensorType type;
  final double value;
  final DateTime timestamp;

  const SensorReading({
    required this.type,
    required this.value,
    required this.timestamp,
  });

  bool get isInSafeRange =>
      value >= type.safeMin && value <= type.safeMax;
}