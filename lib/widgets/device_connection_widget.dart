import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_bluetooth_serial/flutter_bluetooth_serial.dart';
import 'package:dpvcontrol_flutter/services/bluetooth_service.dart';

class DeviceConnectionWidget extends StatefulWidget {
  const DeviceConnectionWidget({Key? key}) : super(key: key);

  @override
  State<DeviceConnectionWidget> createState() => _DeviceConnectionWidgetState();
}

class _DeviceConnectionWidgetState extends State<DeviceConnectionWidget> {
  bool _isScanning = false;

  @override
  Widget build(BuildContext context) {
    final bluetoothService = Provider.of<BluetoothService>(context);
    
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Connect to DPV Device',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              ElevatedButton.icon(
                icon: const Icon(Icons.refresh),
                label: const Text('Scan'),
                onPressed: () async {
                  setState(() {
                    _isScanning = true;
                  });
                  await bluetoothService.discoverDevices();
                  setState(() {
                    _isScanning = false;
                  });
                },
              ),
            ],
          ),
          const SizedBox(height: 16),
          _isScanning
              ? const Center(child: CircularProgressIndicator())
              : _buildDeviceList(bluetoothService),
        ],
      ),
    );
  }

  Widget _buildDeviceList(BluetoothService bluetoothService) {
    if (bluetoothService.devicesList.isEmpty) {
      return const Padding(
        padding: EdgeInsets.all(16.0),
        child: Text(
          'No DPV devices found. Try scanning again.',
          textAlign: TextAlign.center,
        ),
      );
    }

    return SizedBox(
      height: 300,
      child: ListView.builder(
        itemCount: bluetoothService.devicesList.length,
        itemBuilder: (context, index) {
          final device = bluetoothService.devicesList[index];
          return ListTile(
            leading: const Icon(Icons.bluetooth),
            title: Text(device.name ?? 'Unknown device'),
            subtitle: Text(device.address),
            trailing: bluetoothService.isConnecting
                ? const SizedBox(
                    width: 24,
                    height: 24,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : ElevatedButton(
                    onPressed: () async {
                      final success = await bluetoothService.connectToDevice(device);
                      if (success) {
                        Navigator.pop(context);
                      }
                    },
                    child: const Text('Connect'),
                  ),
          );
        },
      ),
    );
  }
} 