import 'dart:async';
import 'dart:math';

import '../models/sensor_metrics.dart';

class SensorSimulationService {
  final StreamController<SensorMetrics> _controller =
      StreamController<SensorMetrics>.broadcast();
  final Random _random = Random();

  Timer? _timer;
  SensorMetrics _current = SensorMetrics.initial();

  bool get isRunning => _timer != null;
  SensorMetrics get current => _current;
  Stream<SensorMetrics> get metricsStream => _controller.stream;

  void start() {
    if (_timer != null) {
      return;
    }
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
  }

  void _tick() {
    final nextLux = 20 + (_random.nextDouble() * 1180);
    final nextTemp = 18 + (_random.nextDouble() * 22);
    final nextSteps = _current.totalSteps + _random.nextInt(8);

    _current = SensorMetrics(
      lux: nextLux,
      temperature: nextTemp,
      totalSteps: nextSteps,
      timestamp: DateTime.now(),
    );

    _controller.add(_current);
  }

  void dispose() {
    stop();
    _controller.close();
  }
}
