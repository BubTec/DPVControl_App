import 'package:flutter/material.dart';
import 'package:dpvcontrol_flutter/models/dpv_model.dart';

class StatsWidget extends StatelessWidget {
  final DPVModel dpvData;
  
  const StatsWidget({
    Key? key,
    required this.dpvData,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'DPV Stats',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: GridView.count(
              crossAxisCount: 2,
              childAspectRatio: 2.0,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              children: [
                _buildStatCard(
                  context: context,
                  icon: Icons.battery_full,
                  title: 'Battery',
                  value: '${dpvData.batteryPercentage.toStringAsFixed(1)}%',
                  color: _getBatteryColor(dpvData.batteryPercentage),
                ),
                _buildStatCard(
                  context: context,
                  icon: Icons.thermostat,
                  title: 'Temperature',
                  value: '${dpvData.temperature.toStringAsFixed(1)}°C',
                  color: _getTemperatureColor(dpvData.temperature),
                ),
                _buildStatCard(
                  context: context,
                  icon: Icons.speed,
                  title: 'Speed',
                  value: '${dpvData.speed.toStringAsFixed(1)} m/s',
                  color: Theme.of(context).colorScheme.primary,
                ),
                _buildStatCard(
                  context: context,
                  icon: Icons.waves,
                  title: 'Depth',
                  value: '${dpvData.depth.toStringAsFixed(1)} m',
                  color: Theme.of(context).colorScheme.secondary,
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Device: ${dpvData.deviceName}',
                style: const TextStyle(
                  fontSize: 12,
                  fontStyle: FontStyle.italic,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
  
  Widget _buildStatCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String value,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  Color _getBatteryColor(double percentage) {
    if (percentage <= 20) {
      return Colors.red;
    } else if (percentage <= 50) {
      return Colors.orange;
    } else {
      return Colors.green;
    }
  }
  
  Color _getTemperatureColor(double temperature) {
    if (temperature >= 50) {
      return Colors.red;
    } else if (temperature >= 40) {
      return Colors.orange;
    } else {
      return Colors.blue;
    }
  }
} 