import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../api/api_service.dart';
import '../models/connection_state_model.dart';

class RemoteScreen extends StatefulWidget {
  const RemoteScreen({Key? key}) : super(key: key);

  @override
  _RemoteScreenState createState() => _RemoteScreenState();
}

class _RemoteScreenState extends State<RemoteScreen> {
  int _motorSpeed = 0;
  int _lampLevel = 0;
  bool _motorEnabled = false;
  bool _lampEnabled = false;
  String? _errorMessage;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final connectionState = Provider.of<ConnectionStateModel>(context);
    final isConnected = connectionState.connectionState == DpvConnectionState.connected;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: isConnected ? _buildRemoteControls() : _buildNotConnectedView(),
      ),
    );
  }

  Widget _buildRemoteControls() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (_errorMessage != null)
          Padding(
            padding: const EdgeInsets.only(bottom: 16.0),
            child: Card(
              color: Colors.red.shade800,
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  children: [
                    const Icon(Icons.error, color: Colors.white),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () {
                        setState(() {
                          _errorMessage = null;
                        });
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        Expanded(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildMotorControl(),
                const SizedBox(height: 24),
                _buildLampControl(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMotorControl() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Motor Control',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Switch(
                  value: _motorEnabled,
                  onChanged: (value) {
                    setState(() {
                      _motorEnabled = value;
                    });
                    if (!value && _motorSpeed > 0) {
                      _controlMotor(action: 'stop');
                    } else if (value && _motorSpeed > 0) {
                      _controlMotor(speed: _motorSpeed);
                    }
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'Speed: $_motorSpeed',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildMotorButton(
                  icon: Icons.remove,
                  onPressed: _motorEnabled && _motorSpeed > 0
                      ? () => _controlMotor(action: 'speed_down')
                      : null,
                ),
                _buildMotorButton(
                  icon: Icons.stop,
                  onPressed: _motorEnabled && _motorSpeed > 0
                      ? () => _controlMotor(action: 'stop')
                      : null,
                ),
                _buildMotorButton(
                  icon: Icons.add,
                  onPressed: _motorEnabled
                      ? () => _controlMotor(action: 'speed_up')
                      : null,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Slider(
              value: _motorSpeed.toDouble(),
              min: 0,
              max: 100,
              divisions: 10,
              label: '$_motorSpeed',
              onChanged: _motorEnabled
                  ? (value) {
                      setState(() {
                        _motorSpeed = value.toInt();
                      });
                    }
                  : null,
              onChangeEnd: _motorEnabled
                  ? (value) {
                      _controlMotor(speed: value.toInt());
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLampControl() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Lamp Control',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Switch(
                  value: _lampEnabled,
                  onChanged: (value) {
                    setState(() {
                      _lampEnabled = value;
                    });
                    _controlLamp();
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.lightbulb,
                  size: 48,
                  color: _lampEnabled && _lampLevel > 0
                      ? Colors.yellow
                      : Colors.grey,
                ),
                const SizedBox(width: 16),
                Text(
                  'Level: $_lampLevel',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Slider(
              value: _lampLevel.toDouble(),
              min: 0,
              max: 5,
              divisions: 5,
              label: '$_lampLevel',
              onChanged: (value) {
                setState(() {
                  _lampLevel = value.toInt();
                  if (_lampLevel > 0 && !_lampEnabled) {
                    _lampEnabled = true;
                  } else if (_lampLevel == 0 && _lampEnabled) {
                    _lampEnabled = false;
                  }
                });
              },
              onChangeEnd: (value) {
                _controlLamp();
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                setState(() {
                  if (_lampLevel == 0) {
                    _lampLevel = 5;
                    _lampEnabled = true;
                  } else {
                    _lampLevel = 0;
                    _lampEnabled = false;
                  }
                });
                _controlLamp();
              },
              icon: Icon(
                _lampLevel > 0 ? Icons.flashlight_off : Icons.flashlight_on,
              ),
              label: Text(_lampLevel > 0 ? 'Turn Off' : 'Turn On'),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 50),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMotorButton({
    required IconData icon,
    required VoidCallback? onPressed,
  }) {
    return ElevatedButton(
      onPressed: _isLoading ? null : onPressed,
      style: ElevatedButton.styleFrom(
        shape: const CircleBorder(),
        padding: const EdgeInsets.all(20),
      ),
      child: Icon(icon, size: 32),
    );
  }

  Widget _buildNotConnectedView() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(
            Icons.wifi_off,
            size: 64,
            color: Colors.red,
          ),
          const SizedBox(height: 24),
          const Text(
            'Not connected to DPVControl network',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 18),
          ),
          const SizedBox(height: 16),
          const Text(
            'Please connect to DPVControl WiFi to use remote control features',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              final connectionModel = Provider.of<ConnectionStateModel>(
                context,
                listen: false,
              );
              connectionModel.connectToNetwork();
            },
            child: const Text('Connect to DPVControl'),
          ),
        ],
      ),
    );
  }

  Future<void> _controlMotor({String? action, int? speed}) async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final api = Provider.of<ApiService>(context, listen: false);
      final response = await api.controlMotor(
        enabled: _motorEnabled,
        action: action,
        speed: speed,
      );

      if (mounted) {
        setState(() {
          _motorSpeed = response['currentSpeed'] ?? _motorSpeed;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to control motor: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _controlLamp() async {
    if (_isLoading) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final api = Provider.of<ApiService>(context, listen: false);
      await api.controlLamp(
        level: _lampLevel,
        enabled: _lampEnabled,
      );

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to control lamp: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }
} 