import 'package:flutter/material.dart';

import '../models/dpv_status.dart';
import 'line_chart_card.dart';

/// Standard set of charts for a list of data points (live data or a session).
class DataCharts extends StatelessWidget {
  const DataCharts({super.key, required this.points});

  final List<DpvDataPoint> points;

  @override
  Widget build(BuildContext context) {
    if (points.length < 2) {
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: Text('Noch nicht genug Daten für Diagramme.')),
      );
    }
    final start = points.first.timestampMs;
    final secs = [for (final p in points) (p.timestampMs - start) / 1000.0];
    List<double?> pick(double? Function(DpvDataPoint) f) =>
        [for (final p in points) f(p)];

    return Column(
      children: [
        LineChartCard(
          title: 'Akku',
          unit: 'V',
          seconds: secs,
          series: [
            ChartSeries('Spannung', Colors.amber, pick((p) => p.batteryVoltage)),
          ],
        ),
        LineChartCard(
          title: 'Ladezustand',
          unit: '%',
          seconds: secs,
          fractionDigits: 0,
          series: [
            ChartSeries('Akku', Colors.green,
                pick((p) => p.batteryLevel.toDouble())),
          ],
        ),
        LineChartCard(
          title: 'Strom',
          unit: 'A',
          seconds: secs,
          series: [
            ChartSeries('Eingang', Colors.redAccent, pick((p) => p.current)),
            ChartSeries('Motor', Colors.blue, pick((p) => p.motorCurrent)),
          ],
        ),
        LineChartCard(
          title: 'Drehzahl',
          unit: 'eRPM',
          seconds: secs,
          fractionDigits: 0,
          series: [
            ChartSeries('eRPM', Colors.purple, pick((p) => p.erpm)),
          ],
        ),
        LineChartCard(
          title: 'Duty-Cycle',
          unit: '%',
          seconds: secs,
          fractionDigits: 0,
          series: [
            ChartSeries('Duty', Colors.teal,
                pick((p) => p.dutyCycle.abs() * 100)),
          ],
        ),
        LineChartCard(
          title: 'Temperaturen',
          unit: '°C',
          seconds: secs,
          series: [
            ChartSeries('Motor', Colors.deepOrange, pick((p) => p.tempMotor)),
            ChartSeries('MOSFET', Colors.pink, pick((p) => p.tempMosfet)),
            ChartSeries('Umgebung', Colors.cyan, pick((p) => p.temperature)),
          ],
        ),
      ],
    );
  }
}
