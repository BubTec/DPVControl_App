import 'package:dio/dio.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/system_status.dart';
import '../models/data_point.dart';
import '../models/device_settings.dart';

class ApiService {
  static const String _baseUrlKey = 'api_base_url';
  static const String _defaultBaseUrl = 'http://192.168.4.1/';
  
  late Dio _dio;
  String _baseUrl = _defaultBaseUrl;

  ApiService() {
    _initDio();
    _loadBaseUrl();
  }

  void _initDio() {
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 5),
      receiveTimeout: const Duration(seconds: 5),
      contentType: 'application/json',
    ));
    
    // Add logging interceptor for debug builds
    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ));
  }

  Future<void> _loadBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    _baseUrl = prefs.getString(_baseUrlKey) ?? _defaultBaseUrl;
    _dio.options.baseUrl = _baseUrl;
  }

  Future<void> updateBaseUrl(String newUrl) async {
    _baseUrl = newUrl;
    _dio.options.baseUrl = _baseUrl;
    
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_baseUrlKey, _baseUrl);
  }

  String get baseUrl => _baseUrl;

  // API methods
  Future<SystemStatus> getStatus() async {
    try {
      final response = await _dio.get('/api/status');
      return SystemStatus.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<List<DataPoint>> getData({int? count, String? range}) async {
    try {
      Map<String, dynamic>? queryParams;
      
      if (count != null || range != null) {
        queryParams = {};
        if (count != null) queryParams['count'] = count;
        if (range != null) queryParams['range'] = range;
      }
      
      final response = await _dio.get('/api/data', queryParameters: queryParams);
      
      if (response.data is List) {
        return (response.data as List)
            .map((item) => DataPoint.fromJson(item))
            .toList();
      }
      
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<List<DataPoint>> getTripLog() async {
    try {
      final response = await _dio.get('/api/trip-log');
      
      if (response.data is List) {
        return (response.data as List)
            .map((item) => DataPoint.fromJson(item))
            .toList();
      }
      
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<DeviceSettings> getSettings() async {
    try {
      final response = await _dio.get('/api/settings');
      return DeviceSettings.fromJson(response.data);
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateSettings(DeviceSettings settings) async {
    try {
      final response = await _dio.post('/api/settings', data: settings.toJson());
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> restoreDefaultSettings() async {
    try {
      final response = await _dio.post('/api/settings/restore');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> updateBeeper(bool enabled) async {
    try {
      final response = await _dio.post('/api/beeper', data: {'enabled': enabled});
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<List<Map<String, dynamic>>> getSessions() async {
    try {
      final response = await _dio.get('/api/sessions');
      
      if (response.data is List) {
        return (response.data as List).cast<Map<String, dynamic>>();
      }
      
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<List<DataPoint>> getSessionData(String session) async {
    try {
      final response = await _dio.get('/api/session-data', 
          queryParameters: {'session': session});
      
      if (response.data is List) {
        return (response.data as List)
            .map((item) => DataPoint.fromJson(item))
            .toList();
      }
      
      return [];
    } catch (e) {
      rethrow;
    }
  }

  Future<String> getSessionCsv(String session) async {
    try {
      final response = await _dio.get('/api/session-csv',
          queryParameters: {'session': session},
          options: Options(responseType: ResponseType.plain));
      
      return response.data.toString();
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> controlMotor({
    required bool enabled,
    String? action,
    int? speed,
  }) async {
    try {
      final Map<String, dynamic> data = {'enabled': enabled};
      if (action != null) data['action'] = action;
      if (speed != null) data['speed'] = speed;
      
      final response = await _dio.post('/api/motor', data: data);
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> controlLamp({required int level, required bool enabled}) async {
    try {
      final response = await _dio.post('/api/lamp', 
          data: {'level': level, 'enabled': enabled});
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getVersion() async {
    try {
      final response = await _dio.get('/api/version');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> deleteAllSessions() async {
    try {
      final response = await _dio.post('/api/delete-all-sessions');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> rebootSystem() async {
    try {
      final response = await _dio.post('/api/reboot');
      return response.data;
    } catch (e) {
      rethrow;
    }
  }
} 