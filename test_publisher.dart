/// Chạy bằng lệnh:  dart run test_publisher.dart
///
/// Gửi dữ liệu giả lập lên 4 topic của ao1 mỗi 30 giây.
/// Giá trị dao động tự nhiên quanh ngưỡng an toàn để dễ quan sát trên biểu đồ.

import 'dart:async';
import 'dart:io';
import 'dart:math';
import 'package:mqtt_client/mqtt_client.dart';
import 'package:mqtt_client/mqtt_server_client.dart';

// ── Cấu hình ──────────────────────────────────────────────────────────────────

const String broker   = 'c32e31d58fb94fc6894f0a836fa250d2.s1.eu.hivemq.cloud';
const int    port     = 8883;
const String username = 'thuann';
const String password = 'thuann66A';
const String pondId   = 'ao1';        // đổi thành ao2 / ao3 để test ao khác
const int    intervalSeconds = 30;    // khớp với app (30s/điểm)

// ── Main ──────────────────────────────────────────────────────────────────────

Future<void> main() async {
  final publisher = SensorPublisher(pondId: pondId);
  await publisher.connect();
  publisher.startPublishing();

  // Giữ process chạy, nhấn Ctrl+C để dừng
  await ProcessSignal.sigint.watch().first;
  print('\n[!] Nhận Ctrl+C — đang ngắt kết nối...');
  publisher.dispose();
}

// ── Publisher ─────────────────────────────────────────────────────────────────

class SensorPublisher {
  final String pondId;
  final _rand = Random();
  late MqttServerClient _client;
  Timer? _timer;

  // Giá trị hiện tại — drift dần theo thời gian để biểu đồ trông thực tế
  double _oxy  = 7.5;   // mg/L  — an toàn: 5–12
  double _ph   = 7.2;   // —      — an toàn: 6.5–8.5
  double _salt = 2.0;   // ppt   — an toàn: 0.5–5
  double _nh3  = 0.15;  // mg/L  — an toàn: 0–0.5

  SensorPublisher({required this.pondId});

  // ── Kết nối ─────────────────────────────────────────────────────────────

  Future<void> connect() async {
    final clientId = 'dart_publisher_${_rand.nextInt(99999)}';
    _client = MqttServerClient.withPort(broker, clientId, port);

    _client.secure          = true;
    _client.securityContext = SecurityContext.defaultContext;
    _client.keepAlivePeriod = 30;
    _client.logging(on: false);

    _client.connectionMessage = MqttConnectMessage()
        .withClientIdentifier(clientId)
        .authenticateAs(username, password)
        .withProtocolVersion(5)
        .startClean();

    print('[*] Đang kết nối tới $broker:$port ...');
    try {
      await _client.connect();
      if (_client.connectionStatus!.state == MqttConnectionState.connected) {
        print('[✓] Kết nối thành công!');
      } else {
        print('[✗] Kết nối thất bại: ${_client.connectionStatus}');
        exit(1);
      }
    } catch (e) {
      print('[✗] Lỗi: $e');
      exit(1);
    }
  }

  // ── Bắt đầu publish ─────────────────────────────────────────────────────

  void startPublishing() {
    print('[*] Bắt đầu gửi dữ liệu mỗi ${intervalSeconds}s — Ctrl+C để dừng\n');
    _publishAll(); // gửi ngay lần đầu, không chờ interval
    _timer = Timer.periodic(Duration(seconds: intervalSeconds), (_) => _publishAll());
  }

  void _publishAll() {
    _drift();  // cập nhật giá trị
    _publish('$pondId/oxy',  _oxy.toStringAsFixed(2));
    _publish('$pondId/ph',   _ph.toStringAsFixed(2));
    _publish('$pondId/salt', _salt.toStringAsFixed(2));
    _publish('$pondId/nh3',  _nh3.toStringAsFixed(3));

    final now = DateTime.now().toIso8601String().substring(11, 19);
    print('[$now] Oxy=${_oxy.toStringAsFixed(2)} mg/L  '
          'pH=${_ph.toStringAsFixed(2)}  '
          'Salt=${_salt.toStringAsFixed(2)} ppt  '
          'NH3=${_nh3.toStringAsFixed(3)} mg/L');
  }

  void _publish(String topic, String value) {
    final builder = MqttClientPayloadBuilder()..addString(value);
    _client.publishMessage(topic, MqttQos.atLeastOnce, builder.payload!);
  }

  // ── Drift — giá trị dao động tự nhiên ────────────────────────────────────
  // Mỗi lần gọi, giá trị thay đổi nhỏ ngẫu nhiên (random walk).
  // Clamp để không vượt ra ngoài range thực tế quá xa.

  double _randomDelta(double magnitude) =>
      (_rand.nextDouble() * 2 - 1) * magnitude;

  void _drift() {
    _oxy  = (_oxy  + _randomDelta(0.3)).clamp(2.0, 14.0);
    _ph   = (_ph   + _randomDelta(0.1)).clamp(5.5, 9.5);
    _salt = (_salt + _randomDelta(0.2)).clamp(0.0, 7.0);
    _nh3  = (_nh3  + _randomDelta(0.05)).clamp(0.0, 1.0);
  }

  // ── Dọn dẹp ─────────────────────────────────────────────────────────────

  void dispose() {
    _timer?.cancel();
    _client.disconnect();
    print('[✓] Đã ngắt kết nối.');
  }
}
