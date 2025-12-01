import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'screens/status_screen.dart';
import 'screens/remote_screen.dart';
import 'models/connection_state_model.dart';
import 'api/api_service.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ConnectionStateModel()),
        Provider(create: (_) => ApiService()),
      ],
      child: const DPVControlApp(),
    ),
  );
}

class DPVControlApp extends StatelessWidget {
  const DPVControlApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'DPVControl',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3F51B5),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  
  static const List<Widget> _screens = [
    StatusScreen(),
    DataScreen(),
    SessionsScreen(),
    RemoteScreen(),
    SettingsScreen(),
    InfoScreen(),
  ];
  
  static const List<String> _titles = [
    'Status',
    'Data',
    'Sessions',
    'Remote',
    'Settings',
    'Info',
  ];
  
  static const List<IconData> _icons = [
    Icons.dashboard,
    Icons.bar_chart,
    Icons.history,
    Icons.settings_remote,
    Icons.settings,
    Icons.info,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_titles[_selectedIndex]),
        backgroundColor: Theme.of(context).colorScheme.primaryContainer,
      ),
      body: SafeArea(
        child: _screens[_selectedIndex],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: List.generate(
          _titles.length,
          (index) => NavigationDestination(
            icon: Icon(_icons[index]),
            label: _titles[index],
          ),
        ),
      ),
    );
  }
}

// Placeholder screens for screens that don't exist yet
class DataScreen extends StatelessWidget {
  const DataScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Data Screen - Coming Soon'),
    );
  }
}

class SessionsScreen extends StatelessWidget {
  const SessionsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Sessions Screen - Coming Soon'),
    );
  }
}

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Settings Screen - Coming Soon'),
    );
  }
}

class InfoScreen extends StatelessWidget {
  const InfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Text('Info Screen - Coming Soon'),
    );
  }
}
