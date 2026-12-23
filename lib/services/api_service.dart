import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import 'package:flutter/foundation.dart';

import '../models/kategori.dart';
import '../models/transaksi.dart';
import '../models/user_model.dart';
import 'api_config.dart';
import 'token_storage.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

/// Semua pemanggilan ke backend Node.js ada di sini.
/// Layar-layar cukup memanggil method ini dan menangkap [ApiException].
class ApiService {
  /// Naik setiap transaksi berubah, supaya Beranda & daftar ikut memuat ulang.
  static final perubahan = ValueNotifier<int>(0);

  static const _batasWaktu = Duration(seconds: 15);

  /// Mengirim request, mengembalikan isi JSON (Map) dari backend.
  /// Format sukses backend: { "data": ... }, format gagal: { "error": { "message": ... } }
  Future<Map<String, dynamic>> _kirim(
    String method,
    String path, {
    Map<String, dynamic>? body,
    Map<String, String>? query,
    bool perluToken = true,
  }) async {
    final headers = <String, String>{'Content-Type': 'application/json'};

    if (perluToken) {
      final token = await TokenStorage.ambil();
      if (token == null) {
        throw ApiException('Sesi berakhir, silakan login ulang');
      }
      headers['Authorization'] = 'Bearer $token';
    }

    final uri = Uri.parse(
      '${ApiConfig.baseUrl}$path',
    ).replace(queryParameters: query);

    final http.Response res;
    try {
      final req = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) req.body = jsonEncode(body);
      final streamed = await req.send().timeout(_batasWaktu);
      res = await http.Response.fromStream(streamed);
    } on TimeoutException {
      throw ApiException('Server tidak merespons, coba lagi');
    } catch (_) {
      throw ApiException(
        'Tidak bisa terhubung ke server (${ApiConfig.baseUrl}). '
        'Pastikan backend sudah jalan.',
      );
    }

    Map<String, dynamic> json = {};
    try {
      final decoded = jsonDecode(res.body);
      if (decoded is Map<String, dynamic>) json = decoded;
    } catch (_) {
      // body kosong / bukan JSON, ditangani lewat status code di bawah
    }

    if (res.statusCode >= 400) {
      // Token ditolak -> hapus supaya splash mengarahkan ke login.
      if (res.statusCode == 401 && perluToken) {
        await TokenStorage.hapus();
        throw ApiException('Sesi berakhir, silakan login ulang');
      }
      final error = json['error'];
      final pesan = error is Map ? error['message'] as String? : null;
      throw ApiException(pesan ?? 'Terjadi kesalahan (${res.statusCode})');
    }

    return json;
  }

  // ---------- Auth & profil ----------

  Future<User> register(String nama, String email, String password) async {
    final json = await _kirim(
      'POST',
      '/api/auth/register',
      body: {'nama': nama, 'email': email, 'password': password},
      perluToken: false,
    );
    return User.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<void> login(String email, String password) async {
    final json = await _kirim(
      'POST',
      '/api/auth/login',
      body: {'email': email, 'password': password},
      perluToken: false,
    );
    final data = json['data'] as Map<String, dynamic>;
    await TokenStorage.simpan(data['token'] as String);
  }

  Future<void> logout() async {
    await TokenStorage.hapus();
  }

  Future<User> getProfile() async {
    final json = await _kirim('GET', '/api/profile');
    return User.fromJson(json['data'] as Map<String, dynamic>);
  }

  Future<void> updateProfile(String nama, String email) async {
    await _kirim('PUT', '/api/profile', body: {'nama': nama, 'email': email});
  }

  Future<void> updatePassword(String lama, String baru) async {
    await _kirim(
      'PUT',
      '/api/profile/password',
      body: {'password_lama': lama, 'password_baru': baru},
    );
  }

  // ---------- Transaksi ----------

  /// Mengambil maksimal 100 transaksi terbaru (batas limit di backend).
  Future<List<Transaksi>> getTransaksiList() async {
    final json = await _kirim(
      'GET',
      '/api/transaksi',
      query: {'limit': '100'},
    );
    final daftar = json['data'] as List<dynamic>;
    return daftar
        .map((e) => Transaksi.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Kategori>> getKategoriList() async {
    final json = await _kirim('GET', '/api/kategori');
    return (json['data'] as List<dynamic>)
        .map((e) => Kategori.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  /// id null -> tambah baru, selain itu -> ubah.
  Future<void> simpanTransaksi({
    String? id,
    required int kategoriId,
    required String keterangan,
    required int nominal,
    required DateTime tanggal,
  }) async {
    await _kirim(
      id == null ? 'POST' : 'PUT',
      id == null ? '/api/transaksi' : '/api/transaksi/$id',
      body: {
        'kategori_id': kategoriId,
        'keterangan': keterangan,
        'nominal': nominal,
        'tanggal': tanggal.toIso8601String().substring(0, 10),
      },
    );
    perubahan.value++;
  }

  Future<void> hapusTransaksi(String id) async {
    await _kirim('DELETE', '/api/transaksi/$id');
    perubahan.value++;
  }
}
