import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/user_model.dart';

class AuthService {
  static const String _tokenKey = 'auth_token';
  static const String _userKey = 'user_data';
  static const String _roleKey = 'user_role';

  void _log(String message) {
    if (kDebugMode) {
      print('[AuthService] $message');
    }
  }

  Future<Map<String, dynamic>> login(String username, String password) async {
    try {
      _log('Attempting login for: $username');
      _log('URL: ${ApiConfig.login}');
      
      final response = await http.post(
        Uri.parse(ApiConfig.login),
        headers: ApiConfig.headers(),
        body: jsonEncode({
          'username': username,
          'password': password,
        }),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        // Handle different response structures from UKK API
        String? token = data['token'] ?? data['access_token'] ?? data['data']?['token'];
        Map<String, dynamic>? userData = data['user'] ?? data['data']?['user'] ?? data['data'];
        
        if (token != null) {
          await saveToken(token);
          
          if (userData != null) {
            final user = UserModel.fromJson(userData);
            await saveUserData(user);
            return {'success': true, 'user': user, 'token': token};
          }
          
          return {'success': true, 'token': token};
        }
        
        return {
          'success': false,
          'message': data['message'] ?? 'Login gagal - token tidak ditemukan'
        };
      } else {
        return {
          'success': false,
          'message': data['message'] ?? data['error'] ?? 'Login gagal'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> register(Map<String, dynamic> data) async {
    try {
      _log('Attempting registration');
      _log('URL: ${ApiConfig.register}');
      _log('Data: $data');
      
      final response = await http.post(
        Uri.parse(ApiConfig.register),
        headers: ApiConfig.headers(),
        body: jsonEncode(data),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Registrasi berhasil',
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? responseData['error'] ?? 'Registrasi gagal',
          'errors': responseData['errors'],
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  /// Register with form data (alternative method if JSON doesn't work)
  Future<Map<String, dynamic>> registerForm(Map<String, String> data) async {
    try {
      _log('Attempting registration with form data');
      _log('URL: ${ApiConfig.register}');
      
      final response = await http.post(
        Uri.parse(ApiConfig.register),
        headers: ApiConfig.formHeaders(),
        body: data,
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final responseData = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          'success': true,
          'message': responseData['message'] ?? 'Registrasi berhasil',
          'data': responseData['data'],
        };
      } else {
        return {
          'success': false,
          'message': responseData['message'] ?? responseData['error'] ?? 'Registrasi gagal',
          'errors': responseData['errors'],
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = await getToken();
    
    if (token != null) {
      try {
        _log('Logging out');
        await http.post(
          Uri.parse(ApiConfig.logout),
          headers: ApiConfig.headers(token: token),
        );
      } catch (e) {
        _log('Logout error (ignored): $e');
      }
    }
    
    await prefs.remove(_tokenKey);
    await prefs.remove(_userKey);
    await prefs.remove(_roleKey);
  }

  Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_tokenKey, token);
    _log('Token saved');
  }

  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_tokenKey);
  }

  Future<void> saveUserData(UserModel user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userKey, jsonEncode(user.toJson()));
    await prefs.setString(_roleKey, user.role);
    _log('User data saved: ${user.role}');
  }

  Future<UserModel?> getUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final userData = prefs.getString(_userKey);
    if (userData != null) {
      return UserModel.fromJson(jsonDecode(userData));
    }
    return null;
  }

  Future<String?> getRole() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_roleKey);
  }

  Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }
}
