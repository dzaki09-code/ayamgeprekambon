import '../config/store_config.dart';

/// Model pengaturan toko (status buka/tutup, rekening DANA, dan catatan toko).
class StoreSettingsModel {
  final bool isOpen;
  final String danaNomor;
  final String danaNama;
  final String catatanToko;

  const StoreSettingsModel({
    this.isOpen = true,
    this.danaNomor = StoreConfig.danaNomor,
    this.danaNama = StoreConfig.danaNama,
    this.catatanToko = StoreConfig.tagline,
  });

  StoreSettingsModel copyWith({
    bool? isOpen,
    String? danaNomor,
    String? danaNama,
    String? catatanToko,
  }) {
    return StoreSettingsModel(
      isOpen: isOpen ?? this.isOpen,
      danaNomor: danaNomor ?? this.danaNomor,
      danaNama: danaNama ?? this.danaNama,
      catatanToko: catatanToko ?? this.catatanToko,
    );
  }

  factory StoreSettingsModel.fromSupabase(Map<String, dynamic> map) {
    final rawCatatan = (map['catatan_toko'] as String?) ?? '';
    final rawNomor = (map['dana_nomor'] as String?) ?? '';
    final rawNama = (map['dana_nama'] as String?) ?? '';
    return StoreSettingsModel(
      isOpen: (map['is_open'] as bool?) ?? true,
      danaNomor: rawNomor.isNotEmpty ? rawNomor : StoreConfig.danaNomor,
      danaNama: rawNama.isNotEmpty ? rawNama : StoreConfig.danaNama,
      catatanToko: rawCatatan.isNotEmpty ? rawCatatan : StoreConfig.tagline,
    );
  }
}
