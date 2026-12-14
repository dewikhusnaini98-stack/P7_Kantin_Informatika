import 'package:flutter/material.dart';

import 'halaman_keranjang.dart';
import 'halaman_rinci_menu.dart';
import 'halaman_riwayat.dart';
import 'jalur.dart';
import 'lencana_keranjang.dart';
import '../main.dart';
import '../model/menu.dart';
import '../service/layanan_notifikasi.dart';

class HalamanUtama extends StatefulWidget {
  const HalamanUtama({super.key});

  @override
  State<HalamanUtama> createState() => _HalamanUtamaState();
}

class _HalamanUtamaState extends State<HalamanUtama> {
  int _indeksTab = 0;

  @override
  void initState() {
    super.initState();
    siapkanNotifikasi();
    dengarkanNotifikasi();
  }

  void _bukaRinciMenu(Menu menu) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (context) => HalamanRinciMenu(menu: menu)),
    );
  }

  List<Widget> get _isiTab => [
    HalamanMenu(onPilihMenu: _bukaRinciMenu),
    const HalamanKeranjang(),
    const HalamanRiwayat(),
    const Center(child: Text('Halaman akun')),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Kantin Informatika')),
      drawer: Drawer(
        child: ListView(
          children: [
            const DrawerHeader(child: Text('Kantin Informatika')),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Foto Menu'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed('/foto-menu');
              },
            ),
            ListTile(
              leading: const Icon(Icons.location_on),
              title: const Text('Cek Lokasi'),
              onTap: () {
                Navigator.pop(context);
                Navigator.pushNamed(context, '/lokasi');
              },
            ),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: const Text('Tentang'),
              onTap: () {
                Navigator.of(context).pop();
                Navigator.of(context).pushNamed(Jalur.tentang);
              },
            ),
          ],
        ),
      ),
      body: IndexedStack(index: _indeksTab, children: _isiTab),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indeksTab,
        onDestinationSelected: (indeks) {
          setState(() => _indeksTab = indeks);
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.restaurant_menu),
            label: 'Menu',
          ),
          NavigationDestination(icon: LencanaKeranjang(), label: 'Keranjang'),
          NavigationDestination(
            icon: Icon(Icons.receipt_long),
            label: 'Riwayat',
          ),
          NavigationDestination(icon: Icon(Icons.person), label: 'Akun'),
        ],
      ),
    );
  }
}
