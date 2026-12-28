import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:dpvcontrol_app/state/device_controller.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
            const MethodChannel('dpvcontrol/network'), (_) async => null);
  });

  test('tries saved home address before the access point', () async {
    SharedPreferences.setMockInitialValues({
      'home_device_url': 'http://192.168.1.42',
    });
    final hosts = <String>[];
    final client = DpvClient(httpClient: MockClient((request) async {
      hosts.add(request.url.host);
      if (request.url.path == '/api/status') return http.Response('{}', 200);
      if (request.url.path == '/api/data') return http.Response('[]', 200);
      return http.Response('{}', 200);
    }));
    final controller = DeviceController(client: client, autoStart: false);
    await controller.start();
    controller.setPaused(true);
    expect(controller.isConnected, isTrue);
    expect(hosts.first, '192.168.1.42');
    controller.dispose();
  });

  test('falls back to AP and remembers reported home IP', () async {
    SharedPreferences.setMockInitialValues({
      'home_device_url': 'http://192.168.1.99',
      'wifi_auto_join': false,
    });
    final hosts = <String>[];
    final client = DpvClient(httpClient: MockClient((request) async {
      hosts.add(request.url.host);
      if (request.url.host == '192.168.1.99') {
        return http.Response('', 503);
      }
      if (request.url.path == '/api/status') {
        return http.Response('{"staIP":"192.168.1.42"}', 200);
      }
      if (request.url.path == '/api/data') return http.Response('[]', 200);
      return http.Response('{}', 200);
    }));
    final controller = DeviceController(client: client, autoStart: false);
    await controller.start();
    controller.setPaused(true);
    expect(controller.isConnected, isTrue);
    expect(hosts.take(2), ['192.168.1.99', '4.3.2.1']);
    expect(controller.homeUrl, 'http://192.168.1.42');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('home_device_url'), 'http://192.168.1.42');
    controller.dispose();
  });
}
