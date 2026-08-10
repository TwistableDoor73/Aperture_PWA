import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../models/sensor_metrics.dart';
import '../theme/wear_theme.dart';
import '../widgets/metric_tile.dart';
import '../widgets/wear_status_chip.dart';

class WearableSensorsScreen extends StatelessWidget {
  const WearableSensorsScreen({
    super.key,
    required this.metrics,
    required this.isSampling,
    required this.isBleReady,
    required this.onBack,
    required this.onToggleSampling,
  });

  final SensorMetrics metrics;
  final bool isSampling;
  final bool isBleReady;
  final VoidCallback onBack;
  final VoidCallback onToggleSampling;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const ValueKey('sensors-screen'),
      margin: const EdgeInsets.all(4),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
      decoration: const BoxDecoration(
        color: WearTheme.cardSurface,
        shape: BoxShape.circle,
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 258,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: onBack,
                      icon: const Icon(Icons.arrow_back, color: WearTheme.polarWhite, size: 16),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints.tightFor(width: 22, height: 22),
                    ),
                    Text(
                      'Sensores',
                      style: GoogleFonts.inter(
                        color: WearTheme.polarWhite,
                        fontWeight: FontWeight.w800,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(width: 22, height: 22),
                  ],
                ),
              ),
              const SizedBox(height: 3),
              MetricTile(
                title: 'Lux',
                value: metrics.lux.toStringAsFixed(0),
                unit: 'lx',
                icon: Icons.wb_sunny_outlined,
                color: WearTheme.statusAmber,
              ),
              const SizedBox(height: 5),
              MetricTile(
                title: 'Temperatura',
                value: metrics.temperature.toStringAsFixed(1),
                unit: 'C',
                icon: Icons.thermostat,
                color: WearTheme.heartRed,
              ),
              const SizedBox(height: 5),
              MetricTile(
                title: 'Total Steps',
                value: metrics.totalSteps.toString(),
                unit: '',
                icon: Icons.directions_walk,
                color: WearTheme.statusBlue,
              ),
              const SizedBox(height: 6),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  WearStatusChip(
                    label: 'SMP',
                    active: isSampling,
                    activeColor: WearTheme.statusGreen,
                  ),
                ],
              ),
              const SizedBox(height: 6),
              FilledButton.icon(
                onPressed: onToggleSampling,
                icon: Icon(isSampling ? Icons.stop : Icons.play_arrow, size: 14),
                label: Text(isSampling ? 'Detener muestreo' : 'Iniciar muestreo'),
                style: FilledButton.styleFrom(
                  foregroundColor: Colors.white,
                  backgroundColor: isSampling ? WearTheme.heartRed : WearTheme.statusGreen,
                  minimumSize: const Size(154, 30),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  textStyle: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
