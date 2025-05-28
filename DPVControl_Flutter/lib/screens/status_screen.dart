import 'package:flutter/material.dart';
import 'dart:async';
import 'package:provider/provider.dart';
import '../api/api_service.dart';
import '../models/system_status.dart';
import '../models/connection_state_model.dart';
import '../widgets/status_card.dart';

class StatusScreen extends StatefulWidget {
  const StatusScreen({Key? key}) : super(key: key);

  @override
  _StatusScreenState createState() => _StatusScreenState();
}

class _StatusScreenState extends State<StatusScreen> {
  SystemStatus? _status;
  String? _errorMessage;
  Timer? _refreshTimer;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _fetchStatus();
    _startAutoRefresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  void _startAutoRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (mounted) {
        _fetchStatus();
      }
    });
  }

  Future<void> _fetchStatus() async {
    final connectionState = Provider.of<ConnectionStateModel>(context, listen: false);
    if (connectionState.connectionState != DpvConnectionState.connected) {
      setState(() {
        _errorMessage = 'Not connected to DPVControl network';
      });
      return;
    }

    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final api = Provider.of<ApiService>(context, listen: false);
      final status = await api.getStatus();
      
      if (mounted) {
        setState(() {
          _status = status;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to fetch status: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final connectionState = Provider.of<ConnectionStateModel>(context);
    final isConnected = connectionState.connectionState == DpvConnectionState.connected;

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: _fetchStatus,
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: _buildContent(isConnected),
        ),
      ),
    );
  }

  Widget _buildContent(bool isConnected) {
    if (!isConnected) {
      return _buildErrorView('Not connected to DPVControl network');
    }

    if (_isLoading && _status == null) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return _buildErrorView(_errorMessage!);
    }

    if (_status == null) {
      return _buildErrorView('No status data available');
    }

    return ListView(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text('Auto-refresh: active',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                )),
            const SizedBox(width: 8),
            Icon(Icons.refresh, size: 16, color: Colors.grey[600]),
          ],
        ),
        const SizedBox(height: 16),
        StatusCard(
          title: 'System Status',
          items: [
            StatusItem(
              title: 'Uptime',
              value: _formatDuration(_status!.uptime),
              icon: Icons.timer,
            ),
            StatusItem(
              title: 'Total Uptime',
              value: _formatDuration(_status!.totalUptime),
              icon: Icons.access_time,
            ),
            StatusItem(
              title: 'Data Points',
              value: '${_status!.dataPoints}',
              icon: Icons.data_usage,
            ),
            StatusItem(
              title: 'Datalogger',
              value: _status!.isDataloggerRunning ? 'Running' : 'Stopped',
              icon: Icons.save,
              valueColor: _status!.isDataloggerRunning
                  ? Colors.green
                  : Colors.grey,
            ),
          ],
        ),
        const SizedBox(height: 16),
        StatusCard(
          title: 'Sensors',
          items: [
            StatusItem(
              title: 'Water Sensor Front',
              value: _status!.waterSensorFront ? 'ALERT' : 'OK',
              icon: Icons.water_drop,
              valueColor: _status!.waterSensorFront ? Colors.red : Colors.green,
            ),
            StatusItem(
              title: 'Water Sensor Back',
              value: _status!.waterSensorBack ? 'ALERT' : 'OK',
              icon: Icons.water_drop,
              valueColor: _status!.waterSensorBack ? Colors.red : Colors.green,
            ),
          ],
        ),
        const SizedBox(height: 16),
        StatusCard(
          title: 'Controls',
          items: [
            StatusItem(
              title: 'Left Button',
              value: _status!.leftButton ? 'Pressed' : 'Released',
              icon: Icons.touch_app,
            ),
            StatusItem(
              title: 'Right Button',
              value: _status!.rightButton ? 'Pressed' : 'Released',
              icon: Icons.touch_app,
            ),
            StatusItem(
              title: 'Lamp Level',
              value: '${_status!.lampLevel}',
              icon: Icons.lightbulb,
            ),
            StatusItem(
              title: 'Beeper',
              value: _status!.beeperEnabled ? 'Enabled' : 'Disabled',
              icon: Icons.volume_up,
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildErrorView(String message) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.error_outline,
            size: 48,
            color: Colors.red,
          ),
          const SizedBox(height: 16),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 16),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _fetchStatus,
            child: const Text('Retry'),
          ),
        ],
      ),
    );
  }

  String _formatDuration(int seconds) {
    final Duration duration = Duration(seconds: seconds);
    final int hours = duration.inHours;
    final int minutes = duration.inMinutes.remainder(60);
    final int secs = duration.inSeconds.remainder(60);
    
    return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
} 