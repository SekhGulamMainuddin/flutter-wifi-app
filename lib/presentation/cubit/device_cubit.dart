import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repository/device_repository.dart';
import 'device_cubit_state.dart';

class DeviceCubit extends Cubit<DeviceCubitState> {
  final DeviceRepository _repository;
  late StreamSubscription _subscription;

  DeviceCubit(this._repository) : super(const DeviceCubitState()) {
    _subscription = _repository.deviceStateStream.listen((deviceState) {
      final logs = List<String>.from(state.logs);
      logs.insert(0, 'Received state: ${deviceState.status} - Uptime: ${deviceState.uptime}');
      if (logs.length > 50) logs.removeLast();

      emit(state.copyWith(
        connected: deviceState.isConnected,
        uptime: deviceState.uptime,
        ledStates: deviceState.leds,
        loading: false,
        logs: logs,
      ));
    });
  }

  void setIp(String ip) {
    emit(state.copyWith(ip: ip));
  }

  Future<void> connect() async {
    emit(state.copyWith(loading: true, error: null));
    try {
      await _repository.connect(state.ip);
    } catch (e) {
      emit(state.copyWith(loading: false, error: e.toString()));
    }
  }

  Future<void> disconnect() async {
    await _repository.disconnect();
  }

  Future<void> toggleLed(int index) async {
    try {
      await _repository.toggleLed(index);
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> turnAllOn() async {
    try {
      await _repository.turnAllOn();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> turnAllOff() async {
    try {
      await _repository.turnAllOff();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> enableBlink() async {
    try {
      await _repository.enableBlink();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  Future<void> disableBlink() async {
    try {
      await _repository.disableBlink();
    } catch (e) {
      emit(state.copyWith(error: e.toString()));
    }
  }

  @override
  Future<void> close() {
    _subscription.cancel();
    return super.close();
  }
}
