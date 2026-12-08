
import 'package:flutter/material.dart';

import 'menu.dart';
import '/model/draft_pesanan.dart';
import 'layanan_api.dart';
import 'galat_api.dart';
import 'kunci_idempoten.dart';

class FormPesanan extends StatefulWidget {
  const FormPesanan({super.key, required this.menu});

  final Menu menu;

  @override
  State<FormPesanan> createState() => _FormPesananState();
}

class _FormPesananState extends State<FormPesanan> {
  final _kunciForm = GlobalKey<FormState>();

  int _jumlahPorsi = 1;
  String _namaPembeli = '';
  String? _catatan;

  bool _sudahDiisi = false;
  bool _sedangKirim = false;

  String? _galatNama;
  String? _galatCatatan;

  Future<void> _simpan() async {
    if (_sedangKirim) return;

    if (!_kunciForm.currentState!.validate()) return;

    _kunciForm.currentState!.save();

    setState(() {
      _sedangKirim = true;
      _galatNama = null;
      _galatCatatan = null;
    });

    try {
      final pesanan = await LayananApi().kirimPesanan(
        DraftPesanan(
          namaPembeli: _namaPembeli,
          catatan: _catatan,
          item: [
            ItemDraft(
              menuId: widget.menu.id,
              porsi: _jumlahPorsi,
            ),
          ],
        ),
        kunciIdempoten: buatKunciIdempoten(),
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Pesanan berhasil dibuat. ID: ${pesanan.id}'),
        ),
      );

      Navigator.of(context).pop(_jumlahPorsi);
    } on GagalValidasi catch (e) {
      if (!mounted) return;

      setState(() {
        _galatNama = e.kolom['nama_pembeli']?.first;
        _galatCatatan = e.kolom['catatan']?.first;
      });
    } on GagalApi catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.pesan)),
      );
    } finally {
      if (mounted) {
        setState(() => _sedangKirim = false);
      }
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
    return PopScope<bool>(
      canPop: !_sudahDiisi && !_sedangKirim,
      onPopInvokedWithResult: (sudahTutup, hasil) async {
        if (sudahTutup || _sedangKirim) return;

        final jadiKeluar = await _tanyaKeluar();

        if (jadiKeluar && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Pesan ${widget.menu.nama}'),
          backgroundColor: Colors.teal,
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _kunciForm,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.menu.nama,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('Harga: Rp${widget.menu.harga}'),
                const SizedBox(height: 16),

                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Nama pemesan',
                    border: OutlineInputBorder(),
                  ),
                  forceErrorText: _galatNama,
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
                    _namaPembeli = nilai!.trim();
                  },
                  onChanged: (nilai) {
                    if (_galatNama != null) {
                      setState(() => _galatNama = null);
                    }
                    if (!_sudahDiisi && nilai.trim().isNotEmpty) {
                      setState(() => _sudahDiisi = true);
                    }
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Jumlah porsi (1–10)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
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
                  onChanged: (nilai) {
                    if (!_sudahDiisi && nilai.trim().isNotEmpty) {
                      setState(() => _sudahDiisi = true);
                    }
                  },
                ),

                const SizedBox(height: 12),

                TextFormField(
                  decoration: const InputDecoration(
                    labelText: 'Catatan pesanan (opsional)',
                    hintText: 'Contoh: Jangan terlalu pedas',
                    border: OutlineInputBorder(),
                    alignLabelWithHint: true,
                  ),
                  forceErrorText: _galatCatatan,
                  maxLines: 3,
                  onSaved: (nilai) {
                    final catatan = nilai?.trim();
                    _catatan = (catatan == null || catatan.isEmpty)
                        ? null
                        : catatan;
                  },
                  onChanged: (nilai) {
                    if (_galatCatatan != null) {
                      setState(() => _galatCatatan = null);
                    }
                    if (!_sudahDiisi && nilai.trim().isNotEmpty) {
                      setState(() => _sudahDiisi = true);
                    }
                  },
                ),

                const SizedBox(height: 16),

                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _sedangKirim ? null : _simpan,
                    child: _sedangKirim
                        ? const CircularProgressIndicator()
                        : const Text('Pesan'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
