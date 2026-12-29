import 'package:material_ui/material_ui.dart';

import '../../../models/detail_pesanan_model.dart';
import '../../../models/pesanan_model.dart';
import '../../../services/supabase_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/admin_header_bar.dart';

/// Halaman Laporan Penjualan Admin dengan filter periode, rincian metode bayar, dan menu terlaris.
class LaporanAdminScreen extends StatefulWidget {
  const LaporanAdminScreen({super.key});

  @override
  State<LaporanAdminScreen> createState() => _LaporanAdminScreenState();
}

class _LaporanAdminScreenState extends State<LaporanAdminScreen> {
  static const List<String> _filterOptions = [
    'Hari Ini',
    '7 Hari Terakhir',
    'Bulan Ini',
    'Semua',
  ];

  String _filterPeriode = 'Hari Ini';
  List<PesananModel> _semuaPesanan = [];
  Map<int, List<DetailPesananModel>> _detailMap = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatLaporan();
  }

  Future<void> _muatLaporan() async {
    try {
      final hasil = await SupabaseService.instance.getSemuaPesanan();
      final Map<int, List<DetailPesananModel>> detailMap = {};
      for (final p in hasil) {
        if (p.status == 'Selesai' && p.id != null) {
          detailMap[p.id!] =
              await SupabaseService.instance.getDetailPesanan(p.id!);
        }
      }
      if (!mounted) return;
      setState(() {
        _semuaPesanan = hasil;
        _detailMap = detailMap;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  bool _masukPeriode(String createdAtStr) {
    if (_filterPeriode == 'Semua') return true;
    final dt = DateTime.tryParse(createdAtStr)?.toLocal();
    if (dt == null) return true;
    final now = DateTime.now();

    if (_filterPeriode == 'Hari Ini') {
      return dt.year == now.year && dt.month == now.month && dt.day == now.day;
    }
    if (_filterPeriode == '7 Hari Terakhir') {
      final startOfToday = DateTime(now.year, now.month, now.day);
      final sevenDaysAgo = startOfToday.subtract(const Duration(days: 6));
      return !dt.isBefore(sevenDaysAgo);
    }
    if (_filterPeriode == 'Bulan Ini') {
      return dt.year == now.year && dt.month == now.month;
    }
    return true;
  }

  List<_MenuLarisItem> _hitungMenuTerlaris(List<PesananModel> selesaiList) {
    final Map<String, _MenuLarisItem> map = {};
    for (final p in selesaiList) {
      final details = _detailMap[p.id] ?? const <DetailPesananModel>[];
      for (final d in details) {
        final prev = map[d.namaMenu];
        if (prev == null) {
          map[d.namaMenu] = _MenuLarisItem(
            namaMenu: d.namaMenu,
            jumlahTerjual: d.jumlah,
            totalOmzet: d.subtotal,
          );
        } else {
          map[d.namaMenu] = _MenuLarisItem(
            namaMenu: d.namaMenu,
            jumlahTerjual: prev.jumlahTerjual + d.jumlah,
            totalOmzet: prev.totalOmzet + d.subtotal,
          );
        }
      }
    }
    final list = map.values.toList()
      ..sort((a, b) => b.jumlahTerjual.compareTo(a.jumlahTerjual));
    return list.take(5).toList();
  }

  @override
  Widget build(BuildContext context) {
    final filteredPesanan =
        _semuaPesanan.where((p) => _masukPeriode(p.createdAt)).toList();
    final selesai =
        filteredPesanan.where((p) => p.status == 'Selesai').toList();
    final totalOmzet = selesai.fold<int>(0, (sum, p) => sum + p.totalHarga);

    final omzetKasir = selesai
        .where((p) => p.metodePembayaran == 'Bayar di Kasir')
        .fold<int>(0, (sum, p) => sum + p.totalHarga);
    final omzetCod = selesai
        .where((p) => p.metodePembayaran == 'COD')
        .fold<int>(0, (sum, p) => sum + p.totalHarga);
    final omzetDana = selesai
        .where((p) => p.metodePembayaran == 'DANA')
        .fold<int>(0, (sum, p) => sum + p.totalHarga);

    final menuTerlaris = _hitungMenuTerlaris(selesai);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AdminHeaderBar(
            title: 'Laporan Penjualan',
            subtitle: 'Admin toko · Ayam Geprek Ambon',
          ),
          Expanded(
            child: _loading
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.maroon),
                  )
                : RefreshIndicator(
                    color: AppColors.maroon,
                    onRefresh: _muatLaporan,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _filterOptions.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final opt = _filterOptions[index];
                        final active = _filterPeriode == opt;
                        return ChoiceChip(
                          label: Text(opt),
                          selected: active,
                          onSelected: (_) =>
                              setState(() => _filterPeriode = opt),
                          selectedColor: AppColors.maroon,
                          backgroundColor: AppColors.white,
                          side: BorderSide(
                            color: active ? AppColors.maroon : AppColors.border,
                          ),
                          labelStyle: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: active
                                ? AppColors.white
                                : AppColors.textSecondary,
                          ),
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AppColors.maroon, AppColors.maroonDark],
                      ),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Total Pendapatan • $_filterPeriode',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.85),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          formatRupiah(totalOmzet),
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          '${selesai.length} transaksi selesai dari total ${filteredPesanan.length} pesanan',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.9),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Rincian Metode Pembayaran',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _buildMetodeCard(
                        'Kasir',
                        omzetKasir,
                        Icons.point_of_sale_rounded,
                        AppColors.maroon,
                      ),
                      const SizedBox(width: 8),
                      _buildMetodeCard(
                        'COD',
                        omzetCod,
                        Icons.delivery_dining_rounded,
                        AppColors.warning,
                      ),
                      const SizedBox(width: 8),
                      _buildMetodeCard(
                        'DANA',
                        omzetDana,
                        Icons.account_balance_wallet_rounded,
                        const Color(0xFF118EEA),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Text(
                    'Menu Paling Laris',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (menuTerlaris.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: const Text(
                        'Belum ada transaksi selesai pada periode ini.',
                        style: TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  else
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Column(
                        children: List.generate(menuTerlaris.length, (idx) {
                          final item = menuTerlaris[idx];
                          return Column(
                            children: [
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 24,
                                      height: 24,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: idx == 0
                                            ? AppColors.gold
                                                .withValues(alpha: 0.3)
                                            : AppColors.maroonSoft,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        '#${idx + 1}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.maroon,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Text(
                                        item.namaMenu,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${item.jumlahTerjual}x',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      formatRupiah(item.totalOmzet),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.maroon,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (idx < menuTerlaris.length - 1)
                                const Divider(height: 1, color: AppColors.border),
                            ],
                          );
                        }),
                      ),
                    ),
                  const SizedBox(height: 18),
                  Text(
                    'Riwayat Transaksi ($_filterPeriode)',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  if (filteredPesanan.isEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 24),
                      child: Center(
                        child: Text(
                          'Belum ada transaksi pada periode ini.',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    )
                  else
                    ...filteredPesanan.map(
                      (p) => Container(
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    '${p.kodePesanan} • ${p.namaPemesan}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Text(
                                    '${p.metodePembayaran} • ${p.statusPembayaran} • ${p.status}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 11,
                                      fontWeight: p.metodePembayaran == 'DANA'
                                          ? FontWeight.w600
                                          : FontWeight.normal,
                                      color: p.statusPembayaran == 'Lunas'
                                          ? AppColors.success
                                          : AppColors.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 10),
                            Text(
                              formatRupiah(p.totalHarga),
                              style: const TextStyle(
                                fontWeight: FontWeight.w800,
                                color: AppColors.maroon,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMetodeCard(
    String label,
    int nominal,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 14, color: color),
                const SizedBox(width: 4),
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              formatRupiah(nominal),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MenuLarisItem {
  final String namaMenu;
  final int jumlahTerjual;
  final int totalOmzet;

  const _MenuLarisItem({
    required this.namaMenu,
    required this.jumlahTerjual,
    required this.totalOmzet,
  });
}
