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
    );
  }
}
