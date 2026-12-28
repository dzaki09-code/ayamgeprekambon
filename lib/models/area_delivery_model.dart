/// Model data untuk tabel `area_delivery` (zona pengantaran sekitar toko).
class AreaDeliveryModel {
  final int id;
  final String namaArea;
  final int ongkir;
  final bool aktif;

  const AreaDeliveryModel({
    required this.id,
    required this.namaArea,
    required this.ongkir,
    this.aktif = true,
  });

  factory AreaDeliveryModel.fromSupabase(Map<String, dynamic> map) {
    return AreaDeliveryModel(
      id: (map['id'] as num?)?.toInt() ?? 0,
      namaArea: (map['nama_area'] as String?) ?? '',
      ongkir: (map['ongkir'] as num?)?.toInt() ?? 0,
      aktif: (map['aktif'] as bool?) ?? true,
    );
  }
}
