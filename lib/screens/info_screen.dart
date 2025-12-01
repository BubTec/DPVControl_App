


import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dpvcontrol_flutter/services/dpv_api_service.dart';

class InfoScreen extends StatelessWidget {
  const InfoScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final apiService = Provider.of<DPVApiService>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Information'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => apiService.loadVersion(),
          ),
        ],
      ),
      body: apiService.isConnected
          ? _buildInfoView(apiService)
          : _buildDisconnectedView(),
    );
  }

  Widget _buildInfoView(DPVApiService apiService) {
    final dpvData = apiService.dpvData;
    final version = apiService.version;
    final settings = apiService.settings;
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Device Information
          _buildInfoCard(
            'Device Information',
            [
              _buildInfoRow('Device Address', apiService.baseUrl),
              _buildInfoRow('Connection Status', dpvData.isConnected ? 'Connected' : 'Disconnected'),
              _buildInfoRow('System Status', dpvData.status.toUpperCase()),
              _buildInfoRow('Uptime', _formatUptime(dpvData.uptime)),
              _buildInfoRow('Total Uptime', _formatTotalUptime(dpvData.totalUptime)),
              _buildInfoRow('Data Points', dpvData.dataPoints.toString()),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Version Information
          if (version != null)
            _buildInfoCard(
              'Version Information',
              [
                _buildInfoRow('Firmware Version', version.firmware),
                _buildInfoRow('Hardware Version', version.hardware),
                _buildInfoRow('API Version', version.api),
                _buildInfoRow('Build Date', version.buildDate),
                _buildInfoRow('Git Commit', version.gitCommit),
              ],
            ),
          
          const SizedBox(height: 16),
          
          // System Configuration (DeviceSettings from API)
          if (settings != null)
            _buildInfoCard(
              'System Configuration',
              [
                _buildInfoRow('Speed Steps', settings.speedSteps.toString()),
                _buildInfoRow('Standby Delay', '${settings.standbyDelaySeconds}s'),
                _buildInfoRow('Battery Power Max', '${settings.batteryPowerMax}A'),
                _buildInfoRow('Min Speed %', (settings.minSpeedPercent * 100).toStringAsFixed(1) + '%'),
                _buildInfoRow('Max Speed eRPM', settings.maxSpeedRpm.toStringAsFixed(0)),
                _buildInfoRow('Speed Up Time', '${settings.speedUpTimeMs}ms'),
                _buildInfoRow('Speed Down Time', '${settings.speedDownTimeMs}ms'),
                _buildInfoRow('Max Overload Time', '${settings.maxTimeOverloadedMs}ms'),
                _buildInfoRow('Jam Min', settings.jamMin.toStringAsFixed(2)),
                _buildInfoRow('Jam Threshold', settings.jamDetectionThreshold.toStringAsFixed(2)),
                _buildInfoRow('Cells In Series', settings.cellsInSeries.toString()),
                _buildInfoRow('LED Bar Num', settings.ledBarNum.toString()),
                _buildInfoRow('LED Bar Brightness', settings.ledBarBrightness.toString()),
                _buildInfoRow('LED Bar Secondary Brightness', settings.ledBarBrightnessSecond.toString()),
                _buildInfoRow('LED Frequency', '${settings.ledFrequency}Hz'),
                _buildInfoRow('Lamp Max Levels', settings.lampMaxLevels.toString()),
                _buildInfoRow('WiFi SSID', settings.wifiSSID),
                _buildInfoRow('Beeper Enabled', settings.beeperEnabled ? 'Yes' : 'No'),
                _buildInfoRow('Standby Blink Start', '${settings.standbyBlinkStartMinutes} min'),
                _buildInfoRow('Standby Blink Duration', '${settings.standbyBlinkDurationSeconds} s'),
              ],
            ),
          
          const SizedBox(height: 16),
          
          // Current Sensor Readings
          _buildInfoCard(
            'Current Sensor Readings',
            [
              _buildInfoRow('Battery Voltage', '${dpvData.batteryVoltage.toStringAsFixed(2)}V'),
              _buildInfoRow('Battery Percentage', '${dpvData.batteryPercentage.toStringAsFixed(1)}%'),
              _buildInfoRow('Motor Temperature', '${dpvData.motorTemperature.toStringAsFixed(1)}°C'),
              _buildInfoRow('MOSFET Temperature', '${dpvData.mosfetTemperature.toStringAsFixed(1)}°C'),
              _buildInfoRow('Input Current', '${dpvData.current.toStringAsFixed(2)}A'),
              _buildInfoRow('Motor Current', '${dpvData.motorCurrent.toStringAsFixed(2)}A'),
              _buildInfoRow('Motor eRPM', dpvData.erpm.toStringAsFixed(0)),
              _buildInfoRow('Motor RPM', dpvData.rpm.toStringAsFixed(0)),
              _buildInfoRow('Duty Cycle', '${(dpvData.dutyCycle * 100).toStringAsFixed(1)}%'),
              _buildInfoRow('Ambient Temperature', '${dpvData.temperature.toStringAsFixed(1)}°C'),
              _buildInfoRow('Humidity', '${dpvData.humidity.toStringAsFixed(1)}%'),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // Device States
          _buildInfoCard(
            'Device States',
            [
              _buildInfoRow('Motor Running', dpvData.motor ? 'Yes' : 'No'),
              _buildInfoRow('Lamp Status', dpvData.lamp ? 'On' : 'Off'),
              _buildInfoRow('Lamp Level', dpvData.lampLevel.toString()),
              _buildInfoRow('Beeper Enabled', dpvData.beeperEnabled ? 'Yes' : 'No'),
              _buildInfoRow('Water Sensor Front', dpvData.waterSensorFront ? 'LEAK DETECTED' : 'OK'),
              _buildInfoRow('Water Sensor Back', dpvData.waterSensorBack ? 'LEAK DETECTED' : 'OK'),
              _buildInfoRow('Left Button', dpvData.leftButton ? 'Pressed' : 'Released'),
              _buildInfoRow('Right Button', dpvData.rightButton ? 'Pressed' : 'Released'),
            ],
          ),
          
          const SizedBox(height: 16),
          
          // App Information
          _buildInfoCard(
            'App Information',
            [
              _buildInfoRow('App Name', 'DPVControl Flutter'),
              _buildInfoRow('App Version', '2.0.0'),
              _buildInfoRow('Flutter Version', '3.x'),
              _buildInfoRow('API Specification', 'v1.2.5'),
              _buildInfoRow('Build Type', 'Release'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(String title, List<Widget> children) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    Color? valueColor;
    if (label.contains('Water Sensor') && value.contains('LEAK')) {
      valueColor = Colors.red;
    } else if (label.contains('Status') && value == 'Connected') {
      valueColor = Colors.green;
    }
    
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              style: TextStyle(
                color: valueColor,
                fontWeight: valueColor != null ? FontWeight.bold : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _formatUptime(int uptimeMs) {
    final duration = Duration(milliseconds: uptimeMs);
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    
    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    } else if (minutes > 0) {
      return '${minutes}m ${seconds}s';
    } else {
      return '${seconds}s';
    }
  }

  String _formatTotalUptime(int totalUptimeSeconds) {
    final duration = Duration(seconds: totalUptimeSeconds);
    final days = duration.inDays;
    final hours = duration.inHours.remainder(24);
    final minutes = duration.inMinutes.remainder(60);
    
    if (days > 0) {
      return '${days}d ${hours}h ${minutes}m';
    } else if (hours > 0) {
      return '${hours}h ${minutes}m';
    } else {
      return '${minutes}m';
    }
  }

  Widget _buildDisconnectedView() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.info_outline, size: 80, color: Colors.grey),
          SizedBox(height: 20),
          Text(
            'Not connected to DPV device',
            style: TextStyle(fontSize: 18),
          ),
          SizedBox(height: 10),
          Text(
            'Connect to view system information',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}



