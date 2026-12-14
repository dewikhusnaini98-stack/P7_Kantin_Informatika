import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'galat_api.dart';
import '../konfigurasi.dart';
import '../model/menu.dart';
import '../model/draft_pesanan.dart';
import '../model/pesanan.dart';
import 'package:image_picker/image_picker.dart';

class LayananApi {
  Future<http.Response> _kirim(
    Future<http.Response> Function() aksi,
  ) async {
    try {
      return await aksi().timeout(const Duration(seconds: 10));
    } on SocketException {
      throw GagalJaringan('Periksa sambungan Anda');
    } on TimeoutException {
      throw GagalJaringan('Server lambat, coba lagi');
    } on http.ClientException {
      throw GagalJaringan('Periksa sambungan Anda');
    }
  }

  Never _lemparGalat(http.Response tanggapan) {
    Map<String, dynamic> tubuh;
    try {
      tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
    } catch (_) {
      throw GagalServer(
        tanggapan.statusCode,
        'Tanggapan server tidak terbaca',
      );
    }

    final pesan = tubuh['message'] as String? ?? 'Galat di server';

    switch (tanggapan.statusCode) {
      case 422:
        final mentah = (tubuh['errors'] as Map<String, dynamic>?) ??
            const <String, dynamic>{};
        throw GagalValidasi(
          mentah.map((kolom, daftar) => MapEntry(
                kolom,
                (daftar as List).map((e) => e.toString()).toList(),
              )),
        );
      case 409:
        throw GagalKonflik(pesan);
      default:
        throw GagalServer(tanggapan.statusCode, pesan);
    }
  }

  Future<List<Menu>> ambilMenu() async {
    final tanggapan = await _kirim(() => http.get(
          Uri.parse('$alamatDasar/api/menu'),
          headers: {'Accept': 'application/json'},
        ));

    if (tanggapan.statusCode != 200) {
      _lemparGalat(tanggapan);
    }

    final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
    final data = tubuh['data'] as List<dynamic>;
    return data
        .map((e) => Menu.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<List<Pesanan>> ambilRiwayat() async {
    final tanggapan = await _kirim(() => http.get(
          Uri.parse('$alamatDasar/api/pesanan'),
          headers: {'Accept': 'application/json'},
        ));

    if (tanggapan.statusCode != 200) {
      _lemparGalat(tanggapan);
    }

    final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
    final data = tubuh['data'] as List<dynamic>;
    return data
        .map((e) => Pesanan.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<Pesanan> kirimPesanan(
    DraftPesanan draft, {
    required String kunciIdempoten,
  }) async {
    final tanggapan = await _kirim(() => http.post(
          Uri.parse('$alamatDasar/api/pesanan'),
          headers: {
            'Accept': 'application/json',
            'Content-Type': 'application/json',
            'X-Kunci-Idempoten': kunciIdempoten,
          },
          body: jsonEncode(draft.toJson()),
        ));

    if (tanggapan.statusCode == 200 || tanggapan.statusCode == 201) {
      final tubuh = jsonDecode(tanggapan.body) as Map<String, dynamic>;
      return Pesanan.fromJson(tubuh['data'] as Map<String, dynamic>);
    }

    _lemparGalat(tanggapan);
  }

Future<String> unggahFoto(int idMenu, XFile foto) async {
  final permintaan = http.MultipartRequest(
    'POST',
    Uri.parse('$alamatDasar/api/menu/$idMenu/foto'),
  )
    ..headers['Accept'] = 'application/json'
    ..files.add(
      await http.MultipartFile.fromPath('foto', foto.path),
    );

  final respons = await http.Response.fromStream(
    await permintaan.send().timeout(
      const Duration(seconds: 30),
    ),
  );

  if (respons.statusCode != 200) {
    _lemparGalat(respons);
  }

  final tubuh = jsonDecode(respons.body) as Map<String, dynamic>;
  return tubuh['data']['foto_url'] as String;
}

}
