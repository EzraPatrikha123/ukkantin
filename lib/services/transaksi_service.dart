import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/transaksi_model.dart';
import 'auth_service.dart';

class TransaksiService {
  final AuthService _authService = AuthService();

  void _log(String message) {
    if (kDebugMode) {
      print('[TransaksiService] $message');
    }
  }

  Future<Map<String, dynamic>> getAllTransaksi() async {
    try {
      final token = await _authService.getToken();
      _log('GET: ${ApiConfig.transaksi}');
      
      final response = await http.get(
        Uri.parse(ApiConfig.transaksi),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final transaksiData = data['data'] ?? data;
        if (transaksiData is List) {
          final List<TransaksiModel> transaksiList = transaksiData
              .map((transaksi) => TransaksiModel.fromJson(transaksi))
              .toList();
          return {'success': true, 'data': transaksiList};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data transaksi'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> getTransaksiByStanId(int stanId) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.transaksi}?id_stan=$stanId';
      _log('GET: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final transaksiData = data['data'] ?? data;
        if (transaksiData is List) {
          final List<TransaksiModel> transaksiList = transaksiData
              .map((transaksi) => TransaksiModel.fromJson(transaksi))
              .toList();
          return {'success': true, 'data': transaksiList};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data transaksi'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> getTransaksiBySiswaId(int siswaId) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.transaksi}?id_siswa=$siswaId';
      _log('GET: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final transaksiData = data['data'] ?? data;
        if (transaksiData is List) {
          final List<TransaksiModel> transaksiList = transaksiData
              .map((transaksi) => TransaksiModel.fromJson(transaksi))
              .toList();
          return {'success': true, 'data': transaksiList};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data transaksi'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> getTransaksiById(int id) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.transaksi}/$id';
      _log('GET: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final transaksiData = data['data'] ?? data;
        final transaksi = TransaksiModel.fromJson(transaksiData);
        return {'success': true, 'data': transaksi};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data transaksi'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> createTransaksi(TransaksiModel transaksi) async {
    try {
      final token = await _authService.getToken();
      _log('POST: ${ApiConfig.transaksi}');
      _log('Data: ${jsonEncode(transaksi.toJson())}');
      
      final response = await http.post(
        Uri.parse(ApiConfig.transaksi),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode(transaksi.toJson()),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'Transaksi berhasil dibuat', 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal membuat transaksi',
          'errors': data['errors'],
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> updateTransaksiStatus(int id, String status) async {
    try {
      final token = await _authService.getToken();
      // Try dedicated status endpoint first
      var url = '${ApiConfig.transaksiStatus}/$id';
      _log('PUT: $url');
      
      var response = await http.put(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode({'status': status}),
      );

      // Fallback to regular endpoint if status endpoint doesn't exist
      if (response.statusCode == 404) {
        url = '${ApiConfig.transaksi}/$id';
        _log('Fallback PUT: $url');
        response = await http.put(
          Uri.parse(url),
          headers: ApiConfig.headers(token: token),
          body: jsonEncode({'status': status}),
        );
      }

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Status transaksi berhasil diupdate'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengupdate status transaksi'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> confirmTransaksi(int id) async {
    return updateTransaksiStatus(id, 'dikonfirmasi');
  }

  Future<Map<String, dynamic>> completeTransaksi(int id) async {
    return updateTransaksiStatus(id, 'selesai');
  }

  Future<Map<String, dynamic>> cancelTransaksi(int id) async {
    return updateTransaksiStatus(id, 'dibatalkan');
  }

  Future<Map<String, dynamic>> deleteTransaksi(int id) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.transaksi}/$id';
      _log('DELETE: $url');
      
      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Transaksi berhasil dihapus'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menghapus transaksi'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  // Detail Transaksi methods
  Future<Map<String, dynamic>> getDetailTransaksi(int transaksiId) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.detailTransaksi}?id_transaksi=$transaksiId';
      _log('GET: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final detailData = data['data'] ?? data;
        if (detailData is List) {
          final List<DetailTransaksiModel> detailList = detailData
              .map((detail) => DetailTransaksiModel.fromJson(detail))
              .toList();
          return {'success': true, 'data': detailList};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil detail transaksi'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> addDetailTransaksi(DetailTransaksiModel detail) async {
    try {
      final token = await _authService.getToken();
      _log('POST: ${ApiConfig.detailTransaksi}');
      _log('Data: ${jsonEncode(detail.toJson())}');
      
      final response = await http.post(
        Uri.parse(ApiConfig.detailTransaksi),
        headers: ApiConfig.headers(token: token),
        body: jsonEncode(detail.toJson()),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {'success': true, 'message': 'Detail transaksi berhasil ditambahkan', 'data': data['data']};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menambahkan detail transaksi',
          'errors': data['errors'],
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}
