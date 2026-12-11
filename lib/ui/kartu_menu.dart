import 'package:flutter/material.dart';

import '../model/menu.dart';

class KartuMenuPetak extends StatelessWidget {
  const KartuMenuPetak({super.key, required this.menu});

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
            ),
            Text(
              menu.nama,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
            Text('Rp${menu.harga}'),
          ],
        ),
      ),
    );
  }
}
