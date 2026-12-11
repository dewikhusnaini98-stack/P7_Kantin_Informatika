import 'dart:convert';

import 'menu.dart';

const String jsonMenu = '''
{
  "status": "sukses",
  "data": [
    {"id": 1, "nama": "Nasi Goreng", "harga": 5000,
     "kategori": "makanan", "tersedia": true, "catatan": null},
    {"id": 2, "nama": "Es Teh Manis", "harga": 15000,
     "kategori": "minuman", "tersedia": true, "catatan": null},
    {"id": 3, "nama": "Soto Ayam", "harga": 125000,
     "kategori": "makanan", "tersedia": false, "catatan": null}
  ]
}
''';

List<Menu> muatMenuDummy() {
  final peta = jsonDecode(jsonMenu) as Map<String, dynamic>;
  final daftar = peta['data'] as List<dynamic>;
  return daftar
      .map((item) => Menu.fromJson(item as Map<String, dynamic>))
      .toList();
}

List<Menu> muatMenuBanyak() {
  final asli = muatMenuDummy();
  final hasil = <Menu>[];
  for (var putaran = 1; putaran <= 20; putaran++) {
    for (final menu in asli) {
      hasil.add(
        Menu(
          id: hasil.length + 1,
          nama: '${menu.nama} $putaran',
          harga: menu.harga,
          kategori: menu.kategori,
          tersedia: menu.tersedia,
          catatan: menu.catatan,
        ),
      );
    }
  }
  return hasil;
}

final List<Menu> _menuStore = muatMenuBanyak();
int _idBerikutnya = _menuStore.length + 1;

List<Menu> dummySemuaMenu() => List.unmodifiable(_menuStore);

Menu dummyTambah(Menu menu) {
  final baru = menu.copyWith(id: _idBerikutnya++);
  _menuStore.add(baru);
  return baru;
}

Menu dummyEdit(Menu menu) {
  final index = _menuStore.indexWhere((m) => m.id == menu.id);
  if (index != -1) {
    _menuStore[index] = menu;
  }
  return menu;
}

void dummyHapus(int id) {
  _menuStore.removeWhere((m) => m.id == id);
}
