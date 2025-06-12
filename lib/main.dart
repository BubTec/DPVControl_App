import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dpvcontrol_flutter/utils/theme_provider.dart';
import 'package:dpvcontrol_flutter/services/dpv_api_service.dart';
import 'package:dpvcontrol_flutter/providers/sessions_provider.dart';
import 'package:dpvcontrol_flutter/screens/home_screen.dart';
import 'package:dpvcontrol_flutter/screens/sessions_screen.dart';
import 'package:dpvcontrol_flutter/screens/settings_screen.dart';
import 'package:dpvcontrol_flutter/screens/data_screen.dart';
import 'package:dpvcontrol_flutter/screens/remote_screen.dart';
import 'package:dpvcontrol_flutter/screens/info_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => DPVApiService()),
        ChangeNotifierProvider(create: (_) => SessionsProvider()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'DPVControl',
            theme: themeProvider.getLightTheme(),
            darkTheme: themeProvider.getDarkTheme(),
            themeMode: themeProvider.themeMode,
            home: const MainScreen(),
            debugShowCheckedModeBanner: false,
          );
        },
      ),
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  
  static const List<Widget> _screens = [
    HomeScreen(),
    DataScreen(),
    SessionsScreen(),
    RemoteScreen(),
    SettingsScreen(),
    InfoScreen(),
  ];
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: _screens,
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Status',
          ),
          NavigationDestination(
            icon: Icon(Icons.analytics_outlined),
            selectedIcon: Icon(Icons.analytics),
            label: 'Data',
          ),
          NavigationDestination(
            icon: Icon(Icons.waves_outlined),
            selectedIcon: Icon(Icons.waves),
            label: 'Sessions',
          ),
          NavigationDestination(
            icon: Icon(Icons.control_camera_outlined),
            selectedIcon: Icon(Icons.control_camera),
            label: 'Remote',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outlined),
            selectedIcon: Icon(Icons.info),
            label: 'Info',
          ),
        ],
      ),
    );
  }
} 