import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aplikasi_ayamgeprekambon/main.dart';
import 'package:aplikasi_ayamgeprekambon/screens/login_screen.dart';
import 'package:aplikasi_ayamgeprekambon/utils/validators.dart';

void main() {
  testWidgets('Validasi login hanya muncul setelah mencoba masuk',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));

    expect(find.text('Email wajib diisi.'), findsNothing);

    await tester.enterText(find.byType(TextFormField).last, 'password');
    expect(find.text('Email wajib diisi.'), findsNothing);

    await tester.tap(find.text('Masuk'));
    await tester.pump();

    expect(find.text('Email wajib diisi.'), findsOneWidget);
  });

  testWidgets('Menampilkan Splash Screen Ayam Geprek Ambon',
      (WidgetTester tester) async {
    await tester.pumpWidget(const AyamGeprekAmbonApp());

    // Pastikan teks merek tampil di layar pembuka
    expect(find.text('AYAM GEPREK AMBON'), findsOneWidget);

    // Selesaikan animasi splash screen dan verifikasi transisi ke Beranda Pelanggan
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    expect(find.text('Mau makan di mana hari ini?'), findsOneWidget);
  });

  group('AppValidators', () {
    test('Validasi Nama Lengkap', () {
      expect(AppValidators.validateNama(''), isNotNull);
      expect(AppValidators.validateNama('   '), isNotNull);
      expect(AppValidators.validateNama('Ab'), isNotNull);
      expect(AppValidators.validateNama('Budi Santoso'), isNull);
    });

    test('Validasi Nomor HP Indonesia', () {
      expect(AppValidators.validateNoHpIndonesia(''), isNotNull);
      expect(AppValidators.validateNoHpIndonesia('0812abc'), isNotNull);
      expect(AppValidators.validateNoHpIndonesia('0712345678'), isNotNull);
      expect(AppValidators.validateNoHpIndonesia('081234567'), isNotNull);
      expect(AppValidators.validateNoHpIndonesia('08123456789012'), isNotNull);
      expect(AppValidators.validateNoHpIndonesia('081234567890'), isNull);
    });

    test('Validasi Email', () {
      expect(AppValidators.validateEmail(''), isNotNull);
      expect(AppValidators.validateEmail('budi.com'), isNotNull);
      expect(AppValidators.validateEmail('budi@gmail'), isNotNull);
      expect(AppValidators.validateEmail('nama@gmail.com'), isNull);
    });

    test('Validasi Password & Konfirmasi Password', () {
      expect(AppValidators.validatePassword('1234567'), isNotNull);
      expect(AppValidators.validatePassword('12345678'), isNull);
      expect(
        AppValidators.validateConfirmPassword('12345679', '12345678'),
        isNotNull,
      );
      expect(
        AppValidators.validateConfirmPassword('12345678', '12345678'),
        isNull,
      );
    });

    test('Hashing & verifikasi password tidak menyimpan teks biasa', () {
      final hash = AppValidators.hashPassword('rahasia123');
      expect(hash, isNot('rahasia123'));
      expect(hash.contains(':'), isTrue);
      expect(AppValidators.verifyPassword('rahasia123', hash), isTrue);
      expect(AppValidators.verifyPassword('salah123', hash), isFalse);
    });
  });
}
