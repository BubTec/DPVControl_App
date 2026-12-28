import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/device_controller.dart';
import '../widgets/common.dart';

class RemoteScreen extends StatefulWidget {
  const RemoteScreen({super.key});

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  double _speed = 50;
  bool _busy = false;

  Future<void> _command(Future<String?> Function() action) async {
    if (_busy) return;
    setState(() => _busy = true);
    final error = await action();
    if (!mounted) return;
    setState(() => _busy = false);
    reportResult(context, error);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DeviceController>();
    final s = c.status;
    final enabled = c.isConnected;
    final scheme = Theme.of(context).colorScheme;
    final levels = c.lampMaxLevels;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        SizedBox(
          height: 72,
          child: FilledButton.icon(
            style: FilledButton.styleFrom(
              backgroundColor: scheme.error,
              foregroundColor: scheme.onError,
            ),
            icon: const Icon(Icons.stop_circle, size: 32),
            label: const Text('MOTOR STOPP',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            onPressed: enabled
                ? () async {
                    // Never blocked by a running command: stopping must always work.
                    final error = await c.stopMotor();
                    if (context.mounted) reportResult(context, error);
                  }
                : null,
          ),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Motor',
          trailing: Text(s.motorOn ? 'läuft' : 'aus',
              style: TextStyle(
                  color: s.motorOn ? Colors.green : null,
                  fontWeight: FontWeight.bold)),
          child: Column(children: [
            Text('${_speed.round()} %',
                style: Theme.of(context).textTheme.headlineMedium),
            Slider(
              value: _speed,
              min: 1,
              max: 100,
              divisions: 99,
              label: '${_speed.round()} %',
              onChanged: enabled ? (v) => setState(() => _speed = v) : null,
              onChangeEnd: enabled && s.motorOn
                  ? (v) => _command(() => c.setMotorSpeed(v.round()))
                  : null,
            ),
            Wrap(
              spacing: 8,
              children: [
                for (final p in const [25, 50, 75, 100])
                  OutlinedButton(
                    onPressed: enabled
                        ? () {
                            setState(() => _speed = p.toDouble());
                            if (s.motorOn) _command(() => c.setMotorSpeed(p));
                          }
                        : null,
                    child: Text('$p %'),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.remove),
                  label: const Text('Langsamer'),
                  onPressed: enabled && s.motorOn
                      ? () => _command(() =>
                          c.run(() => c.client.stepMotor(up: false)))
                      : null,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  icon: const Icon(Icons.add),
                  label: const Text('Schneller'),
                  onPressed: enabled && s.motorOn
                      ? () => _command(
                          () => c.run(() => c.client.stepMotor(up: true)))
                      : null,
                ),
              ),
            ]),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.play_arrow),
                label: Text(s.motorOn
                    ? 'Geschwindigkeit setzen (${_speed.round()} %)'
                    : 'Motor starten (${_speed.round()} %)'),
                onPressed: enabled
                    ? () async {
                        if (!s.motorOn) {
                          final ok = await confirm(
                            context,
                            title: 'Motor starten?',
                            message:
                                'Der Antrieb startet mit ${_speed.round()} %. '
                                'Sicherstellen, dass der Propeller frei ist.',
                            action: 'Starten',
                          );
                          if (!ok || !context.mounted) return;
                        }
                        _command(() => c.setMotorSpeed(_speed.round()));
                      }
                    : null,
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Lampe',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (var i = 0; i < levels; i++)
                ChoiceChip(
                  label: Text(i == 0 ? 'Aus' : 'Stufe $i'),
                  selected: s.lampLevel == i,
                  onSelected:
                      enabled ? (_) => _command(() => c.setLampLevel(i)) : null,
                ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: SwitchListTile(
            title: const Text('Piepser'),
            subtitle: Text(s.beeperActive ? 'piept gerade' : 'Signaltöne des Geräts'),
            value: s.beeperEnabled,
            onChanged: enabled
                ? (v) => _command(() => c.setBeeper(v))
                : null,
          ),
        ),
      ],
    );
  }
}
