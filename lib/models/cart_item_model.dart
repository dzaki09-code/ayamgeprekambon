/// Model item di keranjang belanja pelanggan.
class CartItemModel {
  final String cartKey;
  final int menuId;
  final String namaMenu;
  final String? gambarUrl;
  final int jumlah;
  final String levelPedas;
  final String jenisSambal;
  final bool sambalDipisah;
  final String topping;
  final String catatan;
  final int hargaSatuan;
  final int subtotal;

  const CartItemModel({
    required this.cartKey,
    required this.menuId,
    required this.namaMenu,
    this.gambarUrl,
    required this.jumlah,
    required this.levelPedas,
    required this.jenisSambal,
    this.sambalDipisah = false,
    this.topping = '',
    this.catatan = '',
    required this.hargaSatuan,
    required this.subtotal,
  });

  CartItemModel copyWith({int? jumlah}) {
    final qty = jumlah ?? this.jumlah;
    return CartItemModel(
      cartKey: cartKey,
      menuId: menuId,
      namaMenu: namaMenu,
      gambarUrl: gambarUrl,
      jumlah: qty,
      levelPedas: levelPedas,
      jenisSambal: jenisSambal,
      sambalDipisah: sambalDipisah,
      topping: topping,
      catatan: catatan,
      hargaSatuan: hargaSatuan,
      subtotal: qty * hargaSatuan,
    );
  }

  Map<String, dynamic> toDetailInsertMap(int pesananId) {
    return {
      'pesanan_id': pesananId,
      'menu_id': menuId,
      'nama_menu': namaMenu,
      'jumlah': jumlah,
      'level_pedas': levelPedas,
      'jenis_sambal': jenisSambal,
      'sambal_dipisah': sambalDipisah,
      'topping': topping,
      'catatan': catatan,
      'harga_satuan': hargaSatuan,
      'subtotal': subtotal,
    };
  }
}
