import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/detail_pesanan_model.dart';
import '../models/keranjang_model.dart';
import '../models/menu_model.dart';
import '../models/pesanan_model.dart';
import '../models/user_model.dart';

/// Kelas pembantu (Singleton) untuk mengelola seluruh operasi database SQLite lokal.
class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  /// Mengambil instance database; jika belum ada, akan dibuat terlebih dahulu.
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('ayam_geprek_ambon.db');
    return _database!;
  }

  /// Membuka atau membuat file database di folder penyimpanan aplikasi HP.
  Future<Database> _initDB(String fileName) async {
    final String dbPath = await getDatabasesPath();
    final String path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
    );
  }

  /// Membuat 5 tabel utama saat aplikasi pertama kali dijalankan.
  Future<void> _createDB(Database db, int version) async {
    // 1. Tabel users
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        no_hp TEXT NOT NULL,
        password TEXT NOT NULL,
        alamat TEXT NOT NULL,
        role TEXT NOT NULL,
        saldo_geprekpay INTEGER NOT NULL,
        poin_berkah INTEGER NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    // 2. Tabel menu
    await db.execute('''
      CREATE TABLE menu (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_menu TEXT NOT NULL,
        kategori TEXT NOT NULL,
        deskripsi TEXT NOT NULL,
        harga INTEGER NOT NULL,
        harga_coret INTEGER,
        stok_porsi INTEGER NOT NULL,
        tersedia INTEGER NOT NULL,
        is_terlaris INTEGER NOT NULL,
        rating REAL NOT NULL
      )
    ''');

    // 3. Tabel keranjang
    await db.execute('''
      CREATE TABLE keranjang (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        menu_id INTEGER NOT NULL,
        nama_menu TEXT NOT NULL,
        jumlah INTEGER NOT NULL,
        level_pedas TEXT NOT NULL,
        jenis_sambal TEXT NOT NULL,
        sambal_dipisah INTEGER NOT NULL,
        topping TEXT,
        catatan TEXT,
        harga_satuan INTEGER NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (menu_id) REFERENCES menu (id)
      )
    ''');

    // 4. Tabel pesanan
    await db.execute('''
      CREATE TABLE pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        kode_pesanan TEXT NOT NULL,
        user_id INTEGER NOT NULL,
        nama_pemesan TEXT NOT NULL,
        metode_pengambilan TEXT NOT NULL,
        alamat_pengiriman TEXT NOT NULL,
        metode_pembayaran TEXT NOT NULL,
        kode_voucher TEXT,
        diskon INTEGER NOT NULL,
        subtotal INTEGER NOT NULL,
        ongkir INTEGER NOT NULL,
        biaya_layanan INTEGER NOT NULL,
        total_harga INTEGER NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    // 5. Tabel detail_pesanan
    await db.execute('''
      CREATE TABLE detail_pesanan (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        pesanan_id INTEGER NOT NULL,
        menu_id INTEGER NOT NULL,
        nama_menu TEXT NOT NULL,
        jumlah INTEGER NOT NULL,
        level_pedas TEXT NOT NULL,
        jenis_sambal TEXT NOT NULL,
        topping TEXT,
        catatan TEXT,
        harga_satuan INTEGER NOT NULL,
        subtotal INTEGER NOT NULL,
        FOREIGN KEY (pesanan_id) REFERENCES pesanan (id),
        FOREIGN KEY (menu_id) REFERENCES menu (id)
      )
    ''');

    // Isi data awal (seed) agar aplikasi langsung berisi saat pertama dibuka
    await _seedInitialData(db);
  }

  /// Mengisi data awal: 2 akun demo (pelanggan & admin), 12 menu, dan contoh pesanan.
  Future<void> _seedInitialData(Database db) async {
    final String sekarang = DateTime.now().toIso8601String();

    // Seed Akun Pelanggan Demo
    final int budiId = await db.insert('users', {
      'nama': 'Budi Pratama',
      'email': 'budi@gmail.com',
      'no_hp': '081234567890',
      'password': '12345678',
      'alamat': 'Jl. Sudirman No. 42, Menteng, Jakarta Pusat',
      'role': 'pelanggan',
      'saldo_geprekpay': 85000,
      'poin_berkah': 1250,
      'created_at': sekarang,
    });

    // Seed Akun Admin Demo
    await db.insert('users', {
      'nama': 'Admin Outlet Sudirman',
      'email': 'admin@ayamgeprekambon.com',
      'no_hp': '081111222333',
      'password': 'admin123',
      'alamat': 'Outlet Sudirman No. 45, Jakarta Pusat',
      'role': 'admin',
      'saldo_geprekpay': 0,
      'poin_berkah': 0,
      'created_at': sekarang,
    });

    // Seed Daftar Menu sesuai desain Figma
    final List<Map<String, dynamic>> daftarMenuAwal = [
      {
        'nama_menu': 'Paket Ayam Geprek Komplit',
        'kategori': 'Paket Ayam',
        'deskripsi':
            'Ayam goreng tepung renyah digeprek dengan sambal bawang segar, nasi hangat, lalapan, dan es teh manis.',
        'harga': 28000,
        'harga_coret': 32000,
        'stok_porsi': 48,
        'tersedia': 1,
        'is_terlaris': 1,
        'rating': 4.9,
      },
      {
        'nama_menu': 'Ayam Geprek',
        'kategori': 'Paket Ayam',
        'deskripsi': 'Ayam goreng krispi dengan sambal rawit segar level 1-5.',
        'harga': 16000,
        'harga_coret': null,
        'stok_porsi': 35,
        'tersedia': 1,
        'is_terlaris': 1,
        'rating': 4.9,
      },
      {
        'nama_menu': 'Ayam Bakar Madu',
        'kategori': 'Paket Ayam',
        'deskripsi':
            'Paha/dada ayam bakar bumbu madu rempah gurih manis meresap.',
        'harga': 16000,
        'harga_coret': null,
        'stok_porsi': 18,
        'tersedia': 1,
        'is_terlaris': 1,
        'rating': 4.8,
      },
      {
        'nama_menu': 'Ayam Penyet Terasi',
        'kategori': 'Paket Ayam',
        'deskripsi': 'Ayam goreng empuk dengan sambal uleg terasi matang.',
        'harga': 15000,
        'harga_coret': null,
        'stok_porsi': 0,
        'tersedia': 0,
        'is_terlaris': 1,
        'rating': 4.9,
      },
      {
        'nama_menu': 'Mie Pedas Juara Ambon',
        'kategori': 'Mie Pedas',
        'deskripsi':
            'Mie kenyal dengan chili oil khas Ambon, taburan ayam, dan pangsit renyah.',
        'harga': 18000,
        'harga_coret': null,
        'stok_porsi': 25,
        'tersedia': 1,
        'is_terlaris': 1,
        'rating': 4.9,
      },
      {
        'nama_menu': 'Paket Geprek Mozarella',
        'kategori': 'Paket Ayam',
        'deskripsi':
            'Ayam geprek krispi disiram keju mozzarella lumer panas dan nasi hangat.',
        'harga': 33000,
        'harga_coret': 36000,
        'stok_porsi': 3,
        'tersedia': 1,
        'is_terlaris': 0,
        'rating': 4.8,
      },
      {
        'nama_menu': 'Ikan Laut Bakar',
        'kategori': 'Paket Ayam',
        'deskripsi': 'Ikan segar bakar bumbu khas dengan sambal kecap & lalapan.',
        'harga': 18000,
        'harga_coret': null,
        'stok_porsi': 14,
        'tersedia': 1,
        'is_terlaris': 0,
        'rating': 4.7,
      },
      {
        'nama_menu': 'Nasi 3T',
        'kategori': 'Cemilan',
        'deskripsi': 'Nasi hangat dengan tahu, tempe, dan telur balado hemat.',
        'harga': 9000,
        'harga_coret': null,
        'stok_porsi': 30,
        'tersedia': 1,
        'is_terlaris': 0,
        'rating': 4.6,
      },
      {
        'nama_menu': 'Nasi Goreng Ayam',
        'kategori': 'Mie Pedas',
        'deskripsi': 'Nasi goreng spesial dengan topping ayam suwir gurih.',
        'harga': 20000,
        'harga_coret': null,
        'stok_porsi': 20,
        'tersedia': 1,
        'is_terlaris': 0,
        'rating': 4.8,
      },
      {
        'nama_menu': 'Burger Katsu',
        'kategori': 'Burger & Kebab',
        'deskripsi': 'Burger roti lembut dengan chicken katsu krispi dan mayo.',
        'harga': 13000,
        'harga_coret': null,
        'stok_porsi': 22,
        'tersedia': 1,
        'is_terlaris': 0,
        'rating': 4.7,
      },
      {
        'nama_menu': 'Teh Es Jumbo',
        'kategori': 'Minuman Segar',
        'deskripsi': 'Es teh manis segar ukuran jumbo pelepas dahaga.',
        'harga': 5000,
        'harga_coret': null,
        'stok_porsi': 80,
        'tersedia': 1,
        'is_terlaris': 0,
        'rating': 4.9,
      },
      {
        'nama_menu': 'Jus Alpukat',
        'kategori': 'Minuman Segar',
        'deskripsi': 'Jus alpukat kental dengan susu cokelat nikmat.',
        'harga': 10000,
        'harga_coret': null,
        'stok_porsi': 25,
        'tersedia': 1,
        'is_terlaris': 0,
        'rating': 4.8,
      },
    ];

    for (final item in daftarMenuAwal) {
      await db.insert('menu', item);
    }

    // Seed 2 contoh pesanan agar Riwayat Pelanggan & Dashboard Admin langsung terisi
    final int pesananSelesaiId = await db.insert('pesanan', {
      'kode_pesanan': '#AGA-20231124-089',
      'user_id': budiId,
      'nama_pemesan': 'Budi Pratama',
      'metode_pengambilan': 'Delivery',
      'alamat_pengiriman': 'Jl. Sudirman No. 42, Menteng, Jakarta Pusat',
      'metode_pembayaran': 'GeprekPay',
      'kode_voucher': 'GEPREKJUMAT',
      'diskon': 15000,
      'subtotal': 100000,
      'ongkir': 12000,
      'biaya_layanan': 3000,
      'total_harga': 100000,
      'status': 'Selesai',
      'created_at': sekarang,
    });

    await db.insert('detail_pesanan', {
      'pesanan_id': pesananSelesaiId,
      'menu_id': 1,
      'nama_menu': 'Paket Ayam Geprek Komplit',
      'jumlah': 2,
      'level_pedas': 'Level 5 (Super Pedas)',
      'jenis_sambal': 'Sambal Bawang Ori',
      'topping': '',
      'catatan': 'Sambal dipisah, kuah timun banyakin',
      'harga_satuan': 28000,
      'subtotal': 56000,
    });

    await db.insert('detail_pesanan', {
      'pesanan_id': pesananSelesaiId,
      'menu_id': 5,
      'nama_menu': 'Mie Pedas Juara Ambon',
      'jumlah': 1,
      'level_pedas': 'Level 3 (Sedang)',
      'jenis_sambal': 'Sambal Bawang Ori',
      'topping': 'Kulit Ayam Krispi',
      'catatan': 'Ekstra pangsit krispi',
      'harga_satuan': 18000,
      'subtotal': 18000,
    });

    final int pesananBaruId = await db.insert('pesanan', {
      'kode_pesanan': '#AGA-104',
      'user_id': budiId,
      'nama_pemesan': 'Budi Pratama',
      'metode_pengambilan': 'Delivery',
      'alamat_pengiriman': 'Jl. Sudirman No. 42, Menteng, Jakarta Pusat',
      'metode_pembayaran': 'GeprekPay',
      'kode_voucher': '',
      'diskon': 0,
      'subtotal': 74000,
      'ongkir': 12000,
      'biaya_layanan': 3000,
      'total_harga': 89000,
      'status': 'Menunggu',
      'created_at': sekarang,
    });

    await db.insert('detail_pesanan', {
      'pesanan_id': pesananBaruId,
      'menu_id': 1,
      'nama_menu': 'Paket Ayam Geprek Komplit',
      'jumlah': 2,
      'level_pedas': 'Level 5 (Super Pedas)',
      'jenis_sambal': 'Sambal Bawang Ori',
      'topping': '',
      'catatan': 'Paha bawah, timun dibanyakin ya kak',
      'harga_satuan': 28000,
      'subtotal': 56000,
    });

    await db.insert('detail_pesanan', {
      'pesanan_id': pesananBaruId,
      'menu_id': 5,
      'nama_menu': 'Mie Pedas Juara Ambon',
      'jumlah': 1,
      'level_pedas': 'Level 3 (Sedang)',
      'jenis_sambal': 'Sambal Bawang Ori',
      'topping': '',
      'catatan': '',
      'harga_satuan': 18000,
      'subtotal': 18000,
    });
  }

  // ==================== OPERASI USER (AUTENTIKASI & PROFIL) ====================

  /// Mendaftarkan pengguna baru ke tabel `users`.
  /// Mengembalikan null jika email sudah terdaftar.
  Future<UserModel?> registerUser(UserModel user) async {
    final db = await database;

    final existing = await db.query(
      'users',
      where: 'email = ?',
      whereArgs: [user.email.trim().toLowerCase()],
    );

    if (existing.isNotEmpty) {
      return null;
    }

    final map = user.toMap();
    map['email'] = user.email.trim().toLowerCase();
    final int newId = await db.insert('users', map);

    return UserModel(
      id: newId,
      nama: user.nama,
      email: map['email'] as String,
      noHp: user.noHp,
      password: user.password,
      alamat: user.alamat,
      role: user.role,
      saldoGeprekPay: user.saldoGeprekPay,
      poinBerkah: user.poinBerkah,
      createdAt: user.createdAt,
    );
  }

  /// Memeriksa kecocokan email/username dan password saat login.
  Future<UserModel?> loginUser(String emailAtauNama, String password) async {
    final db = await database;
    final String input = emailAtauNama.trim().toLowerCase();

    final result = await db.query(
      'users',
      where: '(LOWER(email) = ? OR LOWER(nama) = ?) AND password = ?',
      whereArgs: [input, input, password],
      limit: 1,
    );

    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  /// Mengambil data user terbaru berdasarkan ID.
  Future<UserModel?> getUserById(int userId) async {
    final db = await database;
    final result = await db.query(
      'users',
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  /// Memperbarui data profil pengguna (nama, noHp, alamat).
  Future<int> updateUserProfil({
    required int userId,
    required String nama,
    required String noHp,
    required String alamat,
  }) async {
    final db = await database;
    return await db.update(
      'users',
      {
        'nama': nama,
        'no_hp': noHp,
        'alamat': alamat,
      },
      where: 'id = ?',
      whereArgs: [userId],
    );
  }

  // ==================== OPERASI MENU (KATALOG & KELOLA ADMIN) ====================

  /// Mengambil seluruh daftar menu, bisa difilter kategori atau kata kunci pencarian.
  Future<List<MenuModel>> getAllMenu({
    String? kategori,
    String? keyword,
  }) async {
    final db = await database;
    final List<String> conditions = [];
    final List<dynamic> args = [];

    if (kategori != null && kategori != 'Semua') {
      conditions.add('kategori = ?');
      args.add(kategori);
    }
    if (keyword != null && keyword.trim().isNotEmpty) {
      conditions.add('LOWER(nama_menu) LIKE ?');
      args.add('%${keyword.trim().toLowerCase()}%');
    }

    final result = await db.query(
      'menu',
      where: conditions.isEmpty ? null : conditions.join(' AND '),
      whereArgs: args.isEmpty ? null : args,
      orderBy: 'id ASC',
    );

    return result.map((e) => MenuModel.fromMap(e)).toList();
  }

  /// Mengambil menu yang ditandai sebagai Menu Terlaris untuk Beranda.
  Future<List<MenuModel>> getMenuTerlaris() async {
    final db = await database;
    final result = await db.query(
      'menu',
      where: 'is_terlaris = 1',
      orderBy: 'id ASC',
    );
    return result.map((e) => MenuModel.fromMap(e)).toList();
  }

  Future<int> insertMenu(MenuModel menu) async {
    final db = await database;
    return await db.insert('menu', menu.toMap());
  }

  Future<int> updateMenu(MenuModel menu) async {
    final db = await database;
    return await db.update(
      'menu',
      menu.toMap(),
      where: 'id = ?',
      whereArgs: [menu.id],
    );
  }

  Future<int> updateStokMenu(int menuId, int stokBaru) async {
    final db = await database;
    return await db.update(
      'menu',
      {
        'stok_porsi': stokBaru,
        'tersedia': stokBaru > 0 ? 1 : 0,
      },
      where: 'id = ?',
      whereArgs: [menuId],
    );
  }

  Future<int> toggleTersediaMenu(int menuId, bool tersedia) async {
    final db = await database;
    return await db.update(
      'menu',
      {'tersedia': tersedia ? 1 : 0},
      where: 'id = ?',
      whereArgs: [menuId],
    );
  }

  Future<int> deleteMenu(int menuId) async {
    final db = await database;
    return await db.delete('menu', where: 'id = ?', whereArgs: [menuId]);
  }

  // ==================== OPERASI KERANJANG ====================

  Future<List<KeranjangModel>> getKeranjangByUser(int userId) async {
    final db = await database;
    final result = await db.query(
      'keranjang',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return result.map((e) => KeranjangModel.fromMap(e)).toList();
  }

  Future<int> getJumlahItemKeranjang(int userId) async {
    final db = await database;
    final result = await db.rawQuery(
      'SELECT SUM(jumlah) as total FROM keranjang WHERE user_id = ?',
      [userId],
    );
    final total = result.first['total'];
    if (total == null) return 0;
    return (total as num).toInt();
  }

  Future<int> tambahKeKeranjang(KeranjangModel item) async {
    final db = await database;
    return await db.insert('keranjang', item.toMap());
  }

  Future<int> updateJumlahKeranjang(int keranjangId, int jumlahBaru) async {
    final db = await database;
    if (jumlahBaru <= 0) {
      return await hapusItemKeranjang(keranjangId);
    }
    return await db.update(
      'keranjang',
      {'jumlah': jumlahBaru},
      where: 'id = ?',
      whereArgs: [keranjangId],
    );
  }

  Future<int> hapusItemKeranjang(int keranjangId) async {
    final db = await database;
    return await db.delete(
      'keranjang',
      where: 'id = ?',
      whereArgs: [keranjangId],
    );
  }

  Future<int> kosongkanKeranjang(int userId) async {
    final db = await database;
    return await db.delete(
      'keranjang',
      where: 'user_id = ?',
      whereArgs: [userId],
    );
  }

  // ==================== OPERASI PESANAN & DETAIL PESANAN ====================

  /// Membuat pesanan baru dari isi keranjang, lalu mengosongkan keranjang.
  /// Jika membayar pakai GeprekPay, saldo otomatis dipotong dan poin bertambah.
  Future<int> buatPesanan({
    required PesananModel pesanan,
    required List<KeranjangModel> items,
  }) async {
    final db = await database;

    return await db.transaction((txn) async {
      // 1. Simpan header pesanan
      final int pesananId = await txn.insert('pesanan', pesanan.toMap());

      // 2. Simpan rincian tiap menu yang dibeli
      for (final item in items) {
        final detail = DetailPesananModel(
          pesananId: pesananId,
          menuId: item.menuId,
          namaMenu: item.namaMenu,
          jumlah: item.jumlah,
          levelPedas: item.levelPedas,
          jenisSambal: item.jenisSambal,
          topping: item.topping,
          catatan: item.catatan,
          hargaSatuan: item.hargaSatuan,
          subtotal: item.subtotal,
        );
        await txn.insert('detail_pesanan', detail.toMap());
      }

      // 3. Potong saldo GeprekPay jika memilih metode GeprekPay
      if (pesanan.metodePembayaran == 'GeprekPay') {
        await txn.rawUpdate(
          'UPDATE users SET saldo_geprekpay = saldo_geprekpay - ? WHERE id = ?',
          [pesanan.totalHarga, pesanan.userId],
        );
      }

      // 4. Tambah Poin Berkah (+50 poin setiap transaksi)
      await txn.rawUpdate(
        'UPDATE users SET poin_berkah = poin_berkah + 50 WHERE id = ?',
        [pesanan.userId],
      );

      // 5. Kosongkan keranjang milik user tersebut
      await txn.delete(
        'keranjang',
        where: 'user_id = ?',
        whereArgs: [pesanan.userId],
      );

      return pesananId;
    });
  }

  Future<List<PesananModel>> getPesananByUser(int userId) async {
    final db = await database;
    final result = await db.query(
      'pesanan',
      where: 'user_id = ?',
      whereArgs: [userId],
      orderBy: 'id DESC',
    );
    return result.map((e) => PesananModel.fromMap(e)).toList();
  }

  Future<List<PesananModel>> getSemuaPesanan({String? status}) async {
    final db = await database;
    final result = await db.query(
      'pesanan',
      where: status == null ? null : 'status = ?',
      whereArgs: status == null ? null : [status],
      orderBy: 'id DESC',
    );
    return result.map((e) => PesananModel.fromMap(e)).toList();
  }

  Future<List<DetailPesananModel>> getDetailPesanan(int pesananId) async {
    final db = await database;
    final result = await db.query(
      'detail_pesanan',
      where: 'pesanan_id = ?',
      whereArgs: [pesananId],
    );
    return result.map((e) => DetailPesananModel.fromMap(e)).toList();
  }

  Future<int> updateStatusPesanan(int pesananId, String statusBaru) async {
    final db = await database;
    return await db.update(
      'pesanan',
      {'status': statusBaru},
      where: 'id = ?',
      whereArgs: [pesananId],
    );
  }
}
