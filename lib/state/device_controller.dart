import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../api/dpv_client.dart';
import '../api/firmware_update_service.dart';
import '../models/dpv_settings.dart';
import '../models/dpv_status.dart';
import '../l10n/l10n.dart';

enum ConnectionPhase { connecting, connected, disconnected }

class WifiNetwork {
  const WifiNetwork(this.ssid, {this.secure = true});

  final String ssid;

  /// Needs a password (WPA/WPA2/WPA3/WEP).
  final bool secure;
}

/// Central app state: connection to the device, live status and commands.
class DeviceController extends ChangeNotifier {
  DeviceController({DpvClient? client, bool autoStart = true})
      : _client = client ?? DpvClient() {
    _apUrl = _client.baseUrl;
    if (autoStart) unawaited(start());
  }

  static const _prefsUrlKey = 'device_url';
  static const _prefsHomeUrlKey = 'home_device_url';
  static const _prefsSsidKey = 'wifi_ssid';
  static const _prefsPasswordKey = 'wifi_password';
  static const _prefsAutoJoinKey = 'wifi_auto_join';
  static const _prefsWifiConfiguredKey = 'wifi_configured';

  /// Only a suggestion in the setup dialog; the user may have renamed the network.
  static const suggestedWifiSsid = 'DPVControl';
  static const _networkChannel = MethodChannel('dpvcontrol/network');
  static const liveBufferSize = 300;
  static const _pollInterval = Duration(seconds: 1);
  static const _retryInterval = Duration(seconds: 3);
  static const _maxMissedPolls = 3;

  /// Short enough to repeat a lost keepalive before the device stops the motor.
  static const _drivingTimeout = Duration(seconds: 2);

  final DpvClient _client;
  final ListQueue<DpvDataPoint> _live = ListQueue();

  ConnectionPhase _phase = ConnectionPhase.disconnected;
  DpvStatus _status = const DpvStatus();
  DpvSettings? _settings;
  DpvVersion? _version;
  // Built on read so that the text follows a language change.
  String Function()? _lastError;
  Timer? _timer;
  bool _polling = false;
  bool _paused = false;
  bool _disposed = false;
  int _missedPolls = 0;

  /// The motor was started or changed here, so every poll sends a keepalive.
  bool _drivesMotor = false;
  int _liveSeq = 0;
  bool _joining = false;
  int _connectionAttempt = 0;
  bool _updatingFirmware = false;
  bool _joinTriedThisOutage = false;
  DateTime? _nextAutoJoinScan;
  String Function()? _autoJoinScanError;
  String _wifiSsid = '';
  String _wifiPassword = '';
  bool _wifiConfigured = false;
  bool _wifiSetupRequested = false;
  String? _wifiSetupHint;
  bool _autoJoin = true;
  String _homeUrl = '';
  String _apUrl = DpvClient.defaultBaseUrl;

  DpvClient get client => _client;
  ConnectionPhase get phase => _phase;
  bool get isConnected =>
      _phase == ConnectionPhase.connected && !_updatingFirmware;
  bool get isUpdatingFirmware => _updatingFirmware;
  bool get isConnecting => _phase == ConnectionPhase.connecting;
  DpvStatus get status => _status;
  DpvSettings? get settings => _settings;
  DpvVersion? get version => _version;
  String? get lastError => _lastError?.call();
  String get baseUrl => _client.baseUrl;
  String get homeUrl => _homeUrl;
  String get wifiSsid => _wifiSsid;
  String get wifiPassword => _wifiPassword;
  bool get autoJoinWifi => _autoJoin;
  bool get isJoiningWifi => _joining;
  bool get wifiConfigured => _wifiConfigured;

  /// True when the UI should ask the user for the device WiFi (name + password).
  bool get wifiSetupRequested => _wifiSetupRequested;

  /// Why the setup is requested (e.g. wrong password), shown in the dialog.
  String? get wifiSetupHint => _wifiSetupHint;

  void requestWifiSetup([String? hint]) {
    _wifiSetupHint = hint;
    _wifiSetupRequested = true;
    _notify();
  }

  void acknowledgeWifiSetup() {
    _wifiSetupRequested = false;
  }

  /// Lists nearby WiFi networks (needs location permission on Android).
  /// Returns null when scanning is not possible or permission was denied.
  Future<List<WifiNetwork>?> scanWifi() async {
    if (defaultTargetPlatform != TargetPlatform.android) return null;
    try {
      final list = await _networkChannel
          .invokeMethod<List<Object?>>('scanWifi')
          .timeout(const Duration(seconds: 30));
      if (list == null) {
        _log('WiFi scan: not possible (permission?)');
        return null;
      }
      final result = <WifiNetwork>[];
      for (final e in list) {
        if (e is Map) {
          final ssid = e['ssid'];
          if (ssid is String && ssid.isNotEmpty) {
            result.add(WifiNetwork(ssid, secure: e['secure'] != false));
          }
        } else if (e is String && e.isNotEmpty) {
          result.add(WifiNetwork(e));
        }
      }
      _log('WiFi scan: ${result.length} networks');
      return result;
    } catch (e) {
      _log('WiFi scan failed: $e');
      return null;
    }
  }

  void _log(String message) => debugPrint('[DPVControl] $message');

  /// Samples collected while the app is connected, oldest first.
  List<DpvDataPoint> get liveData => List.unmodifiable(_live);

  /// Number of lamp levels including "off"; falls back to the factory default.
  int get lampMaxLevels => _settings?.lampMaxLevels ?? 3;

  Future<void> start() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(_prefsUrlKey);
    _homeUrl = prefs.getString(_prefsHomeUrlKey) ?? '';
    if (saved != null && saved.isNotEmpty) {
      _client.baseUrl = saved;
      if (_isApAddress) {
        _apUrl = _client.baseUrl;
      } else if (_homeUrl.isEmpty) {
        _homeUrl = _client.baseUrl;
      }
    }
    _wifiSsid = prefs.getString(_prefsSsidKey) ?? '';
    _wifiPassword = prefs.getString(_prefsPasswordKey) ?? '';
    _wifiConfigured = prefs.getBool(_prefsWifiConfiguredKey) ?? false;
    _autoJoin = prefs.getBool(_prefsAutoJoinKey) ?? true;
    await connect(automatic: true);
  }

  Future<void> setBaseUrl(String url) async {
    _client.baseUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsUrlKey, _client.baseUrl);
    if (_isApAddress) {
      _apUrl = _client.baseUrl;
    } else {
      _homeUrl = _client.baseUrl;
      await prefs.setString(_prefsHomeUrlKey, _homeUrl);
    }
    await connect();
  }

  Future<void> setHomeUrl(String url) async {
    final trimmed = url.trim();
    _homeUrl = trimmed.isEmpty ? '' : DpvClient.normalizeBaseUrl(trimmed);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsHomeUrlKey, _homeUrl);
    await connect();
  }

  Future<void> _rememberHomeAddress(DpvStatus status) async {
    final ip = status.staIp.trim();
    final parts = ip.split('.');
    if (parts.length != 4 ||
        parts.any((p) => int.tryParse(p) == null ||
            int.parse(p) < 0 || int.parse(p) > 255) ||
        ip == '0.0.0.0' || ip == '4.3.2.1' || ip == '192.168.4.1') {
      return;
    }
    final url = DpvClient.normalizeBaseUrl(ip);
    if (url == _homeUrl) return;
    _homeUrl = url;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsHomeUrlKey, url);
    _notify();
  }

  Future<void> setWifi({required String ssid, required String password, required bool autoJoin}) async {
    _wifiSsid = ssid.trim();
    _wifiPassword = password;
    _autoJoin = autoJoin;
    _wifiConfigured = _wifiSsid.isNotEmpty;
    _wifiSetupRequested = false;
    _joinTriedThisOutage = false;
    _nextAutoJoinScan = null;
    _autoJoinScanError = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_prefsSsidKey, _wifiSsid);
    await prefs.setString(_prefsPasswordKey, _wifiPassword);
    await prefs.setBool(_prefsAutoJoinKey, _autoJoin);
    await prefs.setBool(_prefsWifiConfiguredKey, _wifiConfigured);
    await connect();
  }

  bool get _isApAddress {
    final host = Uri.tryParse(_client.baseUrl)?.host;
    return host == '4.3.2.1' || host == '192.168.4.1';
  }

  /// Joins the device's own WiFi from within the app (Android 10+).
  Future<bool> _joinWifi() async {
    if (defaultTargetPlatform != TargetPlatform.android) return false;
    try {
      _log('Joining WiFi "$_wifiSsid" '
          '(${_wifiPassword.isEmpty ? 'open' : 'with password'})');
      final ok = await _networkChannel.invokeMethod<bool>('joinWifi', {
        'ssid': _wifiSsid,
        'password': _wifiPassword,
      }).timeout(const Duration(seconds: 50));
      _log('Join WiFi "$_wifiSsid": ${ok == true ? 'connected' : 'failed'}');
      return ok ?? false;
    } catch (e) {
      _log('Join WiFi "$_wifiSsid" error: $e');
      return false;
    }
  }

  /// Routes all traffic through WiFi although the DPV network has no internet.
  Future<void> _bindWifi() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _networkChannel
          .invokeMethod<bool>('bindWifi')
          .timeout(const Duration(seconds: 4));
    } catch (_) {
      // Not fatal: the default route may already be the DPV WiFi.
    }
  }

  Future<void> _releaseWifi() async {
    if (defaultTargetPlatform != TargetPlatform.android) return;
    try {
      await _networkChannel.invokeMethod<void>('releaseWifi');
    } on PlatformException {
      // The default route may still be usable.
    } on MissingPluginException {
      // Non-Android tests and older platform implementations.
    }
  }

  /// Automatic attempts only ask Android to join a network visible in a scan.
  /// Manual attempts may still try networks that a scan cannot discover.
  Future<void> connect({bool join = true, bool automatic = false}) async {
    if (_updatingFirmware) return;
    final attempt = ++_connectionAttempt;
    _timer?.cancel();
    _phase = ConnectionPhase.connecting;
    _version = null;
    _lastError = null;
    _missedPolls = 0;
    _drivesMotor = false;
    _notify();

    if (_homeUrl.isNotEmpty) {
      await _releaseWifi();
      _client.baseUrl = _homeUrl;
      try {
        _status = await _client.getStatus();
        _phase = ConnectionPhase.connected;
        _joinTriedThisOutage = false;
        _notify();
        _liveSeq = 0;
        _live.clear();
        _pushLive(_status);
        unawaited(_rememberHomeAddress(_status));
        unawaited(_loadDeviceInfo());
        _schedule();
        return;
      } on DpvApiException catch (e) {
        _log('Heimnetz ${_client.baseUrl} nicht erreichbar: ${e.message}');
      }
    }
    _client.baseUrl = _apUrl;
    await _bindWifi();
    try {
      _status = await _client.getStatus();
      _phase = ConnectionPhase.connected;
      _joinTriedThisOutage = false;
      _notify();
      _liveSeq = 0;
      _live.clear();
      _pushLive(_status);
      unawaited(_rememberHomeAddress(_status));
      unawaited(_loadDeviceInfo());
    } on DpvApiException catch (e) {
      _lastError = () => e.message;
      _log('Device ${_client.baseUrl} not reachable: ${e.message}');
      var recovered = false;
      if (join && _autoJoin && _isApAddress) {
        if (!_wifiConfigured) {
          _joinTriedThisOutage = true;
          _wifiSetupRequested = true;
          _wifiSetupHint = null;
        } else {
          if (automatic && defaultTargetPlatform == TargetPlatform.android) {
            final ssid = _wifiSsid;
            final nextScan = _nextAutoJoinScan;
            if (nextScan != null && DateTime.now().isBefore(nextScan)) {
              _lastError = _autoJoinScanError;
              _phase = ConnectionPhase.disconnected;
              _notify();
              _schedule();
              return;
            }
            final networks = await scanWifi();
            if (_disposed ||
                attempt != _connectionAttempt ||
                _wifiSsid != ssid ||
                !_autoJoin) {
              return;
            }
            if (networks == null || !networks.any((n) => n.ssid == ssid)) {
              _lastError = networks == null
                  ? () => l10n.scanUnavailable
                  : () => l10n.wifiNotFound(ssid);
              _autoJoinScanError = _lastError;
              _nextAutoJoinScan = DateTime.now().add(const Duration(seconds: 30));
              _phase = ConnectionPhase.disconnected;
              _notify();
              _schedule();
              return;
            }
          }
          _nextAutoJoinScan = null;
          _autoJoinScanError = null;
          _joinTriedThisOutage = true;
          _joining = true;
          _notify();
          final joined = await _joinWifi();
          _joining = false;
          if (joined) {
            try {
              _status = await _client.getStatus();
              recovered = true;
            } on DpvApiException catch (e2) {
              _lastError = () => e2.message;
            }
          } else {
            final ssid = _wifiSsid;
            _lastError = () => l10n.wifiJoinFailed(ssid);
            _wifiSetupHint = l10n.wifiJoinHint(ssid);
            _wifiSetupRequested = true;
          }
        }
      }
      if (recovered) {
        _log('Connected to ${_client.baseUrl} after joining WiFi');
        _lastError = null;
        _phase = ConnectionPhase.connected;
        _joinTriedThisOutage = false;
        _notify();
        _liveSeq = 0;
        _live.clear();
        _pushLive(_status);
        unawaited(_rememberHomeAddress(_status));
        unawaited(_loadDeviceInfo());
      } else {
        _phase = ConnectionPhase.disconnected;
        _notify();
      }
    }
    _schedule();
  }

  Future<void> _loadDeviceInfo() async {
    final address = baseUrl;
    try {
      final settings = await _client.getSettings();
      if (!isConnected || baseUrl != address) return;
      _settings = settings;
      final version = await _client.getVersion();
      if (!isConnected || baseUrl != address) return;
      _version = version;
      _notify();
      final history = await _client.getData(count: 120);
      if (isConnected &&
          baseUrl == address &&
          _live.length <= 1 &&
          history.isNotEmpty) {
        _live
          ..clear()
          ..addAll(history);
        _pushLive(_status);
        _notify();
      }
    } on DpvApiException catch (e) {
      _lastError = () => e.message;
      _notify();
    }
  }

  void _schedule() {
    _timer?.cancel();
    if (_disposed || _paused || _updatingFirmware) return;
    _timer = Timer(isConnected ? _pollInterval : _retryInterval, _tick);
  }

  Future<void> _tick() async {
    if (_disposed || _paused || _updatingFirmware) return;
    if (_polling || _joining) {
      _schedule();
      return;
    }
    _polling = true;
    try {
      if (isConnected) {
        await _pollStatus();
      } else {
        // One automatic WiFi re-join per outage; afterwards plain retries only.
        await connect(join: !_joinTriedThisOutage, automatic: true);
        return;
      }
    } finally {
      _polling = false;
    }
    _schedule();
  }

  /// Sent with the polls on purpose: when they end (app in the background,
  /// connection lost), the device stops the motor.
  Future<void> _keepMotorAlive() async {
    final version = _version?.version;
    if (version != null && !FirmwareUpdateService.needsMotorKeepAlive(version)) {
      return;
    }
    try {
      if (!await _client.keepMotorAlive(timeout: _drivingTimeout)) {
        _drivesMotor = false;
      }
    } on DpvApiException catch (e) {
      _log('Motor keepalive failed: ${e.message}');
    }
  }

  Future<void> _pollStatus() async {
    if (_drivesMotor) await _keepMotorAlive();
    try {
      _status = _drivesMotor
          ? await _client.getStatus(timeout: _drivingTimeout)
          : await _client.getStatus();
      unawaited(_rememberHomeAddress(_status));
      _missedPolls = 0;
      _lastError = null;
      _pushLive(_status);
      _notify();
    } on DpvApiException catch (e) {
      _missedPolls++;
      if (_missedPolls >= _maxMissedPolls) {
        _lastError = () => e.message;
        _phase = ConnectionPhase.disconnected;
        _notify();
      }
    }
  }

  void _pushLive(DpvStatus s) {
    _liveSeq += 1000;
    _live.addLast(DpvDataPoint(
      timestampMs: s.uptimeMs != 0 ? s.uptimeMs : _liveSeq,
      tempMotor: s.motorTemperature,
      tempMosfet: s.mosfetTemperature,
      batteryVoltage: s.batteryVoltage,
      current: s.inputCurrent,
      motorCurrent: s.motorCurrent,
      erpm: s.erpm,
      dutyCycle: s.dutyCycle,
      temperature: s.temperature,
      humidity: s.humidity,
      batteryLevel: s.batteryLevel,
      leakFront: s.waterFront,
      leakBack: s.waterBack,
      ledBrightness: s.lampLevel,
      totalUptimeSeconds: s.totalUptimeSeconds,
    ));
    while (_live.length > liveBufferSize) {
      _live.removeFirst();
    }
  }

  /// Stops polling while the app is in the background.
  void setPaused(bool paused) {
    if (_paused == paused) return;
    _paused = paused;
    if (paused) {
      _timer?.cancel();
    } else {
      _timer = Timer(const Duration(milliseconds: 100), _tick);
    }
  }

  /// Runs a device command and refreshes the status afterwards.
  /// Returns an error text, or null on success.
  Future<String?> run(Future<void> Function() command) async {
    if (_updatingFirmware) return l10n.firmwareUpdateRunning;
    try {
      await command();
      try {
        _status = await _client.getStatus();
        _notify();
      } on DpvApiException {
        // The next poll will report a lost connection.
      }
      return null;
    } on DpvApiException catch (e) {
      return e.message;
    }
  }

  Future<String?> setMotorSpeed(int percent) {
    _drivesMotor = true;
    return run(() => _client.setMotorSpeed(percent));
  }

  Future<String?> stepMotor({required bool up}) {
    _drivesMotor = true;
    return run(() => _client.stepMotor(up: up));
  }

  Future<String?> stopMotor() {
    // Without keepalive the device stops the motor even if this request fails.
    _drivesMotor = false;
    return run(_client.stopMotor);
  }

  Future<String?> setLampLevel(int level) =>
      run(() => _client.setLampLevel(level));

  Future<String?> setBeeper(bool enabled) async {
    final err = await run(() => _client.setBeeper(enabled));
    if (err == null) _settings?['beeperEnabled'] = enabled;
    return err;
  }

  Future<String?> resetLeakAlarm({bool front = true, bool back = true}) =>
      run(() => _client.resetLeakAlarm(front: front, back: back));

  Future<String?> saveSettings(DpvSettings settings) async {
    final err = await run(() => _client.saveSettings(settings));
    if (err == null) {
      _settings = settings;
      _notify();
    }
    return err;
  }

  Future<String?> restoreDefaultSettings() async {
    final err = await run(_client.restoreDefaultSettings);
    if (err == null) {
      try {
        _settings = await _client.getSettings();
        _notify();
      } on DpvApiException catch (e) {
        return e.message;
      }
    }
    return err;
  }

  /// The device restarts; wait for it to come back.
  Future<String?> reboot() async {
    if (_updatingFirmware) return l10n.firmwareUpdateRunning;
    try {
      await _client.reboot();
    } on DpvApiException catch (e) {
      return e.message;
    }
    _phase = ConnectionPhase.disconnected;
    _notify();
    return null;
  }

  Future<void> updateFirmware(
    String url, {
    required String expectedBaseUrl,
    required String expectedVersion,
  }) async {
    if (!isConnected ||
        baseUrl != expectedBaseUrl ||
        _version?.version != expectedVersion) {
      throw DpvApiException(l10n.connectionChanged);
    }
    if (_status.motorOn) {
      throw DpvApiException(l10n.motorRunningStopFirst);
    }
    _updatingFirmware = true;
    _timer?.cancel();
    _notify();
    try {
      await _client.updateFirmware(url, expectedBaseUrl: expectedBaseUrl);
      _version = null;
      _phase = ConnectionPhase.disconnected;
    } on DpvApiException catch (e) {
      // Without an HTTP reply the controller may have restarted (with the new
      // or the previous firmware), so reconnect and read its version again.
      if (e.statusCode == null) {
        _version = null;
        _phase = ConnectionPhase.disconnected;
      }
      rethrow;
    } finally {
      _updatingFirmware = false;
      _notify();
      _schedule();
    }
  }

  void _notify() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _timer?.cancel();
    _client.close();
    super.dispose();
  }
}
