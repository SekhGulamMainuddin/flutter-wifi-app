import '../entities/device_state.dart';

abstract class DeviceRepository {
  Stream<DeviceState> get deviceStateStream;
  
  Future<void> connect(String ip);
  Future<void> disconnect();
  Future<void> turnAllOn();
  Future<void> turnAllOff();
  Future<void> toggleLed(int index);
  Future<void> enableBlink();
  Future<void> disableBlink();
}
