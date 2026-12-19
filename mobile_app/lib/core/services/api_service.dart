import 'dart:convert';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/api_constants.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final bool isNetworkError;

  const ApiException(
    this.message, {
    this.statusCode,
    this.isNetworkError = false,
  });
}

class ApiService {
  static const String _tokenKey = 'auth_jwt_token_v1';
  static const String _userKey = 'auth_user_profile_v1';

  static String? _sessionToken;
  static Map<String, dynamic>? _sessionUser;

  final Dio _dio;

  ApiService({Dio? dio})
    : _dio =
          dio ??
          Dio(
            BaseOptions(
              baseUrl: ApiConstants.backendBaseUrl,
              connectTimeout: const Duration(seconds: 5),
              receiveTimeout: const Duration(seconds: 6),
              headers: {'Content-Type': 'application/json'},
            ),
          ) {
    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await getToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  Future<String?> getToken() async {
    if (_sessionToken != null && _sessionToken!.isNotEmpty) {
      return _sessionToken;
    }
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<Map<String, dynamic>?> getSavedUser() async {
    if (_sessionUser != null) {
      return Map<String, dynamic>.from(_sessionUser!);
    }
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_userKey);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  Future<String?> getSavedUserId() async {
    final user = await getSavedUser();
    return user?['id'] as String?;
  }

  Future<bool> hasAuthenticatedSession() async {
    final token = await getToken();
    final userId = await getSavedUserId();
    return token != null &&
        token.isNotEmpty &&
        userId != null &&
        userId.isNotEmpty;
  }

  Future<void> saveSession({
    required String token,
    required Map<String, dynamic> user,
    bool persist = true,
  }) async {
    _sessionToken = token;
    _sessionUser = Map<String, dynamic>.from(user);
    final prefs = await SharedPreferences.getInstance();
    if (persist) {
      await prefs.setString(_tokenKey, token);
      await prefs.setString(_userKey, jsonEncode(user));
    } else {
      await prefs.remove(_tokenKey);
      await prefs.remove(_userKey);
    }
  }

  Future<void> saveLocalUser(Map<String, dynamic> user) async {
    _sessionUser = Map<String, dynamic>.from(user);
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(_tokenKey)) {
      await prefs.setString(_userKey, jsonEncode(user));
    }
  }

  Future<void> clearSession() async {
    _sessionToken = null;
    _sessionUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
  }

  ApiException _mapDioError(DioException e, {String? endpointPath}) {
    final isNetwork =
        e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout ||
        e.type == DioExceptionType.connectionError;
    final fullUrl = endpointPath != null
        ? '${_dio.options.baseUrl}$endpointPath'
        : e.requestOptions.uri.toString();
    final data = e.response?.data;
    final serverMessage = data is Map<String, dynamic>
        ? (data['error'] as String?)
        : null;
    debugPrint(
      '[ApiService] Request failed ($fullUrl) '
      'status=${e.response?.statusCode} networkError=$isNetwork '
      'error=${serverMessage ?? e.message}',
    );
    final friendlyMessage = isNetwork
        ? 'Cannot reach server at ${ApiConstants.backendBaseUrl}. Check that Flask is running.'
        : (serverMessage ?? e.message ?? 'Request failed.');
    return ApiException(
      friendlyMessage,
      statusCode: e.response?.statusCode,
      isNetworkError: isNetwork,
    );
  }

  // --- Auth & Profile ---

  Future<Map<String, dynamic>> register({
    required String fullName,
    required String email,
    required String password,
  }) async {
    const endpoint = '/auth/register';
    debugPrint('[ApiService] POST ${_dio.options.baseUrl}$endpoint');
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        endpoint,
        data: {
          'full_name': fullName,
          'email': email,
          'password': password,
        },
      );
      debugPrint(
        '[ApiService] POST ${_dio.options.baseUrl}$endpoint -> ${response.statusCode}',
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw _mapDioError(e, endpointPath: endpoint);
    }
  }

  Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    const endpoint = '/auth/login';
    debugPrint('[ApiService] POST ${_dio.options.baseUrl}$endpoint');
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        endpoint,
        data: {'email': email, 'password': password},
      );
      debugPrint(
        '[ApiService] POST ${_dio.options.baseUrl}$endpoint -> ${response.statusCode}',
      );
      return response.data ?? <String, dynamic>{};
    } on DioException catch (e) {
      throw _mapDioError(e, endpointPath: endpoint);
    }
  }

  Future<Map<String, dynamic>?> updateProfile({
    required String userId,
    required String fullName,
    String? fullNameUr,
    required String email,
    required String location,
    String? locationUr,
    required List<String> primaryCrops,
  }) async {
    const String endpointPrefix = '/auth/profile/';
    final endpoint = '$endpointPrefix$userId';
    debugPrint('[ApiService] PUT ${_dio.options.baseUrl}$endpoint');
    try {
      final response = await _dio.put<Map<String, dynamic>>(
        endpoint,
        data: {
          'full_name': fullName,
          'full_name_ur': ?fullNameUr,
          'email': email,
          'location': location,
          'location_ur': ?locationUr,
          'primary_crops': primaryCrops,
        },
      );
      debugPrint(
        '[ApiService] PUT ${_dio.options.baseUrl}$endpoint -> ${response.statusCode}',
      );
      return response.data?['user'] as Map<String, dynamic>?;
    } catch (e) {
      debugPrint('[ApiService] PUT ${_dio.options.baseUrl}$endpoint failed: $e');
      return null;
    }
  }

  // --- Scans ---

  Future<List<Map<String, dynamic>>?> fetchScans({
    required String userId,
    String? crop,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/scans',
        queryParameters: {
          'user_id': userId,
          if (crop != null && crop.isNotEmpty) 'crop': crop,
        },
      );
      final list = response.data?['scans'] as List<dynamic>?;
      return list?.cast<Map<String, dynamic>>();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createScan({
    required String userId,
    required String cropType,
    required String predictedDisease,
    required int confidenceScore,
    required bool isHealthy,
    required List<String> tags,
    required String dateLabel,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/scans',
        data: {
          'user_id': userId,
          'crop_type': cropType,
          'predicted_disease': predictedDisease,
          'confidence_score': confidenceScore,
          'risk_level': isHealthy ? 'LOW' : 'MODERATE',
          'is_healthy': isHealthy,
          'tags': tags,
          'date_label': dateLabel,
        },
      );
      return response.data?['scan'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  // --- Farm Notes ---

  Future<List<Map<String, dynamic>>?> fetchNotes({
    required String userId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/notes',
        queryParameters: {'user_id': userId},
      );
      final list = response.data?['notes'] as List<dynamic>?;
      return list?.cast<Map<String, dynamic>>();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createNote({
    required String userId,
    required String title,
    required String section,
    required String body,
    required List<String> tags,
    required bool hasPhoto,
    required String date,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/notes',
        data: {
          'user_id': userId,
          'title': title,
          'section': section,
          'body': body,
          'tags': tags,
          'has_photo': hasPhoto,
          'date': date,
        },
      );
      return response.data?['note'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  Future<void> updateNote({
    required String noteId,
    required String title,
    required String section,
    required String body,
    required List<String> tags,
    required bool hasPhoto,
  }) async {
    try {
      await _dio.put<Map<String, dynamic>>(
        '/notes/$noteId',
        data: {
          'title': title,
          'section': section,
          'body': body,
          'tags': tags,
          'has_photo': hasPhoto,
        },
      );
    } catch (_) {
      // Offline fallback keeps local edit
    }
  }

  Future<void> deleteNote(String noteId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/notes/$noteId');
    } catch (_) {
      // Offline fallback keeps local delete
    }
  }

  // --- Reminders ---

  Future<List<Map<String, dynamic>>?> fetchReminders({
    required String userId,
  }) async {
    try {
      final response = await _dio.get<Map<String, dynamic>>(
        '/reminders',
        queryParameters: {'user_id': userId},
      );
      final list = response.data?['reminders'] as List<dynamic>?;
      return list?.cast<Map<String, dynamic>>();
    } catch (_) {
      return null;
    }
  }

  Future<Map<String, dynamic>?> createReminder({
    required String userId,
    required String title,
    required String subtitle,
    required String time,
    required String dayGroup,
    required String taskType,
  }) async {
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        '/reminders',
        data: {
          'user_id': userId,
          'title': title,
          'subtitle': subtitle,
          'time': time,
          'day_group': dayGroup,
          'task_type': taskType,
        },
      );
      return response.data?['reminder'] as Map<String, dynamic>?;
    } catch (_) {
      return null;
    }
  }

  Future<void> toggleReminder({
    required String reminderId,
    required bool isCompleted,
  }) async {
    try {
      await _dio.patch<Map<String, dynamic>>(
        '/reminders/$reminderId/toggle',
        data: {'is_completed': isCompleted},
      );
    } catch (_) {
      // Offline fallback keeps local toggle
    }
  }

  Future<void> deleteReminder(String reminderId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('/reminders/$reminderId');
    } catch (_) {
      // Offline fallback keeps local delete
    }
  }
}
