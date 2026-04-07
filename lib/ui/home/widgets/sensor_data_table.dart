import 'package:flutter/material.dart';
import 'package:nuoitrongthuysan/core/theme/app_theme.dart';
import 'package:nuoitrongthuysan/domain/entities/sensor_reading.dart';

class SensorDataTable extends StatelessWidget {
  final Map<SensorType, SensorReading?> latestReadings;
  final bool isDark;

  const SensorDataTable({super.key, required this.latestReadings, required this.isDark});

  Color _colorFor(SensorType type) {
    switch (type) {
      case SensorType.oxy:  return AppTheme.oxyColor;
      case SensorType.ph:   return AppTheme.phColor;
      case SensorType.salt: return AppTheme.saltColor;
      case SensorType.nh3:  return AppTheme.nh3Color;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: AppTheme.surfaceCard(isDark),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppTheme.border(isDark)),
        ),
        child: Column(
          children: [
            _header(),
            Divider(height: 1, color: AppTheme.border(isDark)),
            ...SensorType.values.asMap().entries.map((e) {
              final isLast = e.key == SensorType.values.length - 1;
              return _row(e.value, isLast: isLast);
            }),
          ],
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: Row(
        children: [
          _hcell('Thông số', flex: 2),
          _hcell('Giá trị', flex: 2, align: TextAlign.center),
          _hcell('Đơn vị', flex: 1, align: TextAlign.center),
          _hcell('Trạng thái', flex: 1, align: TextAlign.right),
        ],
      ),
    );
  }

  Widget _hcell(String text, {int flex = 1, TextAlign align = TextAlign.left}) {
    return Expanded(
      flex: flex,
      child: Text(text,
          textAlign: align,
          style: TextStyle(
              color: AppTheme.textSecondary(isDark),
              fontSize: 11,
              letterSpacing: 1.2,
              fontWeight: FontWeight.w600)),
    );
  }

  Widget _row(SensorType type, {bool isLast = false}) {
    final reading = latestReadings[type];
    final color = _colorFor(type);
    final hasData = reading != null;

    return Column(
      children: [
        if (!isLast)
          Divider(height: 1, color: AppTheme.border(isDark), indent: 16, endIndent: 16),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            children: [
              Expanded(
                flex: 2,
                child: Row(
                  children: [
                    Container(
                      width: 3, height: 20,
                      decoration: BoxDecoration(
                          color: color, borderRadius: BorderRadius.circular(2)),
                    ),
                    const SizedBox(width: 10),
                    Text(type.label,
                        style: TextStyle(
                            color: AppTheme.textPrimary(isDark),
                            fontSize: 14,
                            fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  hasData ? reading!.value.toStringAsFixed(2) : '---',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: hasData ? color : AppTheme.textSecondary(isDark),
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5),
                ),
              ),
              Expanded(
                flex: 1,
                child: Text(type.unit,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: AppTheme.textSecondary(isDark), fontSize: 11)),
              ),
              Expanded(
                flex: 1,
                child: hasData
                    ? _StatusChip(reading: reading!, isDark: isDark)
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  final SensorReading reading;
  final bool isDark;
  const _StatusChip({required this.reading, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final ok = reading.isInSafeRange;
    final color = ok ? AppTheme.connected : AppTheme.disconnected;
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: color.withOpacity(0.4)),
        ),
        child: Text(
          ok ? 'OK' : 'CẢNH BÁO',
          style: TextStyle(
              color: color, fontSize: 9, fontWeight: FontWeight.w700, letterSpacing: 0.8),
        ),
      ),
    );
  }
}