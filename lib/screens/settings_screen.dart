import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dpvcontrol_flutter/utils/theme_provider.dart';
import 'package:dpvcontrol_flutter/services/bluetooth_service.dart';
import 'package:dpvcontrol_flutter/providers/sessions_provider.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final bluetoothService = Provider.of<BluetoothService>(context);
    final sessionsProvider = Provider.of<SessionsProvider>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          _buildSectionHeader(context, 'Appearance'),
          _buildThemeSelector(context, themeProvider),
          
          _buildSectionHeader(context, 'Connection'),
          _buildConnectionSettings(context, bluetoothService),
          
          _buildSectionHeader(context, 'Data Management'),
          _buildDataManagementSettings(context, sessionsProvider),
          
          _buildSectionHeader(context, 'About'),
          _buildAboutSettings(context),
        ],
      ),
    );
  }
  
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 16,
          fontWeight: FontWeight.bold,
          color: Theme.of(context).colorScheme.primary,
        ),
      ),
    );
  }
  
  Widget _buildThemeSelector(BuildContext context, ThemeProvider themeProvider) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          ListTile(
            title: const Text('App Theme'),
            subtitle: const Text('Change the appearance of the app'),
            leading: const Icon(Icons.color_lens),
            trailing: DropdownButton<ThemeMode>(
              value: themeProvider.themeMode,
              onChanged: (ThemeMode? newMode) {
                if (newMode != null) {
                  themeProvider.setThemeMode(newMode);
                }
              },
              items: const [
                DropdownMenuItem(
                  value: ThemeMode.system,
                  child: Text('System'),
                ),
                DropdownMenuItem(
                  value: ThemeMode.light,
                  child: Text('Light'),
                ),
                DropdownMenuItem(
                  value: ThemeMode.dark,
                  child: Text('Dark'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildConnectionSettings(
    BuildContext context, 
    BluetoothService bluetoothService
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          SwitchListTile(
            title: const Text('Auto-connect to last device'),
            subtitle: const Text(
              'Automatically connect to the last used DPV device on startup'
            ),
            value: false, // Replace with actual setting
            onChanged: (bool value) {
              // TODO: Implement auto-connect feature
            },
          ),
          ListTile(
            title: const Text('Paired Devices'),
            subtitle: Text(
              bluetoothService.devicesList.isEmpty 
                ? 'No paired devices'
                : '${bluetoothService.devicesList.length} devices paired'
            ),
            leading: const Icon(Icons.bluetooth),
            onTap: () {
              // Show paired devices dialog
              showModalBottomSheet(
                context: context,
                builder: (context) => _buildPairedDevicesList(context, bluetoothService),
              );
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildPairedDevicesList(
    BuildContext context, 
    BluetoothService bluetoothService
  ) {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Paired Devices',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  await bluetoothService.discoverDevices();
                },
                child: const Text('Refresh'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          bluetoothService.devicesList.isEmpty
              ? const Center(
                  child: Text('No paired devices found'),
                )
              : Expanded(
                  child: ListView.builder(
                    itemCount: bluetoothService.devicesList.length,
                    itemBuilder: (context, index) {
                      final device = bluetoothService.devicesList[index];
                      return ListTile(
                        title: Text(device.name ?? 'Unknown device'),
                        subtitle: Text(device.address),
                        trailing: ElevatedButton(
                          onPressed: () async {
                            await bluetoothService.connectToDevice(device);
                            Navigator.pop(context);
                          },
                          child: const Text('Connect'),
                        ),
                      );
                    },
                  ),
                ),
        ],
      ),
    );
  }
  
  Widget _buildDataManagementSettings(
    BuildContext context, 
    SessionsProvider sessionsProvider
  ) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          ListTile(
            title: const Text('Session Data'),
            subtitle: Text(
              '${sessionsProvider.sessions.length} recorded sessions'
            ),
            leading: const Icon(Icons.storage),
          ),
          ListTile(
            title: const Text('Clear All Session Data'),
            subtitle: const Text(
              'Delete all recorded sessions. This action cannot be undone.'
            ),
            leading: const Icon(Icons.delete_forever, color: Colors.red),
            onTap: () {
              _showClearDataConfirmationDialog(context, sessionsProvider);
            },
          ),
        ],
      ),
    );
  }
  
  void _showClearDataConfirmationDialog(
    BuildContext context, 
    SessionsProvider sessionsProvider
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Data'),
        content: const Text(
          'Are you sure you want to delete all session data? This action cannot be undone.'
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('CANCEL'),
          ),
          TextButton(
            onPressed: () {
              // TODO: Add method to clear all sessions
              Navigator.of(context).pop();
            },
            child: const Text(
              'DELETE ALL',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
  
  Widget _buildAboutSettings(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          ListTile(
            title: const Text('App Version'),
            subtitle: const Text('1.0.0'),
            leading: const Icon(Icons.info_outline),
          ),
          ListTile(
            title: const Text('Developer'),
            subtitle: const Text('DPV Control Team'),
            leading: const Icon(Icons.code),
          ),
          ListTile(
            title: const Text('Check for Updates'),
            leading: const Icon(Icons.system_update),
            onTap: () {
              // TODO: Implement update check
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('You are using the latest version'),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
} 