abstract class PlatformBridge {
  Stream<Map<String, dynamic>> get eventStream;
  
  Future<void> connect(String ip);
  Future<void> disconnect();
  Future<void> turnAllOn();
  Future<void> turnAllOff();
  Future<void> toggleLed(int index);
  Future<void> enableBlink();
  Future<void> disableBlink();
}
