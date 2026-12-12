import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/stok.dart';
import 'session_service.dart';

/// Mengelola komunikasi API untuk operasi CRUD stok bahan, riwayat, dan statistik.
class StokService {
  /// URL dasar untuk endpoint API manajemen stok.
  final String baseUrl = 'http://192.168.1.24:8080/v1/stok';

  Future<dynamic> _authHeaders() async {
    final token = await SessionService.getToken();
    return <String, String>{
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  /// Mengambil daftar stok bahan milik pengguna yang sedang terautentikasi.
  Future<List<Stok>> getStokByUser(int idUser) async {
    try {
      final response = await http.get(
        Uri.parse(baseUrl),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> dataList = body['data'] ?? [];
        return dataList.map((e) => Stok.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Menambahkan data [stok] baru ke server dan mengembalikan `id_stok` yang terbuat,
  /// atau `null` jika proses gagal.
  Future<int?> createStok(Stok stok) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: await _authHeaders(),
        body: jsonEncode(stok.toJson()),
      );
      if (response.statusCode == 200 || response.statusCode == 201) {
        final body = jsonDecode(response.body);
        final data = body['data'];
        if (data is Map && data['id_stok'] != null) {
          return data['id_stok'] as int;
        }
        final latestList = await getStokByUser(stok.idUser);
        if (latestList.isNotEmpty) {
          latestList.sort((a, b) => (b.idStok ?? 0).compareTo(a.idStok ?? 0));
          return latestList.first.idStok;
        }
        return -1;
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  /// Menghapus data stok berdasarkan [idStok] menggunakan metode soft delete.
  Future<bool> hapusStok(int idStok) async {
    try {
      final response = await http.patch(
        Uri.parse('$baseUrl/$idStok/hapus'),
        headers: await _authHeaders(),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Memperbarui data stok berdasarkan [idStok] dengan nilai baru dari [stok].
  Future<bool> updateStok(int idStok, Stok stok) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$idStok'),
        headers: await _authHeaders(),
        body: jsonEncode(stok.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  /// Mengambil daftar riwayat penggunaan atau penghapusan stok milik pengguna.
  Future<List<Stok>> getRiwayatByUser(int idUser) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/riwayat'),
        headers: await _authHeaders(),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> dataList = body['data'] ?? [];
        return dataList.map((e) => Stok.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Mengambil ringkasan data statistik stok milik pengguna yang sedang terautentikasi.
  Future<dynamic> getStatistikByUser(int idUser) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/statistik'),
        headers: await _authHeaders(),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      return null;
    }
  }
}
