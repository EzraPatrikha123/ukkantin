import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import 'auth_service.dart';

/// A wrapper class for making HTTP requests to the API with better error handling
class ApiClient {
  static final ApiClient _instance = ApiClient._internal();
  factory ApiClient() => _instance;
  ApiClient._internal();

  final AuthService _authService = AuthService();

  /// Log API requests and responses for debugging
  void _log(String message) {
    if (kDebugMode) {
      print('[ApiClient] $message');
    }
  }

  /// Get token from AuthService
  Future<String?> _getToken() async {
    return await _authService.getToken();
  }

  /// Parse response and return standardized result
  Map<String, dynamic> _parseResponse(http.Response response) {
    _log('Response Status: ${response.statusCode}');
    _log('Response Body: ${response.body}');
    
    try {
      final data = jsonDecode(response.body);
      
      if (response.statusCode >= 200 && response.statusCode < 300) {
        return {
          'success': true,
          'data': data['data'] ?? data,
          'message': data['message'] ?? 'Success',
          'statusCode': response.statusCode,
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? data['error'] ?? 'Request failed',
          'errors': data['errors'],
          'statusCode': response.statusCode,
        };
      }
    } catch (e) {
      return {
        'success': false,
        'message': 'Failed to parse response: ${response.body}',
        'statusCode': response.statusCode,
      };
    }
  }

  /// Handle exceptions and return standardized error
  Map<String, dynamic> _handleError(dynamic error) {
    _log('Error: $error');
    
    if (error is SocketException) {
      return {
        'success': false,
        'message': 'Tidak dapat terhubung ke server. Periksa koneksi internet Anda.',
      };
    } else if (error is FormatException) {
      return {
        'success': false,
        'message': 'Format response tidak valid dari server.',
      };
    } else if (error is HttpException) {
      return {
        'success': false,
        'message': 'HTTP Error: ${error.message}',
      };
    }
    
    return {
      'success': false,
      'message': 'Error: ${error.toString()}',
    };
  }

  /// GET request
  Future<Map<String, dynamic>> get(
    String url, {
    Map<String, String>? queryParams,
    bool requiresAuth = true,
  }) async {
    try {
      final token = requiresAuth ? await _getToken() : null;
      final uri = queryParams != null 
          ? Uri.parse(url).replace(queryParameters: queryParams)
          : Uri.parse(url);
      
      _log('GET: $uri');
      
      final response = await http.get(
        uri,
        headers: ApiConfig.headers(token: token),
      );
      
      return _parseResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// POST request with JSON body
  Future<Map<String, dynamic>> post(
    String url, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final token = requiresAuth ? await _getToken() : null;
      
      _log('POST: $url');
      _log('Body: ${jsonEncode(body)}');
      
      final response = await http.post(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
        body: body != null ? jsonEncode(body) : null,
      );
      
      return _parseResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// POST request with form-urlencoded body (some APIs prefer this)
  Future<Map<String, dynamic>> postForm(
    String url, {
    Map<String, String>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final token = requiresAuth ? await _getToken() : null;
      
      _log('POST FORM: $url');
      _log('Body: $body');
      
      final response = await http.post(
        Uri.parse(url),
        headers: ApiConfig.formHeaders(token: token),
        body: body,
      );
      
      return _parseResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// PUT request with JSON body
  Future<Map<String, dynamic>> put(
    String url, {
    Map<String, dynamic>? body,
    bool requiresAuth = true,
  }) async {
    try {
      final token = requiresAuth ? await _getToken() : null;
      
      _log('PUT: $url');
      _log('Body: ${jsonEncode(body)}');
      
      final response = await http.put(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
        body: body != null ? jsonEncode(body) : null,
      );
      
      return _parseResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// DELETE request
  Future<Map<String, dynamic>> delete(
    String url, {
    bool requiresAuth = true,
  }) async {
    try {
      final token = requiresAuth ? await _getToken() : null;
      
      _log('DELETE: $url');
      
      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );
      
      return _parseResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Multipart POST request for file uploads
  Future<Map<String, dynamic>> uploadFile(
    String url, {
    required String fileField,
    required String filePath,
    Map<String, String>? fields,
    bool requiresAuth = true,
  }) async {
    try {
      final token = requiresAuth ? await _getToken() : null;
      
      _log('UPLOAD: $url');
      _log('File: $filePath');
      
      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll(ApiConfig.multipartHeaders(token: token));
      
      if (fields != null) {
        request.fields.addAll(fields);
      }
      
      request.files.add(await http.MultipartFile.fromPath(fileField, filePath));
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      return _parseResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }

  /// Multipart PUT request for file uploads with update
  Future<Map<String, dynamic>> uploadFileWithPut(
    String url, {
    required String fileField,
    required String filePath,
    Map<String, String>? fields,
    bool requiresAuth = true,
  }) async {
    try {
      final token = requiresAuth ? await _getToken() : null;
      
      _log('UPLOAD PUT: $url');
      _log('File: $filePath');
      
      // Some APIs don't support PUT with multipart, use POST with _method field
      final request = http.MultipartRequest('POST', Uri.parse(url));
      request.headers.addAll(ApiConfig.multipartHeaders(token: token));
      
      request.fields['_method'] = 'PUT'; // Laravel-style method spoofing
      
      if (fields != null) {
        request.fields.addAll(fields);
      }
      
      request.files.add(await http.MultipartFile.fromPath(fileField, filePath));
      
      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);
      
      return _parseResponse(response);
    } catch (e) {
      return _handleError(e);
    }
  }
}
