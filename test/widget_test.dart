import 'package:flutter_test/flutter_test.dart';
import 'package:aplikasi_ayamgeprekambon/main.dart';

void main() {
  testWidgets('Menampilkan Splash Screen Ayam Geprek Ambon',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AyamGeprekAmbonApp());

    // Pastikan teks merek tampil di layar pembuka
    expect(find.text('AYAM GEPREK AMBON'), findsOneWidget);
  });
}
