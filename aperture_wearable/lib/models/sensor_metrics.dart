class SensorMetrics {
  const SensorMetrics({
    required this.lux,
    required this.temperature,
    required this.totalSteps,
    required this.timestamp,
  });

  final double lux;
  final double temperature;
  final int totalSteps;
  final DateTime timestamp;

  factory SensorMetrics.initial() {
    return SensorMetrics(
      lux: 20.0,
      temperature: 18.0,
      totalSteps: 0,
      timestamp: DateTime.now(),
    );
  }
}
