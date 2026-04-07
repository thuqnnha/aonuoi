import 'package:flutter/material.dart';
import 'package:nuoitrongthuysan/core/theme/app_theme.dart';
import 'package:nuoitrongthuysan/mqtt/mqtt_service.dart';

class ConnectionStatusBar extends StatelessWidget {
  final MqttConnectionState state;
  final bool isDark;

  const ConnectionStatusBar({super.key, required this.state, required this.isDark});

  Color get _color {
    switch (state) {
      case MqttConnectionState.connected:    return AppTheme.connected;
      case MqttConnectionState.connecting:   return AppTheme.connecting;
      case MqttConnectionState.error:        return AppTheme.disconnected;
      case MqttConnectionState.disconnected: return AppTheme.disconnected;
    }
  }

  String get _label {
    switch (state) {
      case MqttConnectionState.connected:    return 'CONNECTED';
      case MqttConnectionState.connecting:   return 'CONNECTING...';
      case MqttConnectionState.error:        return 'ERROR';
      case MqttConnectionState.disconnected: return 'DISCONNECTED';
    }
  }

  IconData get _icon {
    switch (state) {
      case MqttConnectionState.connected:    return Icons.wifi;
      case MqttConnectionState.connecting:   return Icons.wifi_find;
      case MqttConnectionState.error:        return Icons.wifi_off;
      case MqttConnectionState.disconnected: return Icons.wifi_off;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppTheme.surfaceCard(isDark),
        border: Border(
          bottom: BorderSide(color: _color.withOpacity(0.3), width: 1),
        ),
      ),
      child: Row(
        children: [
          _PulseDot(
            color: _color,
            active: state == MqttConnectionState.connected ||
                state == MqttConnectionState.connecting,
          ),
          const SizedBox(width: 8),
          Icon(_icon, color: _color, size: 16),
          const SizedBox(width: 6),
          Text(_label,
              style: TextStyle(
                  color: _color,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.5)),
          const Spacer(),
          Text('HiveMQ Cloud',
              style: TextStyle(
                  color: AppTheme.textSecondary(isDark),
                  fontSize: 10,
                  letterSpacing: 0.5)),
        ],
      ),
    );
  }
}

class _PulseDot extends StatefulWidget {
  final Color color;
  final bool active;
  const _PulseDot({required this.color, required this.active});

  @override
  State<_PulseDot> createState() => _PulseDotState();
}

class _PulseDotState extends State<_PulseDot> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _anim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))
      ..repeat(reverse: true);
    _anim = Tween<double>(begin: 0.4, end: 1.0).animate(_ctrl);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.active) {
      return Container(
        width: 8, height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color.withOpacity(0.4),
        ),
      );
    }
    return FadeTransition(
      opacity: _anim,
      child: Container(
        width: 8, height: 8,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: widget.color,
          boxShadow: [BoxShadow(color: widget.color.withOpacity(0.6), blurRadius: 6)],
        ),
      ),
    );
  }
}