import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Kumpulan validasi input form & layanan hashing password
/// (digunakan oleh UI frontend dan lapisan service/backend).
class AppValidators {
  static final RegExp _emailRegex = RegExp(
    r'^[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}$',
  );

  static final RegExp _digitsOnlyRegex = RegExp(r'^[0-9]+$');

  /// 1. Validasi Nama Lengkap: wajib diisi, tidak boleh hanya spasi, min. 3 karakter.
  static String? validateNama(String? value) {
    if (value == null || value.isEmpty || value.trim().isEmpty) {
      return 'Nama lengkap wajib diisi.';
    }
    if (value.trim().length < 3) {
      return 'Nama lengkap minimal 3 karakter.';
    }
    return null;
  }

  /// 2. Validasi Nomor HP / WhatsApp:
  /// wajib diisi, hanya angka, format nomor HP Indonesia (08... / 628...), 10-13 digit.
  static String? validateNoHpIndonesia(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) {
      return 'Nomor HP / WhatsApp wajib diisi.';
    }
    if (!_digitsOnlyRegex.hasMatch(v)) {
      return 'Nomor HP hanya boleh berisi angka.';
    }
    if (!v.startsWith('08') && !v.startsWith('628')) {
      return 'Gunakan format nomor HP Indonesia (diawali 08 atau 628).';
    }
    if (v.length < 10 || v.length > 13) {
      return 'Nomor HP harus terdiri dari 10 hingga 13 digit.';
    }
    return null;
  }

  /// 3. Validasi Email: wajib diisi, format email valid dengan @ dan domain benar.
  static String? validateEmail(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) {
      return 'Email wajib diisi.';
    }
    if (!_emailRegex.hasMatch(v)) {
      return 'Format email tidak valid (contoh: nama@gmail.com).';
    }
    return null;
  }

  /// 4. Validasi Password: wajib diisi, minimal 8 karakter (saat daftar).
  static String? validatePassword(String? value, {bool isRegister = true}) {
    if (value == null || value.isEmpty) {
      return 'Password wajib diisi.';
    }
    if (isRegister && value.length < 8) {
      return 'Password minimal 8 karakter.';
    }
    return null;
  }

  /// 5. Validasi Konfirmasi Password: wajib diisi & harus sama dengan password.
  static String? validateConfirmPassword(String? value, String password) {
    if (value == null || value.isEmpty) {
      return 'Konfirmasi password wajib diisi.';
    }
    if (value != password) {
      return 'Konfirmasi password tidak sama dengan password.';
    }
    return null;
  }

  /// Menghasilkan salt acak + hash SHA-256 agar password tidak disimpan sebagai teks biasa.
  static String hashPassword(String password) {
    final random = Random.secure();
    final saltBytes = List<int>.generate(16, (_) => random.nextInt(256));
    final salt = base64UrlEncode(saltBytes);
    final digest = sha256.convert(utf8.encode('$salt:$password'));
    return '$salt:${digest.toString()}';
  }

  /// Memverifikasi password teks input terhadap hash tersimpan (`salt:hash`).
  static bool verifyPassword(String password, String storedHash) {
    final parts = storedHash.split(':');
    if (parts.length != 2) return false;
    final salt = parts[0];
    final expectedHash = parts[1];
    final digest = sha256.convert(utf8.encode('$salt:$password')).toString();
    return digest == expectedHash;
  }
}
