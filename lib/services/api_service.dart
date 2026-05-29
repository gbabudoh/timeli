import 'package:dio/dio.dart';

class ApiService {
  static final ApiService _instance = ApiService._internal();
  factory ApiService() => _instance;
  ApiService._internal();

  late Dio _dio;
  String _baseUrl = 'http://localhost:3000/api'; // Default for development

  bool get isInitialized => true; // Always initialized after constructor

  /// Initialize the API service
  void initialize({String? baseUrl}) {
    _baseUrl = baseUrl ?? _baseUrl;
    
    _dio = Dio(BaseOptions(
      baseUrl: _baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 10),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
    ));

    // Add interceptors for logging and error handling
    _dio.interceptors.add(LogInterceptor(
      requestBody: true,
      responseBody: true,
      logPrint: (obj) => print(obj),
    ));

    _dio.interceptors.add(InterceptorsWrapper(
      onError: (error, handler) {
        _handleError(error);
        handler.next(error);
      },
    ));
  }

  /// Handle API errors
  void _handleError(DioException error) {
    switch (error.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        print('API Timeout: ${error.message}');
        break;
      case DioExceptionType.badResponse:
        print('API Bad Response: ${error.response?.statusCode} - ${error.response?.data}');
        break;
      case DioExceptionType.cancel:
        print('API Request Cancelled');
        break;
      case DioExceptionType.connectionError:
        print('API Connection Error: ${error.message}');
        break;
      case DioExceptionType.unknown:
        print('API Unknown Error: ${error.message}');
        break;
      default:
        print('API Error: ${error.message}');
    }
  }

  // Authentication endpoints
  Future<Map<String, dynamic>?> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post('/auth/login', data: {
        'email': email,
        'password': password,
      });
      return response.data;
    } catch (e) {
      print('Login error: $e');
      return null;
    }
  }

  Future<Map<String, dynamic>?> register({
    required String name,
    required String email,
    required String password,
    String? timeZone,
  }) async {
    try {
      final response = await _dio.post('/auth/register', data: {
        'name': name,
        'email': email,
        'password': password,
        'timeZone': timeZone,
      });
      return response.data;
    } catch (e) {
      print('Register error: $e');
      return null;
    }
  }

  // Pulse endpoints
  Future<Map<String, dynamic>?> getPulseData(String timeZone) async {
    try {
      final response = await _dio.get('/pulse/$timeZone');
      return response.data;
    } catch (e) {
      print('Get pulse data error: $e');
      return null;
    }
  }

  Future<List<Map<String, dynamic>>?> searchCities(String query) async {
    try {
      final response = await _dio.get('/pulse/search', queryParameters: {
        'q': query,
      });
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Search cities error: $e');
      return null;
    }
  }

  // Golden Window endpoints
  Future<Map<String, dynamic>?> findGoldenWindow({
    required List<String> timeZones,
    required Map<String, dynamic> preferences,
  }) async {
    try {
      final response = await _dio.post('/schedule/find-window', data: {
        'timeZones': timeZones,
        'preferences': preferences,
      });
      return response.data;
    } catch (e) {
      print('Find golden window error: $e');
      return null;
    }
  }

  Future<bool> saveSchedulingGroup({
    required String name,
    required List<String> timeZones,
    required Map<String, dynamic> preferences,
  }) async {
    try {
      await _dio.post('/schedule/groups', data: {
        'name': name,
        'timeZones': timeZones,
        'preferences': preferences,
      });
      return true;
    } catch (e) {
      print('Save scheduling group error: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>?> getSchedulingGroups() async {
    try {
      final response = await _dio.get('/schedule/groups');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Get scheduling groups error: $e');
      return null;
    }
  }

  // Travel endpoints
  Future<Map<String, dynamic>?> getJetLagTips({
    required String fromTimeZone,
    required String toTimeZone,
    required DateTime departureTime,
  }) async {
    try {
      final response = await _dio.post('/travel/jet-lag-tips', data: {
        'fromTimeZone': fromTimeZone,
        'toTimeZone': toTimeZone,
        'departureTime': departureTime.toIso8601String(),
      });
      return response.data;
    } catch (e) {
      print('Get jet lag tips error: $e');
      return null;
    }
  }

  Future<bool> saveTrip({
    required String name,
    required String fromTimeZone,
    required String toTimeZone,
    required DateTime departureTime,
    DateTime? returnTime,
  }) async {
    try {
      await _dio.post('/travel/trips', data: {
        'name': name,
        'fromTimeZone': fromTimeZone,
        'toTimeZone': toTimeZone,
        'departureTime': departureTime.toIso8601String(),
        'returnTime': returnTime?.toIso8601String(),
      });
      return true;
    } catch (e) {
      print('Save trip error: $e');
      return false;
    }
  }

  Future<List<Map<String, dynamic>>?> getTrips() async {
    try {
      final response = await _dio.get('/travel/trips');
      return List<Map<String, dynamic>>.from(response.data);
    } catch (e) {
      print('Get trips error: $e');
      return null;
    }
  }

  // Utility methods
  Future<bool> checkConnection() async {
    try {
      await _dio.get('/health');
      return true;
    } catch (e) {
      return false;
    }
  }

  void setAuthToken(String token) {
    _dio.options.headers['Authorization'] = 'Bearer $token';
  }

  void clearAuthToken() {
    _dio.options.headers.remove('Authorization');
  }
}