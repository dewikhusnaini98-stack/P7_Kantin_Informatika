import 'dart:convert';

import 'package:http/http.dart' as http;

import '../model/data_dummy.dart';
import '../model/menu.dart';

class ApiService {
  // true = pakai data dummy lokal, false = panggil API Laravel asli
  static const bool useDummyData = false;

  // Ganti dengan IP/URL sesuai server Laravel Anda
  // Jika emulator Android, gunakan 10.0.2.2 sebagai ganti localhost
  static const String _baseUrl = 'http://192.168.1.12:8000/api';

  // ── GET semua menu ────────────────────────────────────────────────
  static Future<List<Menu>> getMenus() async {
    if (useDummyData) {
      await Future.delayed(const Duration(milliseconds: 600));
      return dummySemuaMenu();
    }

    final uri = Uri.parse('$_baseUrl/menus');
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      final List<dynamic> data = body['data'];
      return data
          .map((item) => Menu.fromJson(item as Map<String, dynamic>))
          .toList();
    } else {
      throw Exception('Gagal memuat menu: ${response.statusCode}');
    }
  }

  // ── POST tambah menu ──────────────────────────────────────────────
  static Future<Menu> tambahMenu(Menu menu) async {
    if (useDummyData) {
      await Future.delayed(const Duration(milliseconds: 300));
      return dummyTambah(menu);
    }

    final uri = Uri.parse('$_baseUrl/menus');
    final response = await http.post(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(menu.toJson()),
    );

    if (response.statusCode == 201) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      return Menu.fromJson(body['data'] as Map<String, dynamic>);
    } else {
      throw Exception('Gagal menambah menu: ${response.body}');
    }
  }

  // ── PUT edit menu ─────────────────────────────────────────────────
  static Future<Menu> editMenu(Menu menu) async {
    if (useDummyData) {
      await Future.delayed(const Duration(milliseconds: 300));
      return dummyEdit(menu);
    }

    final uri = Uri.parse('$_baseUrl/menus/${menu.id}');
    final response = await http.put(
      uri,
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      body: jsonEncode(menu.toJson()),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> body = jsonDecode(response.body);
      return Menu.fromJson(body['data'] as Map<String, dynamic>);
    } else {
      throw Exception('Gagal mengedit menu: ${response.body}');
    }
  }

  // ── DELETE hapus menu ─────────────────────────────────────────────
  static Future<void> hapusMenu(int id) async {
    if (useDummyData) {
      await Future.delayed(const Duration(milliseconds: 300));
      dummyHapus(id);
      return;
    }

    final uri = Uri.parse('$_baseUrl/menus/$id');
    final response = await http.delete(
      uri,
      headers: {'Accept': 'application/json'},
    );

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus menu: ${response.body}');
    }
  }
}
