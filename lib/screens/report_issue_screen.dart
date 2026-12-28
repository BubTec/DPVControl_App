import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../api/app_update_service.dart';
import '../api/dpv_client.dart';
import '../api/issue_report.dart';
import '../state/device_controller.dart';
import '../widgets/common.dart';

class ReportIssueScreen extends StatefulWidget {
  const ReportIssueScreen({super.key});

  @override
  State<ReportIssueScreen> createState() => _ReportIssueScreenState();
}

class _ReportIssueScreenState extends State<ReportIssueScreen> {
  IssueReport? _report;
  String? _csv;
  String? _csvName;
  bool _loading = true;
  bool _sharing = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _prepare());
  }

  Future<void> _prepare() async {
    final c = context.read<DeviceController>();
    setState(() => _loading = true);

    var appVersion = 'unknown';
    try {
      appVersion = await AppUpdateService().installedVersion();
    } catch (_) {
      // Keep the placeholder; the report is still useful without it.
    }

    String? sessionName;
    String? csv;
    String? csvName;
    String? deviceError;
    if (c.isConnected) {
      try {
        final sessions = await c.client.getSessions();
        if (sessions.isNotEmpty) {
          final latest = sessions.first;
          sessionName = latest.displayName;
          csvName = latest.filename.replaceAll('.bin', '.csv');
          csv = await c.client.getSessionCsv(latest.filename);
        }
      } on DpvApiException catch (e) {
        deviceError = e.message;
      }
    } else {
      deviceError = c.lastError ?? 'Not connected to the controller';
    }

    if (!mounted) return;
    setState(() {
      _report = IssueReport(
        appVersion: appVersion,
        androidVersion: Platform.operatingSystemVersion,
        firmwareVersion: c.version?.version,
        status: c.isConnected ? c.status : null,
        settings: c.isConnected ? c.settings : null,
        sessionName: sessionName,
        deviceError: deviceError,
      );
      _csv = csv;
      _csvName = csvName;
      _loading = false;
    });
  }

  Future<void> _share() async {
    final report = _report;
    if (report == null) return;
    setState(() => _sharing = true);
    try {
      final dir = await getTemporaryDirectory();
      final reportFile = File('${dir.path}/${IssueReport.reportFileName}');
      await reportFile.writeAsString(report.reportText);
      final files = [XFile(reportFile.path, mimeType: 'text/plain')];
      final csv = _csv;
      final csvName = _csvName;
      if (csv != null && csvName != null) {
        final csvFile = File('${dir.path}/$csvName');
        await csvFile.writeAsString(csv);
        files.add(XFile(csvFile.path, mimeType: 'text/csv'));
      }
      await SharePlus.instance.share(ShareParams(
        files: files,
        subject: 'DPVControl problem report',
      ));
    } catch (e) {
      if (mounted) reportResult(context, 'Teilen fehlgeschlagen: $e');
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  Future<void> _openIssue() async {
    final report = _report;
    if (report == null) return;
    // GitHub does not reliably prefill issue forms from the URL, so the
    // report is also placed on the clipboard to be pasted into the form.
    await Clipboard.setData(ClipboardData(text: report.reportText));
    if (mounted) {
      showSnack(context, 'Bericht in die Zwischenablage kopiert. '
          'Im Formular einfügen.');
    }
    // A browser tab is used on purpose: the GitHub app opens the link but
    // ignores issue forms, so only the title would be prefilled there.
    var opened = false;
    for (final mode in [
      LaunchMode.inAppBrowserView,
      LaunchMode.externalApplication,
    ]) {
      try {
        opened = await launchUrl(report.issueUri, mode: mode);
      } catch (_) {
        opened = false;
      }
      if (opened) break;
    }
    if (!opened && mounted) {
      reportResult(context, 'Der Browser konnte nicht geöffnet werden.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final report = _report;
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Problem melden'),
        actions: [
          IconButton(
            tooltip: 'Neu laden',
            icon: const Icon(Icons.refresh),
            onPressed: _loading ? null : _prepare,
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'So geht es',
            child: const Text(
              '1. "Dateien teilen" erstellt den Bericht und die letzte Session. '
              'Das funktioniert auch ohne Internet, zum Beispiel im Geräte-WLAN.\n'
              '2. "GitHub-Formular öffnen" kopiert den Bericht in die Zwischenablage '
              'und öffnet das Issue im Browser. '
              'Dafür brauchst du Internet und einen GitHub-Account.\n'
              '3. Füge den Bericht im Feld "Device and app information" ein, '
              'lade die geteilten Dateien hoch und beschreibe das Problem.',
            ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'Vorschau',
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : SelectableText(
                    report?.reportText ?? '',
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                  ),
          ),
          const SizedBox(height: 12),
          SectionCard(
            title: 'Session',
            child: Text(
              _csvName != null
                  ? 'Mitgesendet wird: $_csvName'
                  : 'Keine Session vorhanden oder das Gerät ist nicht verbunden.',
              style: TextStyle(color: _csvName != null ? null : scheme.error),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              icon: _sharing
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.ios_share),
              label: const Text('Dateien teilen'),
              onPressed: _loading || _sharing ? null : _share,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.open_in_browser),
              label: const Text('GitHub-Formular öffnen'),
              onPressed: _loading ? null : _openIssue,
            ),
          ),
        ],
      ),
    );
  }
}
