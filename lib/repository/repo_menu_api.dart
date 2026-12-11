import '../lokal/sumber_lokal.dart';
import '../model/hasil_menu.dart';
import '../service/galat_api.dart';
import '../service/layanan_api.dart';
import 'repo_menu.dart';

class RepositoriMenuApi implements RepositoriMenu {
  RepositoriMenuApi({
    required this._layanan,
    required this._lokal,
  });

  final LayananApi _layanan;
  final SumberLokalMenu _lokal;

  @override
  Future<HasilMenu> ambilMenu() async {
    try {
      final daftar = await _layanan.ambilMenu();
      await _lokal.simpanMenu(daftar);
      return HasilMenu(daftar: daftar, dariCache: false);
    } on GagalJaringan {
      final cadangan = await _lokal.bacaMenu();
      if (cadangan.isEmpty) rethrow;

      return HasilMenu(
        daftar: cadangan,
        dariCache: true,
        diperbaruiPada: await _lokal.waktuPembaruan(),
      );
    }
  }

  @override
  Stream<HasilMenu> pantauMenu() async* {
    final simpanan = await _lokal.bacaMenu();
    if (simpanan.isNotEmpty) {
      yield HasilMenu(
        daftar: simpanan,
        dariCache: true,
        diperbaruiPada: await _lokal.waktuPembaruan(),
      );
    }

    try {
      final segar = await _layanan.ambilMenu();
      await _lokal.simpanMenu(segar);
      yield HasilMenu(daftar: segar, dariCache: false);
    } on GagalJaringan {
      if (simpanan.isEmpty) rethrow;
    }
  }
}
