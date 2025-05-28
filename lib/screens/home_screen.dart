import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dpvcontrol_flutter/models/dpv_model.dart';
import 'package:dpvcontrol_flutter/services/bluetooth_service.dart';
import 'package:dpvcontrol_flutter/providers/sessions_provider.dart';
import 'package:dpvcontrol_flutter/widgets/device_connection_widget.dart';
import 'package:dpvcontrol_flutter/widgets/control_panel_widget.dart';
import 'package:dpvcontrol_flutter/widgets/stats_widget.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _isRecording = false;

  @override
  Widget build(BuildContext context) {
    final bluetoothService = Provider.of<BluetoothService>(context);
    final sessionsProvider = Provider.of<SessionsProvider>(context);
    final DPVModel dpvData = bluetoothService.dpvData;
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('DPV Control'),
        actions: [
          IconButton(
            icon: Icon(
              bluetoothService.isConnected 
                ? Icons.bluetooth_connected 
                : Icons.bluetooth_disabled
            ),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => const DeviceConnectionWidget(),
              );
            },
          ),
        ],
      ),
      body: bluetoothService.isConnected 
        ? _buildConnectedView(dpvData, bluetoothService, sessionsProvider)
        : _buildDisconnectedView(),
    );
  }
  
  Widget _buildConnectedView(
    DPVModel dpvData, 
    BluetoothService bluetoothService, 
    SessionsProvider sessionsProvider
  ) {
    return Column(
      children: [
        // Stats display area
        Expanded(
          flex: 2,
          child: StatsWidget(dpvData: dpvData),
        ),
        
        // Session recording controls
        Container(
          padding: const EdgeInsets.all(8.0),
          color: Theme.of(context).colorScheme.surfaceVariant,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                sessionsProvider.isSessionActive
                    ? 'Recording Session'
                    : 'Ready to Record',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: sessionsProvider.isSessionActive
                      ? Colors.red
                      : Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(width: 16),
              ElevatedButton.icon(
                icon: Icon(
                  sessionsProvider.isSessionActive
                      ? Icons.stop
                      : Icons.fiber_manual_record,
                  color: sessionsProvider.isSessionActive
                      ? Colors.red
                      : Colors.green,
                ),
                label: Text(
                  sessionsProvider.isSessionActive
                      ? 'Stop Session'
                      : 'Start Session'
                ),
                onPressed: () {
                  if (sessionsProvider.isSessionActive) {
                    sessionsProvider.endCurrentSession(dpvData);
                  } else {
                    sessionsProvider.startNewSession(dpvData);
                  }
                },
              ),
            ],
          ),
        ),
        
        // Control panel
        Expanded(
          flex: 3,
          child: ControlPanelWidget(
            bluetoothService: bluetoothService,
          ),
        ),
      ],
    );
  }
  
  Widget _buildDisconnectedView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.bluetooth_disabled,
            size: 80,
            color: Colors.grey,
          ),
          const SizedBox(height: 20),
          const Text(
            'Not connected to any DPV device',
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 30),
          ElevatedButton.icon(
            icon: const Icon(Icons.bluetooth_searching),
            label: const Text('Connect to DPV'),
            onPressed: () {
              showModalBottomSheet(
                context: context,
                builder: (context) => const DeviceConnectionWidget(),
              );
            },
          ),
        ],
      ),
    );
  }
} 