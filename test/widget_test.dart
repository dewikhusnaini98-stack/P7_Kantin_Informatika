import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:kantin_informatika/provider/keranjang_state.dart';
import 'package:kantin_informatika/main.dart';

void main() {
  testWidgets('Aplikasi Kantin memuat halaman menu utama', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider<KeranjangState>(
        create: (_) => KeranjangState(),
        child: const AplikasiKantin(),
      ),
    );

    expect(find.text('Menu Kantin'), findsOneWidget);
  });
}
