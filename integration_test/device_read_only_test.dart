import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

const deviceUrl = String.fromEnvironment('DPV_TEST_URL');

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group(
    'read-only device integration',
    () {
      late DpvClient client;

      setUp(() {
        client = DpvClient(baseUrl: deviceUrl);
      });

      tearDown(() {
        client.close();
      });

      testWidgets('reads status and firmware version', (tester) async {
        final status = await client.getStatus();
        final version = await client.getVersion();

        expect(status.uptimeMs, greaterThanOrEqualTo(0));
        expect(status.batteryLevel, inInclusiveRange(0, 100));
        expect(status.storageUsedFraction, inInclusiveRange(0.0, 1.0));
        expect(version.version, isNotEmpty);
        expect(version.version, isNot('unknown'));
      });

      testWidgets('reads settings and recent data', (tester) async {
        final settings = await client.getSettings();
        final points = await client.getData(count: 10);

        expect(settings.toJson(), isNotEmpty);
        expect(settings.lampMaxLevels, inInclusiveRange(2, 10));
        expect(points.length, lessThanOrEqualTo(10));
        for (final point in points) {
          expect(point.timestampMs, greaterThanOrEqualTo(0));
          expect(point.batteryLevel, inInclusiveRange(0, 100));
        }
      });

      testWidgets('reads sessions and available session data', (tester) async {
        final sessions = await client.getSessions();
        for (final session in sessions) {
          expect(session.filename, isNotEmpty);
        }
        if (sessions.isNotEmpty) {
          final data = await client.getSessionData(sessions.first.filename);
          expect(data.totalDatapoints, greaterThanOrEqualTo(0));
        }
      });

      testWidgets('serializes concurrent read requests', (tester) async {
        final results = await Future.wait([
          client.getStatus(),
          client.getVersion(),
          client.getSettings(),
          client.getData(count: 5),
          client.getSessions(),
        ]);
        expect(results, hasLength(5));
      });
    },
    skip: deviceUrl.isEmpty
        ? 'Pass --dart-define=DPV_TEST_URL=<device URL>'
        : null,
  );
}
