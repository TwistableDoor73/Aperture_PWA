import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/sensor_metrics.dart';
import '../models/user_profile.dart';
import '../services/ble_gatt_service.dart';
import '../services/sensor_simulation_service.dart';
import '../services/user_profile_service.dart';

class WearableAppProvider extends ChangeNotifier {
  WearableAppProvider({
    UserProfileService? userProfileService,
    SensorSimulationService? sensorSimulationService,
    BleGattService? bleGattService,
  })  : _userProfileService = userProfileService ?? MockMobileSyncUserProfileService(),
        _sensorSimulationService = sensorSimulationService ?? SensorSimulationService(),
        _bleGattService = bleGattService ?? MethodChannelBleGattService() {
    _bootstrap();
  }

  final UserProfileService _userProfileService;
  final SensorSimulationService _sensorSimulationService;
  final BleGattService _bleGattService;

  StreamSubscription<SensorMetrics>? _metricsSubscription;

  UserProfile? _connectedUser;
  SensorMetrics _metrics = SensorMetrics.initial();
  bool _isUserLoading = true;
  bool _isSampling = false;
  bool _isBleReady = false;

  UserProfile? get connectedUser => _connectedUser;
  SensorMetrics get metrics => _metrics;
  bool get isUserLoading => _isUserLoading;
  bool get isSampling => _isSampling;
  bool get isBleReady => _isBleReady;

  Future<void> _bootstrap() async {
    try {
      _connectedUser = await _userProfileService.getConnectedUser();
    } catch (_) {
      _connectedUser = null;
    } finally {
      _isUserLoading = false;
      notifyListeners();
    }
  }

  Future<void> toggleSampling() async {
    if (_isSampling) {
      await stopSampling();
      return;
    }
    await startSampling();
  }

  Future<void> startSampling() async {
    if (_isSampling) {
      return;
    }

    _isBleReady = await _bleGattService.start();
    _isSampling = true;

    await _metricsSubscription?.cancel();
    _metricsSubscription = _sensorSimulationService.metricsStream.listen(_onMetricsTick);

    _sensorSimulationService.start();
    notifyListeners();
  }

  Future<void> stopSampling() async {
    if (!_isSampling) {
      return;
    }

    _sensorSimulationService.stop();
    await _metricsSubscription?.cancel();
    _metricsSubscription = null;

    _isSampling = false;
    await _bleGattService.stop();
    _isBleReady = false;
    notifyListeners();
  }

  void _onMetricsTick(SensorMetrics nextMetrics) {
    _metrics = nextMetrics;
    if (_isBleReady) {
      unawaited(_bleGattService.publishMetrics(nextMetrics));
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _sensorSimulationService.stop();
    unawaited(_metricsSubscription?.cancel());
    unawaited(_bleGattService.stop());
    _sensorSimulationService.dispose();
    super.dispose();
  }
}
