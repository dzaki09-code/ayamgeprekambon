import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/detail_pesanan_model.dart';
import '../models/menu_model.dart';
import '../models/pesanan_model.dart';
import '../models/user_model.dart';

/// Service terpusat untuk komunikasi aplikasi Admin Flutter dengan Supabase.
class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  SupabaseClient get _client => Supabase.instance.client;

  // ===========================================================================
  // AUTH ADMIN
  // ===========================================================================

  /// Login ke Supabase Auth dan memverifikasi bahwa akun memiliki role 'admin'.
  Future<UserModel> loginAdmin(String email, String password) async {
    final AuthResponse res = await _client.auth.signInWithPassword(
      email: email.trim(),
      password: password.trim(),
    );

    final User? authUser = res.user;
    if (authUser == null) {
      throw Exception('Login gagal. Periksa email dan password Anda.');
    }

    final Map<String, dynamic>? profile = await _client
        .from('profiles')
        .select()
        .eq('id', authUser.id)
        .maybeSingle();

    if (profile == null || profile['role'] != 'admin') {
      await _client.auth.signOut();
      throw Exception('Akses ditolak. Akun ini bukan akun Admin toko.');
    }

    return UserModel(
      id: 0,
      nama: (profile['nama'] as String?) ?? 'Admin Toko',
      email: authUser.email ?? email.trim(),
      noHp: (profile['no_hp'] as String?) ?? '',
      password: '',
      alamat: (profile['alamat'] as String?) ?? '',
      role: 'admin',
      saldoGeprekPay: 0,
      poinBerkah: 0,
      createdAt: (profile['created_at'] as String?) ??
          DateTime.now().toIso8601String(),
    );
  }

  Future<void> logout() async {
    await _client.auth.signOut();
  }

  // ===========================================================================
  // KELOLA MENU & UPLOAD FOTO (BUCKET: menu-images)
  // ===========================================================================

  Future<List<MenuModel>> getAllMenu({
    String kategori = 'Semua',
    String keyword = '',
  }) async {
    var query = _client.from('menu').select();

    if (kategori != 'Semua') {
      query = query.eq('kategori', kategori);
    }

    if (keyword.trim().isNotEmpty) {
      query = query.ilike('nama_menu', '%${keyword.trim()}%');
    }

    final List<dynamic> rows = await query.order('id', ascending: true);
    return rows
        .map((e) => MenuModel.fromSupabase(e as Map<String, dynamic>))
        .toList();
  }

  /// Upload foto menu ke bucket `menu-images` dan mengembalikan URL publiknya.
  Future<String> uploadMenuImage(XFile imageFile) async {
    final Uint8List bytes = await imageFile.readAsBytes();
    final String ext = imageFile.name.contains('.')
        ? imageFile.name.split('.').last.toLowerCase()
        : 'jpg';
    final String safeExt =
        (ext == 'png' || ext == 'webp' || ext == 'jpeg' || ext == 'jpg')
            ? ext
            : 'jpg';
    final String contentType =
        safeExt == 'png' ? 'image/png' : (safeExt == 'webp' ? 'image/webp' : 'image/jpeg');
    final String fileName =
        'menu_${DateTime.now().millisecondsSinceEpoch}.$safeExt';

    await _client.storage.from('menu-images').uploadBinary(
          fileName,
          bytes,
          fileOptions: FileOptions(
            contentType: contentType,
            upsert: true,
          ),
        );

    return _client.storage.from('menu-images').getPublicUrl(fileName);
  }

  Future<void> insertMenu(MenuModel menu) async {
    await _client.from('menu').insert(menu.toSupabaseMap());
  }

  Future<void> updateMenu(MenuModel menu) async {
    if (menu.id == null) return;
    await _client.from('menu').update(menu.toSupabaseMap()).eq('id', menu.id!);
  }

  Future<void> deleteMenu(int id) async {
    await _client.from('menu').delete().eq('id', id);
  }

  Future<void> updateStokMenu(int id, int stokBaru) async {
    await _client.from('menu').update({
      'stok_porsi': stokBaru,
      'tersedia': stokBaru > 0,
    }).eq('id', id);
  }

  Future<void> toggleTersediaMenu(int id, bool tersedia) async {
    await _client.from('menu').update({'tersedia': tersedia}).eq('id', id);
  }

  // ===========================================================================
  // PESANAN & REALTIME DASHBOARD ADMIN
  // ===========================================================================

  Future<List<PesananModel>> getSemuaPesanan() async {
    final List<dynamic> rows = await _client
        .from('pesanan')
        .select()
        .order('created_at', ascending: false);

    return rows
        .map((e) => PesananModel.fromSupabase(e as Map<String, dynamic>))
        .toList();
  }

  /// Stream real-time untuk tabel `pesanan` agar order baru langsung muncul di Admin.
  Stream<List<PesananModel>> streamPesanan() {
    return _client
        .from('pesanan')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(PesananModel.fromSupabase).toList());
  }

  Future<List<DetailPesananModel>> getDetailPesanan(int pesananId) async {
    final List<dynamic> rows = await _client
        .from('detail_pesanan')
        .select()
        .eq('pesanan_id', pesananId);

    return rows
        .map((e) => DetailPesananModel.fromSupabase(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> updateStatusPesanan(int pesananId, String statusBaru) async {
    await _client
        .from('pesanan')
        .update({'status': statusBaru}).eq('id', pesananId);
  }

  Future<void> konfirmasiPembayaran(
    int pesananId,
    String statusPembayaranBaru,
  ) async {
    await _client
        .from('pesanan')
        .update({'status_pembayaran': statusPembayaranBaru}).eq('id', pesananId);
  }
}
