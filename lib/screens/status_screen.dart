import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/device_controller.dart';
import '../widgets/common.dart';

class StatusScreen extends StatelessWidget {
  const StatusScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DeviceController>();
    final s = c.status;
    final scheme = Theme.of(context).colorScheme;
    final connected = c.isConnected;

    final batteryColor = s.batteryLevel < 15
        ? scheme.error
        : (s.batteryLevel < 30 ? Colors.orange : Colors.green);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (connected && (s.hasLeak || s.hasLeakAlarm)) ...[
          Card(
            color: scheme.errorContainer,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Icon(Icons.water_drop, color: scheme.onErrorContainer),
                    const SizedBox(width: 8),
                    Text('Wassereinbruch!',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: scheme.onErrorContainer)),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    [
                      if (s.waterFront) 'Sensor vorne meldet Wasser',
                      if (s.waterBack) 'Sensor hinten meldet Wasser',
                      if (s.leakAlarmFront && !s.waterFront)
                        'Gespeicherter Alarm: vorne',
                      if (s.leakAlarmBack && !s.waterBack)
                        'Gespeicherter Alarm: hinten',
                      if (s.leakAlarmPersistent &&
                          !s.leakAlarmFront &&
                          !s.leakAlarmBack)
                        'Gespeicherter Alarm',
                    ].join('\n'),
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                  if (s.hasLeakAlarm) ...[
                    const SizedBox(height: 8),
                    FilledButton.tonal(
                      onPressed: () async {
                        final ok = await confirm(
                          context,
                          title: 'Alarm zurücksetzen?',
                          message:
                              'Nur zurücksetzen, wenn das Gehäuse geprüft und trocken ist.',
                          action: 'Zurücksetzen',
                          destructive: true,
                        );
                        if (!ok || !context.mounted) return;
                        final error = await c.resetLeakAlarm();
                        if (!context.mounted) return;
                        reportResult(context, error,
                            'Leckalarm zurückgesetzt');
                      },
                      child: const Text('Leckalarm zurücksetzen'),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (connected && s.humidityWarning) ...[
          Card(
            color: scheme.tertiaryContainer,
            child: ListTile(
              leading: Icon(Icons.water_drop_outlined,
                  color: scheme.onTertiaryContainer),
              title: Text('Hohe Luftfeuchtigkeit',
                  style: TextStyle(color: scheme.onTertiaryContainer)),
              subtitle: Text(
                  'Feuchtigkeit im Gehäuse über dem Warnwert. Gehäuse prüfen.',
                  style: TextStyle(color: scheme.onTertiaryContainer)),
            ),
          ),
          const SizedBox(height: 12),
        ],
        if (connected && !s.loggingActive) ...[
          Card(
            color: scheme.tertiaryContainer,
            child: ListTile(
              leading: Icon(Icons.sd_card_alert,
                  color: scheme.onTertiaryContainer),
              title: Text('Aufzeichnung pausiert',
                  style: TextStyle(color: scheme.onTertiaryContainer)),
              subtitle: Text(
                  'Gerätespeicher voll oder nicht verfügbar. Alte Sessions löschen.',
                  style: TextStyle(color: scheme.onTertiaryContainer)),
            ),
          ),
          const SizedBox(height: 12),
        ],
        SectionCard(
          title: 'Akku',
          child: Column(children: [
            Row(children: [
              Text('${s.batteryLevel}%',
                  style: Theme.of(context)
                      .textTheme
                      .displaySmall
                      ?.copyWith(color: batteryColor)),
              const SizedBox(width: 16),
              Expanded(
                child: LinearProgressIndicator(
                  value: s.batteryLevel / 100,
                  minHeight: 12,
                  color: batteryColor,
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ]),
            const SizedBox(height: 12),
            ValueTile(
                label: 'Spannung',
                value: '${s.batteryVoltage.toStringAsFixed(1)} V',
                icon: Icons.bolt),
            const SizedBox(height: 6),
            ValueTile(
                label: 'Eingangsstrom',
                value: '${s.inputCurrent.toStringAsFixed(1)} A',
                icon: Icons.electric_meter),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Antrieb',
          trailing: Chip(
            label: Text(s.motorOn ? 'läuft' : 'aus'),
            backgroundColor: s.motorOn ? Colors.green.withValues(alpha: 0.25) : null,
            visualDensity: VisualDensity.compact,
          ),
          child: Column(children: [
            ValueTile(
                label: 'Drehzahl',
                value: '${s.erpm.toStringAsFixed(0)} eRPM',
                icon: Icons.speed),
            const SizedBox(height: 6),
            ValueTile(
                label: 'Duty-Cycle',
                value: '${(s.dutyCycle.abs() * 100).toStringAsFixed(0)} %',
                icon: Icons.percent),
            const SizedBox(height: 6),
            ValueTile(
                label: 'Motorstrom',
                value: '${s.motorCurrent.toStringAsFixed(1)} A',
                icon: Icons.electrical_services),
            const SizedBox(height: 6),
            ValueTile(
                label: 'Motortemperatur',
                value: '${s.motorTemperature.toStringAsFixed(1)} °C',
                icon: Icons.thermostat,
                color: s.motorTemperature > 80 ? scheme.error : null),
            const SizedBox(height: 6),
            ValueTile(
                label: 'MOSFET-Temperatur',
                value: '${s.mosfetTemperature.toStringAsFixed(1)} °C',
                icon: Icons.thermostat,
                color: s.mosfetTemperature > 80 ? scheme.error : null),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Gerät',
          child: Column(children: [
            ValueTile(
                label: 'Lampe',
                value: s.lampOn
                    ? 'Stufe ${s.lampLevel} / ${c.lampMaxLevels - 1}'
                    : 'aus',
                icon: Icons.flashlight_on),
            const SizedBox(height: 6),
            ValueTile(
                label: 'Piepser',
                value: s.beeperEnabled ? 'an' : 'aus',
                icon: Icons.volume_up),
            const SizedBox(height: 6),
            ValueTile(
                label: 'Wassersensor vorne / hinten',
                value:
                    '${s.waterFront ? 'NASS' : 'trocken'} / ${s.waterBack ? 'NASS' : 'trocken'}',
                icon: Icons.water_drop,
                color: s.hasLeak ? scheme.error : null),
            const SizedBox(height: 6),
            ValueTile(
                label: 'Umgebung',
                value: s.temperature == null || s.humidity == null
                    ? '–'
                    : '${s.temperature!.toStringAsFixed(1)} °C / ${s.humidity!.toStringAsFixed(0)} %',
                icon: Icons.cloud),
            const SizedBox(height: 6),
            ValueTile(
                label: 'Betriebszeit gesamt',
                value: _formatDuration(s.totalUptimeSeconds),
                icon: Icons.timer),
          ]),
        ),
        if (s.storageTotalBytes > 0) ...[
          const SizedBox(height: 12),
          SectionCard(
            title: 'Gerätespeicher',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                LinearProgressIndicator(
                  value: s.storageUsedFraction,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
                const SizedBox(height: 6),
                Text(
                    '${_kb(s.storageUsedBytes)} von ${_kb(s.storageTotalBytes)} belegt'),
              ],
            ),
          ),
        ],
      ],
    );
  }

  static String _kb(int bytes) => '${(bytes / 1024).toStringAsFixed(0)} KB';

  static String _formatDuration(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    return '$h h $m min';
  }
}
