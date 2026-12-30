import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../l10n/l10n.dart';

class ChartSeries {
  const ChartSeries(this.label, this.color, this.values);

  final String label;
  final Color color;

  /// One value per sample; null values leave a gap.
  final List<double?> values;
}

/// Card with a title, a legend and a line chart over sample index / time.
class LineChartCard extends StatelessWidget {
  const LineChartCard({
    super.key,
    required this.title,
    required this.unit,
    required this.series,
    this.seconds,
    this.fractionDigits = 1,
  });

  final String title;
  final String unit;
  final List<ChartSeries> series;

  /// X axis time per sample in seconds; null labels by sample number.
  final List<double>? seconds;
  final int fractionDigits;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bars = <LineChartBarData>[];
    double? minY;
    double? maxY;
    for (final s in series) {
      final spots = <FlSpot>[];
      for (var i = 0; i < s.values.length; i++) {
        final v = s.values[i];
        if (v == null || !v.isFinite) {
          spots.add(FlSpot.nullSpot);
          continue;
        }
        spots.add(FlSpot(seconds != null ? seconds![i] : i.toDouble(), v));
        minY = minY == null || v < minY ? v : minY;
        maxY = maxY == null || v > maxY ? v : maxY;
      }
      bars.add(LineChartBarData(
        spots: spots,
        color: s.color,
        barWidth: 2,
        isCurved: false,
        dotData: const FlDotData(show: false),
      ));
    }

    final hasData = minY != null && maxY != null;
    var lo = minY ?? 0;
    var hi = maxY ?? 1;
    if (hi - lo < 1e-6) {
      lo -= 1;
      hi += 1;
    }
    final pad = (hi - lo) * 0.1;

    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 12, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Row(
                children: [
                  Expanded(
                    child: Text('$title ($unit)',
                        style: theme.textTheme.titleMedium),
                  ),
                  for (final s in series)
                    Padding(
                      padding: const EdgeInsets.only(left: 10),
                      child: Row(mainAxisSize: MainAxisSize.min, children: [
                        Container(width: 10, height: 10, color: s.color),
                        const SizedBox(width: 4),
                        Text(s.label, style: theme.textTheme.bodySmall),
                      ]),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 180,
              child: hasData
                  ? LineChart(
                      duration: Duration.zero,
                      LineChartData(
                        minY: lo - pad,
                        maxY: hi + pad,
                        lineBarsData: bars,
                        borderData: FlBorderData(show: false),
                        gridData: FlGridData(
                          drawVerticalLine: false,
                          getDrawingHorizontalLine: (_) => FlLine(
                            color: theme.dividerColor.withValues(alpha: 0.4),
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          topTitles: const AxisTitles(),
                          rightTitles: const AxisTitles(),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: seconds != null,
                              reservedSize: 24,
                              getTitlesWidget: (v, meta) {
                                if (v == meta.min || v == meta.max) {
                                  return const SizedBox.shrink();
                                }
                                return SideTitleWidget(
                                  meta: meta,
                                  child: Text(_formatTime(v),
                                      style: theme.textTheme.labelSmall),
                                );
                              },
                            ),
                          ),
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 44,
                              getTitlesWidget: (v, meta) {
                                if (v == meta.min || v == meta.max) {
                                  return const SizedBox.shrink();
                                }
                                return SideTitleWidget(
                                  meta: meta,
                                  child: Text(v.toStringAsFixed(fractionDigits),
                                      style: theme.textTheme.labelSmall),
                                );
                              },
                            ),
                          ),
                        ),
                        lineTouchData: LineTouchData(
                          touchTooltipData: LineTouchTooltipData(
                            getTooltipItems: (spots) => [
                              for (final s in spots)
                                LineTooltipItem(
                                  '${series[s.barIndex].label}: '
                                  '${s.y.toStringAsFixed(fractionDigits)} $unit',
                                  TextStyle(
                                    color: series[s.barIndex].color,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    )
                  : Center(
                      child: Text(context.l10n.noData,
                          style: theme.textTheme.bodyMedium),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  static String _formatTime(double secs) {
    final total = secs.round();
    final m = total ~/ 60;
    final s = total % 60;
    return '$m:${s.toString().padLeft(2, '0')}';
  }
}
