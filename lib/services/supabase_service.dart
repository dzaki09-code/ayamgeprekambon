import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../config/supabase_config.dart';
import '../models/area_delivery_model.dart';
import '../models/cart_item_model.dart';
import '../models/detail_pesanan_model.dart';
import '../models/menu_model.dart';
import '../models/pesanan_model.dart';
import '../models/store_settings_model.dart';
import '../models/user_model.dart';
import '../utils/validators.dart';

/// Service terpusat untuk komunikasi aplikasi Admin Flutter dengan Supabase.
class SupabaseService {
  SupabaseService._();
  static final SupabaseService instance = SupabaseService._();

  SupabaseClient get _client => Supabase.instance.client;

  // ===========================================================================
  // DATA MOCK LOKAL (AKTIF SAAT SupabaseConfig.useMockData == true)
  // ===========================================================================

  int _mockNextMenuId = 36;
  int _mockNextPesananId = 105;
  int _mockNextDetailId = 7;
  StoreSettingsModel _mockStoreSettings = const StoreSettingsModel();
  UserModel? _mockCustomerUser;
  final Map<String, UserModel> _mockRegisteredCustomers = {};
  final StreamController<List<PesananModel>> _mockPesananController =
      StreamController<List<PesananModel>>.broadcast();
  final StreamController<List<MenuModel>> _mockMenuController =
      StreamController<List<MenuModel>>.broadcast();
  final StreamController<StoreSettingsModel> _mockStoreSettingsController =
      StreamController<StoreSettingsModel>.broadcast();

  final List<AreaDeliveryModel> _mockAreas = const [
    AreaDeliveryModel(id: 1, namaArea: 'Sekitar Toko (< 1 km)', ongkir: 2000),
    AreaDeliveryModel(id: 2, namaArea: 'Ambon Kota / Sirimau', ongkir: 5000),
    AreaDeliveryModel(id: 3, namaArea: 'Passo / Baguala', ongkir: 8000),
  ];

  final List<MenuModel> _mockMenu = [
    // ======================== MAKANAN ========================
    MenuModel(
      id: 1,
      namaMenu: 'Nasi 3T',
      kategori: 'Makanan',
      deskripsi: 'Nasi hangat dengan tahu, tempe, dan telur goreng + sambal.',
      harga: 9000,
      stokPorsi: 25,
      tersedia: true,
      isTerlaris: true,
      rating: 4.9,
    ),
    MenuModel(
      id: 2,
      namaMenu: 'Ayam Geprek',
      kategori: 'Makanan',
      deskripsi: 'Ayam goreng crispy digeprek dengan sambal pilihan.',
      harga: 16000,
      stokPorsi: 30,
      tersedia: true,
      isTerlaris: true,
      rating: 4.9,
    ),
    MenuModel(
      id: 3,
      namaMenu: 'Ayam Penyet',
      kategori: 'Makanan',
      deskripsi: 'Ayam goreng empuk penyet dengan sambal uleg khas Ambon.',
      harga: 16000,
      stokPorsi: 25,
      tersedia: true,
      isTerlaris: true,
      rating: 4.9,
    ),
    MenuModel(
      id: 4,
      namaMenu: 'Ayam Bakar',
      kategori: 'Makanan',
      deskripsi: 'Ayam bakar bumbu kecap rempah gurih manis meresap.',
      harga: 16000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 5,
      namaMenu: 'Ikan Laut Bakar',
      kategori: 'Makanan',
      deskripsi: 'Ikan laut segar bakar dengan sambal khas.',
      harga: 18000,
      stokPorsi: 15,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 6,
      namaMenu: 'Ikan Goreng',
      kategori: 'Makanan',
      deskripsi: 'Ikan goreng renyah disajikan dengan sambal dan lalapan.',
      harga: 18000,
      stokPorsi: 15,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 7,
      namaMenu: 'Nasi Goreng',
      kategori: 'Makanan',
      deskripsi: 'Nasi goreng spesial bumbu racik gurih.',
      harga: 12000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 8,
      namaMenu: 'MieNas (Mie Nasi Goreng)',
      kategori: 'Makanan',
      deskripsi: 'Perpaduan mie dan nasi goreng porsi mengenyangkan.',
      harga: 15000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 9,
      namaMenu: 'Nasi Goreng Ayam',
      kategori: 'Makanan',
      deskripsi: 'Nasi goreng spesial dengan potongan daging ayam melimpah.',
      harga: 20000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: true,
      rating: 4.9,
    ),
    MenuModel(
      id: 10,
      namaMenu: 'Mie Pedas Level 1-5',
      kategori: 'Makanan',
      deskripsi: 'Mie pedas gurih dengan tingkat kepedasan level 1 sampai 5.',
      harga: 10000,
      stokPorsi: 25,
      tersedia: true,
      isTerlaris: true,
      rating: 4.8,
    ),
    MenuModel(
      id: 11,
      namaMenu: 'Mie Goreng Bahagia',
      kategori: 'Makanan',
      deskripsi: 'Mie goreng nikmat dengan topping lengkap.',
      harga: 10000,
      stokPorsi: 25,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 12,
      namaMenu: 'Mie Kuah',
      kategori: 'Makanan',
      deskripsi: 'Mie kuah hangat dengan bumbu gurih.',
      harga: 10000,
      stokPorsi: 25,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 13,
      namaMenu: 'Mie Kwetiaw',
      kategori: 'Makanan',
      deskripsi: 'Kwetiaw goreng/kuah lembut dengan bumbu spesial.',
      harga: 12000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),

    // ======================== CEMILAN ========================
    MenuModel(
      id: 14,
      namaMenu: 'Corndog Mozarella',
      kategori: 'Cemilan',
      deskripsi: 'Corndog renyah dengan isian keju mozarella lumer.',
      harga: 10000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: true,
      rating: 4.8,
    ),
    MenuModel(
      id: 15,
      namaMenu: 'Kebab Special',
      kategori: 'Cemilan',
      deskripsi:
          'Kebab panggang isi daging melimpah, sayuran, dan saus spesial.',
      harga: 12000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: true,
      rating: 4.9,
    ),
    MenuModel(
      id: 16,
      namaMenu: 'Kebab Pedas / Beef',
      kategori: 'Cemilan',
      deskripsi: 'Harga bervariasi Rp 8.000 - Rp 10.000 sesuai ukuran.',
      harga: 8000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 17,
      namaMenu: 'Kebab Manis',
      kategori: 'Cemilan',
      deskripsi: 'Harga bervariasi Rp 8.000 - Rp 10.000 dengan isian manis.',
      harga: 8000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 18,
      namaMenu: 'Pisang Gembul',
      kategori: 'Cemilan',
      deskripsi: 'Pisang olahan lembut dengan topping pilihan.',
      harga: 10000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 19,
      namaMenu: 'Pisang Krispi',
      kategori: 'Cemilan',
      deskripsi: 'Pisang goreng tepung krispi dengan topping manis.',
      harga: 10000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 20,
      namaMenu: 'Banana Roll',
      kategori: 'Cemilan',
      deskripsi: 'Gulungan pisang renyah dengan saus cokelat/keju.',
      harga: 10000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 21,
      namaMenu: 'Sate Pisang',
      kategori: 'Cemilan',
      deskripsi: 'Sate pisang manis dengan balutan topping lezat.',
      harga: 5000,
      stokPorsi: 25,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 22,
      namaMenu: 'Burger Special (Daging)',
      kategori: 'Cemilan',
      deskripsi: 'Burger roti lembut dengan patty daging, selada, dan saus.',
      harga: 12000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: true,
      rating: 4.8,
    ),
    MenuModel(
      id: 23,
      namaMenu: 'Sandwich',
      kategori: 'Cemilan',
      deskripsi: 'Harga bervariasi Rp 5.000 - Rp 8.000.',
      harga: 5000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 24,
      namaMenu: 'Martabak Mie',
      kategori: 'Cemilan',
      deskripsi: 'Martabak telur isi mie gurih digoreng renyah.',
      harga: 10000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 25,
      namaMenu: 'Roti Bakar Milo & Berbagai Toping',
      kategori: 'Cemilan',
      deskripsi: 'Roti bakar hangat dengan taburan Milo dan aneka topping.',
      harga: 5000,
      stokPorsi: 25,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 26,
      namaMenu: 'Telur Gulung',
      kategori: 'Cemilan',
      deskripsi: 'Jajanan telur gulung gurih lengkap dengan saus.',
      harga: 10000,
      stokPorsi: 25,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 27,
      namaMenu: 'Takoyaki',
      kategori: 'Cemilan',
      deskripsi: 'Harga bervariasi Rp 6.000 - Rp 10.000 sesuai porsi.',
      harga: 6000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),

    // ======================== MINUMAN ========================
    MenuModel(
      id: 28,
      namaMenu: 'Fruit Thai Smoothies',
      kategori: 'Minuman',
      deskripsi: 'Minuman smoothies buah segar ala Thailand.',
      harga: 15000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: true,
      rating: 4.9,
    ),
    MenuModel(
      id: 29,
      namaMenu: 'Jus Mangga / Naga',
      kategori: 'Minuman',
      deskripsi: 'Jus buah segar pilihan mangga atau buah naga.',
      harga: 10000,
      stokPorsi: 25,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 30,
      namaMenu: 'Alpukat Kental',
      kategori: 'Minuman',
      deskripsi: 'Jus alpukat kental manis dengan susu cokelat.',
      harga: 10000,
      stokPorsi: 20,
      tersedia: true,
      isTerlaris: true,
      rating: 4.9,
    ),
    MenuModel(
      id: 31,
      namaMenu: 'Capucino Dingin',
      kategori: 'Minuman',
      deskripsi: 'Es capucino segar nikmat.',
      harga: 8000,
      stokPorsi: 30,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 32,
      namaMenu: 'Fanta Susu',
      kategori: 'Minuman',
      deskripsi: 'Perpaduan soda Fanta dingin dan susu kental manis.',
      harga: 8000,
      stokPorsi: 30,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 33,
      namaMenu: 'Ekstrajoss Susu',
      kategori: 'Minuman',
      deskripsi: 'Minuman segar Ekstrajoss campur susu dingin.',
      harga: 8000,
      stokPorsi: 30,
      tersedia: true,
      isTerlaris: false,
      rating: 4.7,
    ),
    MenuModel(
      id: 34,
      namaMenu: 'Jeruk Peras',
      kategori: 'Minuman',
      deskripsi: 'Jeruk peras asli segar dingin atau hangat.',
      harga: 8000,
      stokPorsi: 30,
      tersedia: true,
      isTerlaris: false,
      rating: 4.8,
    ),
    MenuModel(
      id: 35,
      namaMenu: 'Es Teh',
      kategori: 'Minuman',
      deskripsi: 'Es teh manis segar pelepas dahaga.',
      harga: 5000,
      stokPorsi: 50,
      tersedia: true,
      isTerlaris: true,
      rating: 4.8,
    ),
  ];

  final List<PesananModel> _mockPesanan = [
    PesananModel(
      id: 101,
      kodePesanan: 'AGA-2026-0101',
      userId: 1,
      namaPemesan: 'Budi Santoso',
      noHp: '081234567890',
      metodePengambilan: 'Dine-In',
      nomorMeja: 2,
      alamatPengiriman: 'Meja 2',
      metodePembayaran: 'Bayar di Kasir',
      statusPembayaran: 'Belum Lunas',
      subtotal: 41000,
      ongkir: 0,
      biayaLayanan: 0,
      totalHarga: 41000,
      status: 'Menunggu',
      createdAt: DateTime.now()
          .subtract(const Duration(minutes: 8))
          .toIso8601String(),
    ),
    PesananModel(
      id: 102,
      kodePesanan: 'AGA-2026-0102',
      userId: 2,
      namaPemesan: 'Siti Aminah',
      noHp: '082198765432',
      metodePengambilan: 'Delivery',
      areaPengantaran: 'Ambon Kota',
      alamatPengiriman: 'Jl. Diponegoro No. 14',
      patokan: 'Depan Apotek Sehat',
      metodePembayaran: 'DANA',
      statusPembayaran: 'Menunggu Verifikasi',
      buktiBayarUrl: 'mock://bukti-dana-102',
      subtotal: 43000,
      ongkir: 5000,
      biayaLayanan: 0,
      totalHarga: 48000,
      status: 'Dimasak',
      createdAt: DateTime.now()
          .subtract(const Duration(minutes: 25))
          .toIso8601String(),
    ),
    PesananModel(
      id: 103,
      kodePesanan: 'AGA-2026-0103',
      userId: 3,
      namaPemesan: 'Rizky Pratama',
      noHp: '085211223344',
      metodePengambilan: 'Take Away',
      waktuAmbil: '12:30 WIT',
      alamatPengiriman: 'Ambil di Toko',
      metodePembayaran: 'Bayar di Kasir',
      statusPembayaran: 'Lunas',
      subtotal: 25000,
      ongkir: 0,
      biayaLayanan: 0,
      totalHarga: 25000,
      status: 'Selesai',
      createdAt: DateTime.now()
          .subtract(const Duration(hours: 2))
          .toIso8601String(),
    ),
    PesananModel(
      id: 104,
      kodePesanan: 'AGA-2026-0104',
      userId: 4,
      namaPemesan: 'Dewi Lestari',
      noHp: '081344556677',
      metodePengambilan: 'Take Away',
      waktuAmbil: '13:00 WIT',
      alamatPengiriman: 'Ambil di Toko',
      metodePembayaran: 'Bayar di Kasir',
      statusPembayaran: 'Lunas',
      subtotal: 36000,
      ongkir: 0,
      biayaLayanan: 0,
      totalHarga: 36000,
      status: 'Selesai',
      createdAt: DateTime.now()
          .subtract(const Duration(hours: 3))
          .toIso8601String(),
    ),
  ];

  final Map<int, List<DetailPesananModel>> _mockDetailPesanan = {
    101: [
      DetailPesananModel(
        id: 1,
        pesananId: 101,
        menuId: 1,
        namaMenu: 'Paket Ayam Geprek Original',
        jumlah: 2,
        levelPedas: 'Level 3',
        jenisSambal: 'Sambal Bawang',
        hargaSatuan: 18000,
        subtotal: 36000,
      ),
      DetailPesananModel(
        id: 2,
        pesananId: 101,
        menuId: 4,
        namaMenu: 'Es Teh Manis Jumbo',
        jumlah: 1,
        levelPedas: 'Tidak Pedas',
        jenisSambal: '-',
        hargaSatuan: 5000,
        subtotal: 5000,
      ),
    ],
    102: [
      DetailPesananModel(
        id: 3,
        pesananId: 102,
        menuId: 1,
        namaMenu: 'Paket Ayam Geprek Original',
        jumlah: 1,
        levelPedas: 'Level 5',
        jenisSambal: 'Sambal Bawang',
        sambalDipisah: true,
        hargaSatuan: 18000,
        subtotal: 18000,
      ),
      DetailPesananModel(
        id: 4,
        pesananId: 102,
        menuId: 2,
        namaMenu: 'Paket Ayam Geprek Keju Mozarella',
        jumlah: 1,
        levelPedas: 'Level 2',
        jenisSambal: 'Sambal Matah',
        hargaSatuan: 25000,
        subtotal: 25000,
      ),
    ],
    103: [
      DetailPesananModel(
        id: 5,
        pesananId: 103,
        menuId: 2,
        namaMenu: 'Paket Ayam Geprek Keju Mozarella',
        jumlah: 1,
        levelPedas: 'Level 1',
        jenisSambal: 'Sambal Bawang',
        hargaSatuan: 25000,
        subtotal: 25000,
      ),
    ],
    104: [
      DetailPesananModel(
        id: 6,
        pesananId: 104,
        menuId: 1,
        namaMenu: 'Paket Ayam Geprek Original',
        jumlah: 2,
        levelPedas: 'Level 2',
        jenisSambal: 'Sambal Bawang',
        hargaSatuan: 18000,
        subtotal: 36000,
      ),
    ],
  };

  void _emitMockPesanan() {
    if (!_mockPesananController.isClosed) {
      _mockPesananController.add(List<PesananModel>.from(_mockPesanan));
    }
  }

  void _emitMockMenu() {
    if (!_mockMenuController.isClosed) {
      _mockMenuController.add(List<MenuModel>.from(_mockMenu));
    }
  }

  // ===========================================================================
  // AUTH ADMIN
  // ===========================================================================

  /// Login ke Supabase Auth dan memverifikasi bahwa akun memiliki role 'admin'.
  Future<UserModel> loginAdmin(String email, String password) async {
    final emailErr = AppValidators.validateEmail(email);
    if (emailErr != null) throw Exception(emailErr);

    final passErr = AppValidators.validatePassword(password, isRegister: false);
    if (passErr != null) throw Exception(passErr);

    final cleanEmail = email.trim().toLowerCase();

    if (SupabaseConfig.useMockData) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      return UserModel(
        id: 1,
        nama: 'Admin Toko (Mock)',
        email: cleanEmail,
        noHp: '081200000000',
        password: AppValidators.hashPassword(password),
        alamat: 'Outlet Ayam Geprek Ambon',
        role: 'admin',
        saldoGeprekPay: 0,
        poinBerkah: 0,
        createdAt: DateTime.now().toIso8601String(),
      );
    }

    late final AuthResponse res;
    try {
      res = await _client.auth.signInWithPassword(
        email: cleanEmail,
        password: password,
      );
    } on AuthException catch (e) {
      throw Exception(_terjemahkanAuthError(e.message));
    }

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
      createdAt:
          (profile['created_at'] as String?) ??
          DateTime.now().toIso8601String(),
    );
  }

  Future<void> logout() async {
    if (SupabaseConfig.useMockData) return;
    await _client.auth.signOut();
  }

  // ===========================================================================
  // KELOLA MENU & UPLOAD FOTO (BUCKET: menu-images)
  // ===========================================================================

  Future<List<MenuModel>> getAllMenu({
    String kategori = 'Semua',
    String keyword = '',
  }) async {
    if (SupabaseConfig.useMockData) {
      final String q = keyword.trim().toLowerCase();
      return _mockMenu.where((m) {
        final matchKat = kategori == 'Semua' || m.kategori == kategori;
        final matchKey = q.isEmpty || m.namaMenu.toLowerCase().contains(q);
        return matchKat && matchKey;
      }).toList();
    }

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

    if (SupabaseConfig.useMockData) {
      return 'data:image/$safeExt;base64,${base64Encode(bytes)}';
    }

    final String contentType = safeExt == 'png'
        ? 'image/png'
        : (safeExt == 'webp' ? 'image/webp' : 'image/jpeg');
    final String fileName =
        'menu_${DateTime.now().millisecondsSinceEpoch}.$safeExt';

    await _client.storage
        .from('menu-images')
        .uploadBinary(
          fileName,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );

    return _client.storage.from('menu-images').getPublicUrl(fileName);
  }

  Future<void> insertMenu(MenuModel menu) async {
    if (SupabaseConfig.useMockData) {
      _mockMenu.add(
        MenuModel(
          id: _mockNextMenuId++,
          namaMenu: menu.namaMenu,
          kategori: menu.kategori,
          deskripsi: menu.deskripsi,
          harga: menu.harga,
          hargaCoret: menu.hargaCoret,
          stokPorsi: menu.stokPorsi,
          tersedia: menu.tersedia,
          isTerlaris: menu.isTerlaris,
          rating: menu.rating,
          gambarUrl: menu.gambarUrl,
        ),
      );
      _emitMockMenu();
      return;
    }

    await _client.from('menu').insert(menu.toSupabaseMap());
  }

  Future<void> updateMenu(MenuModel menu) async {
    if (menu.id == null) return;
    if (SupabaseConfig.useMockData) {
      final idx = _mockMenu.indexWhere((m) => m.id == menu.id);
      if (idx != -1) _mockMenu[idx] = menu;
      _emitMockMenu();
      return;
    }

    await _client.from('menu').update(menu.toSupabaseMap()).eq('id', menu.id!);
  }

  Future<void> deleteMenu(int id) async {
    if (SupabaseConfig.useMockData) {
      _mockMenu.removeWhere((m) => m.id == id);
      _emitMockMenu();
      return;
    }

    await _client.from('menu').delete().eq('id', id);
  }

  Future<void> updateStokMenu(int id, int stokBaru) async {
    if (SupabaseConfig.useMockData) {
      final idx = _mockMenu.indexWhere((m) => m.id == id);
      if (idx != -1) {
        final m = _mockMenu[idx];
        _mockMenu[idx] = MenuModel(
          id: m.id,
          namaMenu: m.namaMenu,
          kategori: m.kategori,
          deskripsi: m.deskripsi,
          harga: m.harga,
          hargaCoret: m.hargaCoret,
          stokPorsi: stokBaru,
          tersedia: stokBaru > 0,
          isTerlaris: m.isTerlaris,
          rating: m.rating,
          gambarUrl: m.gambarUrl,
        );
        _emitMockMenu();
      }
      return;
    }

    await _client
        .from('menu')
        .update({'stok_porsi': stokBaru, 'tersedia': stokBaru > 0})
        .eq('id', id);
  }

  Future<void> toggleTersediaMenu(int id, bool tersedia) async {
    if (SupabaseConfig.useMockData) {
      final idx = _mockMenu.indexWhere((m) => m.id == id);
      if (idx != -1) {
        final m = _mockMenu[idx];
        _mockMenu[idx] = MenuModel(
          id: m.id,
          namaMenu: m.namaMenu,
          kategori: m.kategori,
          deskripsi: m.deskripsi,
          harga: m.harga,
          hargaCoret: m.hargaCoret,
          stokPorsi: m.stokPorsi,
          tersedia: tersedia,
          isTerlaris: m.isTerlaris,
          rating: m.rating,
          gambarUrl: m.gambarUrl,
        );
        _emitMockMenu();
      }
      return;
    }

    await _client.from('menu').update({'tersedia': tersedia}).eq('id', id);
  }

  // ===========================================================================
  // PESANAN & REALTIME DASHBOARD ADMIN
  // ===========================================================================

  Future<List<PesananModel>> getSemuaPesanan() async {
    if (SupabaseConfig.useMockData) {
      return List<PesananModel>.from(_mockPesanan);
    }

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
    if (SupabaseConfig.useMockData) {
      return _mockPesananController.stream;
    }

    return _client
        .from('pesanan')
        .stream(primaryKey: ['id'])
        .order('created_at', ascending: false)
        .map((rows) => rows.map(PesananModel.fromSupabase).toList());
  }

  Future<List<DetailPesananModel>> getDetailPesanan(int pesananId) async {
    if (SupabaseConfig.useMockData) {
      return _mockDetailPesanan[pesananId] ?? [];
    }

    final List<dynamic> rows = await _client
        .from('detail_pesanan')
        .select()
        .eq('pesanan_id', pesananId);

    return rows
        .map((e) => DetailPesananModel.fromSupabase(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> updateStatusPesanan(int pesananId, String statusBaru) async {
    if (SupabaseConfig.useMockData) {
      final idx = _mockPesanan.indexWhere((p) => p.id == pesananId);
      if (idx != -1) {
        final p = _mockPesanan[idx];
        _mockPesanan[idx] = PesananModel(
          id: p.id,
          kodePesanan: p.kodePesanan,
          userId: p.userId,
          userUuid: p.userUuid,
          namaPemesan: p.namaPemesan,
          noHp: p.noHp,
          metodePengambilan: p.metodePengambilan,
          nomorMeja: p.nomorMeja,
          waktuAmbil: p.waktuAmbil,
          areaPengantaran: p.areaPengantaran,
          alamatPengiriman: p.alamatPengiriman,
          patokan: p.patokan,
          metodePembayaran: p.metodePembayaran,
          statusPembayaran: p.statusPembayaran,
          buktiBayarUrl: p.buktiBayarUrl,
          catatanKembalian: p.catatanKembalian,
          catatanPesanan: p.catatanPesanan,
          kodeVoucher: p.kodeVoucher,
          diskon: p.diskon,
          subtotal: p.subtotal,
          ongkir: p.ongkir,
          biayaLayanan: p.biayaLayanan,
          totalHarga: p.totalHarga,
          status: statusBaru,
          createdAt: p.createdAt,
        );
        _emitMockPesanan();
      }
      return;
    }

    await _client
        .from('pesanan')
        .update({'status': statusBaru})
        .eq('id', pesananId);
  }

  Future<void> konfirmasiPembayaran(
    int pesananId,
    String statusPembayaranBaru,
  ) async {
    if (SupabaseConfig.useMockData) {
      final idx = _mockPesanan.indexWhere((p) => p.id == pesananId);
      if (idx != -1) {
        final p = _mockPesanan[idx];
        _mockPesanan[idx] = PesananModel(
          id: p.id,
          kodePesanan: p.kodePesanan,
          userId: p.userId,
          userUuid: p.userUuid,
          namaPemesan: p.namaPemesan,
          noHp: p.noHp,
          metodePengambilan: p.metodePengambilan,
          nomorMeja: p.nomorMeja,
          waktuAmbil: p.waktuAmbil,
          areaPengantaran: p.areaPengantaran,
          alamatPengiriman: p.alamatPengiriman,
          patokan: p.patokan,
          metodePembayaran: p.metodePembayaran,
          statusPembayaran: statusPembayaranBaru,
          buktiBayarUrl: p.buktiBayarUrl,
          catatanKembalian: p.catatanKembalian,
          catatanPesanan: p.catatanPesanan,
          kodeVoucher: p.kodeVoucher,
          diskon: p.diskon,
          subtotal: p.subtotal,
          ongkir: p.ongkir,
          biayaLayanan: p.biayaLayanan,
          totalHarga: p.totalHarga,
          status: p.status,
          createdAt: p.createdAt,
        );
        _emitMockPesanan();
      }
      return;
    }

    await _client
        .from('pesanan')
        .update({'status_pembayaran': statusPembayaranBaru})
        .eq('id', pesananId);
  }

  // ===========================================================================
  // LAYANAN PELANGGAN (MENU REALTIME, AUTH DELIVERY, CHECKOUT & TRACKING)
  // ===========================================================================

  User? get currentAuthUser =>
      SupabaseConfig.useMockData ? null : _client.auth.currentUser;

  UserModel? get mockCustomerUser => _mockCustomerUser;

  /// Stream real-time daftar menu untuk pelanggan.
  Stream<List<MenuModel>> streamMenu() {
    if (SupabaseConfig.useMockData) {
      return _mockMenuController.stream;
    }

    return _client
        .from('menu')
        .stream(primaryKey: ['id'])
        .order('id', ascending: true)
        .map((rows) => rows.map(MenuModel.fromSupabase).toList());
  }

  /// Mengambil daftar area delivery yang aktif beserta ongkirnya.
  Future<List<AreaDeliveryModel>> getAreaDelivery() async {
    if (SupabaseConfig.useMockData) {
      return List<AreaDeliveryModel>.from(_mockAreas);
    }

    final List<dynamic> rows = await _client
        .from('area_delivery')
        .select()
        .eq('aktif', true)
        .order('ongkir', ascending: true);

    return rows
        .map((e) => AreaDeliveryModel.fromSupabase(e as Map<String, dynamic>))
        .toList();
  }

  /// Mengambil profil pelanggan yang sedang login (atau null jika tamu).
  Future<UserModel?> getCurrentCustomerProfile() async {
    if (SupabaseConfig.useMockData) {
      return _mockCustomerUser;
    }

    final User? authUser = _client.auth.currentUser;
    if (authUser == null) return null;

    final Map<String, dynamic>? profile = await _client
        .from('profiles')
        .select()
        .eq('id', authUser.id)
        .maybeSingle();

    if (profile == null) return null;

    return UserModel(
      id: 0,
      nama: (profile['nama'] as String?) ?? 'Pelanggan',
      email: authUser.email ?? '',
      noHp: (profile['no_hp'] as String?) ?? '',
      password: '',
      alamat: (profile['alamat'] as String?) ?? '',
      role: (profile['role'] as String?) ?? 'pelanggan',
      saldoGeprekPay: 0,
      poinBerkah: 0,
      createdAt:
          (profile['created_at'] as String?) ??
          DateTime.now().toIso8601String(),
    );
  }

  /// Login akun pelanggan (terutama untuk layanan Delivery).
  Future<UserModel> loginPelanggan(String email, String password) async {
    final emailErr = AppValidators.validateEmail(email);
    if (emailErr != null) throw Exception(emailErr);

    final passErr = AppValidators.validatePassword(password, isRegister: false);
    if (passErr != null) throw Exception(passErr);

    final cleanEmail = email.trim().toLowerCase();

    if (SupabaseConfig.useMockData) {
      await Future<void>.delayed(const Duration(milliseconds: 250));
      final existing = _mockRegisteredCustomers[cleanEmail];
      if (existing != null) {
        if (!AppValidators.verifyPassword(password, existing.password)) {
          throw Exception(
            'Email atau password salah. Silakan periksa kembali.',
          );
        }
        _mockCustomerUser = existing;
        return _mockCustomerUser!;
      }

      _mockCustomerUser = UserModel(
        id: 99,
        nama: 'Pelanggan Ambon',
        email: cleanEmail,
        noHp: '081234567890',
        password: AppValidators.hashPassword(password),
        alamat: 'Jl. Pattimura No. 12, Ambon',
        role: 'pelanggan',
        createdAt: DateTime.now().toIso8601String(),
      );
      return _mockCustomerUser!;
    }

    late final AuthResponse res;
    try {
      res = await _client.auth.signInWithPassword(
        email: cleanEmail,
        password: password,
      );
    } on AuthException catch (e) {
      throw Exception(_terjemahkanAuthError(e.message));
    }

    if (res.user == null) {
      throw Exception('Login gagal. Periksa email dan password Anda.');
    }

    final profile = await getCurrentCustomerProfile();
    if (profile != null) return profile;

    return UserModel(
      id: 0,
      nama: res.user!.userMetadata?['nama'] as String? ?? 'Pelanggan',
      email: res.user!.email ?? email.trim(),
      noHp: res.user!.userMetadata?['no_hp'] as String? ?? '',
      password: '',
      alamat: res.user!.userMetadata?['alamat'] as String? ?? '',
      role: 'pelanggan',
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  /// Daftar akun pelanggan baru (validasi backend + password di-hash).
  Future<UserModel> registerPelanggan({
    required String nama,
    required String noHp,
    required String email,
    required String password,
    String? confirmPassword,
    String alamat = '',
    String patokan = '',
  }) async {
    final namaErr = AppValidators.validateNama(nama);
    if (namaErr != null) throw Exception(namaErr);

    final hpErr = AppValidators.validateNoHpIndonesia(noHp);
    if (hpErr != null) throw Exception(hpErr);

    final emailErr = AppValidators.validateEmail(email);
    if (emailErr != null) throw Exception(emailErr);

    final passErr = AppValidators.validatePassword(password, isRegister: true);
    if (passErr != null) throw Exception(passErr);

    if (confirmPassword != null) {
      final confirmErr = AppValidators.validateConfirmPassword(
        confirmPassword,
        password,
      );
      if (confirmErr != null) throw Exception(confirmErr);
    }

    final cleanEmail = email.trim().toLowerCase();
    final hashedPassword = AppValidators.hashPassword(password);

    if (SupabaseConfig.useMockData) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      if (_mockRegisteredCustomers.containsKey(cleanEmail)) {
        throw Exception(
          'Email sudah terdaftar. Silakan gunakan email lain atau masuk.',
        );
      }
      final newUser = UserModel(
        id: 100 + _mockRegisteredCustomers.length,
        nama: nama.trim(),
        email: cleanEmail,
        noHp: noHp.trim(),
        password: hashedPassword,
        alamat: alamat.trim(),
        role: 'pelanggan',
        createdAt: DateTime.now().toIso8601String(),
      );
      _mockRegisteredCustomers[cleanEmail] = newUser;
      return newUser;
    }

    late final AuthResponse res;
    try {
      res = await _client.auth.signUp(
        email: cleanEmail,
        password: password,
        data: {
          'nama': nama.trim(),
          'no_hp': noHp.trim(),
          'alamat': alamat.trim(),
          'patokan': patokan.trim(),
          'role': 'pelanggan',
        },
      );
    } on AuthException catch (e) {
      throw Exception(_terjemahkanAuthError(e.message));
    }

    if (res.user == null) {
      throw Exception('Pendaftaran gagal. Silakan coba lagi.');
    }

    if (res.session != null) {
      await _client.auth.signOut();
    }

    return UserModel(
      id: 0,
      nama: nama.trim(),
      email: email.trim(),
      noHp: noHp.trim(),
      password: '',
      alamat: alamat.trim(),
      role: 'pelanggan',
      createdAt: DateTime.now().toIso8601String(),
    );
  }

  String _terjemahkanAuthError(String message) {
    final lower = message.toLowerCase();
    if (lower.contains('invalid login credentials') ||
        lower.contains('invalid credentials')) {
      return 'Email atau password salah. Silakan periksa kembali.';
    }
    if (lower.contains('already registered') ||
        lower.contains('user already exists')) {
      return 'Email sudah terdaftar. Silakan masuk atau gunakan email lain.';
    }
    if (lower.contains('email not confirmed')) {
      return 'Email belum diverifikasi. Silakan cek kotak masuk email Anda.';
    }
    if (lower.contains('password')) {
      return 'Password tidak memenuhi syarat keamanan (minimal 8 karakter).';
    }
    return message;
  }

  Future<void> logoutPelanggan() async {
    if (SupabaseConfig.useMockData) {
      _mockCustomerUser = null;
      return;
    }
    await _client.auth.signOut();
  }

  /// Upload bukti transfer DANA ke bucket `payment-proofs`.
  Future<String> uploadPaymentProof(XFile imageFile) async {
    if (SupabaseConfig.useMockData) {
      return 'mock://bukti-dana-${DateTime.now().millisecondsSinceEpoch}';
    }

    final Uint8List bytes = await imageFile.readAsBytes();
    final String ext = imageFile.name.contains('.')
        ? imageFile.name.split('.').last.toLowerCase()
        : 'jpg';
    final String safeExt =
        (ext == 'png' || ext == 'webp' || ext == 'jpeg' || ext == 'jpg')
        ? ext
        : 'jpg';
    final String contentType = safeExt == 'png'
        ? 'image/png'
        : (safeExt == 'webp' ? 'image/webp' : 'image/jpeg');
    final String fileName =
        'dana_${DateTime.now().millisecondsSinceEpoch}.$safeExt';

    await _client.storage
        .from('payment-proofs')
        .uploadBinary(
          fileName,
          bytes,
          fileOptions: FileOptions(contentType: contentType, upsert: true),
        );

    return _client.storage.from('payment-proofs').getPublicUrl(fileName);
  }

  String _generateKodePesanan(String tipePesanan) {
    final String prefix = tipePesanan == 'Dine-In'
        ? 'DI'
        : (tipePesanan == 'Take Away' ? 'TA' : 'DL');
    final int rand = 1000 + Random().nextInt(9000);
    return 'AGA-$prefix-$rand';
  }

  /// Membuat pesanan baru beserta detail itemnya.
  Future<PesananModel> buatPesanan({
    required String namaPemesan,
    required String noHp,
    required String tipePesanan,
    int? nomorMeja,
    String? waktuAmbil,
    String? areaPengantaran,
    required String alamatPengiriman,
    String patokan = '',
    required String metodePembayaran,
    required String statusPembayaran,
    String? buktiBayarUrl,
    String catatanKembalian = '',
    String catatanPesanan = '',
    required int subtotal,
    required int ongkir,
    required int totalHarga,
    required List<CartItemModel> items,
  }) async {
    final String kodePesanan = _generateKodePesanan(tipePesanan);

    if (SupabaseConfig.useMockData) {
      await Future<void>.delayed(const Duration(milliseconds: 300));
      final int newId = _mockNextPesananId++;
      final pesanan = PesananModel(
        id: newId,
        kodePesanan: kodePesanan,
        userId: _mockCustomerUser?.id ?? 0,
        namaPemesan: namaPemesan.trim(),
        noHp: noHp.trim(),
        metodePengambilan: tipePesanan,
        nomorMeja: tipePesanan == 'Dine-In' ? nomorMeja : null,
        waktuAmbil: tipePesanan == 'Take Away' ? waktuAmbil : null,
        areaPengantaran: tipePesanan == 'Delivery' ? areaPengantaran : null,
        alamatPengiriman: alamatPengiriman,
        patokan: patokan,
        metodePembayaran: metodePembayaran,
        statusPembayaran: statusPembayaran,
        buktiBayarUrl: buktiBayarUrl,
        catatanKembalian: catatanKembalian,
        catatanPesanan: catatanPesanan.trim(),
        subtotal: subtotal,
        ongkir: ongkir,
        biayaLayanan: 0,
        totalHarga: totalHarga,
        status: 'Menunggu',
        createdAt: DateTime.now().toIso8601String(),
      );
      _mockPesanan.insert(0, pesanan);
      _mockDetailPesanan[newId] = items
          .map(
            (i) => DetailPesananModel(
              id: _mockNextDetailId++,
              pesananId: newId,
              menuId: i.menuId,
              namaMenu: i.namaMenu,
              jumlah: i.jumlah,
              levelPedas: i.levelPedas,
              jenisSambal: i.jenisSambal,
              sambalDipisah: i.sambalDipisah,
              topping: i.topping,
              catatan: i.catatan,
              hargaSatuan: i.hargaSatuan,
              subtotal: i.subtotal,
            ),
          )
          .toList();
      _emitMockPesanan();
      return pesanan;
    }

    final User? authUser = _client.auth.currentUser;
    final Map<String, dynamic> pesananRow = await _client
        .from('pesanan')
        .insert({
          'kode_pesanan': kodePesanan,
          'user_id': authUser?.id,
          'nama_pemesan': namaPemesan.trim(),
          'no_hp': noHp.trim(),
          'tipe_pesanan': tipePesanan,
          'nomor_meja': tipePesanan == 'Dine-In' ? nomorMeja : null,
          'waktu_ambil': tipePesanan == 'Take Away' ? waktuAmbil : null,
          'area_pengantaran': tipePesanan == 'Delivery'
              ? areaPengantaran
              : null,
          'alamat_pengiriman': alamatPengiriman,
          'patokan': tipePesanan == 'Delivery' ? patokan.trim() : '',
          'metode_pembayaran': metodePembayaran,
          'status_pembayaran': statusPembayaran,
          'bukti_bayar_url': buktiBayarUrl,
          'catatan_kembalian': metodePembayaran == 'COD'
              ? catatanKembalian
              : '',
          'catatan_pesanan': catatanPesanan.trim(),
          'subtotal': subtotal,
          'ongkir': ongkir,
          'total_harga': totalHarga,
          'status': 'Menunggu',
        })
        .select()
        .single();

    final PesananModel created = PesananModel.fromSupabase(pesananRow);
    final int pesananId = created.id!;

    final List<Map<String, dynamic>> detailRows = items
        .map((item) => item.toDetailInsertMap(pesananId))
        .toList();

    await _client.from('detail_pesanan').insert(detailRows);
    return created;
  }

  /// Mengambil riwayat pesanan Delivery milik pelanggan yang sedang login.
  Future<List<PesananModel>> getRiwayatDeliveryPelanggan() async {
    if (SupabaseConfig.useMockData) {
      return _mockPesanan
          .where((p) => p.metodePengambilan == 'Delivery')
          .toList();
    }

    final User? authUser = _client.auth.currentUser;
    if (authUser == null) return [];

    final List<dynamic> rows = await _client
        .from('pesanan')
        .select()
        .eq('user_id', authUser.id)
        .eq('tipe_pesanan', 'Delivery')
        .order('created_at', ascending: false);

    return rows
        .map((e) => PesananModel.fromSupabase(e as Map<String, dynamic>))
        .toList();
  }

  /// Stream real-time riwayat pesanan Delivery milik pelanggan yang sedang login.
  Stream<List<PesananModel>> streamPesananPelanggan() {
    if (SupabaseConfig.useMockData) {
      return _mockPesananController.stream;
    }

    final User? authUser = _client.auth.currentUser;
    if (authUser == null) {
      return Stream.value(const <PesananModel>[]);
    }

    return _client
        .from('pesanan')
        .stream(primaryKey: ['id'])
        .eq('user_id', authUser.id)
        .order('created_at', ascending: false)
        .map((rows) => rows.map(PesananModel.fromSupabase).toList());
  }

  Stream<List<PesananModel>> streamRiwayatDeliveryPelanggan() {
    if (SupabaseConfig.useMockData) {
      return _mockPesananController.stream.map(
        (list) => list.where((p) => p.metodePengambilan == 'Delivery').toList(),
      );
    }

    final User? authUser = _client.auth.currentUser;
    if (authUser == null) {
      return Stream.value(const <PesananModel>[]);
    }

    return _client
        .from('pesanan')
        .stream(primaryKey: ['id'])
        .eq('user_id', authUser.id)
        .order('created_at', ascending: false)
        .map(
          (rows) => rows
              .map(PesananModel.fromSupabase)
              .where((p) => p.metodePengambilan == 'Delivery')
              .toList(),
        );
  }

  /// Mengambil pesanan berdasarkan kode pesanan (untuk lacak status).
  Future<PesananModel?> getPesananByKode(String kodePesanan) async {
    final String cleanCode = kodePesanan.trim().toUpperCase();
    if (cleanCode.isEmpty) return null;

    if (SupabaseConfig.useMockData) {
      for (final p in _mockPesanan) {
        if (p.kodePesanan.toUpperCase() == cleanCode) return p;
      }
      return null;
    }

    final Map<String, dynamic>? row = await _client
        .from('pesanan')
        .select()
        .eq('kode_pesanan', cleanCode)
        .maybeSingle();

    if (row == null) return null;
    return PesananModel.fromSupabase(row);
  }

  /// Stream status pesanan secara real-time berdasarkan ID pesanan.
  Stream<PesananModel?> streamPesananById(int pesananId) {
    if (SupabaseConfig.useMockData) {
      return _mockPesananController.stream.map((list) {
        for (final p in list) {
          if (p.id == pesananId) return p;
        }
        return null;
      });
    }

    return _client
        .from('pesanan')
        .stream(primaryKey: ['id'])
        .eq('id', pesananId)
        .map((rows) {
          if (rows.isEmpty) return null;
          return PesananModel.fromSupabase(rows.first);
        });
  }

  // ===========================================================================
  // PENGATURAN TOKO & DANA (BUKA/TUTUP, NO. DANA, CATATAN TOKO REALTIME)
  // ===========================================================================

  Future<StoreSettingsModel> getStoreSettings() async {
    if (SupabaseConfig.useMockData) {
      return _mockStoreSettings;
    }

    final Map<String, dynamic>? row = await _client
        .from('store_settings')
        .select()
        .eq('id', 1)
        .maybeSingle();

    if (row == null) return const StoreSettingsModel();
    return StoreSettingsModel.fromSupabase(row);
  }

  Stream<StoreSettingsModel> streamStoreSettings() {
    if (SupabaseConfig.useMockData) {
      return _mockStoreSettingsController.stream;
    }

    return _client
        .from('store_settings')
        .stream(primaryKey: ['id'])
        .eq('id', 1)
        .map((rows) {
          if (rows.isEmpty) return const StoreSettingsModel();
          return StoreSettingsModel.fromSupabase(rows.first);
        });
  }

  Future<void> updateStoreSettings({
    required String danaNomor,
    required String danaNama,
    required String catatanToko,
  }) async {
    if (SupabaseConfig.useMockData) {
      _mockStoreSettings = _mockStoreSettings.copyWith(
        danaNomor: danaNomor.trim(),
        danaNama: danaNama.trim(),
        catatanToko: catatanToko.trim(),
      );
      if (!_mockStoreSettingsController.isClosed) {
        _mockStoreSettingsController.add(_mockStoreSettings);
      }
      return;
    }

    await _client.from('store_settings').upsert({
      'id': 1,
      'dana_nomor': danaNomor.trim(),
      'dana_nama': danaNama.trim(),
      'catatan_toko': catatanToko.trim(),
      'updated_at': DateTime.now().toIso8601String(),
    });
  }

  Future<bool> getStatusToko() async {
    final settings = await getStoreSettings();
    return settings.isOpen;
  }

  Stream<bool> streamStatusToko() {
    return streamStoreSettings().map((s) => s.isOpen);
  }

  Future<void> updateStatusToko(bool isOpen) async {
    if (SupabaseConfig.useMockData) {
      _mockStoreSettings = _mockStoreSettings.copyWith(isOpen: isOpen);
      if (!_mockStoreSettingsController.isClosed) {
        _mockStoreSettingsController.add(_mockStoreSettings);
      }
      return;
    }

    await _client.from('store_settings').upsert({
      'id': 1,
      'is_open': isOpen,
      'updated_at': DateTime.now().toIso8601String(),
    });
  }
}
