/// Model data untuk tabel `detail_pesanan` (rincian menu dalam satu pesanan).
class DetailPesananModel {
  final int? id;
  final int pesananId;
  final int menuId;
  final String namaMenu;
  final int jumlah;
  final String levelPedas;
  final String jenisSambal;
  final bool sambalDipisah;
  final String topping;
  final String catatan;
  final int hargaSatuan;
  final int subtotal;
  final String? gambarUrl;
  final String? gambarUrl2;
  final String? gambarUrl3;

  DetailPesananModel({
    this.id,
    required this.pesananId,
    required this.menuId,
    required this.namaMenu,
    required this.jumlah,
    required this.levelPedas,
    required this.jenisSambal,
    this.sambalDipisah = false,
    this.topping = '',
    this.catatan = '',
    required this.hargaSatuan,
    required this.subtotal,
    this.gambarUrl,
    this.gambarUrl2,
    this.gambarUrl3,
  });

  List<String> get imageUrls => [gambarUrl, gambarUrl2, gambarUrl3]
      .whereType<String>()
      .map((url) => url.trim())
      .where((url) => url.isNotEmpty)
      .toList();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'pesanan_id': pesananId,
      'menu_id': menuId,
      'nama_menu': namaMenu,
      'jumlah': jumlah,
      'level_pedas': levelPedas,
      'jenis_sambal': jenisSambal,
      'topping': topping,
      'catatan': catatan,
      'harga_satuan': hargaSatuan,
      'subtotal': subtotal,
    };
  }

  factory DetailPesananModel.fromMap(Map<String, dynamic> map) {
    return DetailPesananModel(
      id: map['id'] as int?,
      pesananId: map['pesanan_id'] as int,
      menuId: map['menu_id'] as int,
      namaMenu: map['nama_menu'] as String,
      jumlah: map['jumlah'] as int,
      levelPedas: map['level_pedas'] as String,
      jenisSambal: map['jenis_sambal'] as String,
      topping: (map['topping'] as String?) ?? '',
      catatan: (map['catatan'] as String?) ?? '',
      hargaSatuan: map['harga_satuan'] as int,
      subtotal: map['subtotal'] as int,
    );
  }

  /// Mengubah data JSON dari tabel `detail_pesanan` Supabase.
  factory DetailPesananModel.fromSupabase(Map<String, dynamic> map) {
    final menu = map['menu'] is Map<String, dynamic>
        ? map['menu'] as Map<String, dynamic>
        : null;
    return DetailPesananModel(
      id: (map['id'] as num?)?.toInt(),
      pesananId: (map['pesanan_id'] as num?)?.toInt() ?? 0,
      menuId: (map['menu_id'] as num?)?.toInt() ?? 0,
      namaMenu: (map['nama_menu'] as String?) ?? '',
      jumlah: (map['jumlah'] as num?)?.toInt() ?? 1,
      levelPedas: (map['level_pedas'] as String?) ?? 'Sedang',
      jenisSambal: (map['jenis_sambal'] as String?) ?? 'Sambal Bawang',
      sambalDipisah: (map['sambal_dipisah'] as bool?) ?? false,
      topping: (map['topping'] as String?) ?? '',
      catatan: (map['catatan'] as String?) ?? '',
      hargaSatuan: (map['harga_satuan'] as num?)?.toInt() ?? 0,
      subtotal: (map['subtotal'] as num?)?.toInt() ?? 0,
      gambarUrl: menu?['gambar_url'] as String?,
      gambarUrl2: menu?['gambar_url_2'] as String?,
      gambarUrl3: menu?['gambar_url_3'] as String?,
    );
  }
}
