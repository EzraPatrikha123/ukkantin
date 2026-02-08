import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/siswa_model.dart';
import 'auth_service.dart';

class SiswaService {
  final AuthService _authService = AuthService();

  void _log(String message) {
    if (kDebugMode) {
      print('[SiswaService] $message');
    }
  }

  Future<Map<String, dynamic>> getAllSiswa() async {
    try {
      final token = await _authService.getToken();
      _log('GET: ${ApiConfig.siswa}');
      
      final response = await http.get(
        Uri.parse(ApiConfig.siswa),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final siswaData = data['data'] ?? data;
        if (siswaData is List) {
          final List<SiswaModel> siswaList = siswaData
              .map((siswa) => SiswaModel.fromJson(siswa))
              .toList();
          return {'success': true, 'data': siswaList};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data siswa'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> getSiswaById(int id) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.siswa}/$id';
      _log('GET: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final siswaData = data['data'] ?? data;
        final siswa = SiswaModel.fromJson(siswaData);
        return {'success': true, 'data': siswa};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data siswa'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> createSiswa(SiswaModel siswa, {String? imagePath}) async {
    try {
      final token = await _authService.getToken();
      _log('POST: ${ApiConfig.siswa}');
      
      if (imagePath != null) {
        final request = http.MultipartRequest('POST', Uri.parse(ApiConfig.siswa));
        request.headers.addAll(ApiConfig.multipartHeaders(token: token));
        
        request.fields['nama_siswa'] = siswa.namaSiswa;
        if (siswa.alamat != null) request.fields['alamat'] = siswa.alamat!;
        if (siswa.telp != null) request.fields['telp'] = siswa.telp!;
        if (siswa.idUser != null) request.fields['id_user'] = siswa.idUser.toString();
        
        request.files.add(await http.MultipartFile.fromPath('foto', imagePath));
        
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        
        _log('Status: ${response.statusCode}');
        _log('Response: ${response.body}');
        
        final data = jsonDecode(response.body);
        
        if (response.statusCode == 200 || response.statusCode == 201) {
          return {'success': true, 'message': 'Siswa berhasil ditambahkan', 'data': data['data']};
        } else {
          return {'success': false, 'message': data['message'] ?? 'Gagal menambahkan siswa'};
        }
      } else {
        final response = await http.post(
          Uri.parse(ApiConfig.siswa),
          headers: ApiConfig.headers(token: token),
          body: jsonEncode(siswa.toJson()),
        );

        _log('Status: ${response.statusCode}');
        _log('Response: ${response.body}');

        final data = jsonDecode(response.body);

        if (response.statusCode == 200 || response.statusCode == 201) {
          return {'success': true, 'message': 'Siswa berhasil ditambahkan', 'data': data['data']};
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Gagal menambahkan siswa',
            'errors': data['errors'],
          };
        }
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> updateSiswa(int id, SiswaModel siswa, {String? imagePath}) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.siswa}/$id';
      _log('PUT: $url');

      if (imagePath != null) {
        final request = http.MultipartRequest('POST', Uri.parse(url));
        request.headers.addAll(ApiConfig.multipartHeaders(token: token));
        request.fields['_method'] = 'PUT';
        
        request.fields['nama_siswa'] = siswa.namaSiswa;
        if (siswa.alamat != null) request.fields['alamat'] = siswa.alamat!;
        if (siswa.telp != null) request.fields['telp'] = siswa.telp!;
        if (siswa.idUser != null) request.fields['id_user'] = siswa.idUser.toString();
        
        request.files.add(await http.MultipartFile.fromPath('foto', imagePath));
        
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        
        _log('Status: ${response.statusCode}');
        _log('Response: ${response.body}');
        
        final data = jsonDecode(response.body);
        
        if (response.statusCode == 200) {
          return {'success': true, 'message': 'Siswa berhasil diupdate'};
        } else {
          return {'success': false, 'message': data['message'] ?? 'Gagal mengupdate siswa'};
        }
      } else {
        final response = await http.put(
          Uri.parse(url),
          headers: ApiConfig.headers(token: token),
          body: jsonEncode(siswa.toJson()),
        );

        _log('Status: ${response.statusCode}');
        _log('Response: ${response.body}');

        final data = jsonDecode(response.body);

        if (response.statusCode == 200) {
          return {'success': true, 'message': 'Siswa berhasil diupdate'};
        } else {
          return {
            'success': false,
            'message': data['message'] ?? 'Gagal mengupdate siswa',
            'errors': data['errors'],
          };
        }
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> deleteSiswa(int id) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.siswa}/$id';
      _log('DELETE: $url');
      
      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Siswa berhasil dihapus'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menghapus siswa'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}
