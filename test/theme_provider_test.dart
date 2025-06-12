import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:dpvcontrol_flutter/utils/theme_provider.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('loads saved theme mode on initialization', () async {
    SharedPreferences.setMockInitialValues({'themeMode': ThemeMode.dark.index});
    final provider = ThemeProvider();
    await Future.delayed(Duration.zero);
    expect(provider.themeMode, ThemeMode.dark);
  });

  test('saves theme mode when setThemeMode is called', () async {
    SharedPreferences.setMockInitialValues({});
    final provider = ThemeProvider();
    await Future.delayed(Duration.zero);
    provider.setThemeMode(ThemeMode.light);
    await Future.delayed(Duration.zero);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getInt('themeMode'), ThemeMode.light.index);
    expect(provider.themeMode, ThemeMode.light);
  });
}
