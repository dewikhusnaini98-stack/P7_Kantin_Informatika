class Pesanan {
  Pesanan({
    required this.id,
    required this.namaPembeli,
    required this.total,
    this.catatan,
  });

  final int id;
  final String namaPembeli;
  final int total;
  final String? catatan;

  factory Pesanan.fromJson(Map<String, dynamic> json) => Pesanan(
        id: json['id'] as int,
        namaPembeli: json['nama_pembeli'] as String? ?? '',
        total: json['total'] as int? ?? 0,
        catatan: json['catatan'] as String?,
      );
}
