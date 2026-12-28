import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/dpv_client.dart';
import '../state/device_controller.dart';
import '../widgets/common.dart';
import '../widgets/firmware_update_card.dart';
import '../widgets/wifi_setup_dialog.dart';
import 'report_issue_screen.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key, this.appUpdates});

  final Widget? appUpdates;

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  late final TextEditingController _url;
  @override
  void initState() {
    super.initState();
    final c = context.read<DeviceController>();
    _url = TextEditingController(text: c.homeUrl);
    // Prefs are loaded asynchronously: refresh the field once available.
    Future<void>.delayed(const Duration(seconds: 1), () {
      if (mounted && _url.text.isEmpty) setState(() => _url.text = c.homeUrl);
    });
  }

  @override
  void dispose() {
    _url.dispose();
    super.dispose();
  }

  Future<void> _reboot() async {
    final c = context.read<DeviceController>();
    final ok = await confirm(
      context,
      title: 'Gerät neu starten?',
      message:
          'Der ESP32 startet neu und ist ca. 30 Sekunden nicht erreichbar. '
          'Der Motor wird gestoppt.',
      action: 'Neustart',
      destructive: true,
    );
    if (!ok || !mounted) return;
    final error = await c.reboot();
    if (mounted) reportResult(context, error, 'Neustart ausgelöst');
  }

  Future<void> _vescBridge() async {
    final c = context.read<DeviceController>();
    final ok = await confirm(
      context,
      title: 'VESC-Bridge starten?',
      message:
          'Das Gerät startet im Bridge-Modus neu (nur WLAN + VESC-Durchleitung, '
          'TCP-Port 65102). Motorsteuerung, Tasten und Aufzeichnung sind dann '
          'inaktiv. Aus- und wieder Einschalten kehrt zur normalen Firmware zurück.',
      action: 'Starten',
    );
    if (!ok || !mounted || !c.isConnected) return;
    try {
      final port = await c.client.startVescBridge();
      if (mounted) {
        showSnack(context,
            'VESC-Bridge startet: ${Uri.parse(c.baseUrl).host}:$port');
      }
    } on DpvApiException catch (e) {
      if (mounted) {
        reportResult(
            context,
            e.statusCode == 409
                ? 'Motor läuft – zuerst stoppen.'
                : e.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = context.watch<DeviceController>();
    final s = c.status;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 24),
          child: Column(children: [
            // Transparent logo, tinted to the current text color (dark/light mode).
            Image.asset(
              'assets/logo.png',
              height: 56,
              color: Theme.of(context).colorScheme.onSurface,
              semanticLabel: 'DPVControl',
            ),
            const SizedBox(height: 4),
            Text('Your DIY diving vehicle',
                style: Theme.of(context).textTheme.bodySmall),
          ]),
        ),
        const SizedBox(height: 8),
        if (widget.appUpdates case final appUpdates?) ...[
          appUpdates,
          const SizedBox(height: 12),
        ],
        SectionCard(
          title: 'Verbindung',
          child: Column(children: [
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Heimnetz-IP oder Geräteadresse',
                helperText: 'Leer lassen, wenn nur das Geräte-WLAN genutzt wird.',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (v) => c.setHomeUrl(v),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => c.setHomeUrl(_url.text),
                  child: const Text('Speichern und verbinden'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  _url.clear();
                  c.setHomeUrl('');
                },
                child: const Text('Löschen'),
              ),
            ]),
            const SizedBox(height: 8),
            Text('Gespeichertes Heimnetz: ${c.homeUrl.isEmpty ? "nicht eingerichtet" : c.homeUrl}\n'
                'Heimnetz wird bevorzugt; sonst wird das Geräte-WLAN verwendet. '
                'Die Heimnetz-IP wird auch aus dem Gerätestatus übernommen.'),
            if (c.lastError != null && !c.isConnected) ...[
              const SizedBox(height: 8),
              Text(c.lastError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Gerät-WLAN',
          child: Column(children: [
            ValueTile(
              label: 'Gespeichertes WLAN',
              value: c.wifiConfigured ? c.wifiSsid : 'nicht eingerichtet',
              icon: Icons.wifi,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('WLAN automatisch verbinden'),
              subtitle: const Text(
                  'Die App verbindet sich selbst mit dem gespeicherten WLAN.'),
              value: c.autoJoinWifi,
              onChanged: c.wifiConfigured
                  ? (v) => c.setWifi(
                        ssid: c.wifiSsid,
                        password: c.wifiPassword,
                        autoJoin: v,
                      )
                  : null,
            ),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                icon: const Icon(Icons.wifi_password),
                label: Text(c.wifiConfigured
                    ? 'WLAN / Passwort ändern'
                    : 'WLAN einrichten'),
                onPressed: () => showWifiSetupDialog(context, c),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: 'Gerät',
          child: Column(children: [
            ValueTile(label: 'Firmware', value: c.version?.version ?? '–'),
            const SizedBox(height: 6),
            ValueTile(label: 'Verbunden mit', value: c.baseUrl),
            if (c.isConnected) ...[
              const SizedBox(height: 6),
              ValueTile(label: 'Laufzeit seit Start', value: _uptime(s.uptimeMs ~/ 1000)),
              const SizedBox(height: 6),
              ValueTile(label: 'WLAN-Modus', value: _dash(s.wifiMode)),
              const SizedBox(height: 6),
              ValueTile(label: 'Access Point', value: '${_dash(s.apStatus)} (${_dash(s.apIp)})'),
              const SizedBox(height: 6),
              ValueTile(
                  label: 'Heimnetz',
                  value: s.staSsid.isEmpty
                      ? '–'
                      : '${s.staSsid}: ${_dash(s.staStatus)} ${s.staIp}'),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        if (Platform.isAndroid) ...[
          const FirmwareUpdateCard(),
          const SizedBox(height: 12),
        ],
        SectionCard(
          title: 'Wartung',
          child: Column(children: [
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.usb),
                label: const Text('VESC-Bridge starten'),
                onPressed: c.isConnected ? _vescBridge : null,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.restart_alt),
                label: const Text('Gerät neu starten'),
                onPressed: c.isConnected ? _reboot : null,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.bug_report_outlined),
                label: const Text('Problem melden'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => const ReportIssueScreen(),
                  ),
                ),
              ),
            ),
          ]),
        ),
      ],
    );
  }

  static String _dash(String s) => s.isEmpty ? '–' : s;

  static String _uptime(int seconds) {
    final h = seconds ~/ 3600;
    final m = (seconds % 3600) ~/ 60;
    return '$h h $m min';
  }
}
