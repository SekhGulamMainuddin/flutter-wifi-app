import 'dart:async';
import '../../domain/entities/device_state.dart';
import '../../domain/repository/device_repository.dart';
import '../datasource/platform_bridge.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  final PlatformBridge _platformBridge;
  
  DeviceState _currentState = const DeviceState();
  final _stateController = StreamController<DeviceState>.broadcast();

  DeviceRepositoryImpl(this._platformBridge) {
    _platformBridge.eventStream.listen((event) {
      final type = event['type'] as String?;
      if (type == 'connection') {
        _currentState = _currentState.copyWith(
          isConnected: event['connected'] as bool? ?? false,
        );
      } else if (type == 'state') {
        final ledsList = event['leds'] as List?;
        final boolLeds = ledsList?.map((e) => e == true).toList();
        
        _currentState = _currentState.copyWith(
          status: event['status'] as String?,
          uptime: event['uptime'] as int?,
          leds: boolLeds,
        );
      }
      _stateController.add(_currentState);
    });
  }

  @override
  Stream<DeviceState> get deviceStateStream => _stateController.stream;

  @override
  Future<void> connect(String ip) => _platformBridge.connect(ip);

  @override
  Future<void> disconnect() => _platformBridge.disconnect();

  @override
  Future<void> turnAllOn() => _platformBridge.turnAllOn();

  @override
  Future<void> turnAllOff() => _platformBridge.turnAllOff();

  @override
  Future<void> toggleLed(int index) => _platformBridge.toggleLed(index);

  @override
  Future<void> enableBlink() => _platformBridge.enableBlink();

  @override
  Future<void> disableBlink() => _platformBridge.disableBlink();
}
