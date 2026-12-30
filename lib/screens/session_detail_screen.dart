import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../api/dpv_client.dart';
import '../models/dpv_status.dart';
import '../state/device_controller.dart';
import '../widgets/common.dart';
import '../widgets/data_charts.dart';
import '../l10n/l10n.dart';

class SessionDetailScreen extends StatefulWidget {
  const SessionDetailScreen({super.key, required this.session});

  final DpvSessionGroup session;

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  DpvSessionData? _data;
  String? _error;
  bool _loading = true;
  bool _exporting = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final client = context.read<DeviceController>().client;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await client.getSessionGroupData(widget.session);
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = data.error;
      });
    } on DpvApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _exportCsv() async {
    final client = context.read<DeviceController>().client;
    setState(() => _exporting = true);
    try {
      final csv = await client.getSessionGroupCsv(widget.session);
      final dir = await getTemporaryDirectory();
      final name = widget.session.csvName;
      final file = File('${dir.path}/$name');
      await file.writeAsString(csv);
      await SharePlus.instance.share(ShareParams(
        files: [XFile(file.path, mimeType: 'text/csv')],
        subject: name,
      ));
    } on DpvApiException catch (e) {
      if (mounted) reportResult(context, e.message);
    } catch (e) {
      if (mounted) reportResult(context, context.l10n.exportFailed(e));
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final data = _data;
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.session.title),
        actions: [
          IconButton(
            tooltip: context.l10n.shareCsv,
            icon: _exporting
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.ios_share),
            onPressed: _exporting ? null : _exportCsv,
          ),
          IconButton(
            tooltip: context.l10n.reload,
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _load,
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(_error!, textAlign: TextAlign.center),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    if (data != null)
                      SectionCard(
                        title: context.l10n.summary,
                        child: Column(children: [
                          ValueTile(
                              label: context.l10n.duration,
                              value: _duration(data.durationSeconds)),
                          const SizedBox(height: 6),
                          ValueTile(
                              label: context.l10n.pointsTotalChart,
                              value:
                                  '${data.totalDatapoints} / ${data.points.length}'),
                          if (data.points.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            ValueTile(
                                label: context.l10n.batteryStartEnd,
                                value:
                                    '${data.points.first.batteryLevel}% → ${data.points.last.batteryLevel}%'),
                            const SizedBox(height: 6),
                            ValueTile(
                                label: context.l10n.maxInputCurrent,
                                value:
                                    '${_max(data.points.map((p) => p.current)).toStringAsFixed(1)} A'),
                            const SizedBox(height: 6),
                            ValueTile(
                                label: context.l10n.maxMotorTemperature,
                                value:
                                    '${_max(data.points.map((p) => p.tempMotor)).toStringAsFixed(1)} °C'),
                          ],
                        ]),
                      ),
                    const SizedBox(height: 12),
                    DataCharts(points: data?.points ?? const []),
                  ],
                ),
    );
  }

  static double _max(Iterable<double> v) =>
      v.fold<double>(double.negativeInfinity, (a, b) => b > a ? b : a);

  static String _duration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    final s = seconds % 60;
    return h > 0 ? '$h h $m min' : '$m min $s s';
  }
}
