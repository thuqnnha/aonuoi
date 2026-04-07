import 'dart:math';
import 'package:flutter/material.dart';
import 'package:nuoitrongthuysan/core/theme/app_theme.dart';
import 'package:nuoitrongthuysan/domain/entities/sensor_reading.dart';

class SensorChart extends StatelessWidget {
  final SensorType type;
  final List<SensorReading> readings;
  final Color color;
  final bool isDark;

  const SensorChart({
    super.key,
    required this.type,
    required this.readings,
    required this.color,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard(isDark),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.border(isDark)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
            child: Row(
              children: [
                Container(
                  width: 10, height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: color,
                    boxShadow: [BoxShadow(color: color.withOpacity(0.4), blurRadius: 6)],
                  ),
                ),
                const SizedBox(width: 8),
                Text(type.label,
                    style: TextStyle(
                        color: AppTheme.textPrimary(isDark),
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5)),
                const SizedBox(width: 6),
                if (type.unit.isNotEmpty)
                  Text('(${type.unit})',
                      style: TextStyle(
                          color: AppTheme.textSecondary(isDark), fontSize: 11)),
                const Spacer(),
                if (readings.isNotEmpty)
                  Text(readings.last.value.toStringAsFixed(2),
                      style: TextStyle(
                          color: color, fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(left: 16, top: 4),
            child: Row(
              children: [
                RotatedBox(
                  quarterTurns: 3,
                  child: Text(
                    type.unit.isEmpty ? type.label : type.unit,
                    style: TextStyle(
                        color: AppTheme.textSecondary(isDark), fontSize: 9, letterSpacing: 0.5),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: SizedBox(
                    height: 140,
                    child: readings.isEmpty
                        ? _NoDataPlaceholder(color: color, isDark: isDark)
                        : CustomPaint(
                      painter: _LinePainter(
                        readings: readings,
                        color: color,
                        safeMin: type.safeMin,
                        safeMax: type.safeMax,
                        isDark: isDark,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(40, 2, 16, 10),
            child: Align(
              alignment: Alignment.centerRight,
              child: Text('Thời gian (s)',
                  style: TextStyle(
                      color: AppTheme.textSecondary(isDark), fontSize: 9, letterSpacing: 0.5)),
            ),
          ),
        ],
      ),
    );
  }
}

class _NoDataPlaceholder extends StatelessWidget {
  final Color color;
  final bool isDark;
  const _NoDataPlaceholder({required this.color, required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.show_chart, color: color.withOpacity(0.3), size: 32),
          const SizedBox(height: 6),
          Text('Chưa có dữ liệu',
              style: TextStyle(
                  color: AppTheme.textSecondary(isDark).withOpacity(0.6), fontSize: 11)),
        ],
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  final List<SensorReading> readings;
  final Color color;
  final double safeMin;
  final double safeMax;
  final bool isDark;

  _LinePainter({
    required this.readings,
    required this.color,
    required this.safeMin,
    required this.safeMax,
    required this.isDark,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (readings.isEmpty) return;

    final values = readings.map((r) => r.value).toList();
    final minVal = min(values.reduce(min), safeMin) * 0.9;
    final maxVal = max(values.reduce(max), safeMax) * 1.1;
    final range = maxVal - minVal;
    if (range == 0) return;

    final count = readings.length;
    const padLeft = 36.0;
    const padBottom = 20.0;
    const padTop = 8.0;
    final drawW = size.width - padLeft;
    final drawH = size.height - padBottom - padTop;

    // ── Safe zone ─────────────────────────────────────────────────────────
    final safeTopY = padTop + drawH * (1 - (safeMax - minVal) / range);
    final safeBotY = padTop + drawH * (1 - (safeMin - minVal) / range);
    canvas.drawRect(
      Rect.fromLTRB(padLeft, safeTopY, size.width, safeBotY),
      Paint()..color = color.withOpacity(isDark ? 0.07 : 0.10),
    );

    // ── Grid ──────────────────────────────────────────────────────────────
    final gridColor = isDark
        ? const Color(0xFF1E3A52).withOpacity(0.8)
        : const Color(0xFFDDE5E2).withOpacity(0.8);
    final gridPaint = Paint()..color = gridColor..strokeWidth = 0.5;
    final labelColor = isDark
        ? const Color(0xFF7BA8C4)
        : const Color(0xFF6B8F85);

    for (int i = 0; i <= 4; i++) {
      final y = padTop + drawH * i / 4;
      canvas.drawLine(Offset(padLeft, y), Offset(size.width, y), gridPaint);
      final val = maxVal - (maxVal - minVal) * i / 4;
      final tp = TextPainter(
        text: TextSpan(
          text: val.toStringAsFixed(1),
          style: TextStyle(color: labelColor, fontSize: 8),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(0, y - tp.height / 2));
    }

    // X-axis labels — chỉ vẽ khi có >= 2 điểm để tránh chia cho 0
    if (count >= 2) {
      final totalSeconds = (count - 1) * 30;
      for (int i = 0; i <= min(count - 1, 5); i++) {
        final idx = (count - 1) * i ~/ 5;
        final x = padLeft + drawW * idx / (count - 1);
        final sec = idx * 30 - totalSeconds;
        final tp = TextPainter(
          text: TextSpan(
            text: '${sec}s',
            style: TextStyle(color: labelColor, fontSize: 8),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, size.height - padBottom + 4));
      }
    } else {
      // 1 điểm duy nhất: hiện "0s" ở giữa
      final tp = TextPainter(
        text: TextSpan(text: '0s', style: TextStyle(color: labelColor, fontSize: 8)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(padLeft + drawW / 2 - tp.width / 2, size.height - padBottom + 4));
    }

    // ── Line + fill ───────────────────────────────────────────────────────
    Offset point(int i) {
      final x = padLeft + drawW * i / max(count - 1, 1);
      final y = padTop + drawH * (1 - (values[i] - minVal) / range);
      return Offset(x, y);
    }

    final fillPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [color.withOpacity(isDark ? 0.25 : 0.2), color.withOpacity(0.0)],
      ).createShader(Rect.fromLTWH(0, padTop, size.width, drawH));

    final fillPath = Path()..moveTo(padLeft, padTop + drawH);
    for (int i = 0; i < count; i++) {
      final p = point(i);
      i == 0 ? fillPath.lineTo(p.dx, p.dy) : fillPath.lineTo(p.dx, p.dy);
    }
    fillPath.lineTo(point(count - 1).dx, padTop + drawH);
    fillPath.close();

    canvas.drawPath(fillPath, fillPaint);

    final linePath = Path();
    for (int i = 0; i < count; i++) {
      final p = point(i);
      i == 0 ? linePath.moveTo(p.dx, p.dy) : linePath.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
        linePath,
        Paint()
          ..color = color
          ..strokeWidth = 2.0
          ..style = PaintingStyle.stroke
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round);

    // Last point dot
    final last = point(count - 1);
    canvas.drawCircle(last, 4, Paint()..color = color);
    canvas.drawCircle(last, 4,
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5);
  }

  @override
  bool shouldRepaint(covariant _LinePainter old) =>
      old.readings.length != readings.length || old.isDark != isDark;
}