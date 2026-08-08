import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import '../constants/ble_constants.dart';
import '../models/sensor_metrics.dart';

abstract class BleGattService {
  bool get isRunning;

  Future<bool> start();
  Future<void> stop();
  Future<void> publishMetrics(SensorMetrics metrics);
}

class MethodChannelBleGattService implements BleGattService {
  static const MethodChannel _channel = MethodChannel(BleConstants.bleMethodChannel);

  bool _isRunning = false;

  @override
  bool get isRunning => _isRunning;

  @override
  Future<bool> start() async {
    try {
      final isReady = await _channel.invokeMethod<bool>(
        BleConstants.startGattServerMethod,
        <String, String>{
          'serviceUuid': BleConstants.serviceUuid,
          'luxUuid': BleConstants.luxCharacteristicUuid,
          'temperatureUuid': BleConstants.temperatureCharacteristicUuid,
          'stepsUuid': BleConstants.stepsCharacteristicUuid,
        },
      );
      _isRunning = isReady ?? false;
      return _isRunning;
    } on PlatformException catch (error) {
      debugPrint('BLE start failed: ${error.message}');
      _isRunning = false;
      return false;
    }
  }

  @override
  Future<void> stop() async {
    try {
      await _channel.invokeMethod<void>(BleConstants.stopGattServerMethod);
    } on PlatformException catch (error) {
      debugPrint('BLE stop failed: ${error.message}');
    } finally {
      _isRunning = false;
    }
  }

  @override
  Future<void> publishMetrics(SensorMetrics metrics) async {
    if (!_isRunning) {
      return;
    }

    try {
      await _channel.invokeMethod<void>(
        BleConstants.notifyMetricsMethod,
        <String, dynamic>{
          'lux': metrics.lux,
          'temperature': metrics.temperature,
          'steps': metrics.totalSteps,
        },
      );
    } on PlatformException catch (error) {
      debugPrint('BLE notify failed: ${error.message}');
    }
  }
}
