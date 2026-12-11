import 'package:shared_preferences/shared_preferences.dart';

/// Menyimpan token JWT di penyimpanan perangkat (localStorage di Chrome),
/// jadi login tetap ada walau halaman di-refresh atau aplikasi ditutup.
class TokenStorage {
  static const _kunci = 'token';

  static Future<void> simpan(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kunci, token);
  }

  static Future<String?> ambil() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_kunci);
  }

  static Future<void> hapus() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kunci);
  }
}
