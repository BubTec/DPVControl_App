import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../state/device_controller.dart';
import '../widgets/common.dart';
import '../l10n/l10n.dart';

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
                    Text(context.l10n.leakTitle,
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            color: scheme.onErrorContainer)),
                  ]),
                  const SizedBox(height: 8),
                  Text(
                    [
                      if (s.waterFront) context.l10n.leakFront,
                      if (s.waterBack) context.l10n.leakBack,
                      if (s.leakAlarmFront && !s.waterFront)
                        context.l10n.alarmStoredFront,
                      if (s.leakAlarmBack && !s.waterBack)
                        context.l10n.alarmStoredBack,
                      if (s.leakAlarmPersistent &&
                          !s.leakAlarmFront &&
                          !s.leakAlarmBack)
                        context.l10n.alarmStored,
                    ].join('\n'),
                    style: TextStyle(color: scheme.onErrorContainer),
                  ),
                  if (s.hasLeakAlarm) ...[
                    const SizedBox(height: 8),
                    FilledButton.tonal(
                      onPressed: () async {
                        final ok = await confirm(
                          context,
                          title: context.l10n.resetAlarmTitle,
                          message:
                              context.l10n.resetAlarmMessage,
                          action: context.l10n.reset,
                          destructive: true,
                        );
                        if (!ok || !context.mounted) return;
                        final error = await c.resetLeakAlarm();
                        if (!context.mounted) return;
                        reportResult(context, error,
                            context.l10n.leakAlarmResetDone);
                      },
                      child: Text(context.l10n.resetLeakAlarm),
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
              title: Text(context.l10n.highHumidity,
                  style: TextStyle(color: scheme.onTertiaryContainer)),
              subtitle: Text(
                  context.l10n.highHumidityText,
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
              title: Text(context.l10n.loggingPaused,
                  style: TextStyle(color: scheme.onTertiaryContainer)),
              subtitle: Text(
                  context.l10n.loggingPausedText,
                  style: TextStyle(color: scheme.onTertiaryContainer)),
            ),
          ),
          const SizedBox(height: 12),
        ],
        SectionCard(
          title: context.l10n.battery,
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
                label: context.l10n.voltage,
                value: '${s.batteryVoltage.toStringAsFixed(1)} V',
                icon: Icons.bolt),
            const SizedBox(height: 6),
            ValueTile(
                label: context.l10n.inputCurrent,
                value: '${s.inputCurrent.toStringAsFixed(1)} A',
                icon: Icons.electric_meter),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: context.l10n.drive,
          trailing: Chip(
            label: Text(s.motorOn ? context.l10n.running : context.l10n.off),
            backgroundColor: s.motorOn ? Colors.green.withValues(alpha: 0.25) : null,
            visualDensity: VisualDensity.compact,
          ),
          child: Column(children: [
            ValueTile(
                label: context.l10n.speed,
                value: '${s.erpm.toStringAsFixed(0)} eRPM',
                icon: Icons.speed),
            const SizedBox(height: 6),
            ValueTile(
                label: context.l10n.dutyCycle,
                value: '${(s.dutyCycle.abs() * 100).toStringAsFixed(0)} %',
                icon: Icons.percent),
            const SizedBox(height: 6),
            ValueTile(
                label: context.l10n.motorCurrent,
                value: '${s.motorCurrent.toStringAsFixed(1)} A',
                icon: Icons.electrical_services),
            const SizedBox(height: 6),
            ValueTile(
                label: context.l10n.motorTemperature,
                value: '${s.motorTemperature.toStringAsFixed(1)} °C',
                icon: Icons.thermostat,
                color: s.motorTemperature > 80 ? scheme.error : null),
            const SizedBox(height: 6),
            ValueTile(
                label: context.l10n.mosfetTemperature,
                value: '${s.mosfetTemperature.toStringAsFixed(1)} °C',
                icon: Icons.thermostat,
                color: s.mosfetTemperature > 80 ? scheme.error : null),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: context.l10n.device,
          child: Column(children: [
            ValueTile(
                label: context.l10n.lamp,
                value: s.lampOn
                    ? context.l10n.lampLevelOf(s.lampLevel, c.lampMaxLevels - 1)
                    : context.l10n.off,
                icon: Icons.flashlight_on),
            const SizedBox(height: 6),
            ValueTile(
                label: context.l10n.beeper,
                value: s.beeperEnabled ? context.l10n.on : context.l10n.off,
                icon: Icons.volume_up),
            const SizedBox(height: 6),
            ValueTile(
                label: context.l10n.waterSensors,
                value:
                    '${s.waterFront ? context.l10n.wet : context.l10n.dry} / ${s.waterBack ? context.l10n.wet : context.l10n.dry}',
                icon: Icons.water_drop,
                color: s.hasLeak ? scheme.error : null),
            const SizedBox(height: 6),
            ValueTile(
                label: context.l10n.environment,
                value: s.temperature == null || s.humidity == null
                    ? '–'
                    : '${s.temperature!.toStringAsFixed(1)} °C / ${s.humidity!.toStringAsFixed(0)} %',
                icon: Icons.cloud),
            const SizedBox(height: 6),
            ValueTile(
                label: context.l10n.totalUptime,
                value: _formatDuration(s.totalUptimeSeconds),
                icon: Icons.timer),
          ]),
        ),
        if (s.storageTotalBytes > 0) ...[
          const SizedBox(height: 12),
          SectionCard(
            title: context.l10n.deviceStorage,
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
                    context.l10n.storageUsed(
                      _kb(s.storageUsedBytes), _kb(s.storageTotalBytes))),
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
