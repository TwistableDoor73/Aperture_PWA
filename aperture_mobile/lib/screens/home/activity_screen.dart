import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/activity_provider.dart';
import '../../services/ble_service.dart';

class ActivityScreen extends StatefulWidget {
  const ActivityScreen({super.key});

  @override
  State<ActivityScreen> createState() => _ActivityScreenState();
}

class _ActivityScreenState extends State<ActivityScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ActivityProvider>().initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ActivityProvider>();

    if (provider.criticalAlert != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final alert = provider.criticalAlert;
        if (alert == null || !mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(alert),
            backgroundColor: const Color(0xFFF85149),
          ),
        );
        provider.clearAlert();
      });
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Wearable Metrics')),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _StatusChip(state: provider.connectionState),
            if (provider.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(provider.error!, style: const TextStyle(color: Color(0xFFF85149))),
              ),
            const SizedBox(height: 22),
            _metric('Lux', provider.metrics.lux == null ? '--' : provider.metrics.lux!.toStringAsFixed(1)),
            const SizedBox(height: 12),
            _metric('Temperature', provider.metrics.temperature == null ? '--' : '${provider.metrics.temperature!.toStringAsFixed(1)} °C'),
            const SizedBox(height: 12),
            _metric('Total Steps', provider.metrics.steps?.toString() ?? '--'),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: provider.reconnect,
              icon: const Icon(Icons.refresh),
              label: const Text('Reconnect BLE'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _metric(String title, String value) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF121820),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF222B33)),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: const TextStyle(fontSize: 18, color: Color(0xFFE6EDF3)),
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.state});

  final BleConnectionStateUi state;

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (state) {
      BleConnectionStateUi.searching => ('Searching', const Color(0xFF58A6FF)),
      BleConnectionStateUi.connected => ('Connected', const Color(0xFF2EA043)),
      BleConnectionStateUi.disconnected => ('Disconnected', const Color(0xFF8B949E)),
      BleConnectionStateUi.error => ('Error', const Color(0xFFF85149)),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withValues(alpha: 0.48)),
      ),
      child: Text(
        'BLE: $label',
        style: TextStyle(color: color, fontWeight: FontWeight.w700),
      ),
    );
  }
}
