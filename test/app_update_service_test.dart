import 'dart:convert';

import 'package:dpvcontrol_app/api/app_update_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

Map<String, Object> release({
  String tag = 'v2.10.0',
  bool prerelease = false,
  bool draft = false,
  String assetName = 'app-release.apk',
  String assetState = 'uploaded',
}) => {
  'tag_name': tag,
  'draft': draft,
  'prerelease': prerelease,
  'assets': [
    {'name': assetName, 'state': assetState, 'size': 12345},
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('only newer stable releases with an uploaded APK are offered', () {
    expect(AppUpdate.fromRelease(release(), '2.9.0')?.version, '2.10.0');
    expect(AppUpdate.fromRelease(release(), '2.10.0'), isNull);
    expect(AppUpdate.fromRelease(release(), '3.0.0'), isNull);
    expect(
      AppUpdate.fromRelease(release(tag: 'v2.10.0-rc.1'), '2.9.0'),
      isNull,
    );
    expect(AppUpdate.fromRelease(release(prerelease: true), '2.9.0'), isNull);
    expect(AppUpdate.fromRelease(release(draft: true), '2.9.0'), isNull);
    expect(
      AppUpdate.fromRelease(release(assetName: 'sources.zip'), '2.9.0'),
      isNull,
    );
    expect(
      AppUpdate.fromRelease(release(assetState: 'starter'), '2.9.0'),
      isNull,
    );
  });

  test('the selected release is sent to Android for installation', () async {
    const channel = MethodChannel('dpvcontrol/app_update');
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(channel, (call) async {
      calls.add(call);
      return switch (call.method) {
        'installedVersion' => '2.9.0',
        'latestRelease' => jsonEncode(release()),
        'install' => false,
        _ => throw MissingPluginException(),
      };
    });
    addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

    final service = AppUpdateService();
    final update = await service.check(await service.installedVersion());
    expect(update, isNotNull);
    expect(await service.install(update!), isFalse);
    expect(calls.map((call) => call.method), [
      'installedVersion',
      'latestRelease',
      'install',
    ]);
    expect(calls.last.arguments, {
      'repository': calls[1].arguments['repository'],
      'tag': 'v2.10.0',
      'size': 12345,
    });
  });
}
