import 'package:flutter/material.dart';

class KartuGalat extends StatelessWidget {
  const KartuGalat({
    super.key,
    required this.pesan,
    required this.onCobaLagi,
  });

  final String pesan;
  final VoidCallback onCobaLagi;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onCobaLagi,
              child: const Text('Coba lagi'),
            ),
          ],
        ),
      ),
    );
  }
}
