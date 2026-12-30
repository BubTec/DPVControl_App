import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/device_controller.dart';
import '../widgets/data_charts.dart';
import '../l10n/l10n.dart';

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
              ? context.l10n.livePoints(data.length)
              : context.l10n.noConnectionLast,
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 8),
        DataCharts(points: data),
      ],
    );
  }
}
