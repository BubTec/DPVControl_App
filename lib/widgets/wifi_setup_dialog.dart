import 'package:flutter/material.dart';

import '../state/device_controller.dart';

/// Asks for the WiFi of the DPV (name + password) and stores it.
Future<void> showWifiSetupDialog(
  BuildContext context,
  DeviceController controller,
) {
  return showDialog<void>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _WifiSetupDialog(controller: controller),
  );
}

class _WifiSetupDialog extends StatefulWidget {
  const _WifiSetupDialog({required this.controller});

  final DeviceController controller;

  @override
  State<_WifiSetupDialog> createState() => _WifiSetupDialogState();
}

class _WifiSetupDialogState extends State<_WifiSetupDialog> {
  late final TextEditingController _ssid;
  late final TextEditingController _password;
  bool _obscure = true;
  bool _scanning = false;
  bool _scanFailed = false;
  List<String> _found = const [];

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    _ssid = TextEditingController(
        text: c.wifiSsid.isNotEmpty ? c.wifiSsid : DeviceController.suggestedWifiSsid);
    _password = TextEditingController(text: c.wifiPassword);
    _scan();
  }

  @override
  void dispose() {
    _ssid.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _scan() async {
    setState(() {
      _scanning = true;
      _scanFailed = false;
    });
    final list = await widget.controller.scanWifi();
    if (!mounted) return;
    setState(() {
      _scanning = false;
      _scanFailed = list == null;
      final names = list ?? const <String>[];
      // Networks that look like the DPV first.
      _found = [
        ...names.where((n) => n.toLowerCase().contains('dpv')),
        ...names.where((n) => !n.toLowerCase().contains('dpv')),
      ];
    });
  }

  Future<void> _save() async {
    final ssid = _ssid.text.trim();
    if (ssid.isEmpty) return;
    Navigator.of(context).pop();
    await widget.controller.setWifi(
      ssid: ssid,
      password: _password.text,
      autoJoin: true,
    );
  }

  Future<void> _skip() async {
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final hint = widget.controller.wifiSetupHint;
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('WLAN des DPV einrichten'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hint != null) ...[
              Text(hint, style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 12),
            ] else
              const Padding(
                padding: EdgeInsets.only(bottom: 12),
                child: Text(
                    'Wähle das WLAN deines DPV und gib das Passwort ein. '
                    'Die App merkt es sich und verbindet sich künftig selbst.'),
              ),
            Row(children: [
              Expanded(
                child: Text('Gefundene Netzwerke',
                    style: theme.textTheme.labelLarge),
              ),
              if (_scanning)
                const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
              else
                IconButton(
                  tooltip: 'Neu suchen',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.refresh),
                  onPressed: _scan,
                ),
            ]),
            if (!_scanning && _found.isEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(
                  _scanFailed
                      ? 'Suche nicht möglich (Standortberechtigung?). Name bitte unten eintragen.'
                      : 'Keine Netzwerke gefunden. Name bitte unten eintragen.',
                  style: theme.textTheme.bodySmall,
                ),
              ),
            if (_found.isNotEmpty)
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 160),
                child: ListView(
                  shrinkWrap: true,
                  children: [
                    for (final name in _found)
                      ListTile(
                        dense: true,
                        contentPadding: EdgeInsets.zero,
                        leading: const Icon(Icons.wifi, size: 20),
                        title: Text(name),
                        selected: name == _ssid.text,
                        onTap: () => setState(() => _ssid.text = name),
                      ),
                  ],
                ),
              ),
            const SizedBox(height: 8),
            TextField(
              controller: _ssid,
              onChanged: (_) => setState(() {}),
              decoration: const InputDecoration(
                labelText: 'WLAN-Name (SSID)',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: _obscure,
              decoration: InputDecoration(
                labelText: 'Passwort (leer = offenes WLAN)',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
              onSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: _skip, child: const Text('Später')),
        FilledButton(
          onPressed: _ssid.text.trim().isEmpty ? null : _save,
          child: const Text('Speichern und verbinden'),
        ),
      ],
    );
  }
}
