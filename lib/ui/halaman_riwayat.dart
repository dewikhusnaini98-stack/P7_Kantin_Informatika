import 'package:flutter/material.dart';

import '../lokal/sumber_lokal_pesanan.dart';
import '../model/item_antrean.dart';
import '../model/pesanan.dart';
import '../service/galat_api.dart';
import '../service/layanan_api.dart';
import '../sinkronisasi/pengirim_antrean.dart';

class HalamanRiwayat extends StatefulWidget {
  const HalamanRiwayat({super.key});

  @override
  State<HalamanRiwayat> createState() => _HalamanRiwayatState();
}

class _HalamanRiwayatState extends State<HalamanRiwayat> {
  final _lokal = SumberLokalPesanan();
  final _layanan = LayananApi();
  late final _pengirim = PengirimAntrean(layanan: _layanan, lokal: _lokal);

  List<ItemAntrean> _antrean = const [];
  List<Map<String, Object?>> _antreanGagal = const [];
  List<Pesanan> _riwayatServer = const [];
  String? _galatServer;
  bool _memuat = true;

  @override
  void initState() {
    super.initState();
    _muat();
  }

  Future<void> _muat() async {
    setState(() => _memuat = true);

    final antrean = await _lokal.ambilAntreanMenunggu();
    final gagal = await _lokal.ambilAntreanGagal();
    List<Pesanan> server = const [];
    String? galat;

    try {
      server = await _layanan.ambilRiwayat();
    } on GagalApi catch (e) {
      galat = e.pesan;
    }

    if (!mounted) return;
    setState(() {
      _antrean = antrean;
      _antreanGagal = gagal;
      _riwayatServer = server;
      _galatServer = galat;
      _memuat = false;
    });
  }

  Future<void> _sinkronkan() async {
    await _pengirim.jalankan();
    await _muat();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Pesanan'),
        actions: [
          IconButton(
            onPressed: _sinkronkan,
            icon: const Icon(Icons.sync),
            tooltip: 'Kirim Antrean',
          ),
          IconButton(
            onPressed: _muat,
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
          ),
        ],
      ),
      body: _memuat
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _muat,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  const Text(
                    'Antrean Lokal',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  if (_antrean.isEmpty && _antreanGagal.isEmpty)
                    const Text(
                      'Tidak ada pesanan di antrean',
                      style: TextStyle(color: Colors.grey),
                    )
                  else ...[
                    ..._antrean.map(
                      (item) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(
                            item.ringkasan,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text('Percobaan kirim: ${item.percobaan}'),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Menunggu terkirim',
                              style: TextStyle(
                                color: Colors.amber.shade900,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    ..._antreanGagal.map((row) {
                      final item = ItemAntrean.dariBaris(row);
                      final sebab = row['pesan_galat'] as String? ?? 'Ditolak server';
                      return Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text(
                            item.ringkasan,
                            style: const TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            sebab,
                            style: TextStyle(color: Colors.red.shade700),
                          ),
                          trailing: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.red.shade100,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              'Gagal',
                              style: TextStyle(
                                color: Colors.red.shade900,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 20),
                  const Text(
                    'Riwayat Terkirim (Server)',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  if (_galatServer != null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Riwayat server belum tersedia: $_galatServer',
                        style: const TextStyle(fontSize: 14),
                      ),
                    )
                  else if (_riwayatServer.isEmpty)
                    const Text(
                      'Belum ada riwayat pesanan di server',
                      style: TextStyle(color: Colors.grey),
                    )
                  else
                    ..._riwayatServer.map(
                      (p) => Card(
                        margin: const EdgeInsets.only(bottom: 8),
                        child: ListTile(
                          title: Text('#${p.id} · ${p.namaPembeli}'),
                          trailing: Text('Rp ${p.total}'),
                        ),
                      ),
                    ),
                ],
              ),
            ),
    );
  }
}
