import 'package:flutter/material.dart';
import 'package:dpvcontrol_flutter/services/bluetooth_service.dart';

class ControlPanelWidget extends StatelessWidget {
  final BluetoothService bluetoothService;
  
  const ControlPanelWidget({
    Key? key,
    required this.bluetoothService,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Control Panel',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          
          // Speed control
          const Text(
            'Speed Control',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildControlButton(
                icon: Icons.remove,
                label: 'Decrease',
                onPressed: () => _sendCommand('SPEED_DOWN'),
              ),
              _buildSpeedDisplay(),
              _buildControlButton(
                icon: Icons.add,
                label: 'Increase',
                onPressed: () => _sendCommand('SPEED_UP'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Mode selection
          const Text(
            'Drive Mode',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildModeButton(
                icon: Icons.battery_saver,
                label: 'Eco',
                onPressed: () => _sendCommand('MODE_ECO'),
              ),
              _buildModeButton(
                icon: Icons.speed,
                label: 'Normal',
                onPressed: () => _sendCommand('MODE_NORMAL'),
              ),
              _buildModeButton(
                icon: Icons.rocket_launch,
                label: 'Sport',
                onPressed: () => _sendCommand('MODE_SPORT'),
              ),
            ],
          ),
          const SizedBox(height: 20),
          
          // Emergency stop button
          ElevatedButton.icon(
            icon: const Icon(Icons.stop_circle, color: Colors.white),
            label: const Text('EMERGENCY STOP', style: TextStyle(color: Colors.white)),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              padding: const EdgeInsets.symmetric(vertical: 12),
            ),
            onPressed: () => _sendCommand('STOP'),
          ),
        ],
      ),
    );
  }
  
  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return Column(
      children: [
        ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(16),
          ),
          child: Icon(icon),
        ),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(fontSize: 12)),
      ],
    );
  }
  
  Widget _buildModeButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      icon: Icon(icon, size: 20),
      label: Text(label),
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 8,
        ),
      ),
      onPressed: onPressed,
    );
  }
  
  Widget _buildSpeedDisplay() {
    final speed = bluetoothService.dpvData.speed.toStringAsFixed(1);
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            speed,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),
          const Text('m/s', style: TextStyle(fontSize: 12)),
        ],
      ),
    );
  }
  
  void _sendCommand(String command) {
    bluetoothService.sendCommand(command);
  }
} 