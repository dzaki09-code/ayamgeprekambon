/// Model data untuk tabel `pesanan` (header transaksi pemesanan).
class PesananModel {
  final int? id;
  final String kodePesanan;
  final int userId;
  final String? userUuid; // UUID user dari Supabase Auth (null jika tamu)
  final String namaPemesan;
  final String noHp;
  final String metodePengambilan; // 'Dine-In', 'Take Away', atau 'Delivery'
  final int? nomorMeja; // 1, 2, atau 3 untuk Dine-In
  final String? waktuAmbil; // Khusus Take Away
  final String? areaPengantaran; // Khusus Delivery
  final String alamatPengiriman;
  final String patokan;
  final String metodePembayaran; // 'Bayar di Kasir', 'COD', atau 'DANA'
  final String statusPembayaran; // 'Belum Lunas', 'Menunggu Verifikasi', 'Lunas'
  final String? buktiBayarUrl;
  final String catatanKembalian;
  final String catatanPesanan;
  final String kodeVoucher;
  final int diskon;
  final int subtotal;
  final int ongkir;
  final int biayaLayanan;
  final int totalHarga;
  final String status; // 'Menunggu', 'Dimasak', 'Siap Diambil', 'Diantar', 'Selesai', 'Ditolak'
  final String createdAt;

  PesananModel({
    this.id,
    required this.kodePesanan,
    required this.userId,
    this.userUuid,
    required this.namaPemesan,
    this.noHp = '',
    required this.metodePengambilan,
    this.nomorMeja,
    this.waktuAmbil,
    this.areaPengantaran,
    required this.alamatPengiriman,
    this.patokan = '',
    required this.metodePembayaran,
    this.statusPembayaran = 'Belum Lunas',
    this.buktiBayarUrl,
    this.catatanKembalian = '',
    this.catatanPesanan = '',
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

  /// Mengubah data JSON dari tabel `pesanan` Supabase menjadi PesananModel.
  factory PesananModel.fromSupabase(Map<String, dynamic> map) {
    return PesananModel(
      id: (map['id'] as num?)?.toInt(),
      kodePesanan: (map['kode_pesanan'] as String?) ?? '-',
      userId: 0,
      userUuid: map['user_id'] as String?,
      namaPemesan: (map['nama_pemesan'] as String?) ?? 'Tamu',
      noHp: (map['no_hp'] as String?) ?? '',
      metodePengambilan: (map['tipe_pesanan'] as String?) ?? 'Dine-In',
      nomorMeja: (map['nomor_meja'] as num?)?.toInt(),
      waktuAmbil: map['waktu_ambil'] as String?,
      areaPengantaran: map['area_pengantaran'] as String?,
      alamatPengiriman: (map['alamat_pengiriman'] as String?) ?? '',
      patokan: (map['patokan'] as String?) ?? '',
      metodePembayaran: (map['metode_pembayaran'] as String?) ?? 'Bayar di Kasir',
      statusPembayaran: (map['status_pembayaran'] as String?) ?? 'Belum Lunas',
      buktiBayarUrl: map['bukti_bayar_url'] as String?,
      catatanKembalian: (map['catatan_kembalian'] as String?) ?? '',
      catatanPesanan: (map['catatan_pesanan'] as String?) ?? '',
      subtotal: (map['subtotal'] as num?)?.toInt() ?? 0,
      ongkir: (map['ongkir'] as num?)?.toInt() ?? 0,
      biayaLayanan: 0,
      totalHarga: (map['total_harga'] as num?)?.toInt() ?? 0,
      status: (map['status'] as String?) ?? 'Menunggu',
      createdAt: (map['created_at'] as String?) ?? DateTime.now().toIso8601String(),
    );
  }
}
