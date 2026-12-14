import 'package:firebase_core/firebase_core.dart';

import 'firebase_options.dart';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

// import 'model/data_dummy.dart';
import 'model/menu.dart';
import 'ui/halaman_rinci_menu.dart';
import 'ui/halaman_tentang.dart';
import 'ui/halaman_utama.dart';
import 'service/galat_api.dart';
import 'ui/jalur.dart';
import 'lokal/sumber_lokal.dart';
import 'provider/keranjang_state.dart';
import 'repository/repo_menu_api.dart';
import 'service/layanan_api.dart';
import 'ui/widget/kartu_galat.dart';
import 'ui/widget/pesan_kosong.dart';
import 'halaman/halaman_foto_menu.dart';
import 'halaman/halaman_lokasi.dart';
import 'service/layanan_notifikasi.dart';
import 'halaman/halaman_pesanan_notifikasi.dart';

enum KeadaanMuat { awal, memuat, berhasil, gagal }

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  siapkanNotifikasi();
dengarkanNotifikasi();

  runApp(
    ChangeNotifierProvider<KeranjangState>(
      create: (_) => KeranjangState(),
      child: const AplikasiKantin(),
    ),
  );
}

class AplikasiKantin extends StatelessWidget {
  const AplikasiKantin({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Kantin Informatika',
      debugShowCheckedModeBanner: false,
      navigatorKey: kunciNavigasi,
      scaffoldMessengerKey: kunciSnackbar,
      initialRoute: Jalur.utama,
      routes: {
        Jalur.utama: (context) => const HalamanUtama(),
        Jalur.tentang: (context) => const HalamanTentang(),
        Jalur.rinci: (context) {
          final titipan = ModalRoute.of(context)?.settings.arguments;

          if (titipan is! Menu) {
            return const Scaffold(
              body: Center(child: Text('Data menu tidak diterima')),
            );
          }

          return HalamanRinciMenu(menu: titipan);
        },
        '/foto-menu': (context) => const HalamanFotoMenu(),
        '/lokasi': (context) => const HalamanLokasi(),
        '/pesanan': (context) => const HalamanPesananNotifikasi(),
      },
    );
  }
}

class HalamanMenu extends StatefulWidget {
  const HalamanMenu({super.key, this.onPilihMenu});

  final void Function(Menu menu)? onPilihMenu;

  @override
  State<HalamanMenu> createState() => _HalamanMenuState();
}

class _HalamanMenuState extends State<HalamanMenu> {
  late final TextEditingController _kataKunci;
  KeadaanMuat _keadaan = KeadaanMuat.awal;
  List<Menu> _semuaMenu = const [];
  String? _pesanGalat;
  bool _dariCache = false;
  DateTime? _diperbaruiPada;
  int _jumlahBuild = 0;
  String _kategoriTerpilih = 'semua';
  bool _tampilGrid = false;

  @override
  void initState() {
    super.initState();
    _kataKunci = TextEditingController();
    _muat();
  }

  Future<void> _muat() async {
    setState(() {
      _keadaan = KeadaanMuat.memuat;
      _pesanGalat = null;
    });

    try {
      final repo = RepositoriMenuApi(
        layanan: LayananApi(),
        lokal: SumberLokalMenu(),
      );
      await for (final hasil in repo.pantauMenu()) {
        if (!mounted) return;
        setState(() {
          _semuaMenu = hasil.daftar;
          _dariCache = hasil.dariCache;
          _diperbaruiPada = hasil.diperbaruiPada;
          _keadaan = KeadaanMuat.berhasil;
        });
      }
    } on GagalJaringan catch (e) {
      _tandaiGagal(e.pesan);
    } on GagalKonflik catch (e) {
      _tandaiGagal(e.pesan);
    } on GagalServer catch (_) {
      _tandaiGagal('Ada gangguan di server kami');
    }
  }

  void _tandaiGagal(String pesan) {
    if (!mounted) return;
    setState(() {
      _pesanGalat = pesan;
      _keadaan = KeadaanMuat.gagal;
    });
  }

  @override
  void dispose() {
    _kataKunci.dispose();
    super.dispose();
  }

  List<Menu> get menuTersaring {
    final kunci = _kataKunci.text.toLowerCase().trim();
    List<Menu> hasil;
    if (kunci.isEmpty) {
      hasil = _semuaMenu;
    } else {
      hasil = _semuaMenu
          .where(
            (menu) =>
                menu.nama.toLowerCase().contains(kunci) ||
                menu.kategori.toLowerCase().contains(kunci),
          )
          .toList();
    }
    if (_kategoriTerpilih != 'semua') {
      hasil = hasil
          .where((menu) => menu.kategori == _kategoriTerpilih)
          .toList();
    }
    return hasil;
  }

  @override
  Widget build(BuildContext context) {
    _jumlahBuild++;
    final hasil = menuTersaring;
    return Scaffold(
      appBar: AppBar(
        title: Text('Menu Kantin (Build: $_jumlahBuild)'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            onPressed: () {
              Navigator.of(context).pushNamed(Jalur.tentang);
            },
          ),
          IconButton(
            icon: Icon(_tampilGrid ? Icons.view_list : Icons.grid_view),
            tooltip: _tampilGrid ? 'Tampilan daftar' : 'Tampilan petak',
            onPressed: () => setState(() => _tampilGrid = !_tampilGrid),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _kataKunci,
              decoration: InputDecoration(
                hintText: 'Cari menu',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _kataKunci.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        tooltip: 'Bersihkan pencarian',
                        onPressed: () {
                          _kataKunci.clear();
                          setState(() {});
                        },
                      )
                    : null,
                border: const OutlineInputBorder(),
              ),
              onChanged: (teks) {
                setState(() {});
              },
            ),
          ),
          // ── L2: pilihan kategori ─────────────────────────────────
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 4),
            child: Wrap(
              spacing: 8,
              runSpacing: 4,
              children: [
                for (final kategori in ['semua', 'makanan', 'minuman'])
                  ChoiceChip(
                    label: Text(
                      kategori[0].toUpperCase() + kategori.substring(1),
                    ),
                    selected: _kategoriTerpilih == kategori,
                    onSelected: (_) {
                      setState(() => _kategoriTerpilih = kategori);
                    },
                  ),
              ],
            ),
          ),
          Expanded(child: _isiMenu(hasil)),
        ],
      ),
    );
  }

  Widget _isiMenu(List<Menu> hasil) {
    if (_keadaan == KeadaanMuat.awal || _keadaan == KeadaanMuat.memuat) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_keadaan == KeadaanMuat.gagal) {
      return KartuGalat(
        pesan: _pesanGalat ?? 'Gagal memuat menu',
        onCobaLagi: _muat,
      );
    }

    if (_semuaMenu.isEmpty) {
      return const PesanKosong(pesan: 'Belum ada menu hari ini');
    }

    if (hasil.isEmpty) {
      return const PesanKosong(pesan: 'Menu tidak ditemukan');
    }

    final konten = RefreshIndicator(
      onRefresh: _muat,
      child: _isiDaftarAtauGrid(hasil),
    );
    if (!_dariCache) return konten;

    return Column(
      children: [
        Container(
          width: double.infinity,
          color: Colors.amber.shade100,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Text(
            'Menampilkan data tersimpan per ${_format(_diperbaruiPada)}',
            style: const TextStyle(fontSize: 13),
          ),
        ),
        Expanded(child: konten),
      ],
    );
  }

  String _format(DateTime? waktu) {
    if (waktu == null) return '-';
    final jam = waktu.hour.toString().padLeft(2, '0');
    final menit = waktu.minute.toString().padLeft(2, '0');
    return 'pukul $jam.$menit';
  }

  Widget _isiDaftarAtauGrid(List<Menu> hasil) {
    if (_tampilGrid) {
      return LayoutBuilder(
        builder: (context, batasan) {
          final jumlahKolom = batasan.maxWidth < 360
              ? 1
              : batasan.maxWidth < 600
              ? 2
              : batasan.maxWidth < 900
              ? 3
              : 4;
          final rasio = jumlahKolom == 1 ? 2.5 : 1.3;
          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: jumlahKolom,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: rasio,
            ),
            itemCount: hasil.length,
            itemBuilder: (context, indeks) {
              return GestureDetector(
                onTap: () {
                  if (widget.onPilihMenu != null) {
                    widget.onPilihMenu!(hasil[indeks]);
                  } else {
                    Navigator.of(context)
                        .pushNamed(Jalur.rinci, arguments: hasil[indeks]);
                  }
                },
                child: _KartuMenuPetak(menu: hasil[indeks]),
              );
            },
          );
        },
      );
    }

    return ListView.builder(
      itemCount: hasil.length,
      itemBuilder: (context, indeks) {
        return KartuMenu(
          menu: hasil[indeks],
          onTap: () {
            if (widget.onPilihMenu != null) {
              widget.onPilihMenu!(hasil[indeks]);
            } else {
              Navigator.of(context)
                  .pushNamed(Jalur.rinci, arguments: hasil[indeks]);
            }
          },
        );
      },
    );
  }
}

String formatRupiah(int nilai) {
  final angka = nilai.toString();
  final hasil = StringBuffer();
  for (var i = 0; i < angka.length; i++) {
    final sisa = angka.length - i;
    hasil.write(angka[i]);
    if (sisa > 1 && sisa % 3 == 1) {
      hasil.write('.');
    }
  }
  return 'Rp${hasil.toString()}';
}

class LabelKategori extends StatelessWidget {
  const LabelKategori({super.key, required this.kategori});

  final String kategori;

  @override
  Widget build(BuildContext context) {
    final isMakanan = kategori.toLowerCase() == 'makanan';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: isMakanan ? Colors.teal : Colors.blue,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        kategori,
        style: const TextStyle(
          fontSize: 11,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _KartuMenuPetak extends StatelessWidget {
  const _KartuMenuPetak({required this.menu});

  final Menu menu;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Icon(
              menu.kategori == 'minuman' ? Icons.local_cafe : Icons.restaurant,
              size: 28,
              color: const Color(0xFF0E7A70),
            ),
            Text(
              menu.nama,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                LabelKategori(kategori: menu.kategori),
                Text(
                  formatRupiah(menu.harga),
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _FormPesanan extends StatefulWidget {
  const _FormPesanan({required this.menu, required this.onPesan});

  final Menu menu;
  final void Function(String nama, int porsi) onPesan;

  @override
  State<_FormPesanan> createState() => _FormPesananState();
}

class _FormPesananState extends State<_FormPesanan> {
  final _kunciForm = GlobalKey<FormState>();
  String _namaPemesan = '';
  int _jumlahPorsi = 1;

  void _simpan() {
    if (_kunciForm.currentState!.validate()) {
      _kunciForm.currentState!.save();
      widget.onPesan(_namaPemesan, _jumlahPorsi);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _kunciForm,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Pesan ${widget.menu.nama}',
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            TextFormField(
              decoration: const InputDecoration(
                labelText: 'Nama pemesan',
                border: OutlineInputBorder(),
              ),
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
            const SizedBox(height: 12),
            FilledButton(onPressed: _simpan, child: const Text('Pesan')),
          ],
        ),
      ),
    );
  }
}

class KartuMenu extends StatelessWidget {
  const KartuMenu({super.key, required this.menu, this.onTap});

  final Menu menu;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              Icon(
                menu.kategori == 'minuman'
                    ? Icons.local_cafe
                    : Icons.restaurant,
                size: 36,
                color: const Color(0xFF0E7A70),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      menu.nama,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        LabelKategori(kategori: menu.kategori),
                        if (!menu.tersedia) ...[
                          const SizedBox(width: 8),
                          const Text(
                            'habis',
                            style: TextStyle(
                              color: Colors.red,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      formatRupiah(menu.harga),
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
