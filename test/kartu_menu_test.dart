import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kantin_informatika/main.dart';
import 'package:kantin_informatika/model/menu.dart';

void main() {
  testWidgets('KartuMenu menampilkan nama dan harga menu',
      (WidgetTester tester) async {
    const menu = Menu(
      id: 1,
      nama: 'Nasi Goreng',
      harga: 15000,
      kategori: 'Makanan',
      tersedia: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: KartuMenu(menu: menu),
        ),
      ),
    );

    expect(find.text('Nasi Goreng'), findsOneWidget);
    expect(find.textContaining('15.000'), findsOneWidget);
  });
}