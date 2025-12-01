
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dpvcontrol_flutter/services/dpv_api_service.dart';
import 'package:dpvcontrol_flutter/models/dpv_model.dart';

class DataScreen extends StatefulWidget {
  const DataScreen({Key? key}) : super(key: key);

  @override
  State<DataScreen> createState() => _DataScreenState();
}

class _DataScreenState extends State<DataScreen> {
  String _selectedDataType = 'battery';
  int _dataCount = 60;

  @override
  Widget build(BuildContext context) {
    final apiService = Provider.of<DPVApiService>(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sensor Data'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => apiService.loadDataPoints(count: _dataCount),
          ),
        ],
      ),
      body: apiService.isConnected
          ? _buildDataView(apiService)
          : _buildDisconnectedView(),
    );
  }

  Widget _buildDataView(DPVApiService apiService) {
    return Column(
      children: [
        // Data type selector
        Container(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Row(
                children: [
                  const Text('Data Type: '),
                  Expanded(
                    child: DropdownButton<String>(
                      value: _selectedDataType,
                      isExpanded: true,
                      items: const [
                        DropdownMenuItem(value: 'battery', child: Text('Battery Voltage')),
                        DropdownMenuItem(value: 'temperature', child: Text('Temperature')),
                        DropdownMenuItem(value: 'current', child: Text('Current')),
                        DropdownMenuItem(value: 'rpm', child: Text('Motor RPM')),
                        DropdownMenuItem(value: 'duty', child: Text('Duty Cycle')),
                      ],
                      onChanged: (value) {
                        setState(() {
                          _selectedDataType = value!;
                        });
                      },
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  const Text('Data Points: '),
                  Expanded(
                    child: Slider(
                      value: _dataCount.toDouble(),
                      min: 10,
                      max: 500,
                      divisions: 49,
                      label: _dataCount.toString(),
                      onChanged: (value) {
                        setState(() {
                          _dataCount = value.round();
                        });
                      },
                      onChangeEnd: (value) {
                        apiService.loadDataPoints(count: _dataCount);
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        
        // Chart
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: _buildChart(apiService.dataPoints),
          ),
        ),
        
        // Current values display
        _buildCurrentValues(apiService.dpvData),
      ],
    );
  }

  Widget _buildChart(List<DPVDataPoint> dataPoints) {
    if (dataPoints.isEmpty) {
      return const Center(
        child: Text('No data available'),
      );
    }

    List<FlSpot> spots = [];
    String yAxisLabel = '';
    double minY = 0;
    double maxY = 100;

    for (int i = 0; i < dataPoints.length; i++) {
      double value = 0;
      switch (_selectedDataType) {
        case 'battery':
          value = dataPoints[i].batteryVoltage;
          yAxisLabel = 'Voltage (V)';
          minY = 40;
          maxY = 60;
          break;
        case 'temperature':
          value = dataPoints[i].tempMotor;
          yAxisLabel = 'Temperature (°C)';
          minY = 0;
          maxY = 100;
          break;
        case 'current':
          value = dataPoints[i].current;
          yAxisLabel = 'Current (A)';
          minY = 0;
          maxY = 50;
          break;
        case 'rpm':
          value = dataPoints[i].erpm;
          yAxisLabel = 'eRPM';
          minY = 0;
          maxY = 30000;
          break;
        case 'duty':
          value = dataPoints[i].dutyCycle * 100;
          yAxisLabel = 'Duty Cycle (%)';
          minY = 0;
          maxY = 100;
          break;
      }
      spots.add(FlSpot(i.toDouble(), value));
    }

    return LineChart(
      LineChartData(
        gridData: const FlGridData(show: true),
        titlesData: FlTitlesData(
          leftTitles: AxisTitles(
            axisNameWidget: Text(yAxisLabel),
            sideTitles: const SideTitles(showTitles: true, reservedSize: 50),
          ),
          bottomTitles: const AxisTitles(
            axisNameWidget: Text('Time'),
            sideTitles: SideTitles(showTitles: true, reservedSize: 30),
          ),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        ),
        borderData: FlBorderData(show: true),
        minX: 0,
        maxX: spots.length.toDouble() - 1,
        minY: minY,
        maxY: maxY,
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: Theme.of(context).primaryColor,
            barWidth: 2,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              color: Theme.of(context).primaryColor.withOpacity(0.1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentValues(DPVModel dpvData) {
    return Container(
      padding: const EdgeInsets.all(16.0),
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Current Values',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildValueCard('Battery', '${dpvData.batteryVoltage.toStringAsFixed(1)}V'),
              ),
              Expanded(
                child: _buildValueCard('Motor Temp', '${dpvData.motorTemperature.toStringAsFixed(1)}°C'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildValueCard('Current', '${dpvData.current.toStringAsFixed(1)}A'),
              ),
              Expanded(
                child: _buildValueCard('RPM', dpvData.rpm.toStringAsFixed(0)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildValueCard(String label, String value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          children: [
            Text(label, style: const TextStyle(fontSize: 12)),
            Text(value, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
            'Connect to view sensor data',
            style: TextStyle(color: Colors.grey),
          ),
        ],
      ),
    );
  }
}

