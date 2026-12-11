import 'package:flutter/material.dart';

class PesanKosong extends StatelessWidget {
  const PesanKosong({
    super.key,
    required this.pesan,
  });

  final String pesan;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inbox_outlined, size: 48, color: Colors.grey),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}
