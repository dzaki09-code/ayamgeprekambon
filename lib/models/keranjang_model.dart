/// Model data untuk tabel `keranjang` (item yang dipilih sebelum checkout).
class KeranjangModel {
  final int? id;
  final int userId;
  final int menuId;
  final String namaMenu;
  final int jumlah;
  final String levelPedas;
  final String jenisSambal;
  final bool sambalDipisah;
  final String topping;
  final String catatan;
  final int hargaSatuan;

  KeranjangModel({
    this.id,
    required this.userId,
    required this.menuId,
    required this.namaMenu,
    required this.jumlah,
    required this.levelPedas,
    required this.jenisSambal,
    this.sambalDipisah = false,
    this.topping = '',
    this.catatan = '',
    required this.hargaSatuan,
  });

  int get subtotal => jumlah * hargaSatuan;

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'user_id': userId,
      'menu_id': menuId,
      'nama_menu': namaMenu,
      'jumlah': jumlah,
      'level_pedas': levelPedas,
      'jenis_sambal': jenisSambal,
      'sambal_dipisah': sambalDipisah ? 1 : 0,
      'topping': topping,
      'catatan': catatan,
      'harga_satuan': hargaSatuan,
    };
  }

  factory KeranjangModel.fromMap(Map<String, dynamic> map) {
    return KeranjangModel(
      id: map['id'] as int?,
      userId: map['user_id'] as int,
      menuId: map['menu_id'] as int,
      namaMenu: map['nama_menu'] as String,
      jumlah: map['jumlah'] as int,
      levelPedas: map['level_pedas'] as String,
      jenisSambal: map['jenis_sambal'] as String,
      sambalDipisah: (map['sambal_dipisah'] as int) == 1,
      topping: (map['topping'] as String?) ?? '',
      catatan: (map['catatan'] as String?) ?? '',
      hargaSatuan: map['harga_satuan'] as int,
    );
  }
}
