class Menu {
  const Menu({
    required this.id,
    required this.nama,
    required this.harga,
    required this.kategori,
    required this.tersedia,
    this.catatan,
  });

  final int id;
  final String nama;
  final int harga;
  final String kategori;
  final bool tersedia;
  final String? catatan;

  factory Menu.fromJson(Map<String, dynamic> json) {
    return Menu(
      id: json['id'] as int,
      nama: json['nama'] as String,
      harga: json['harga'] as int,
      kategori: json['kategori'] as String,
      tersedia: json['tersedia'] as bool,
      catatan: json['catatan'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nama': nama,
      'harga': harga,
      'kategori': kategori,
      'tersedia': tersedia,
      if (catatan != null) 'catatan': catatan,
    };
  }

  Menu copyWith({
    int? id,
    String? nama,
    int? harga,
    String? kategori,
    bool? tersedia,
    String? catatan,
  }) {
    return Menu(
      id: id ?? this.id,
      nama: nama ?? this.nama,
      harga: harga ?? this.harga,
      kategori: kategori ?? this.kategori,
      tersedia: tersedia ?? this.tersedia,
      catatan: catatan ?? this.catatan,
    );
  }
}

class ItemPesanan {
  const ItemPesanan({
    required this.menu,
    required this.jumlahPorsi,
    required this.namaPemesan,
  });

  final Menu menu;
  final int jumlahPorsi;
  final String namaPemesan;

  int get totalHarga => menu.harga * jumlahPorsi;
}
