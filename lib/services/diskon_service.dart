import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/diskon_model.dart';
import 'auth_service.dart';

class DiskonService {
  final AuthService _authService = AuthService();

  void _log(String message) {
    if (kDebugMode) {
      print('[DiskonService] $message');
    }
  }

  Future<Map<String, dynamic>> getAllDiskon() async {
    try {
      final token = await _authService.getToken();
      _log('GET: ${ApiConfig.diskon}');
      
      final response = await http.get(
        Uri.parse(ApiConfig.diskon),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final diskonData = data['data'] ?? data;
        if (diskonData is List) {
          final List<DiskonModel> diskonList = diskonData
              .map((diskon) => DiskonModel.fromJson(diskon))
              .toList();
          return {'success': true, 'data': diskonList};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data diskon'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> getDiskonById(int id) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.diskon}/$id';
      _log('GET: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final diskonData = data['data'] ?? data;
        final diskon = DiskonModel.fromJson(diskonData);
        return {'success': true, 'data': diskon};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data diskon'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> createDiskon(DiskonModel diskon) async {
    try {
      final token = await _authService.getToken();
      _log('POST: ${ApiConfig.diskon}');
      _log('Data: ${jsonEncode(diskon.toJson())}');
      
      final response = await http.post(
        Uri.parse(ApiConfig.diskon),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode(diskon.toJson()),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'Diskon berhasil ditambahkan', 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menambahkan diskon',
          'errors': data['errors'],
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> updateDiskon(int id, DiskonModel diskon) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.diskon}/$id';
      _log('PUT: $url');
      _log('Data: ${jsonEncode(diskon.toJson())}');
      
      final response = await http.put(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode(diskon.toJson()),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Diskon berhasil diupdate'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengupdate diskon',
          'errors': data['errors'],
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> deleteDiskon(int id) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.diskon}/$id';
      _log('DELETE: $url');
      
      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Diskon berhasil dihapus'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menghapus diskon'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> getActiveDiskon() async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.diskon}/active';
      _log('GET: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      if (response.statusCode == 404) {
        return await getAllDiskon();
      }

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final diskonData = data['data'] ?? data;
        if (diskonData is List) {
          final List<DiskonModel> diskonList = diskonData
              .map((diskon) => DiskonModel.fromJson(diskon))
              .toList();
          return {'success': true, 'data': diskonList};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data diskon aktif'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}
