import 'package:flutter/material.dart';
import 'package:dpvcontrol_flutter/services/dpv_api_service.dart';

class ControlPanelWidget extends StatefulWidget {
  final DPVApiService apiService;
  
  const ControlPanelWidget({
    Key? key,
    required this.apiService,
  }) : super(key: key);

  @override
  State<ControlPanelWidget> createState() => _ControlPanelWidgetState();
}

class _ControlPanelWidgetState extends State<ControlPanelWidget> {
  double _motorSpeed = 0.0;
  int _lampLevel = 0;

  @override
  Widget build(BuildContext context) {
    final dpvData = widget.apiService.dpvData;
    
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Quick Controls',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 20),
          
          // Current status display
          _buildStatusDisplay(dpvData),
          const SizedBox(height: 20),
          
          // Motor speed control
          const Text(
            'Motor Speed',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Slider(
            value: _motorSpeed,
            min: 0.0,
            max: 1.0,
            divisions: 10,
            label: '${(_motorSpeed * 100).toStringAsFixed(0)}%',
            onChanged: (value) {
              setState(() {
                _motorSpeed = value;
              });
            },
            onChangeEnd: (value) {
              widget.apiService.setMotorSpeed(value);
            },
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildQuickSpeedButton('25%', 0.25),
              _buildQuickSpeedButton('50%', 0.5),
              _buildQuickSpeedButton('75%', 0.75),
              _buildQuickSpeedButton('STOP', 0.0, isStop: true),
            ],
          ),
          const SizedBox(height: 20),
          
          // Lamp control
          const Text(
            'Lamp Control',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildLampButton('OFF', 0),
              _buildLampButton('Low', 1),
              _buildLampButton('Med', 3),
              _buildLampButton('High', 5),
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
            onPressed: () {
              setState(() {
                _motorSpeed = 0.0;
                _lampLevel = 0;
              });
              widget.apiService.setMotorSpeed(0.0);
              widget.apiService.setLampLevel(0);
            },
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatusDisplay(dpvData) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildStatusItem('RPM', dpvData.rpm.toStringAsFixed(0)),
          _buildStatusItem('Battery', '${dpvData.batteryPercentage.toStringAsFixed(1)}%'),
          _buildStatusItem('Temp', '${dpvData.motorTemperature.toStringAsFixed(1)}°C'),
        ],
      ),
    );
  }
  
  Widget _buildStatusItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 12),
        ),
      ],
    );
  }
  
  Widget _buildQuickSpeedButton(String label, double speed, {bool isStop = false}) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _motorSpeed = speed;
        });
        widget.apiService.setMotorSpeed(speed);
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: isStop ? Colors.red : null,
        foregroundColor: isStop ? Colors.white : null,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
  
  Widget _buildLampButton(String label, int level) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          _lampLevel = level;
        });
        widget.apiService.setLampLevel(level);
      },
      style: ElevatedButton.styleFrom(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      ),
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
} 