import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:nuoitrongthuysan/core/theme/app_theme.dart';
import 'package:nuoitrongthuysan/data/repositories/pond_repository.dart';
import 'package:nuoitrongthuysan/data/repositories/theme_repository.dart';
import 'package:nuoitrongthuysan/mqtt/mqtt_manager.dart';
import 'package:nuoitrongthuysan/mqtt/mqtt_service.dart';
import 'package:nuoitrongthuysan/ui/home/home_screen.dart';
import 'package:nuoitrongthuysan/ui/home/home_view_model.dart';
import 'package:device_preview/device_preview.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final themeRepo = await ThemeRepository.create();
  runApp(
    DevicePreview(
      enabled: !kReleaseMode,
      builder: (context) => MyApp(themeRepository: themeRepo),
    ),
  );
}

class MyApp extends StatefulWidget {
  final ThemeRepository themeRepository;
  const MyApp({super.key, required this.themeRepository});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  late final MqttService _mqttService;
  late final MqttManager _mqttManager;
  late final HomeViewModel _homeViewModel;

  @override
  void initState() {
    super.initState();
    _mqttService = MqttService();
    _mqttManager = MqttManager(mqttService: _mqttService);
    _homeViewModel = HomeViewModel(
      mqttService: _mqttService,
      mqttManager: _mqttManager,
      pondRepository: PondRepository(),
      themeRepository: widget.themeRepository,
    );
  }

  @override
  void dispose() {
    _homeViewModel.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _homeViewModel,
      builder: (context, _) {
        return MaterialApp(
          title: 'Aqua Monitor',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode:
          _homeViewModel.isDark ? ThemeMode.dark : ThemeMode.light,
          home: HomeScreen(viewModel: _homeViewModel),
        );
      },
    );
  }
}