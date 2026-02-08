import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/stan_model.dart';
import 'auth_service.dart';

class StanService {
  final AuthService _authService = AuthService();

  void _log(String message) {
    if (kDebugMode) {
      print('[StanService] $message');
    }
  }

  Future<Map<String, dynamic>> getAllStan() async {
    try {
      final token = await _authService.getToken();
      _log('GET: ${ApiConfig.stan}');
      
      final response = await http.get(
        Uri.parse(ApiConfig.stan),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final stanData = data['data'] ?? data;
        if (stanData is List) {
          final List<StanModel> stanList = stanData
              .map((stan) => StanModel.fromJson(stan))
              .toList();
          return {'success': true, 'data': stanList};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data stan'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> getStanById(int id) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.stan}/$id';
      _log('GET: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final stanData = data['data'] ?? data;
        final stan = StanModel.fromJson(stanData);
        return {'success': true, 'data': stan};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data stan'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> createStan(StanModel stan) async {
    try {
      final token = await _authService.getToken();
      _log('POST: ${ApiConfig.stan}');
      _log('Data: ${jsonEncode(stan.toJson())}');
      
      final response = await http.post(
        Uri.parse(ApiConfig.stan),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode(stan.toJson()),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'Stan berhasil ditambahkan', 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menambahkan stan',
          'errors': data['errors'],
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> updateStan(int id, StanModel stan) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.stan}/$id';
      _log('PUT: $url');
      _log('Data: ${jsonEncode(stan.toJson())}');
      
      final response = await http.put(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode(stan.toJson()),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Stan berhasil diupdate'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengupdate stan',
          'errors': data['errors'],
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> deleteStan(int id) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.stan}/$id';
      _log('DELETE: $url');
      
      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Stan berhasil dihapus'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menghapus stan'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}
