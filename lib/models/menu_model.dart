/// Model data untuk tabel `menu` (daftar makanan dan minuman).
class MenuModel {
  final int? id;
  final String namaMenu;
  final String kategori;
  final String deskripsi;
  final int harga;
  final int? hargaCoret;
  final int stokPorsi;
  final bool tersedia;
  final bool isTerlaris;
  final double rating;
  final String? gambarUrl;

  MenuModel({
    this.id,
    required this.namaMenu,
    required this.kategori,
    required this.deskripsi,
    required this.harga,
    this.hargaCoret,
    required this.stokPorsi,
    this.tersedia = true,
    this.isTerlaris = false,
    this.rating = 4.8,
    this.gambarUrl,
  });

  /// Mengubah objek MenuModel menjadi Map untuk disimpan ke SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama_menu': namaMenu,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'harga': harga,
      'harga_coret': hargaCoret,
      'stok_porsi': stokPorsi,
      'tersedia': tersedia ? 1 : 0,
      'is_terlaris': isTerlaris ? 1 : 0,
      'rating': rating,
      'gambar_url': gambarUrl,
    };
  }

  /// Mengubah data Map dari SQLite menjadi objek MenuModel.
  factory MenuModel.fromMap(Map<String, dynamic> map) {
    return MenuModel(
      id: map['id'] as int?,
      namaMenu: map['nama_menu'] as String,
      kategori: map['kategori'] as String,
      deskripsi: map['deskripsi'] as String,
      harga: map['harga'] as int,
      hargaCoret: map['harga_coret'] as int?,
      stokPorsi: map['stok_porsi'] as int,
      tersedia: (map['tersedia'] as int) == 1,
      isTerlaris: (map['is_terlaris'] as int) == 1,
      rating: (map['rating'] as num).toDouble(),
      gambarUrl: map['gambar_url'] as String?,
    );
  }

  /// Mengubah objek MenuModel menjadi Map untuk disimpan ke Supabase.
  Map<String, dynamic> toSupabaseMap() {
    return {
      'nama_menu': namaMenu,
      'kategori': kategori,
      'deskripsi': deskripsi,
      'harga': harga,
      'harga_coret': hargaCoret,
      'stok_porsi': stokPorsi,
      'tersedia': tersedia,
      'is_terlaris': isTerlaris,
      'rating': rating,
      'gambar_url': gambarUrl,
    };
  }

  /// Mengubah data JSON dari Supabase menjadi objek MenuModel.
  factory MenuModel.fromSupabase(Map<String, dynamic> map) {
    return MenuModel(
      id: (map['id'] as num?)?.toInt(),
      namaMenu: (map['nama_menu'] as String?) ?? '',
      kategori: (map['kategori'] as String?) ?? 'Paket Ayam',
      deskripsi: (map['deskripsi'] as String?) ?? '',
      harga: (map['harga'] as num?)?.toInt() ?? 0,
      hargaCoret: (map['harga_coret'] as num?)?.toInt(),
      stokPorsi: (map['stok_porsi'] as num?)?.toInt() ?? 0,
      tersedia: (map['tersedia'] as bool?) ?? true,
      isTerlaris: (map['is_terlaris'] as bool?) ?? false,
      rating: (map['rating'] as num?)?.toDouble() ?? 4.8,
      gambarUrl: map['gambar_url'] as String?,
    );
  }
}
