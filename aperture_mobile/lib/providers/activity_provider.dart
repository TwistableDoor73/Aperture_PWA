import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/activity_metrics.dart';
import '../services/ble_service.dart';

class ActivityProvider extends ChangeNotifier {
  ActivityProvider(this._bleService);

  final BleService _bleService;

  BleConnectionStateUi _connectionState = BleConnectionStateUi.disconnected;
  ActivityMetrics _metrics = const ActivityMetrics();
  String? _error;
  String? _criticalAlert;
  StreamSubscription<BleUpdate>? _sub;

  BleConnectionStateUi get connectionState => _connectionState;
  ActivityMetrics get metrics => _metrics;
  String? get error => _error;
  String? get criticalAlert => _criticalAlert;

  Future<void> initialize() async {
    await _sub?.cancel();

    _sub = _bleService.stream.listen((event) {
      if (event.state != null) {
        _connectionState = event.state!;
      }

      if (event.metrics != null) {
        _metrics = event.metrics!;
        _evaluateCriticalThresholds();
      }

      if (event.error != null) {
        _error = event.error;
      }

      notifyListeners();
    });

    await _bleService.start();
  }

  Future<void> reconnect() async {
    _error = null;
    _criticalAlert = null;
    notifyListeners();
    await _bleService.restart();
  }

  void clearAlert() {
    _criticalAlert = null;
    notifyListeners();
  }

  void _evaluateCriticalThresholds() {
    if ((_metrics.lux ?? 0) > 250) {
      _criticalAlert = 'Critical light exposure detected (${_metrics.lux!.toStringAsFixed(1)} lux).';
      return;
    }

    if ((_metrics.temperature ?? 0) > 38.2) {
      _criticalAlert = 'Critical body temperature detected (${_metrics.temperature!.toStringAsFixed(1)} °C).';
      return;
    }

    if ((_metrics.steps ?? 0) > 30000) {
      _criticalAlert = 'Critical activity threshold exceeded (${_metrics.steps} steps).';
      return;
    }

    _criticalAlert = null;
  }

  @override
  void dispose() {
    _sub?.cancel();
    _bleService.stop();
    super.dispose();
  }
}
