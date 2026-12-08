/// Model data untuk tabel `detail_pesanan` (rincian menu dalam satu pesanan).
class DetailPesananModel {
  final int? id;
  final int pesananId;
  final int menuId;
  final String namaMenu;
  final int jumlah;
  final String levelPedas;
  final String jenisSambal;
  final String topping;
  final String catatan;
  final int hargaSatuan;
  final int subtotal;

  DetailPesananModel({
    this.id,
    required this.pesananId,
    required this.menuId,
    required this.namaMenu,
    required this.jumlah,
    required this.levelPedas,
    required this.jenisSambal,
    this.topping = '',
    this.catatan = '',
    required this.hargaSatuan,
    required this.subtotal,
  });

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
}
