import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/dpv_client.dart';
import '../models/dpv_status.dart';
import '../state/device_controller.dart';
import '../widgets/common.dart';
import 'session_detail_screen.dart';
import '../l10n/l10n.dart';

class SessionsScreen extends StatefulWidget {
  const SessionsScreen({super.key});

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  List<DpvSessionGroup>? _sessions;
  String? _error;
  bool _loading = false;
  bool _wasConnected = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final connected = context.watch<DeviceController>().isConnected;
    if (connected && !_wasConnected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _load());
    }
    _wasConnected = connected;
  }

  Future<void> _load() async {
    if (_loading || !mounted) return;
    final client = context.read<DeviceController>().client;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await client.getSessionGroups();
      if (!mounted) return;
      setState(() => _sessions = list);
    } on DpvApiException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _deleteAll() async {
    final ok = await confirm(
      context,
      title: context.l10n.deleteAllTitle,
      message: context.l10n.deleteAllMessage,
      action: context.l10n.delete,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final controller = context.read<DeviceController>();
    String? error;
    int deleted = 0;
    try {
      deleted = await controller.client.deleteAllSessions();
    } on DpvApiException catch (e) {
      error = e.message;
    }
    if (!mounted) return;
    reportResult(context, error, context.l10n.sessionsDeleted(deleted));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    final connected = context.watch<DeviceController>().isConnected;
    final sessions = _sessions;

    Widget body;
    if (sessions == null) {
      body = Center(
        child: _loading
            ? const CircularProgressIndicator()
            : Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  _error ??
                      (connected
                          ? context.l10n.noData
                          : context.l10n.connectToLoadSessions),
                  textAlign: TextAlign.center,
                ),
              ),
      );
    } else if (sessions.isEmpty) {
      body = Center(child: Text(context.l10n.noSessions));
    } else {
      body = ListView.separated(
        padding: const EdgeInsets.all(8),
        itemCount: sessions.length,
        separatorBuilder: (_, _) => const Divider(height: 1),
        itemBuilder: (context, i) {
          final s = sessions[i];
          return ListTile(
            leading: Icon(s.isCurrent ? Icons.fiber_manual_record : Icons.history,
                color: s.isCurrent ? Colors.red : null),
            title: Text(s.label),
            subtitle: Text(_details(context.l10n, s)),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => ChangeNotifierProvider.value(
                value: context.read<DeviceController>(),
                child: SessionDetailScreen(session: s),
              ),
            )),
          );
        },
      );
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          width: double.infinity,
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh),
                label: Text(context.l10n.refresh),
                onPressed: connected && !_loading ? _load : null,
              ),
              TextButton.icon(
                icon: const Icon(Icons.delete_forever),
                label: Text(context.l10n.deleteAll),
                style: TextButton.styleFrom(
                    foregroundColor: Theme.of(context).colorScheme.error),
                onPressed: connected ? _deleteAll : null,
              ),
            ],
          ),
        ),
        if (_loading && sessions != null) const LinearProgressIndicator(),
        Expanded(child: body),
      ],
    );
  }

  static String _details(AppLocalizations l, DpvSessionGroup s) {
    final parts = l.parts(s.parts.length);
    if (!s.hasStats) return parts;
    return l.dataPointsParts(s.datapoints, parts);
  }
}
