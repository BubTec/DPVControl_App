import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import 'api/app_update_service.dart';
import 'screens/data_screen.dart';
import 'screens/info_screen.dart';
import 'screens/remote_screen.dart';
import 'screens/sessions_screen.dart';
import 'screens/settings_screen.dart';
import 'screens/status_screen.dart';
import 'state/device_controller.dart';
import 'widgets/common.dart';
import 'widgets/wifi_setup_dialog.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const DpvControlApp());
}

class DpvControlApp extends StatelessWidget {
  const DpvControlApp({super.key, this.controller});

  /// Injectable for tests.
  final DeviceController? controller;

  @override
  Widget build(BuildContext context) {
    final seed = Colors.teal;
    final app = MaterialApp(
      title: 'DPVControl',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.system,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme:
            ColorScheme.fromSeed(seedColor: seed, brightness: Brightness.dark),
        useMaterial3: true,
      ),
      home: const MainScreen(),
    );
    if (controller != null) {
      return ChangeNotifierProvider.value(value: controller!, child: app);
    }
    return ChangeNotifierProvider(create: (_) => DeviceController(), child: app);
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> with WidgetsBindingObserver {
  int _index = 0;
  final _appUpdates = AppUpdateService();
  String? _installedVersion;
  AppUpdate? _update;
  bool _checkingUpdate = false;
  bool _installingUpdate = false;
  DateTime? _lastUpdateCheck;

  static const _titles = [
    'Status',
    'Fernbedienung',
    'Daten',
    'Sessions',
    'Einstellungen',
    'Info',
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    if (Platform.isAndroid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _checkForUpdate();
      });
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    context
        .read<DeviceController>()
        .setPaused(state != AppLifecycleState.resumed);
    final lastCheck = _lastUpdateCheck;
    if (Platform.isAndroid &&
        state == AppLifecycleState.resumed &&
        (lastCheck == null ||
            DateTime.now().difference(lastCheck) >=
                const Duration(minutes: 15))) {
      _checkForUpdate();
    }
  }

  Future<void> _checkForUpdate({bool manual = false}) async {
    if (_checkingUpdate || _installingUpdate) return;
    setState(() => _checkingUpdate = true);
    try {
      final installed =
          _installedVersion ?? await _appUpdates.installedVersion();
      if (!mounted) return;
      setState(() => _installedVersion = installed);
      final update = await _appUpdates.check(installed);
      if (!mounted) return;
      _lastUpdateCheck = DateTime.now();
      setState(() => _update = update);
      if (manual && update == null) {
        showSnack(context, 'Keine neuere App-Version mit APK verfügbar.');
      }
    } on PlatformException catch (error) {
      if (mounted && manual) {
        showSnack(context, error.message ?? 'Update-Prüfung fehlgeschlagen.');
      }
    } on FormatException {
      if (mounted && manual) {
        showSnack(context, 'GitHub hat ungültige Release-Daten geliefert.');
      }
    } finally {
      if (mounted) setState(() => _checkingUpdate = false);
    }
  }

  Future<void> _installUpdate() async {
    final update = _update;
    if (update == null || _checkingUpdate || _installingUpdate) return;
    setState(() => _installingUpdate = true);
    try {
      final installerOpened = await _appUpdates.install(update);
      if (mounted && !installerOpened) {
        showSnack(
          context,
          'Erlaube die Installation für DPVControl. Kehre danach zur App '
          'zurück und tippe erneut auf „Aktualisieren“.',
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        showSnack(
          context,
          error.message ?? 'Update konnte nicht geladen werden.',
        );
      }
    } finally {
      if (mounted) setState(() => _installingUpdate = false);
    }
  }

  Widget _appUpdateCard() {
    return SectionCard(
      title: 'App-Updates',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValueTile(label: 'App-Version', value: _installedVersion ?? '–'),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _checkingUpdate || _installingUpdate
                ? null
                : () => _checkForUpdate(manual: true),
            icon: const Icon(Icons.refresh),
            label: Text(
              _checkingUpdate ? 'Suche nach Updates …' : 'Nach Updates suchen',
            ),
          ),
        ],
      ),
    );
  }

  bool _wifiDialogOpen = false;

  void _maybeAskWifi(DeviceController c) {
    if (!c.wifiSetupRequested || _wifiDialogOpen) return;
    _wifiDialogOpen = true;
    c.acknowledgeWifiSetup();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      await showWifiSetupDialog(context, c);
      _wifiDialogOpen = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    _maybeAskWifi(context.watch<DeviceController>());
    final screens = <Widget>[
      const StatusScreen(),
      const RemoteScreen(),
      const DataScreen(),
      const SessionsScreen(),
      const SettingsScreen(),
      InfoScreen(appUpdates: Platform.isAndroid ? _appUpdateCard() : null),
    ];
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_index]),
        actions: [
          Consumer<DeviceController>(
            builder: (_, c, _) => Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Icon(
                c.isConnected ? Icons.wifi : Icons.wifi_off,
                color: c.isConnected ? Colors.green : Colors.redAccent,
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          const ConnectionBanner(),
          if (_update case final update?)
            MaterialBanner(
              content: Text(
                _installingUpdate
                    ? 'DPVControl ${update.version} wird geladen …'
                    : 'DPVControl ${update.version} ist verfügbar.',
              ),
              actions: [
                TextButton(
                  onPressed: _checkingUpdate || _installingUpdate
                      ? null
                      : _installUpdate,
                  child: const Text('Aktualisieren'),
                ),
              ],
            ),
          Expanded(child: IndexedStack(index: _index, children: screens)),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: const [
          NavigationDestination(
              icon: Icon(Icons.dashboard_outlined),
              selectedIcon: Icon(Icons.dashboard),
              label: 'Status'),
          NavigationDestination(
              icon: Icon(Icons.gamepad_outlined),
              selectedIcon: Icon(Icons.gamepad),
              label: 'Remote'),
          NavigationDestination(
              icon: Icon(Icons.show_chart),
              selectedIcon: Icon(Icons.stacked_line_chart),
              label: 'Daten'),
          NavigationDestination(
              icon: Icon(Icons.history),
              selectedIcon: Icon(Icons.history_toggle_off),
              label: 'Sessions'),
          NavigationDestination(
              icon: Icon(Icons.tune),
              selectedIcon: Icon(Icons.tune),
              label: 'Setup'),
          NavigationDestination(
              icon: Icon(Icons.info_outline),
              selectedIcon: Icon(Icons.info),
              label: 'Info'),
        ],
      ),
    );
  }
}
