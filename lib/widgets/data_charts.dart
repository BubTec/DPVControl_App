import 'package:flutter/material.dart';

import '../models/dpv_status.dart';
import 'line_chart_card.dart';
import '../l10n/l10n.dart';

/// Standard set of charts for a list of data points (live data or a session).
class DataCharts extends StatelessWidget {
  const DataCharts({super.key, required this.points});

  final List<DpvDataPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Center(child: Text(context.l10n.notEnoughData)),
      );
    }
    final start = points.first.timestampMs;
    final secs = [for (final p in points) (p.timestampMs - start) / 1000.0];
    List<double?> pick(double? Function(DpvDataPoint) f) =>
        [for (final p in points) f(p)];

    return Column(
      children: [
        LineChartCard(
          title: context.l10n.battery,
          unit: 'V',
          seconds: secs,
          series: [
            ChartSeries(context.l10n.voltage, Colors.amber, pick((p) => p.batteryVoltage)),
          ],
        ),
        LineChartCard(
          title: context.l10n.stateOfCharge,
          unit: '%',
          seconds: secs,
          fractionDigits: 0,
          series: [
            ChartSeries(context.l10n.battery, Colors.green,
                pick((p) => p.batteryLevel.toDouble())),
          ],
        ),
        LineChartCard(
          title: context.l10n.current,
          unit: 'A',
          seconds: secs,
          series: [
            ChartSeries(context.l10n.input, Colors.redAccent, pick((p) => p.current)),
            ChartSeries(context.l10n.motor, Colors.blue, pick((p) => p.motorCurrent)),
          ],
        ),
        LineChartCard(
          title: context.l10n.speed,
          unit: 'eRPM',
          seconds: secs,
          fractionDigits: 0,
          series: [
            ChartSeries('eRPM', Colors.purple, pick((p) => p.erpm)),
          ],
        ),
        LineChartCard(
          title: context.l10n.dutyCycle,
          unit: '%',
          seconds: secs,
          fractionDigits: 0,
          series: [
            ChartSeries('Duty', Colors.teal,
                pick((p) => p.dutyCycle.abs() * 100)),
          ],
        ),
        LineChartCard(
          title: context.l10n.temperatures,
          unit: '°C',
          seconds: secs,
          series: [
            ChartSeries(context.l10n.motor, Colors.deepOrange, pick((p) => p.tempMotor)),
            ChartSeries('MOSFET', Colors.pink, pick((p) => p.tempMosfet)),
            ChartSeries(context.l10n.environment, Colors.cyan, pick((p) => p.temperature)),
          ],
        ),
      ],
    );
  }
}
