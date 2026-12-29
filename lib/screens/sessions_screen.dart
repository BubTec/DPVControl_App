import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/dpv_client.dart';
import '../models/dpv_status.dart';
import '../state/device_controller.dart';
import '../widgets/common.dart';
import 'session_detail_screen.dart';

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
      title: 'Alle Sessions löschen?',
      message:
          'Alle aufgezeichneten Sessions auf dem Gerät werden unwiderruflich gelöscht.',
      action: 'Löschen',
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
    reportResult(context, error, '$deleted Sessions gelöscht');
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
                          ? 'Keine Daten'
                          : 'Verbinden, um Sessions zu laden.'),
                  textAlign: TextAlign.center,
                ),
              ),
      );
    } else if (sessions.isEmpty) {
      body = const Center(child: Text('Keine Sessions auf dem Gerät.'));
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
            subtitle: Text(_details(s)),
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
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
          child: Row(
            children: [
              OutlinedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Aktualisieren'),
                onPressed: connected && !_loading ? _load : null,
              ),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.delete_forever),
                label: const Text('Alle löschen'),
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

  static String _details(DpvSessionGroup s) {
    final parts = s.parts.length == 1 ? '1 Teil' : '${s.parts.length} Teile';
    if (!s.hasStats) return parts;
    return '${s.datapoints} Messpunkte · $parts';
  }
}
