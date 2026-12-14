
import 'package:flutter/material.dart';

class HalamanPesananNotifikasi extends StatelessWidget {
  const HalamanPesananNotifikasi({super.key});

  @override
  Widget build(BuildContext context) {
    final id = ModalRoute.of(context)?.settings.arguments;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Pesanan'),
      ),
      body: Center(
        child: Text(
          'Pesanan #${id ?? '-'}',
          style: const TextStyle(fontSize: 22),
        ),
      ),
    );
  }
}
