import 'dart:convert';

import 'package:dpvcontrol_app/api/dpv_client.dart';
import 'package:dpvcontrol_app/l10n/l10n.dart';
import 'package:dpvcontrol_app/models/dpv_status.dart';
import 'package:dpvcontrol_app/screens/session_detail_screen.dart';
import 'package:dpvcontrol_app/state/device_controller.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

void main() {
  testWidgets('session chart uses the returned points and their timestamps', (
    tester,
  ) async {
    // Every second of 819 rows, so fewer points than chartDatapoints. The rows
    // are 1 s apart at first and 10 s later, so index and time differ.
    final timestamps = [
      for (var row = 0; row < 819; row += 2)
        12000 + (row <= 409 ? row : 409 + (row - 409) * 10) * 1000,
    ];
    expect(timestamps, hasLength(410));

    final controller = DeviceController(
      client: DpvClient(
        baseUrl: 'http://dpv.test',
        httpClient: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'meta': {
                'realStartTimestamp': timestamps.first,
                'realEndTimestamp': timestamps.last,
                'realDurationSeconds': 4499,
                'totalDatapoints': 819,
                'chartDatapoints': 500,
                'skipInterval': 2,
              },
              'data': [
                for (final timestamp in timestamps)
                  {
                    'timestamp': timestamp,
                    'batteryVoltage': 50.2,
                    'temperature': 15.6,
                  },
              ],
            }),
            200,
          ),
        ),
      ),
      autoStart: false,
    );
    addTearDown(controller.dispose);
    // The duration of the live session is taken from the loaded points.
    final session = DpvSessionGroup.group([
      DpvSession.fromJson({
        'filename': 'session_0002.bin',
        'sessionNumber': '0002',
        'splitInfo': '',
        'isCurrent': true,
        'datapoints': 819,
      }),
    ]).single;

    await tester.pumpWidget(
      ChangeNotifierProvider.value(
        value: controller,
        child: MaterialApp(
          locale: const Locale('de'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: SessionDetailScreen(session: session),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('819 / 410'), findsOneWidget);
    expect(find.text('1 h 14 min'), findsOneWidget);
    final seconds = [for (final t in timestamps) (t - timestamps.first) / 1000];
    expect(seconds.last, 4499);
    final charts = tester.widgetList<LineChart>(find.byType(LineChart));
    expect(charts, isNotEmpty);
    for (final chart in charts) {
      for (final bar in chart.data.lineBarsData) {
        expect(bar.spots.map((spot) => spot.x), seconds);
      }
    }
  });
}
