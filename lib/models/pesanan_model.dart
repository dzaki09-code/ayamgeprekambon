/// Model data untuk tabel `pesanan` (header transaksi pemesanan).
class PesananModel {
  final int? id;
  final String kodePesanan;
  final int userId;
  final String namaPemesan;
  final String metodePengambilan; // 'Delivery' atau 'Ambil di Tempat'
  final String alamatPengiriman;
  final String metodePembayaran;
  final String kodeVoucher;
  final int diskon;
  final int subtotal;
  final int ongkir;
  final int biayaLayanan;
  final int totalHarga;
  final String status; // 'Menunggu', 'Dimasak', 'Diantar', 'Selesai', 'Ditolak'
  final String createdAt;

  PesananModel({
    this.id,
    required this.kodePesanan,
    required this.userId,
    required this.namaPemesan,
    required this.metodePengambilan,
    required this.alamatPengiriman,
    required this.metodePembayaran,
    this.kodeVoucher = '',
    this.diskon = 0,
    required this.subtotal,
    required this.ongkir,
    this.biayaLayanan = 3000,
    required this.totalHarga,
    required this.status,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'kode_pesanan': kodePesanan,
      'user_id': userId,
      'nama_pemesan': namaPemesan,
      'metode_pengambilan': metodePengambilan,
      'alamat_pengiriman': alamatPengiriman,
      'metode_pembayaran': metodePembayaran,
      'kode_voucher': kodeVoucher,
      'diskon': diskon,
      'subtotal': subtotal,
      'ongkir': ongkir,
      'biaya_layanan': biayaLayanan,
      'total_harga': totalHarga,
      'status': status,
      'created_at': createdAt,
    };
  }

  factory PesananModel.fromMap(Map<String, dynamic> map) {
    return PesananModel(
      id: map['id'] as int?,
      kodePesanan: map['kode_pesanan'] as String,
      userId: map['user_id'] as int,
      namaPemesan: map['nama_pemesan'] as String,
      metodePengambilan: map['metode_pengambilan'] as String,
      alamatPengiriman: map['alamat_pengiriman'] as String,
      metodePembayaran: map['metode_pembayaran'] as String,
      kodeVoucher: (map['kode_voucher'] as String?) ?? '',
      diskon: map['diskon'] as int,
      subtotal: map['subtotal'] as int,
      ongkir: map['ongkir'] as int,
      biayaLayanan: map['biaya_layanan'] as int,
      totalHarga: map['total_harga'] as int,
      status: map['status'] as String,
      createdAt: map['created_at'] as String,
    );
  }
}
