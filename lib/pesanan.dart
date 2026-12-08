class Pesanan {
  Pesanan({
    required this.id,
    required this.namaPembeli,
    required this.total,
    this.catatan,
    this.dibuatPada,
  });

  final int id;
  final String namaPembeli;
  final int total;
  final String? catatan;
  final DateTime? dibuatPada;

  factory Pesanan.fromJson(Map<String, dynamic> json) {
    return Pesanan(
      id: json['id'] as int,
      namaPembeli: json['nama_pembeli'] as String,
      total: json['total'] as int,
      catatan: json['catatan'] as String?,
      dibuatPada: json['dibuat_pada'] == null
          ? null
          : DateTime.parse(json['dibuat_pada'] as String),
    );
  }
}