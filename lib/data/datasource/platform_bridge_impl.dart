import 'dart:async';
import 'package:flutter/services.dart';
import 'platform_bridge.dart';

class PlatformBridgeImpl implements PlatformBridge {
  static const MethodChannel _methodChannel = MethodChannel('com.edgehax.conference/methods');
  static const EventChannel _eventChannel = EventChannel('com.edgehax.conference/events');

  @override
  Stream<Map<String, dynamic>> get eventStream {
    return _eventChannel.receiveBroadcastStream().map((event) {
      return Map<String, dynamic>.from(event);
    });
  }

  @override
  Future<void> connect(String ip) async {
    await _methodChannel.invokeMethod('connect', {'ip': ip});
  }

  @override
  Future<void> disconnect() async {
    await _methodChannel.invokeMethod('disconnect');
  }

  @override
  Future<void> turnAllOn() async {
    await _methodChannel.invokeMethod('turnAllOn');
  }

  @override
  Future<void> turnAllOff() async {
    await _methodChannel.invokeMethod('turnAllOff');
  }

  @override
  Future<void> toggleLed(int index) async {
    await _methodChannel.invokeMethod('toggleLed', {'index': index});
  }

  @override
  Future<void> enableBlink() async {
    await _methodChannel.invokeMethod('enableBlink');
  }

  @override
  Future<void> disableBlink() async {
    await _methodChannel.invokeMethod('disableBlink');
  }
}
