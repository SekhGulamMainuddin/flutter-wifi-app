class DeviceState {
  final bool isConnected;
  final String status;
  final int uptime;
  final List<bool> leds;

  const DeviceState({
    this.isConnected = false,
    this.status = 'idle',
    this.uptime = 0,
    this.leds = const [false, false, false, false, false],
  });

  DeviceState copyWith({
    bool? isConnected,
    String? status,
    int? uptime,
    List<bool>? leds,
  }) {
    return DeviceState(
      isConnected: isConnected ?? this.isConnected,
      status: status ?? this.status,
      uptime: uptime ?? this.uptime,
      leds: leds ?? this.leds,
    );
  }
}
