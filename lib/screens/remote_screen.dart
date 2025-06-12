

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dpvcontrol_flutter/services/dpv_api_service.dart';

class RemoteScreen extends StatefulWidget {
  const RemoteScreen({Key? key}) : super(key: key);

  @override
  State<RemoteScreen> createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  double _motorSpeed = 0.0;
  int _lampLevel = 0;
  bool _isMotorControlActive = false;

  @override
  Widget build(BuildContext context) {
    final apiService = Provider.of<DPVApiService>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Remote Control'),
        actions: [
          IconButton(
            icon: Icon(
              apiService.isConnected ? Icons.wifi : Icons.wifi_off,
              color: apiService.isConnected ? Colors.green : Colors.red,
            ),
            onPressed: null,
          ),
        ],
      ),
      body: apiService.isConnected
          ? _buildControlView(apiService)
          : _buildDisconnectedView(),
    );
  }

  Widget _buildControlView(DPVApiService apiService) {
    final dpvData = apiService.dpvData;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Status indicators
          _buildStatusCard(dpvData),
          
          const SizedBox(height: 20),
          
          // Motor control
          _buildMotorControlCard(apiService),
          
          const SizedBox(height: 20),
          
          // Lamp control
          _buildLampControlCard(apiService),
          
          const SizedBox(height: 20),
          
          // Beeper control
          _buildBeeperControlCard(apiService),
          
          const SizedBox(height: 20),
          
          // Emergency stop
          _buildEmergencyStopCard(apiService),
        ],
      ),
    );
  }

  Widget _buildStatusCard(dpvData) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'System Status',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatusIndicator(
                    'Motor',
                    dpvData.motor,
                    Icons.settings,
                  ),
                ),
                Expanded(
                  child: _buildStatusIndicator(
                    'Lamp',
                    dpvData.lamp,
                    Icons.lightbulb,
                  ),
                ),
                Expanded(
                  child: _buildStatusIndicator(
                    'Beeper',
                    dpvData.beeperEnabled,
                    Icons.volume_up,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildStatusIndicator(
                    'Water Front',
                    !dpvData.waterSensorFront,
                    Icons.water_drop,
                    isWarning: dpvData.waterSensorFront,
                  ),
                ),
                Expanded(
                  child: _buildStatusIndicator(
                    'Water Back',
                    !dpvData.waterSensorBack,
                    Icons.water_drop,
                    isWarning: dpvData.waterSensorBack,
                  ),
                ),
                Expanded(
                  child: Text(
                    'Battery: ${dpvData.batteryPercentage.toStringAsFixed(1)}%',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusIndicator(String label, bool isActive, IconData icon, {bool isWarning = false}) {
    Color color = isWarning 
        ? Colors.red 
        : (isActive ? Colors.green : Colors.grey);
    
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(fontSize: 12, color: color),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildMotorControlCard(DPVApiService apiService) {
    final dpvData = apiService.dpvData;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Motor Control',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Switch(
                  value: _isMotorControlActive,
                  onChanged: (value) {
                    setState(() {
                      _isMotorControlActive = value;
                      if (!value) {
                        _motorSpeed = 0.0;
                        apiService.setMotorSpeed(0.0);
                      }
                    });
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text('Current RPM: ${dpvData.rpm.toStringAsFixed(0)}'),
            Text('Current Duty: ${(dpvData.dutyCycle * 100).toStringAsFixed(1)}%'),
            const SizedBox(height: 12),
            const Text('Motor Speed:'),
            Slider(
              value: _motorSpeed,
              min: 0.0,
              max: 1.0,
              divisions: 20,
              label: '${(_motorSpeed * 100).toStringAsFixed(0)}%',
              onChanged: _isMotorControlActive ? (value) {
                setState(() {
                  _motorSpeed = value;
                });
              } : null,
              onChangeEnd: _isMotorControlActive ? (value) {
                apiService.setMotorSpeed(value);
              } : null,
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: _isMotorControlActive ? () {
                    setState(() {
                      _motorSpeed = 0.25;
                    });
                    apiService.setMotorSpeed(0.25);
                  } : null,
                  child: const Text('25%'),
                ),
                ElevatedButton(
                  onPressed: _isMotorControlActive ? () {
                    setState(() {
                      _motorSpeed = 0.5;
                    });
                    apiService.setMotorSpeed(0.5);
                  } : null,
                  child: const Text('50%'),
                ),
                ElevatedButton(
                  onPressed: _isMotorControlActive ? () {
                    setState(() {
                      _motorSpeed = 0.75;
                    });
                    apiService.setMotorSpeed(0.75);
                  } : null,
                  child: const Text('75%'),
                ),
                ElevatedButton(
                  onPressed: _isMotorControlActive ? () {
                    setState(() {
                      _motorSpeed = 1.0;
                    });
                    apiService.setMotorSpeed(1.0);
                  } : null,
                  child: const Text('100%'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLampControlCard(DPVApiService apiService) {
    final dpvData = apiService.dpvData;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Lamp Control',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Text('Current Level: ${dpvData.lampLevel}'),
            Text('Status: ${dpvData.lamp ? 'ON' : 'OFF'}'),
            const SizedBox(height: 12),
            const Text('Brightness Level:'),
            Slider(
              value: _lampLevel.toDouble(),
              min: 0,
              max: 5,
              divisions: 5,
              label: _lampLevel.toString(),
              onChanged: (value) {
                setState(() {
                  _lampLevel = value.round();
                });
              },
              onChangeEnd: (value) {
                apiService.setLampLevel(_lampLevel);
              },
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _lampLevel = 0;
                    });
                    apiService.setLampLevel(0);
                  },
                  child: const Text('OFF'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _lampLevel = 1;
                    });
                    apiService.setLampLevel(1);
                  },
                  child: const Text('Low'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _lampLevel = 3;
                    });
                    apiService.setLampLevel(3);
                  },
                  child: const Text('Med'),
                ),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _lampLevel = 5;
                    });
                    apiService.setLampLevel(5);
                  },
                  child: const Text('High'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBeeperControlCard(DPVApiService apiService) {
    final dpvData = apiService.dpvData;
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Beeper',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                Text('Status: ${dpvData.beeperEnabled ? 'Enabled' : 'Disabled'}'),
              ],
            ),
            ElevatedButton.icon(
              icon: Icon(dpvData.beeperEnabled ? Icons.volume_off : Icons.volume_up),
              label: Text(dpvData.beeperEnabled ? 'Disable' : 'Enable'),
              onPressed: () => apiService.toggleBeeper(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmergencyStopCard(DPVApiService apiService) {
    return Card(
      color: Colors.red.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Emergency Stop',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.red,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.red,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                icon: const Icon(Icons.stop, size: 32),
                label: const Text(
                  'STOP ALL',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                onPressed: () {
                  setState(() {
                    _motorSpeed = 0.0;
                    _lampLevel = 0;
                    _isMotorControlActive = false;
                  });
                  apiService.setMotorSpeed(0.0);
                  apiService.setLampLevel(0);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDisconnectedView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.signal_wifi_off, size: 80, color: Colors.grey),
          SizedBox(height: 20),
          Text(
            'Not connected to DPV device',
            style: TextStyle(fontSize: 18),
          ),
          SizedBox(height: 10),
          Text(
            'Connect to use remote control',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}


