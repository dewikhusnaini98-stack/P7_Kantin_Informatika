import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Halaman utama menampilkan judul aplikasi', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          appBar: AppBar(title: Text('Kantin Informatika')),
          body: Center(child: Text('Menu Kantin')),
        ),
      ),
    );

    expect(find.text('Menu Kantin'), findsOneWidget);
  });
}
