import 'package:flutter/material.dart';
import 'package:nuoitrongthuysan/core/theme/app_theme.dart';
import 'package:nuoitrongthuysan/domain/entities/sensor_reading.dart';
import 'package:nuoitrongthuysan/ui/home/home_view_model.dart';
import 'package:nuoitrongthuysan/ui/home/widgets/connection_status_bar.dart';
import 'package:nuoitrongthuysan/ui/home/widgets/pond_selector.dart';
import 'package:nuoitrongthuysan/ui/home/widgets/sensor_chart.dart';
import 'package:nuoitrongthuysan/ui/home/widgets/sensor_data_table.dart';

class HomeScreen extends StatelessWidget {
  final HomeViewModel viewModel;

  const HomeScreen({super.key, required this.viewModel});

  Color _chartColorFor(SensorType type) {
    switch (type) {
      case SensorType.oxy:   return AppTheme.oxyColor;
      case SensorType.ph:    return AppTheme.phColor;
      case SensorType.salt:  return AppTheme.saltColor;
      case SensorType.nh3:   return AppTheme.nh3Color;
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final isDark = viewModel.isDark;
        final latestReadings = {
          for (final t in SensorType.values) t: viewModel.latestFor(t),
        };

        return Scaffold(
          backgroundColor: AppTheme.surface(isDark),
          body: SafeArea(
            child: Column(
              children: [
                _AppHeader(isDark: isDark, onToggleTheme: viewModel.toggleTheme),
                ConnectionStatusBar(state: viewModel.connectionState, isDark: isDark),
                Expanded(
                  child: SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 12),
                        PondSelector(
                          ponds: viewModel.ponds,
                          selected: viewModel.selectedPond,
                          onChanged: viewModel.selectPond,
                          isDark: isDark,
                        ),
                        const SizedBox(height: 4),
                        _SectionLabel(label: 'DỮ LIỆU HIỆN TẠI', isDark: isDark),
                        const SizedBox(height: 8),
                        SensorDataTable(latestReadings: latestReadings, isDark: isDark),
                        const SizedBox(height: 20),
                        _SectionLabel(label: 'BIỂU ĐỒ THEO DÕI', isDark: isDark),
                        const SizedBox(height: 8),
                        ...SensorType.values.map((type) => SensorChart(
                          type: type,
                          readings: viewModel.historyFor(type),
                          color: _chartColorFor(type),
                          isDark: isDark,
                        )),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _AppHeader extends StatelessWidget {
  final bool isDark;
  final VoidCallback onToggleTheme;
  const _AppHeader({required this.isDark, required this.onToggleTheme});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard(isDark),
        border: Border(bottom: BorderSide(color: AppTheme.border(isDark))),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: AppTheme.primary.withOpacity(0.15),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(Icons.water_drop, color: AppTheme.primary, size: 20),
          ),
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Aqua Monitor',
                  style: TextStyle(
                      color: AppTheme.textPrimary(isDark),
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.3)),
              Text('Hệ thống quan trắc ao nuôi',
                  style: TextStyle(
                      color: AppTheme.textSecondary(isDark), fontSize: 11)),
            ],
          ),
          const Spacer(),
          Tooltip(
            message: isDark ? 'Chuyển sang sáng' : 'Chuyển sang tối',
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 300),
              transitionBuilder: (child, anim) => RotationTransition(
                turns: anim,
                child: FadeTransition(opacity: anim, child: child),
              ),
              child: IconButton(
                key: ValueKey(isDark),
                icon: Icon(
                  isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
                  color: AppTheme.primary,
                  size: 22,
                ),
                onPressed: onToggleTheme,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  final String label;
  final bool isDark;
  const _SectionLabel({required this.label, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Container(
            width: 3, height: 12,
            decoration: BoxDecoration(
                color: AppTheme.primary, borderRadius: BorderRadius.circular(2)),
          ),
          const SizedBox(width: 8),
          Text(label,
              style: TextStyle(
                  color: AppTheme.textSecondary(isDark),
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5)),
        ],
      ),
    );
  }
}