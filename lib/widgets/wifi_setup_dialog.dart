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
  bool _showErrors = false;
  bool _scanning = false;
  bool _scanFailed = false;
  List<WifiNetwork> _found = const [];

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
      final nets = list ?? const <WifiNetwork>[];
      bool isDpv(WifiNetwork n) => n.ssid.toLowerCase().contains('dpv');
      // Networks that look like the DPV first.
      _found = [...nets.where(isDpv), ...nets.where((n) => !isDpv(n))];
    });
  }

  WifiNetwork? get _selected {
    final ssid = _ssid.text.trim();
    for (final n in _found) {
      if (n.ssid == ssid) return n;
    }
    return null;
  }

  /// Error text for the password field, or null if the input is usable.
  /// Unknown networks (not in the scan) are treated as WPA2, like the DPV AP.
  String? get _passwordError {
    final secure = _selected?.secure ?? true;
    final len = _password.text.length;
    if (!secure) return null;
    if (len == 0) return 'Passwort erforderlich – dieses WLAN ist verschlüsselt';
    if (len < 8) return 'WPA2-Passwörter haben mindestens 8 Zeichen';
    return null;
  }

  bool get _canSave => _ssid.text.trim().isNotEmpty && _passwordError == null;

  Future<void> _save() async {
    final ssid = _ssid.text.trim();
    if (!_canSave) {
      setState(() => _showErrors = true);
      return;
    }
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
              Wrap(
                spacing: 8,
                children: [
                  for (final net in _found.take(12))
                    ChoiceChip(
                      avatar: Icon(net.secure ? Icons.wifi_password : Icons.wifi,
                          size: 16),
                      label: Text(net.ssid),
                      selected: net.ssid == _ssid.text,
                      onSelected: (_) => setState(() => _ssid.text = net.ssid),
                    ),
                ],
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
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: (_selected?.secure ?? true)
                    ? 'Passwort'
                    : 'Passwort (offenes WLAN, leer lassen)',
                errorText: _showErrors || _password.text.isNotEmpty
                    ? _passwordError
                    : null,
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
          onPressed: _canSave ? _save : null,
          child: const Text('Speichern und verbinden'),
        ),
      ],
    );
  }
}
