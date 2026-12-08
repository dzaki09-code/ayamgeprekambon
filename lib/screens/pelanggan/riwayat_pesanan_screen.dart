import 'package:material_ui/material_ui.dart';

import '../../database/database_helper.dart';
import '../../models/pesanan_model.dart';
import '../../models/user_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import 'detail_pesanan_screen.dart';

/// Layar Daftar Riwayat Pesanan untuk tab Pesanan Pelanggan.
class RiwayatPesananScreen extends StatefulWidget {
  final UserModel user;

  const RiwayatPesananScreen({super.key, required this.user});

  @override
  State<RiwayatPesananScreen> createState() => _RiwayatPesananScreenState();
}

class _RiwayatPesananScreenState extends State<RiwayatPesananScreen> {
  List<PesananModel> _daftarPesanan = [];
  bool _sedangMemuat = true;

  @override
  void initState() {
    super.initState();
    _muatPesanan();
  }

  Future<void> _muatPesanan() async {
    final hasil =
        await DatabaseHelper.instance.getPesananByUser(widget.user.id!);
    if (!mounted) return;
    setState(() {
      _daftarPesanan = hasil;
      _sedangMemuat = false;
    });
  }

  Color _warnaStatus(String status) {
    switch (status) {
      case 'Selesai':
        return AppColors.success;
      case 'Ditolak':
        return AppColors.danger;
      case 'Dimasak':
      case 'Diantar':
        return AppColors.warning;
      default:
        return AppColors.maroon;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Riwayat Pesanan',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        color: AppColors.maroon,
        onRefresh: _muatPesanan,
        child: _sedangMemuat
            ? const Center(
                child: CircularProgressIndicator(color: AppColors.maroon),
              )
            : _daftarPesanan.isEmpty
                ? const Center(
                    child: Text(
                      'Belum ada riwayat pesanan.',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _daftarPesanan.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final p = _daftarPesanan[index];
                      final warna = _warnaStatus(p.status);
                      return InkWell(
                        onTap: () async {
                          await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => DetailPesananScreen(
                                user: widget.user,
                                pesanan: p,
                              ),
                            ),
                          );
                          _muatPesanan();
                        },
                        child: Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    p.kodePesanan,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: warna.withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      p.status,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: warna,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 6),
                              Text(
                                '${p.metodePengambilan} • ${p.metodePembayaran}',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const Divider(height: 18),
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total: ${formatRupiah(p.totalHarga)}',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: AppColors.maroon,
                                    ),
                                  ),
                                  const Text(
                                    'Lihat Detail >',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.maroon,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
      ),
    );
  }
}
