import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dpvcontrol_flutter/services/dpv_api_service.dart';

class DeviceConnectionWidget extends StatefulWidget {
  const DeviceConnectionWidget({Key? key}) : super(key: key);

  @override
  State<DeviceConnectionWidget> createState() => _DeviceConnectionWidgetState();
}

class _DeviceConnectionWidgetState extends State<DeviceConnectionWidget> {
  final TextEditingController _urlController = TextEditingController();
  bool _isConnecting = false;
  
  final List<String> _presetUrls = [
    'http://192.168.4.1',
    'http://4.3.2.1',
    'http://192.168.1.100',
    'http://10.0.0.1',
  ];

  @override
  void initState() {
    super.initState();
    final apiService = Provider.of<DPVApiService>(context, listen: false);
    _urlController.text = apiService.baseUrl;
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final apiService = Provider.of<DPVApiService>(context);
    
    return Container(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Text(
            'Connect to DPV Device',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),
          
          // Current connection status
          if (apiService.isConnected)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green.shade50,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green),
              ),
              child: Row(
                children: [
                  const Icon(Icons.wifi, color: Colors.green),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Connected to ${apiService.baseUrl}',
                      style: const TextStyle(color: Colors.green),
                    ),
                  ),
                  TextButton(
                    onPressed: () async {
                      await apiService.disconnectDevice();
                    },
                    child: const Text('Disconnect'),
                  ),
                ],
              ),
            ),
          
          if (!apiService.isConnected) ...[
            // Manual URL input
            TextField(
              controller: _urlController,
              decoration: const InputDecoration(
                labelText: 'DPV Device URL',
                hintText: 'http://192.168.4.1',
                prefixIcon: Icon(Icons.link),
                border: OutlineInputBorder(),
              ),
              keyboardType: TextInputType.url,
            ),
            
            const SizedBox(height: 12),
            
            // Connect button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                icon: _isConnecting 
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.wifi),
                label: Text(_isConnecting ? 'Connecting...' : 'Connect'),
                onPressed: _isConnecting ? null : () => _connectToDevice(apiService),
              ),
            ),
            
            const SizedBox(height: 16),
            
            // Preset URLs
            const Text(
              'Quick Connect:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            
            SizedBox(
              height: 200,
              child: ListView.builder(
                itemCount: _presetUrls.length,
                itemBuilder: (context, index) {
                  final url = _presetUrls[index];
                  return ListTile(
                    leading: const Icon(Icons.router),
                    title: Text(url),
                    subtitle: _getUrlDescription(url),
                    trailing: _isConnecting
                        ? null
                        : ElevatedButton(
                            onPressed: () => _connectToUrl(apiService, url),
                            child: const Text('Connect'),
                          ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _getUrlDescription(String url) {
    switch (url) {
      case 'http://192.168.4.1':
        return const Text('Default AP Mode');
      case 'http://4.3.2.1':
        return const Text('Captive Portal');
      case 'http://192.168.1.100':
        return const Text('Local Network');
      case 'http://10.0.0.1':
        return const Text('Alternative Network');
      default:
        return const Text('Custom URL');
    }
  }

  Future<void> _connectToDevice(DPVApiService apiService) async {
    final url = _urlController.text.trim();
    if (url.isEmpty) {
      _showErrorSnackBar('Please enter a valid URL');
      return;
    }
    
    await _connectToUrl(apiService, url);
  }

  Future<void> _connectToUrl(DPVApiService apiService, String url) async {
    setState(() {
      _isConnecting = true;
    });

    try {
      final success = await apiService.connectToDevice(url);
      
      if (success) {
        Navigator.pop(context);
        _showSuccessSnackBar('Connected to DPV device');
      } else {
        _showErrorSnackBar('Failed to connect to $url');
      }
    } catch (e) {
      _showErrorSnackBar('Connection error: $e');
    } finally {
      if (mounted) {
        setState(() {
          _isConnecting = false;
        });
      }
    }
  }

  void _showErrorSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSuccessSnackBar(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
} 