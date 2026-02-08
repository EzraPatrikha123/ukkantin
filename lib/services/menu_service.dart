import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import '../config/api_config.dart';
import '../models/menu_model.dart';
import 'auth_service.dart';

class MenuService {
  final AuthService _authService = AuthService();

  void _log(String message) {
    if (kDebugMode) {
      print('[MenuService] $message');
    }
  }

  Future<Map<String, dynamic>> getAllMenu() async {
    try {
      final token = await _authService.getToken();
      _log('GET: ${ApiConfig.menu}');
      
      final response = await http.get(
        Uri.parse(ApiConfig.menu),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final menuData = data['data'] ?? data;
        if (menuData is List) {
          final List<MenuModel> menuList = menuData
              .map((menu) => MenuModel.fromJson(menu))
              .toList();
          return {'success': true, 'data': menuList};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data menu'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> getMenuByStanId(int stanId) async {
    try {
      final token = await _authService.getToken();
      // Try dedicated endpoint first, fallback to query param
      final url = '${ApiConfig.menuBystan}/$stanId';
      _log('GET: $url');
      
      var response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      // If dedicated endpoint fails, try query param
      if (response.statusCode == 404) {
        final fallbackUrl = '${ApiConfig.menu}?id_stan=$stanId';
        _log('Fallback GET: $fallbackUrl');
        response = await http.get(
          Uri.parse(fallbackUrl),
          headers: ApiConfig.headers(token: token),
        );
      }

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final menuData = data['data'] ?? data;
        if (menuData is List) {
          final List<MenuModel> menuList = menuData
              .map((menu) => MenuModel.fromJson(menu))
              .toList();
          return {'success': true, 'data': menuList};
        }
        return {'success': true, 'data': []};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data menu'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> getMenuById(int id) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.menu}/$id';
      _log('GET: $url');
      
      final response = await http.get(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final menuData = data['data'] ?? data;
        final menu = MenuModel.fromJson(menuData);
        return {'success': true, 'data': menu};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal mengambil data menu'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> createMenu(MenuModel menu, {String? imagePath}) async {
    try {
      final token = await _authService.getToken();
      _log('POST: ${ApiConfig.menu}');
      
      if (imagePath != null) {
        // Use multipart request for file upload
        final request = http.MultipartRequest('POST', Uri.parse(ApiConfig.menu));
        request.headers.addAll(ApiConfig.multipartHeaders(token: token));
        
        request.fields['nama_makanan'] = menu.namaMakanan;
        request.fields['harga'] = menu.harga.toString();
        request.fields['jenis'] = menu.jenis;
        if (menu.deskripsi != null) request.fields['deskripsi'] = menu.deskripsi!;
        if (menu.idStan != null) request.fields['id_stan'] = menu.idStan.toString();
        
        request.files.add(await http.MultipartFile.fromPath('foto', imagePath));
        
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        
        _log('Status: ${response.statusCode}');
        _log('Response: ${response.body}');
        
        final data = jsonDecode(response.body);
        
        if (response.statusCode == 200 || response.statusCode == 201) {
          return {'success': true, 'message': 'Menu berhasil ditambahkan', 'data': data['data']};
        } else {
          return {'success': false, 'message': data['message'] ?? 'Gagal menambahkan menu'};
        }
      } else {
        // JSON request without file
        final response = await http.post(
          Uri.parse(ApiConfig.menu),
          headers: ApiConfig.headers(token: token),
          body: jsonEncode(menu.toJson()),
        );

        _log('Status: ${response.statusCode}');
        _log('Response: ${response.body}');

        final data = jsonDecode(response.body);

        if (response.statusCode == 200 || response.statusCode == 201) {
          return {'success': true, 'message': 'Menu berhasil ditambahkan', 'data': data['data']};
        } else {
          return {'success': false, 'message': data['message'] ?? 'Gagal menambahkan menu'};
        }
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> updateMenu(int id, MenuModel menu, {String? imagePath}) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.menu}/$id';
      _log('PUT: $url');

      if (imagePath != null) {
        // Use multipart request with method spoofing for file upload
        final request = http.MultipartRequest('POST', Uri.parse(url));
        request.headers.addAll(ApiConfig.multipartHeaders(token: token));
        request.fields['_method'] = 'PUT'; // Laravel method spoofing
        
        request.fields['nama_makanan'] = menu.namaMakanan;
        request.fields['harga'] = menu.harga.toString();
        request.fields['jenis'] = menu.jenis;
        if (menu.deskripsi != null) request.fields['deskripsi'] = menu.deskripsi!;
        if (menu.idStan != null) request.fields['id_stan'] = menu.idStan.toString();
        
        request.files.add(await http.MultipartFile.fromPath('foto', imagePath));
        
        final streamedResponse = await request.send();
        final response = await http.Response.fromStream(streamedResponse);
        
        _log('Status: ${response.statusCode}');
        _log('Response: ${response.body}');
        
        final data = jsonDecode(response.body);
        
        if (response.statusCode == 200) {
          return {'success': true, 'message': 'Menu berhasil diupdate'};
        } else {
          return {'success': false, 'message': data['message'] ?? 'Gagal mengupdate menu'};
        }
      } else {
        final response = await http.put(
          Uri.parse(url),
          headers: ApiConfig.headers(token: token),
          body: jsonEncode(menu.toJson()),
        );

        _log('Status: ${response.statusCode}');
        _log('Response: ${response.body}');

        final data = jsonDecode(response.body);

        if (response.statusCode == 200) {
          return {'success': true, 'message': 'Menu berhasil diupdate'};
        } else {
          return {'success': false, 'message': data['message'] ?? 'Gagal mengupdate menu'};
        }
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }

  Future<Map<String, dynamic>> deleteMenu(int id) async {
    try {
      final token = await _authService.getToken();
      final url = '${ApiConfig.menu}/$id';
      _log('DELETE: $url');
      
      final response = await http.delete(
        Uri.parse(url),
        headers: ApiConfig.headers(token: token),
      );

      _log('Status: ${response.statusCode}');
      _log('Response: ${response.body}');

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {'success': true, 'message': 'Menu berhasil dihapus'};
      } else {
        return {
          'success': false,
          'message': data['message'] ?? 'Gagal menghapus menu'
        };
      }
    } catch (e) {
      _log('Error: $e');
      return {'success': false, 'message': 'Error: ${e.toString()}'};
    }
  }
}
