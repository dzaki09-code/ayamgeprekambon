import 'package:material_ui/material_ui.dart';

/// Kumpulan warna utama aplikasi Ayam Geprek Ambon sesuai desain Figma.
/// Tema dominan: Maroon / Merah Tua dan Putih.
class AppColors {
  // Nama warna legacy yang digunakan beberapa layar lama.
  static const Color primary = maroon;
  static const Color cream = Color(0xFFFFF8F0);

  // Warna utama merek (Maroon)
  static const Color maroon = Color(0xFF800018);
  static const Color maroonDark = Color(0xFF4D000E);
  static const Color maroonLight = Color(0xFFA3152B);
  static const Color maroonSoft = Color(0xFFFCEEEF);

  // Warna aksen dari banner promo & badge
  static const Color gold = Color(0xFFFFC107);
  static const Color goldDark = Color(0xFFE0A800);

  // Warna netral & latar belakang
  static const Color white = Color(0xFFFFFFFF);
  static const Color background = Color(0xFFF8F8FA);
  static const Color inputFill = Color(0xFFF2F3F5);
  static const Color border = Color(0xFFE5E7EB);

  // Warna teks
  static const Color textPrimary = Color(0xFF1F2937);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textMuted = Color(0xFF9CA3AF);

  // Warna status
  static const Color success = Color(0xFF16A34A);
  static const Color successSoft = Color(0xFFDCFCE7);
  static const Color warning = Color(0xFFD97706);
  static const Color warningSoft = Color(0xFFFEF3C7);
  static const Color danger = Color(0xFFDC2626);
  static const Color dangerSoft = Color(0xFFFEE2E2);
}
