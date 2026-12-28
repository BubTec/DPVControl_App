import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/device_controller.dart';
import '../widgets/data_charts.dart';

/// Live charts built from the status polls (seeded with the device's recent log).
class DataScreen extends StatelessWidget {
  const DataScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DeviceController>();
    final data = c.liveData;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(
          c.isConnected
              ? '${data.length} Messpunkte (live, ca. 1 pro Sekunde)'
              : 'Keine Verbindung – letzte Messwerte',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        DataCharts(points: data),
      ],
    );
  }
}
