import 'package:dpvcontrol_app/api/issue_report.dart';
import 'package:dpvcontrol_app/models/dpv_settings.dart';
import 'package:dpvcontrol_app/models/dpv_status.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const secret = 'supersecret-wifi-key';

  DpvSettings settings() => DpvSettings({
        'wifiSSID': 'MyScooterNet',
        'wifiPassword': secret,
        'staSSID': 'HomeNet',
        'staPassword': secret,
        'lampMaxLevels': 3,
      });

  IssueReport report({String? deviceError, String? sessionName}) => IssueReport(
        appVersion: '2.1.2',
        androidVersion: 'Android 14',
        firmwareVersion: '3.0.9',
        status: const DpvStatus(batteryVoltage: 52.1, motorOn: false),
        settings: settings(),
        sessionName: sessionName,
        deviceError: deviceError,
      );

  test('redactSettings removes passwords and network names', () {
    final redacted = IssueReport.redactSettings(settings().toJson());
    expect(redacted.containsKey('wifiPassword'), isFalse);
    expect(redacted.containsKey('staPassword'), isFalse);
    expect(redacted.containsKey('wifiSSID'), isFalse);
    expect(redacted.containsKey('staSSID'), isFalse);
    expect(redacted['lampMaxLevels'], 3);
  });

  test('report text never contains passwords or network names', () {
    final text = report(sessionName: 'Session 0003').reportText;
    expect(text, isNot(contains(secret)));
    expect(text, isNot(contains('MyScooterNet')));
    expect(text, isNot(contains('HomeNet')));
    expect(text, contains('lampMaxLevels'));
    expect(text, contains('battery voltage (V): 52.1'));
  });

  test('summary is limited in length', () {
    final long = report(deviceError: 'x' * 5000);
    expect(long.summary.length, lessThanOrEqualTo(1000));
  });

  test('issue URL points to the bug form and prefills the app info', () {
    final uri = report(sessionName: 'Session 0003').issueUri;
    expect(uri.host, 'github.com');
    expect(uri.path, '/BubTec/DPVControl_App/issues/new');
    expect(uri.queryParameters['template'], 'bug_report.yml');
    expect(uri.queryParameters['title'], contains('2.1.2'));
    expect(uri.queryParameters['app_info'], contains('Session: Session 0003'));
    expect(uri.queryParameters['app_info'], isNot(contains(secret)));
  });

  test('report without device data still has app information', () {
    final offline = IssueReport(
      appVersion: '2.1.2',
      androidVersion: 'Android 14',
      deviceError: 'Not connected to the controller',
    );
    expect(offline.reportText, contains('App version: 2.1.2'));
    expect(offline.reportText, contains('Firmware: not connected'));
    expect(offline.summary, contains('Device error: Not connected'));
    expect(offline.issueUri.queryParameters['app_info'], isNotEmpty);
  });
}
