import 'package:flutter/material.dart';

import '../model/menu.dart';

enum AksiUbahPesanan { diubah, dihapus }

class HasilUbahPesanan {
  const HasilUbahPesanan({required this.aksi, this.pesananBaru});

  final AksiUbahPesanan aksi;
  final ItemPesanan? pesananBaru;
}

class HalamanUbahPesanan extends StatefulWidget {
  const HalamanUbahPesanan({super.key, required this.pesananLama});

  final ItemPesanan pesananLama;

  @override
  State<HalamanUbahPesanan> createState() => _HalamanUbahPesananState();
}

class _HalamanUbahPesananState extends State<HalamanUbahPesanan> {
  final _kunciForm = GlobalKey<FormState>();
  late String _namaPemesan;
  late int _jumlahPorsi;
  bool _sudahDiubah = false;

  @override
  void initState() {
    super.initState();
    _namaPemesan = widget.pesananLama.namaPemesan;
    _jumlahPorsi = widget.pesananLama.jumlahPorsi;
  }

  void _simpan() {
    if (_kunciForm.currentState!.validate()) {
      _kunciForm.currentState!.save();
      final pesananBaru = ItemPesanan(
        menu: widget.pesananLama.menu,
        namaPemesan: _namaPemesan,
        jumlahPorsi: _jumlahPorsi,
      );
      Navigator.of(context).pop(
        HasilUbahPesanan(
          aksi: AksiUbahPesanan.diubah,
          pesananBaru: pesananBaru,
        ),
      );
    }
  }

  Future<void> _konfirmasiHapus() async {
    final yakin = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Hapus Pesanan?'),
          content: Text(
            'Apakah Anda yakin ingin menghapus pesanan ${widget.pesananLama.menu.nama}?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Batal'),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: TextButton.styleFrom(foregroundColor: Colors.red),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );

    if (yakin == true && mounted) {
      Navigator.of(context)
          .pop(const HasilUbahPesanan(aksi: AksiUbahPesanan.dihapus));
    }
  }

  Future<bool> _tanyaKeluar() async {
    final jawaban = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Keluar tanpa menyimpan?'),
          content: const Text('Perubahan pesanan Anda akan hilang.'),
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
    return PopScope(
      canPop: !_sudahDiubah,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        final bolehKeluar = await _tanyaKeluar();
        if (bolehKeluar && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Ubah Pesanan: ${widget.pesananLama.menu.nama}'),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: 'Hapus Pesanan',
              onPressed: _konfirmasiHapus,
            ),
          ],
        ),
        body: Form(
          key: _kunciForm,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                initialValue: _namaPemesan,
                decoration: const InputDecoration(
                  labelText: 'Nama Pemesan',
                  border: OutlineInputBorder(),
                ),
                onChanged: (nilai) {
                  if (!_sudahDiubah &&
                      nilai != widget.pesananLama.namaPemesan) {
                    setState(() => _sudahDiubah = true);
                  }
                },
                validator: (nilai) {
                  if (nilai == null || nilai.trim().isEmpty) {
                    return 'Nama pemesan tidak boleh kosong';
                  }
                  return null;
                },
                onSaved: (nilai) => _namaPemesan = nilai!.trim(),
              ),
              const SizedBox(height: 16),
              TextFormField(
                initialValue: _jumlahPorsi.toString(),
                decoration: const InputDecoration(
                  labelText: 'Jumlah Porsi',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                onChanged: (nilai) {
                  if (!_sudahDiubah &&
                      nilai != widget.pesananLama.jumlahPorsi.toString()) {
                    setState(() => _sudahDiubah = true);
                  }
                },
                validator: (nilai) {
                  final angka = int.tryParse(nilai ?? '');
                  if (angka == null || angka < 1) {
                    return 'Jumlah porsi minimal 1';
                  }
                  return null;
                },
                onSaved: (nilai) => _jumlahPorsi = int.parse(nilai!),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _simpan,
                icon: const Icon(Icons.save),
                label: const Text('Simpan Perubahan'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _konfirmasiHapus,
                style: OutlinedButton.styleFrom(foregroundColor: Colors.red),
                icon: const Icon(Icons.delete_outline),
                label: const Text('Hapus Pesanan Ini'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
