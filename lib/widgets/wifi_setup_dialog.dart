import 'package:flutter/material.dart';

import '../state/device_controller.dart';
import '../l10n/l10n.dart';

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
    if (len == 0) return context.l10n.passwordRequired;
    if (len < 8) return context.l10n.passwordTooShort;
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
      title: Text(context.l10n.wifiDialogTitle),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (hint != null) ...[
              Text(hint, style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 12),
            ] else
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Text(context.l10n.wifiDialogText),
              ),
            Row(children: [
              Expanded(
                child: Text(context.l10n.foundNetworks,
                    style: theme.textTheme.labelLarge),
              ),
              if (_scanning)
                const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
              else
                IconButton(
                  tooltip: context.l10n.scanAgain,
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
                      ? context.l10n.scanNotPossible
                      : context.l10n.noNetworks,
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
              decoration: InputDecoration(
                labelText: context.l10n.wifiName,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _password,
              obscureText: _obscure,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: (_selected?.secure ?? true)
                    ? context.l10n.password
                    : context.l10n.passwordOpen,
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
        TextButton(onPressed: _skip, child: Text(context.l10n.later)),
        FilledButton(
          onPressed: _canSave ? _save : null,
          child: Text(context.l10n.saveAndConnect),
        ),
      ],
    );
  }
}
