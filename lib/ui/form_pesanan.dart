import 'package:flutter/material.dart';

import '../lokal/sumber_lokal_pesanan.dart';
import '../repository/repositori_pesanan_api.dart';
import '../service/galat_api.dart';
import '../service/layanan_api.dart';
import '../model/menu.dart';
import '../model/draft_pesanan.dart';

class HasilPesanan {
  const HasilPesanan({required this.namaPemesan, required this.jumlahPorsi});

  final String namaPemesan;
  final int jumlahPorsi;
}

class FormPesanan extends StatefulWidget {
  const FormPesanan({super.key, required this.menu});

  final Menu menu;

  @override
  State<FormPesanan> createState() => _FormPesananState();
}

class _FormPesananState extends State<FormPesanan> {
  final _kunciForm = GlobalKey<FormState>();
  String _namaPemesan = '';
  int _jumlahPorsi = 1;
  bool _sudahDiisi = false;
  String? _galatNama;
  bool _sedangKirim = false;

  Future<void> _kirim() async {
    if (_sedangKirim) return;
    if (!_kunciForm.currentState!.validate()) return;
    _kunciForm.currentState!.save();

    setState(() {
      _galatNama = null;
      _sedangKirim = true;
    });

    try {
      final repo = RepositoriPesananApi(
        layanan: LayananApi(),
        lokal: SumberLokalPesanan(),
      );
      final hasil = await repo.buatPesanan(
        DraftPesanan(
          namaPembeli: _namaPemesan,
          item: [ItemDraft(menuId: widget.menu.id, porsi: _jumlahPorsi)],
        ),
      );
      if (!mounted) return;
      if (hasil.diantrekan) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pesanan masuk antrean lokal (menunggu terkirim)'),
          ),
        );
        Navigator.of(context).pop();
        return;
      }
      Navigator.of(context).pop<int>(_jumlahPorsi);
    } on GagalValidasi catch (e) {
      if (!mounted) return;
      setState(() {
        _galatNama = e.kolom['nama_pembeli']?.first;
      });
    } on GagalApi catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.pesan)),
      );
    } finally {
      if (mounted) setState(() => _sedangKirim = false);
    }
  }

  Future<bool> _tanyaKeluar() async {
    final jawaban = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar tanpa menyimpan?'),
          content: const Text('Isian pesanan Anda akan hilang.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Keluar'),
            ),
          ],
        );
      },
    );
    return jawaban ?? false;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope<int>(
      canPop: !_sudahDiisi,
      onPopInvokedWithResult: (sudahTutup, hasil) async {
        if (sudahTutup) {
          return;
        }
        final jadiKeluar = await _tanyaKeluar();
        if (jadiKeluar && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(title: Text('Pesan ${widget.menu.nama}')),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _kunciForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextFormField(
                  decoration: InputDecoration(
                    labelText: 'Nama pemesan',
                    border: const OutlineInputBorder(),
                    errorText: _galatNama,
                  ),
                  onChanged: (nilai) {
                    if (!_sudahDiisi && nilai.trim().isNotEmpty) {
                      setState(() => _sudahDiisi = true);
                    }
                  },
                  validator: (nilai) {
                    if (nilai == null || nilai.trim().isEmpty) {
                      return 'Nama wajib diisi';
                    }
                    if (nilai.trim().length < 3) {
                      return 'Nama minimal 3 huruf';
                    }
                    return null;
                  },
                  onSaved: (nilai) {
                    _namaPemesan = (nilai ?? '').trim();
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Jumlah porsi',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  onChanged: (nilai) {
                    if (!_sudahDiisi && nilai.trim().isNotEmpty) {
                      setState(() => _sudahDiisi = true);
                    }
                  },
                  validator: (nilai) {
                    if (nilai == null || nilai.trim().isEmpty) {
                      return 'Jumlah porsi wajib diisi';
                    }
                    final angka = int.tryParse(nilai.trim());
                    if (angka == null) {
                      return 'Isi dengan angka saja';
                    }
                    if (angka < 1 || angka > 10) {
                      return 'Pesanan 1 sampai 10 porsi';
                    }
                    return null;
                  },
                  onSaved: (nilai) {
                    _jumlahPorsi = int.parse(nilai!.trim());
                  },
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _sedangKirim ? null : _kirim,
                  child: const Text('Pesan'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
