import 'dart:convert';

import '../models/dpv_settings.dart';
import '../models/dpv_status.dart';

/// Content of a problem report and the prefilled GitHub issue link.
class IssueReport {
  IssueReport({
    required this.appVersion,
    required this.androidVersion,
    this.firmwareVersion,
    this.status,
    this.settings,
    this.sessionName,
    this.deviceError,
  });

  static const repository = 'BubTec/DPVControl_App';
  static const template = 'bug_report.yml';
  static const reportFileName = 'DPVControl-report.txt';

  /// Keeps the issue URL well below the length limits of browsers and GitHub.
  static const _maxSummaryLength = 1000;

  static final _secretKey = RegExp('password|ssid', caseSensitive: false);

  final String appVersion;
  final String androidVersion;
  final String? firmwareVersion;
  final DpvStatus? status;
  final DpvSettings? settings;
  final String? sessionName;
  final String? deviceError;

  /// Removes Wi-Fi passwords and network names before a report leaves the app.
  static Map<String, dynamic> redactSettings(Map<String, dynamic> raw) => {
        for (final entry in raw.entries)
          if (!_secretKey.hasMatch(entry.key)) entry.key: entry.value,
      };

  /// Short text that is prefilled into the issue form.
  String get summary {
    final text = [
      'App: $appVersion',
      'Android: $androidVersion',
      'Firmware: ${firmwareVersion ?? 'not connected'}',
      if (sessionName != null) 'Session: $sessionName',
      if (deviceError != null) 'Device error: $deviceError',
    ].join('\n');
    return text.length <= _maxSummaryLength
        ? text
        : text.substring(0, _maxSummaryLength);
  }

  /// Full content of the report file that is shared with the issue.
  String get reportText {
    final lines = <String>[
      'DPVControl problem report',
      '',
      'App version: $appVersion',
      'Android: $androidVersion',
      'Firmware: ${firmwareVersion ?? 'not connected'}',
      'Session: ${sessionName ?? 'none'}',
    ];
    if (deviceError != null) lines.add('Device error: $deviceError');

    final s = status;
    if (s != null) {
      lines
        ..add('')
        ..add('Status:')
        ..add('  uptime (s): ${s.uptimeMs ~/ 1000}')
        ..add('  battery voltage (V): ${s.batteryVoltage}')
        ..add('  motor on: ${s.motorOn}')
        ..add('  leak alarm: ${s.hasLeakAlarm}')
        ..add('  logging active: ${s.loggingActive}')
        ..add('  storage used: ${(s.storageUsedFraction * 100).round()} %')
        ..add('  wifi mode: ${s.wifiMode}');
    }

    final current = settings;
    if (current != null) {
      final redacted = redactSettings(current.toJson());
      lines
        ..add('')
        ..add('Settings (passwords and network names removed):')
        ..add(const JsonEncoder.withIndent('  ').convert(redacted));
    }
    return lines.join('\n');
  }

  Uri get issueUri => Uri.https(
        'github.com',
        '/$repository/issues/new',
        {
          'template': template,
          'title':
              'Problem: App $appVersion, Firmware ${firmwareVersion ?? 'unknown'}',
          'app_info': summary,
        },
      );
}
