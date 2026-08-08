class ActivityMetrics {
  final double? lux;
  final double? temperature;
  final int? steps;

  const ActivityMetrics({
    this.lux,
    this.temperature,
    this.steps,
  });

  ActivityMetrics copyWith({
    double? lux,
    double? temperature,
    int? steps,
  }) {
    return ActivityMetrics(
      lux: lux ?? this.lux,
      temperature: temperature ?? this.temperature,
      steps: steps ?? this.steps,
    );
  }
}
