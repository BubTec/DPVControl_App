import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:dpvcontrol_app/api/firmware_update_service.dart';
import 'package:dpvcontrol_app/l10n/l10n.dart';
import 'package:dpvcontrol_app/state/device_controller.dart';
import 'package:dpvcontrol_app/widgets/firmware_update_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

const releaseUrl =
    'https://github.com/BubTec/DPVControl/releases/download/v3.0.10/firmware.bin';

Map<String, Object> release({
  String url = releaseUrl,
  bool prerelease = false,
  String name = 'firmware.bin',
}) => {
  'tag_name': 'v3.0.10',
  'draft': false,
  'prerelease': prerelease,
  'assets': [
    {'name': name, 'state': 'uploaded', 'browser_download_url': url},
  ],
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'recent releases only include supported official firmware assets',
    () async {
      const channel = MethodChannel('dpvcontrol/app_update');
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(channel, (call) async {
            expect(call.method, 'recentReleases');
            return jsonEncode([
              release(),
              release(prerelease: true),
              release(url: 'https://other.invalid/firmware.bin'),
              {...release(), 'tag_name': 'v3.0.4'},
              {...release(), 'draft': true},
            ]);
          });
      addTearDown(
        () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(channel, null),
      );
      final releases = await FirmwareUpdateService().recentReleases();
      expect(releases.length, 2);
      expect(releases.first.tag, 'v3.0.10');
      expect(releases.last.prerelease, isTrue);
    },
  );

  test('only newer stable official firmware updates are offered', () {
    final findUpdate = FirmwareUpdateService.newerReleaseTag;
    expect(findUpdate(release(), '3.0.9'), 'v3.0.10');
    expect(findUpdate(release(), '3.0.10'), isNull);
    expect(findUpdate(release(), '3.1.0'), isNull);
    expect(findUpdate(release(prerelease: true), '3.0.9'), isNull);
    expect(findUpdate(release(name: 'bootloader.bin'), '3.0.9'), isNull);
    expect(
      findUpdate(release(url: 'https://other.invalid/firmware.bin'), '3.0.9'),
      isNull,
    );
    expect(FirmwareUpdateService.supportsAutomaticUpdate('3.0.7'), isFalse);
    expect(FirmwareUpdateService.supportsAutomaticUpdate('3.0.8'), isTrue);
    expect(FirmwareUpdateService.supportsAutomaticUpdate('unknown'), isFalse);
  });

  test('the motor keepalive is only sent to firmware that knows it', () {
    expect(FirmwareUpdateService.needsMotorKeepAlive('2.0.27'), isFalse);
    expect(FirmwareUpdateService.needsMotorKeepAlive('3.0.10'), isFalse);
    expect(FirmwareUpdateService.needsMotorKeepAlive('3.0.11'), isTrue);
    expect(FirmwareUpdateService.needsMotorKeepAlive('unknown'), isTrue);
  });

  test(
    'the queued firmware update never goes to a different controller',
    () async {
      final started = Completer<void>();
      final reply = Completer<http.Response>();
      final paths = <String>[];
      final client = DpvClient(
        httpClient: MockClient((request) {
          paths.add(request.url.path);
          started.complete();
          return reply.future;
        }),
      );
      addTearDown(client.close);
      final status = client.getStatus();
      await started.future;
      final update = client.updateFirmware(
        releaseUrl,
        expectedBaseUrl: client.baseUrl,
      );
      final checked = expectLater(update, throwsA(isA<DpvApiException>()));
      client.baseUrl = 'http://192.168.1.2';
      reply.complete(http.Response('{"status":"ok"}', 200));
      await status;
      await checked;
      expect(paths, ['/api/status']);
    },
  );

  test('the firmware update request arrives in one TCP segment', () async {
    final server = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(server.close);
    final chunks = <List<int>>[];
    server.listen((socket) {
      socket.listen((chunk) {
        chunks.add(chunk);
        const reply = '{"success":true,"message":"Update OK. Rebooting..."}';
        socket.write(
          'HTTP/1.1 200 OK\r\nContent-Type: application/json\r\n'
          'Content-Length: ${reply.length}\r\n\r\n$reply',
        );
        // Like the restarting controller: the connection is never closed.
        addTearDown(socket.destroy);
      });
    });
    final client = DpvClient(baseUrl: 'http://127.0.0.1:${server.port}');
    addTearDown(client.close);

    await client.updateFirmware(releaseUrl, expectedBaseUrl: client.baseUrl);

    final request = latin1.decode(chunks.single);
    expect(request, startsWith('POST /api/firmware/update HTTP/1.1\r\n'));
    expect(request, contains('\r\nContent-Type: application/json\r\n'));
    expect(request, contains('\r\nContent-Length: 85\r\n'));
    expect(request, endsWith('\r\n\r\n${jsonEncode({'url': releaseUrl})}'));
  });

  test('raw responses need a complete header and body', () {
    final request = http.Request('POST', Uri.parse('http://4.3.2.1/x'));
    http.Response? parse(String raw, {required bool closed}) =>
        DpvClient.parseRawResponse(latin1.encode(raw), request, closed: closed);
    final reply = parse(
      'HTTP/1.1 500 Error\r\ncontent-length: 2\r\n\r\n{}junk',
      closed: false,
    )!;
    expect(reply.statusCode, 500);
    expect(reply.body, '{}');
    expect(parse('HTTP/1.1 200 OK\r\n', closed: false), isNull);
    expect(
      parse('HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\n{}', closed: false),
      isNull,
    );
    expect(parse('HTTP/1.1 200 OK\r\n\r\n{}', closed: false), isNull);
    expect(parse('HTTP/1.1 200 OK\r\n\r\n{}', closed: true)!.body, '{}');
    expect(
      () => parse('HTTP/1.1 200 OK\r\n', closed: true),
      throwsA(isA<http.ClientException>()),
    );
    expect(
      () =>
          parse('HTTP/1.1 200 OK\r\nContent-Length: 5\r\n\r\n{}', closed: true),
      throwsA(isA<http.ClientException>()),
    );
  });

  test('a lost update reply makes the app read the version again', () async {
    var version = '3.0.9';
    final client = DpvClient(
      httpClient: MockClient((request) async {
        switch (request.url.path) {
          case '/api/status':
            return http.Response('{"status":"ok","motor":false}', 200);
          case '/api/version':
            return http.Response('{"version":"$version"}', 200);
          case '/api/settings':
            return http.Response('{}', 200);
          case '/api/data':
            return http.Response('[]', 200);
          case '/api/firmware/update':
            // The controller restarts before its reply arrives.
            version = '3.0.10';
            throw http.ClientException('Connection reset by peer');
        }
        throw StateError('Unexpected request ${request.url.path}');
      }),
    );
    final device = DeviceController(client: client, autoStart: false);
    addTearDown(device.dispose);
    await device.connect();
    device.setPaused(true);
    await pumpEventQueue();
    expect(device.version?.version, '3.0.9');

    await expectLater(
      device.updateFirmware(
        releaseUrl,
        expectedBaseUrl: client.baseUrl,
        expectedVersion: '3.0.9',
      ),
      throwsA(isA<DpvApiException>()),
    );
    expect(device.version, isNull);
    expect(device.isConnected, isFalse);

    await device.connect();
    await pumpEventQueue();
    expect(device.version?.version, '3.0.10');
  });

  testWidgets(
    'firmware update posts only after confirmation and offers manual fallback on 404',
    (tester) async {
      const channel = MethodChannel('dpvcontrol/app_update');
      const network = MethodChannel('dpvcontrol/network');
      final messenger = tester.binding.defaultBinaryMessenger;
      final calls = <MethodCall>[];
      messenger.setMockMethodCallHandler(channel, (call) async {
        calls.add(call);
        return call.method == 'latestRelease' ? jsonEncode(release()) : true;
      });
      messenger.setMockMethodCallHandler(network, (_) async => true);
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));
      addTearDown(() => messenger.setMockMethodCallHandler(network, null));
      final updates = <http.Request>[];
      final client = DpvClient(
        httpClient: MockClient((request) async {
          switch (request.url.path) {
            case '/api/status':
              return http.Response('{"status":"ok","motor":false}', 200);
            case '/api/version':
              return http.Response('{"version":"3.0.9"}', 200);
            case '/api/settings':
              return http.Response('{}', 200);
            case '/api/data':
              return http.Response('[]', 200);
            case '/api/firmware/update':
              updates.add(request);
              return http.Response(
                '{"success":false,"error":"Not found"}',
                404,
              );
          }
          throw StateError('Unexpected request ${request.url.path}');
        }),
      );
      final device = DeviceController(client: client, autoStart: false);
      addTearDown(device.dispose);
      await device.connect();
      device.setPaused(true);
      await tester.pumpWidget(
        ChangeNotifierProvider.value(
          value: device,
          child: const MaterialApp(
            locale: Locale('de'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: FirmwareUpdateCard()),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Nach Firmware suchen'));
      await tester.pumpAndSettle();
      expect(calls.single.arguments, {'repository': 'BubTec/DPVControl'});
      await tester.tap(find.text('Firmware v3.0.10 installieren'));
      await tester.pumpAndSettle();
      expect(updates, isEmpty);
      await tester.tap(find.text('Abbrechen'));
      await tester.pumpAndSettle();
      expect(updates, isEmpty);

      await tester.tap(find.text('Firmware v3.0.10 installieren'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Installieren'));
      await tester.pumpAndSettle();
      expect(updates.single.method, 'POST');
      expect(jsonDecode(updates.single.body), {'url': releaseUrl});
      expect(
        find.textContaining('unterstützt kein automatisches Update'),
        findsOneWidget,
      );
      await tester.tap(find.text('Manuelle Update-Seite öffnen'));
      await tester.pumpAndSettle();
      expect(calls.last.method, 'openFirmwarePage');
      expect(calls.last.arguments, {'url': 'http://4.3.2.1/update'});
    },
  );
}
