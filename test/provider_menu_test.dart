
import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/model/hasil_menu.dart';
import 'package:kantin_informatika/model/menu.dart';
import 'package:kantin_informatika/provider/provider_menu.dart';
import 'package:kantin_informatika/repository/repo_menu.dart';

class FakeRepositoriMenu implements RepositoriMenu {
  FakeRepositoriMenu({this.serverGagal = false});

  final bool serverGagal;

  @override
  Future<HasilMenu> ambilMenu() async {
    return HasilMenu(daftar: [], dariCache: false);
  }

  @override
  Stream<HasilMenu> pantauMenu() async* {
    if (serverGagal) {
      yield HasilMenu(
        daftar: [
          const Menu(
            id: 2,
            nama: 'Soto Ayam',
            harga: 15000,
            kategori: 'Makanan',
            tersedia: true,
          ),
        ],
        dariCache: true,
      );
    } else {
      yield HasilMenu(
        daftar: [
          const Menu(
            id: 1,
            nama: 'Nasi Goreng',
            harga: 15000,
            kategori: 'Makanan',
            tersedia: true,
          ),
        ],
        dariCache: false,
      );
    }
  }
}

void main() {
  test('server berhasil: menu terbaru yang tampil', () async {
    final provider = ProviderMenu(
      repositori: FakeRepositoriMenu(),
    );

    await provider.muat();

    expect(provider.daftar.single.nama, 'Nasi Goreng');
    expect(provider.dariCache, false);

    provider.dispose();
  });

  test('server gagal: salinan tetap tampil', () async {
    final provider = ProviderMenu(
      repositori: FakeRepositoriMenu(serverGagal: true),
    );

    await provider.muat();

    expect(provider.daftar.single.nama, 'Soto Ayam');
    expect(provider.dariCache, true);

    provider.dispose();
  });
}
