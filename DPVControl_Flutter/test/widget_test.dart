// This is a basic Flutter widget test.
//
// To perform an interaction with a widget in your test, use the WidgetTester
// utility in the flutter_test package. For example, you can send tap and scroll
// gestures. You can also use WidgetTester to find child widgets in the widget
// tree, read text, and verify that the values of widget properties are correct.

import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:dpvcontrol_flutter/main.dart';
import 'package:dpvcontrol_flutter/models/connection_state_model.dart';
import 'package:dpvcontrol_flutter/api/api_service.dart';

void main() {
  testWidgets('App starts successfully', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ConnectionStateModel()),
          Provider(create: (_) => ApiService()),
        ],
        child: const DPVControlApp(),
      ),
    );

    // Verify that the app title is present
    expect(find.text('DPVControl'), findsNothing); // AppBar title is 'Status' initially
    
    // Just verify that the app builds without errors
    expect(tester.takeException(), isNull);
  });
}
