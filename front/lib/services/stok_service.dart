import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/stok.dart';

class StokService {
  final String baseUrl = 'http://192.168.1.116:8080/v1/stok';

  Future<List<Stok>> getStokByUser(int idUser) async {
    try {
      final response = await http.get(Uri.parse('$baseUrl?id_user=$idUser'));
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> dataList = body['data'] ?? [];
        return dataList.map((e) => Stok.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error getStokByUser: $e');
      return [];
    }
  }

  Future<bool> createStok(Stok stok) async {
    try {
      final response = await http.post(
        Uri.parse(baseUrl),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(stok.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error createStok: $e');
      return false;
    }
  }

  Future<bool> hapusStok(int idStok) async {
    try {
      final response = await http.patch(Uri.parse('$baseUrl/$idStok/hapus'));
      return response.statusCode == 200;
    } catch (e) {
      print('Error hapusStok: $e');
      return false;
    }
  }

  Future<bool> updateStok(int idStok, Stok stok) async {
    try {
      final response = await http.put(
        Uri.parse('$baseUrl/$idStok'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(stok.toJson()),
      );
      return response.statusCode == 200;
    } catch (e) {
      print('Error updateStok: $e');
      return false;
    }
  }

  Future<List<Stok>> getRiwayatByUser(int idUser) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/riwayat?id_user=$idUser'),
      );
      if (response.statusCode == 200) {
        final body = jsonDecode(response.body);
        final List<dynamic> dataList = body['data'] ?? [];
        return dataList.map((e) => Stok.fromJson(e)).toList();
      }
      return [];
    } catch (e) {
      print('Error getRiwayatByUser: $e');
      return [];
    }
  }

  Future<dynamic> getStatistikByUser(int idUser) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/statistik?id_user=$idUser'),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return null;
    } catch (e) {
      print('Error getStatistikByUser: $e');
      return null;
    }
  }
}
