import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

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
      const InfoScreen(),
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
