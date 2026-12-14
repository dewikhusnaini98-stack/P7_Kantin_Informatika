import '../model/item_keranjang.dart';

int hitungTotal(List<ItemKeranjang> isi, {int ongkir = 0}) {
  final totalBelanja = isi.fold<int>(
    0,
    (total, item) => total + item.subtotal,
  );

  return totalBelanja + ongkir;
}