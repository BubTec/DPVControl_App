import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/dpv_client.dart';
import '../state/device_controller.dart';
import '../widgets/common.dart';

class InfoScreen extends StatefulWidget {
  const InfoScreen({super.key});

  @override
  State<InfoScreen> createState() => _InfoScreenState();
}

class _InfoScreenState extends State<InfoScreen> {
  late final TextEditingController _url;
  late final TextEditingController _ssid;
  late final TextEditingController _password;
  late bool _autoJoin;

  @override
  void initState() {
    super.initState();
    final c = context.read<DeviceController>();
    _url = TextEditingController(text: c.baseUrl);
    _ssid = TextEditingController(text: c.wifiSsid);
    _password = TextEditingController(text: c.wifiPassword);
    _autoJoin = c.autoJoinWifi;
    // Prefs are loaded asynchronously: refresh the fields once available.
    Future<void>.delayed(const Duration(seconds: 1), () {
      if (!mounted) return;
      setState(() {
        _url.text = c.baseUrl;
        _ssid.text = c.wifiSsid;
        _password.text = c.wifiPassword;
        _autoJoin = c.autoJoinWifi;
      });
    });
  }

  @override
  void dispose() {
    _url.dispose();
    _ssid.dispose();
    _password.dispose();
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
    if (!ok || !mounted) return;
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
        SectionCard(
          title: 'Verbindung',
          child: Column(children: [
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Geräteadresse',
                helperText: 'Standard: http://4.3.2.1 (DPV-WLAN)',
                border: OutlineInputBorder(),
              ),
              onSubmitted: (v) => c.setBaseUrl(v),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => c.setBaseUrl(_url.text),
                  child: const Text('Verbinden'),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  _url.text = DpvClient.defaultBaseUrl;
                  c.setBaseUrl(_url.text);
                },
                child: const Text('Standard'),
              ),
            ]),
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
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('WLAN automatisch verbinden'),
              subtitle: const Text(
                  'Die App verbindet sich selbst mit dem DPV-WLAN (Android fragt einmal nach).'),
              value: _autoJoin,
              onChanged: (v) => setState(() => _autoJoin = v),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _ssid,
              decoration: const InputDecoration(
                labelText: 'SSID',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Passwort (leer = offenes WLAN)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: () => c.setWifi(
                  ssid: _ssid.text,
                  password: _password.text,
                  autoJoin: _autoJoin,
                ),
                child: const Text('Speichern und verbinden'),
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
