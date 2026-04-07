import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:nuoitrongthuysan/core/constants/app_constants.dart';
import 'package:nuoitrongthuysan/data/repositories/pond_repository.dart';
import 'package:nuoitrongthuysan/data/repositories/theme_repository.dart';
import 'package:nuoitrongthuysan/domain/entities/pond.dart';
import 'package:nuoitrongthuysan/domain/entities/sensor_reading.dart';
import 'package:nuoitrongthuysan/mqtt/mqtt_manager.dart';
import 'package:nuoitrongthuysan/mqtt/mqtt_service.dart';

class SensorHistory {
  final List<SensorReading> readings;
  SensorReading? get latest => readings.isEmpty ? null : readings.last;

  const SensorHistory({required this.readings});
}

class HomeViewModel extends ChangeNotifier {
  final MqttService mqttService;
  final MqttManager _mqttManager;
  final PondRepository _pondRepository;
  final ThemeRepository _themeRepository;

  HomeViewModel({
    required this.mqttService,
    required MqttManager mqttManager,
    required PondRepository pondRepository,
    required ThemeRepository themeRepository,
  })  : _mqttManager = mqttManager,
        _pondRepository = pondRepository,
        _themeRepository = themeRepository {
    _init();
  }

  // ── State ─────────────────────────────────────────────────────────────────

  late bool _isDark = _themeRepository.isDark;
  bool get isDark => _isDark;

  void toggleTheme() {
    _isDark = !_isDark;
    _themeRepository.setDark(_isDark);
    notifyListeners();
  }

  MqttConnectionState _connectionState = MqttConnectionState.disconnected;
  MqttConnectionState get connectionState => _connectionState;

  List<Pond> _ponds = [];
  List<Pond> get ponds => _ponds;

  Pond? _selectedPond;
  Pond? get selectedPond => _selectedPond;

  final Map<SensorType, List<SensorReading>> _history = {
    for (final t in SensorType.values) t: [],
  };

  List<SensorReading> historyFor(SensorType type) =>
      List.unmodifiable(_history[type] ?? []);

  SensorReading? latestFor(SensorType type) {
    final list = _history[type];
    return (list == null || list.isEmpty) ? null : list.last;
  }

  StreamSubscription? _connSub;
  StreamSubscription? _readingSub;

  // ── Init ──────────────────────────────────────────────────────────────────

  void _init() {
    _ponds = _pondRepository.getPonds();
    _selectedPond = _ponds.isNotEmpty ? _ponds.first : null;

    _connSub = mqttService.connectionState.listen((state) {
      _connectionState = state;
      notifyListeners();
    });

    _readingSub = _mqttManager.readings.listen(_onReading);

    mqttService.connect().then((_) {
      if (_selectedPond != null) {
        _mqttManager.selectPond(_selectedPond!.id);
      }
    });
  }

  void selectPond(Pond pond) {
    if (_selectedPond?.id == pond.id) return;
    _selectedPond = pond;
    // Clear history when switching pond
    for (final t in SensorType.values) {
      _history[t]!.clear();
    }
    _mqttManager.selectPond(pond.id);
    notifyListeners();
  }

  void _onReading(SensorReading reading) {
    final list = _history[reading.type]!;
    list.add(reading);
    if (list.length > AppConstants.chartMaxPoints) {
      list.removeAt(0);
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _connSub?.cancel();
    _readingSub?.cancel();
    _mqttManager.dispose();
    mqttService.dispose();
    super.dispose();
  }
}