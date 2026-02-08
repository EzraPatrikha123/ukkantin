class ApiConfig {
  // Base URL - Remove trailing slash, we'll add it in endpoints
  static const String baseUrl = 'https://ukk-p2.smktelkom-mlg.sch.id';
  
  // Auth endpoints
  static const String login = '$baseUrl/api/login';
  static const String register = '$baseUrl/api/regist'; // UKK API uses 'regist'
  static const String logout = '$baseUrl/api/logout';
  
  // Stan endpoints
  static const String stan = '$baseUrl/api/stan';
  
  // Menu endpoints
  static const String menu = '$baseUrl/api/menu';
  static const String menuBystan = '$baseUrl/api/menubystan'; // Menu by stan ID
  
  // Siswa endpoints
  static const String siswa = '$baseUrl/api/siswa';
  
  // Diskon endpoints
  static const String diskon = '$baseUrl/api/diskon';
  
  // Transaksi endpoints
  static const String transaksi = '$baseUrl/api/transaksi';
  static const String detailTransaksi = '$baseUrl/api/detail_transaksi';
  static const String transaksiStatus = '$baseUrl/api/transaksi/status';
  
  // For image/file URLs
  static String getImageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    if (path.startsWith('http')) return path;
    return '$baseUrl/storage/$path';
  }
  
  // Headers for JSON requests
  static Map<String, String> headers({String? token}) {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
  
  // Headers for form-urlencoded requests (some school APIs prefer this)
  static Map<String, String> formHeaders({String? token}) {
    return {
      'Content-Type': 'application/x-www-form-urlencoded',
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
  
  // Headers for multipart/form-data requests (file uploads)
  static Map<String, String> multipartHeaders({String? token}) {
    return {
      'Accept': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }
}
