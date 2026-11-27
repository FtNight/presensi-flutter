import 'package:shared_preferences/shared_preferences.dart';

class ApiConfig {
  static const String defaultBaseUrl = 'http://10.198.19.242:8000';
  static const String baseUrlKey = 'api_base_url';
  static const String tokenKey = 'auth_token';

  // Endpoint paths
  static const String login = '/login';
  static const String saya = '/saya';
  static const String cekLokasi = '/cek-lokasi';
  static const String absenMasuk = '/absen/masuk';
  static const String absenPulang = '/absen/pulang';
  static const String absenSaya = '/absen/saya';
  static const String lokasi = '/lokasi';
  static const String pengaturan = '/pengaturan';

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    final savedUrl = prefs.getString(baseUrlKey);
    if (savedUrl == null || savedUrl.trim().isEmpty) {
      await prefs.setString(baseUrlKey, defaultBaseUrl);
      return defaultBaseUrl;
    }
    return savedUrl;
  }

  static Future<void> setBaseUrl(String url) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = url.trim().replaceAll(RegExp(r'/+$'), '');
    await prefs.setString(baseUrlKey, normalized.isEmpty ? defaultBaseUrl : normalized);
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(tokenKey);
  }

  static Future<void> setToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(tokenKey, token);
  }

  static Future<void> clearToken() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(tokenKey);
  }
}
