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
import 'l10n/l10n.dart';

Future<void> main() async {
  final binding = WidgetsFlutterBinding.ensureInitialized();
  await loadAppLocale(binding.platformDispatcher.locale);
  runApp(const DpvControlApp());
}

class DpvControlApp extends StatelessWidget {
  const DpvControlApp({super.key, this.controller});

  /// Injectable for tests.
  final DeviceController? controller;

  @override
  Widget build(BuildContext context) {
    final seed = Colors.teal;
    final app = ValueListenableBuilder(
      valueListenable: appLocale,
      builder: (_, locale, _) => MaterialApp(
      title: 'DPVControl',
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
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
      ),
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
        showSnack(context, context.l10n.noNewerAppVersion);
      }
    } on PlatformException catch (error) {
      if (mounted && manual) {
        showSnack(context, platformErrorText(
          context.l10n,
          error,
          context.l10n.updateCheckFailed,
        ));
      }
    } on FormatException {
      if (mounted && manual) {
        showSnack(context, context.l10n.invalidReleaseData);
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
          context.l10n.allowInstall,
        );
      }
    } on PlatformException catch (error) {
      if (mounted) {
        showSnack(
          context,
          platformErrorText(
            context.l10n,
            error,
            context.l10n.updateDownloadFailed,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _installingUpdate = false);
    }
  }

  Widget _appUpdateCard() {
    return SectionCard(
      title: context.l10n.appUpdates,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ValueTile(label: context.l10n.appVersion, value: _installedVersion ?? '–'),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _checkingUpdate || _installingUpdate
                ? null
                : () => _checkForUpdate(manual: true),
            icon: const Icon(Icons.refresh),
            label: Text(
              _checkingUpdate
                  ? context.l10n.checkingUpdates
                  : context.l10n.checkUpdates,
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
        title: Text([
          context.l10n.navStatus,
          context.l10n.titleRemote,
          context.l10n.titleData,
          context.l10n.navSessions,
          context.l10n.titleSettings,
          context.l10n.navInfo,
        ][_index]),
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
                    ? context.l10n.updateLoading(update.version)
                    : context.l10n.updateAvailable(update.version),
              ),
              actions: [
                TextButton(
                  onPressed: _checkingUpdate || _installingUpdate
                      ? null
                      : _installUpdate,
                  child: Text(context.l10n.update),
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
        destinations: [
          NavigationDestination(
              icon: const Icon(Icons.dashboard_outlined),
              selectedIcon: const Icon(Icons.dashboard),
              label: context.l10n.navStatus),
          NavigationDestination(
              icon: const Icon(Icons.gamepad_outlined),
              selectedIcon: const Icon(Icons.gamepad),
              label: context.l10n.navRemote),
          NavigationDestination(
              icon: const Icon(Icons.show_chart),
              selectedIcon: const Icon(Icons.stacked_line_chart),
              label: context.l10n.titleData),
          NavigationDestination(
              icon: const Icon(Icons.history),
              selectedIcon: const Icon(Icons.history_toggle_off),
              label: context.l10n.navSessions),
          NavigationDestination(
              icon: const Icon(Icons.tune),
              selectedIcon: const Icon(Icons.tune),
              label: context.l10n.navSetup),
          NavigationDestination(
              icon: const Icon(Icons.info_outline),
              selectedIcon: const Icon(Icons.info),
              label: context.l10n.navInfo),
        ],
      ),
    );
  }
}
