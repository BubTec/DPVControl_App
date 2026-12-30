import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/dpv_client.dart';
import '../state/device_controller.dart';
import '../widgets/common.dart';
import '../widgets/firmware_update_card.dart';
import '../widgets/wifi_setup_dialog.dart';
import 'report_issue_screen.dart';
import '../l10n/l10n.dart';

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
      title: context.l10n.rebootTitle,
      message: context.l10n.rebootMessage,
      action: context.l10n.restart,
      destructive: true,
    );
    if (!ok || !mounted) return;
    final error = await c.reboot();
    if (mounted) reportResult(context, error, context.l10n.rebootDone);
  }

  Future<void> _vescBridge() async {
    final c = context.read<DeviceController>();
    final ok = await confirm(
      context,
      title: context.l10n.bridgeTitle,
      message: context.l10n.bridgeMessage,
      action: context.l10n.start,
    );
    if (!ok || !mounted || !c.isConnected) return;
    try {
      final port = await c.client.startVescBridge();
      if (mounted) {
        showSnack(context,
            context.l10n
                .bridgeStarting('${Uri.parse(c.baseUrl).host}:$port'));
      }
    } on DpvApiException catch (e) {
      if (mounted) {
        reportResult(
            context,
            e.statusCode == 409
                ? context.l10n.motorRunningStopFirst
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
          title: context.l10n.connection,
          child: Column(children: [
            TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              decoration: InputDecoration(
                labelText: context.l10n.homeAddressLabel,
                helperText: context.l10n.homeAddressHelper,
                helperMaxLines: 2,
                border: const OutlineInputBorder(),
              ),
              onSubmitted: (v) => c.setHomeUrl(v),
            ),
            const SizedBox(height: 12),
            Row(children: [
              Expanded(
                child: FilledButton(
                  onPressed: () => c.setHomeUrl(_url.text),
                  child: Text(context.l10n.saveAndConnect),
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                onPressed: () {
                  _url.clear();
                  c.setHomeUrl('');
                },
                child: Text(context.l10n.delete),
              ),
            ]),
            const SizedBox(height: 8),
            Text(
                '${context.l10n.savedHome(c.homeUrl.isEmpty ? context.l10n.notConfigured : c.homeUrl)}\n'
                '${context.l10n.homePreferred}'),
            if (c.lastError != null && !c.isConnected) ...[
              const SizedBox(height: 8),
              Text(c.lastError!,
                  style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ],
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: context.l10n.deviceWifi,
          child: Column(children: [
            ValueTile(
              label: context.l10n.savedWifi,
              value: c.wifiConfigured ? c.wifiSsid : context.l10n.notConfigured,
              icon: Icons.wifi,
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(context.l10n.autoJoin),
              subtitle: Text(context.l10n.autoJoinText),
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
                    ? context.l10n.changeWifi
                    : context.l10n.setupWifi),
                onPressed: () => showWifiSetupDialog(context, c),
              ),
            ),
          ]),
        ),
        const SizedBox(height: 12),
        SectionCard(
          title: context.l10n.device,
          child: Column(children: [
            ValueTile(label: 'Firmware', value: c.version?.version ?? '–'),
            const SizedBox(height: 6),
            ValueTile(label: context.l10n.connectedWith, value: c.baseUrl),
            if (c.isConnected) ...[
              const SizedBox(height: 6),
              ValueTile(label: context.l10n.uptime, value: _uptime(s.uptimeMs ~/ 1000)),
              const SizedBox(height: 6),
              ValueTile(label: context.l10n.wifiMode, value: _dash(s.wifiMode)),
              const SizedBox(height: 6),
              ValueTile(label: context.l10n.accessPoint, value: '${_dash(s.apStatus)} (${_dash(s.apIp)})'),
              const SizedBox(height: 6),
              ValueTile(
                  label: context.l10n.homeNetwork,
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
          title: context.l10n.maintenance,
          child: Column(children: [
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.usb),
                label: Text(context.l10n.startBridge),
                onPressed: c.isConnected ? _vescBridge : null,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.restart_alt),
                label: Text(context.l10n.rebootDevice),
                onPressed: c.isConnected ? _reboot : null,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                icon: const Icon(Icons.bug_report_outlined),
                label: Text(context.l10n.reportProblem),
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
