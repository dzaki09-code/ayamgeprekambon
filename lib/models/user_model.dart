/// Model data untuk tabel `users` (pelanggan dan admin).
class UserModel {
  final int? id;
  final String nama;
  final String email;
  final String noHp;
  final String password;
  final String alamat;
  final String role; // 'pelanggan' atau 'admin'
  final int saldoGeprekPay;
  final int poinBerkah;
  final String createdAt;

  UserModel({
    this.id,
    required this.nama,
    required this.email,
    required this.noHp,
    required this.password,
    required this.alamat,
    this.role = 'pelanggan',
    this.saldoGeprekPay = 85000,
    this.poinBerkah = 1250,
    required this.createdAt,
  });

  /// Mengubah objek UserModel menjadi Map agar bisa disimpan ke SQLite.
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'email': email,
      'no_hp': noHp,
      'password': password,
      'alamat': alamat,
      'role': role,
      'saldo_geprekpay': saldoGeprekPay,
      'poin_berkah': poinBerkah,
      'created_at': createdAt,
    };
  }

  /// Mengubah data Map dari SQLite kembali menjadi objek UserModel.
  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'] as int?,
      nama: map['nama'] as String,
      email: map['email'] as String,
      noHp: map['no_hp'] as String,
      password: map['password'] as String,
      alamat: map['alamat'] as String,
      role: map['role'] as String,
      saldoGeprekPay: map['saldo_geprekpay'] as int,
      poinBerkah: map['poin_berkah'] as int,
      createdAt: map['created_at'] as String,
    );
  }
}
