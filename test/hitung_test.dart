import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/logika/hitung.dart';
import 'package:kantin_informatika/model/menu.dart';
import 'package:kantin_informatika/model/item_keranjang.dart';

void main() {
  const nasi = Menu(
    id: 1,
    nama: 'Nasi Goreng',
    harga: 15000,
    kategori: 'makanan',
    tersedia: true,
  );

  const teh = Menu(
    id: 2,
    nama: 'Es Teh Manis',
    harga: 4000,
    kategori: 'minuman',
    tersedia: true,
  );

  const soto = Menu(
    id: 3,
    nama: 'Soto Ayam',
    harga: 13000,
    kategori: 'makanan',
    tersedia: true,
  );

  test('menghitung total dua nasi goreng dan satu es teh', () {
    final isi = [
      const ItemKeranjang(menu: nasi, jumlah: 2),
      const ItemKeranjang(menu: teh, jumlah: 1),
    ];

    expect(hitungTotal(isi), 34000);
  });

  test('menghitung total beserta ongkir', () {
    final isi = [
      const ItemKeranjang(menu: nasi, jumlah: 2),
      const ItemKeranjang(menu: teh, jumlah: 1),
    ];

    expect(hitungTotal(isi, ongkir: 5000), 39000);
  });

  test('keranjang kosong menghasilkan total nol', () {
    expect(hitungTotal([]), 0);
  });

  test('menghitung tiga porsi soto ayam', () {
    final isi = [
      const ItemKeranjang(menu: soto, jumlah: 3),
    ];

    expect(hitungTotal(isi), 39000);
  });
}