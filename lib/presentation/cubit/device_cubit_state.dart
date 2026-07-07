import 'package:equatable/equatable.dart';

class DeviceCubitState extends Equatable {
  final bool connected;
  final String deviceName;
  final String ip;
  final int uptime;
  final List<bool> ledStates;
  final bool loading;
  final String? error;
  final List<String> logs;

  const DeviceCubitState({
    this.connected = false,
    this.deviceName = 'ESP32 WiFi Controller',
    this.ip = '192.168.4.1',
    this.uptime = 0,
    this.ledStates = const [false, false, false, false, false],
    this.loading = false,
    this.error,
    this.logs = const [],
  });

  DeviceCubitState copyWith({
    bool? connected,
    String? deviceName,
    String? ip,
    int? uptime,
    List<bool>? ledStates,
    bool? loading,
    String? error,
    List<String>? logs,
  }) {
    return DeviceCubitState(
      connected: connected ?? this.connected,
      deviceName: deviceName ?? this.deviceName,
      ip: ip ?? this.ip,
      uptime: uptime ?? this.uptime,
      ledStates: ledStates ?? this.ledStates,
      loading: loading ?? this.loading,
      error: error, // Can be null
      logs: logs ?? this.logs,
    );
  }

  @override
  List<Object?> get props => [connected, deviceName, ip, uptime, ledStates, loading, error, logs];
}
