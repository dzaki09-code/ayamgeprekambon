import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../config/supabase_config.dart';
import '../../models/detail_pesanan_model.dart';
import '../../models/menu_model.dart';
import '../../models/pesanan_model.dart';
import '../../models/user_model.dart';
import '../../services/supabase_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../../widgets/logo_widget.dart';

/// Layar Dashboard Admin & Pesanan sesuai desain Figma:
/// Status outlet, peringatan stok menipis, 4 kartu statistik (2x2),
/// tab Antrean Dapur (Pesanan Baru, Sedang Dimasak, Diantar, Selesai),
/// serta tombol aksi ubah status pesanan.
class DashboardAdminScreen extends StatefulWidget {
  final UserModel user;
  final VoidCallback onBukaKelolaMenu;

  const DashboardAdminScreen({
    super.key,
    required this.user,
    required this.onBukaKelolaMenu,
  });

  @override
  State<DashboardAdminScreen> createState() => _DashboardAdminScreenState();
}

class _DashboardAdminScreenState extends State<DashboardAdminScreen> {
  bool _outletBuka = true;
  String _tabStatus = 'Menunggu';
  List<PesananModel> _semuaPesanan = [];
  List<MenuModel> _stokKritis = [];
  Map<int, List<DetailPesananModel>> _detailMap = {};
  bool _sedangMemuat = true;
  StreamSubscription<List<PesananModel>>? _pesananSub;

  @override
  void initState() {
    super.initState();
    _muatDashboard();
    if (SupabaseConfig.isConfigured) {
      _pesananSub = SupabaseService.instance.streamPesanan().listen((list) async {
        await _muatDetailDanStok(list);
      });
    }
  }

  @override
  void dispose() {
    _pesananSub?.cancel();
    super.dispose();
  }

  Future<void> _muatDetailDanStok(List<PesananModel> pesananList) async {
    final menuList = await SupabaseService.instance.getAllMenu();

    final Map<int, List<DetailPesananModel>> mapDetail = {};
    for (final p in pesananList) {
      if (p.id != null) {
        mapDetail[p.id!] =
            await SupabaseService.instance.getDetailPesanan(p.id!);
      }
    }

    if (!mounted) return;
    setState(() {
      _semuaPesanan = pesananList;
      _stokKritis = menuList.where((m) => m.stokPorsi <= 5).toList();
      _detailMap = mapDetail;
      _sedangMemuat = false;
    });
  }

  Future<void> _muatDashboard() async {
    try {
      final pesananList = await SupabaseService.instance.getSemuaPesanan();
      await _muatDetailDanStok(pesananList);
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangMemuat = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat dashboard: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _ubahStatusPesanan(int pesananId, String statusBaru) async {
    await SupabaseService.instance.updateStatusPesanan(pesananId, statusBaru);
    if (statusBaru == 'Selesai') {
      await SupabaseService.instance.konfirmasiPembayaran(pesananId, 'Lunas');
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Status pesanan diubah menjadi: $statusBaru'),
        backgroundColor: statusBaru == 'Ditolak'
            ? AppColors.danger
            : AppColors.success,
      ),
    );
    _muatDashboard();
  }

  Future<void> _konfirmasiBayarDana(int pesananId) async {
    if (!SupabaseConfig.isConfigured) return;
    await SupabaseService.instance.konfirmasiPembayaran(pesananId, 'Lunas');
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Pembayaran DANA dikonfirmasi Lunas!'),
        backgroundColor: AppColors.success,
      ),
    );
    _muatDashboard();
  }

  void _lihatBuktiBayar(String url) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Bukti Transfer DANA'),
        content: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: Image.network(
            url,
            fit: BoxFit.contain,
            errorBuilder: (_, _, _) => const Padding(
              padding: EdgeInsets.all(20),
              child: Text('Gagal memuat gambar bukti transfer.'),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final int totalPenjualan = _semuaPesanan
        .where((p) => p.status == 'Selesai')
        .fold(0, (sum, p) => sum + p.totalHarga);

    final int pesananAktifCount = _semuaPesanan
        .where((p) =>
            p.status == 'Menunggu' ||
            p.status == 'Dimasak' ||
            p.status == 'Siap Diambil' ||
            p.status == 'Diantar')
        .length;

    final int pesananSelesaiCount =
        _semuaPesanan.where((p) => p.status == 'Selesai').length;

    final List<PesananModel> pesananTampil =
        _semuaPesanan.where((p) => p.status == _tabStatus).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.maroon,
          onRefresh: _muatDashboard,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Admin
                Container(
                  color: AppColors.white,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: Row(
                    children: [
                      const LogoWidget(size: 38),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Ayam Geprek Ambon',
                              style: TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              _outletBuka
                                  ? 'Outlet Buka (Online)'
                                  : 'Outlet Tutup',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                                color: _outletBuka
                                    ? AppColors.success
                                    : AppColors.danger,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Switch(
                        value: _outletBuka,
                        activeThumbColor: AppColors.success,
                        onChanged: (val) => setState(() => _outletBuka = val),
                      ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 2. Banner Alert Stok Menipis
                      if (_stokKritis.isNotEmpty)
                        Container(
                          margin: const EdgeInsets.only(bottom: 14),
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: AppColors.dangerSoft,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: AppColors.danger.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.warning_amber_rounded,
                                color: AppColors.danger,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  'Stok Menipis! ${_stokKritis.map((e) => '${e.namaMenu} (${e.stokPorsi})').join(', ')}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.danger,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: widget.onBukaKelolaMenu,
                                child: const Text(
                                  'Update',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.maroon,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                      // 3. 4 Kartu Statistik (2x2)
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              title: 'Total Penjualan',
                              value: formatRupiah(totalPenjualan),
                              subtitle: 'Pesanan selesai',
                              isMaroon: false,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildStatCard(
                              title: 'Pesanan Aktif',
                              value: '$pesananAktifCount Pesanan',
                              subtitle: 'LIVE Antrean',
                              isMaroon: true,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(
                            child: _buildStatCard(
                              title: 'Pesanan Selesai',
                              value: '$pesananSelesaiCount Pesanan',
                              subtitle: 'Terkirim & lunas',
                              isMaroon: false,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _buildStatCard(
                              title: 'Rata Masak',
                              value: '12 Menit',
                              subtitle: 'Estimasi dapur',
                              isMaroon: false,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),

                      // 4. Antrean Dapur
                      const Text(
                        'Antrean Dapur',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Tab Status Pesanan
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildStatusTab('Menunggu', 'Pesanan Baru'),
                            const SizedBox(width: 8),
                            _buildStatusTab('Dimasak', 'Sedang Dimasak'),
                            const SizedBox(width: 8),
                            _buildStatusTab('Siap Diambil', 'Siap Diambil'),
                            const SizedBox(width: 8),
                            _buildStatusTab('Diantar', 'Diantar'),
                            const SizedBox(width: 8),
                            _buildStatusTab('Selesai', 'Selesai'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),

                      // 5. Daftar Kartu Pesanan
                      if (_sedangMemuat)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(
                              color: AppColors.maroon,
                            ),
                          ),
                        )
                      else if (pesananTampil.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Center(
                            child: Text(
                              'Tidak ada pesanan pada tab ini.',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ),
                        )
                      else
                        ...pesananTampil.map((p) => _buildOrderCard(p)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required String value,
    required String subtitle,
    required bool isMaroon,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isMaroon ? AppColors.maroon : AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: isMaroon ? null : Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: isMaroon
                  ? AppColors.white.withValues(alpha: 0.85)
                  : AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isMaroon ? AppColors.white : AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: isMaroon ? AppColors.gold : AppColors.success,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusTab(String statusKey, String label) {
    final int count =
        _semuaPesanan.where((p) => p.status == statusKey).length;
    final bool aktif = _tabStatus == statusKey;

    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: aktif,
      selectedColor: AppColors.maroon,
      backgroundColor: AppColors.white,
      labelStyle: TextStyle(
        color: aktif ? AppColors.white : AppColors.textPrimary,
        fontSize: 12,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (_) => setState(() => _tabStatus = statusKey),
    );
  }

  Widget _buildOrderCard(PesananModel p) {
    final details = _detailMap[p.id] ?? [];

    String infoPengambilan = p.metodePengambilan;
    if (p.metodePengambilan == 'Dine-In' && p.nomorMeja != null) {
      infoPengambilan = 'Dine-In • Meja ${p.nomorMeja}';
    } else if (p.metodePengambilan == 'Take Away') {
      infoPengambilan =
          'Take Away${p.waktuAmbil != null ? ' • ${p.waktuAmbil}' : ''}';
    } else if (p.metodePengambilan == 'Delivery') {
      infoPengambilan =
          'Delivery${p.areaPengantaran != null ? ' • ${p.areaPengantaran}' : ''}';
    }

    final bool isLunas = p.statusPembayaran == 'Lunas';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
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
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                p.kodePesanan,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: isLunas
                          ? AppColors.successSoft
                          : AppColors.warningSoft,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${p.metodePembayaran} • ${p.statusPembayaran}',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: isLunas ? AppColors.success : AppColors.warning,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${p.namaPemesan} • $infoPengambilan',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
          ),
          if (p.noHp.isNotEmpty)
            Text(
              'No. HP/WA: ${p.noHp}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          if (p.metodePengambilan == 'Delivery' &&
              p.alamatPengiriman.isNotEmpty)
            Text(
              '${p.alamatPengiriman}${p.patokan.isNotEmpty ? ' (Patokan: ${p.patokan})' : ''}',
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          if (p.metodePembayaran == 'COD' && p.catatanKembalian.isNotEmpty)
            Text(
              'Info Kembalian COD: ${p.catatanKembalian}',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.maroon,
              ),
            ),
          if (p.metodePembayaran == 'DANA' &&
              (p.buktiBayarUrl != null && p.buktiBayarUrl!.isNotEmpty)) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: () => _lihatBuktiBayar(p.buktiBayarUrl!),
                  icon: const Icon(Icons.receipt_outlined, size: 15),
                  label: const Text(
                    'Lihat Bukti DANA',
                    style: TextStyle(fontSize: 11),
                  ),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 32),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                  ),
                ),
                if (!isLunas && p.id != null) ...[
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _konfirmasiBayarDana(p.id!),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      minimumSize: const Size(0, 32),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    child: const Text(
                      'Konfirmasi Lunas',
                      style: TextStyle(fontSize: 11),
                    ),
                  ),
                ],
              ],
            ),
          ],
          const Divider(height: 18),
          ...details.map(
            (d) => Padding(
              padding: const EdgeInsets.only(bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      '${d.jumlah}x ${d.namaMenu} (${d.levelPedas} - ${d.jenisSambal}${d.sambalDipisah ? ', Pisah' : ''})${d.topping.isNotEmpty ? ' + ${d.topping}' : ''}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Text(
                    formatRupiah(d.subtotal),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Divider(height: 16),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Pembayaran',
                style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
              ),
              Text(
                formatRupiah(p.totalHarga),
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                  color: AppColors.maroon,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Tombol Aksi sesuai status & tipe pesanan
          if (p.status == 'Menunggu')
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => _ubahStatusPesanan(p.id!, 'Ditolak'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.danger,
                    side: const BorderSide(color: AppColors.danger),
                    minimumSize: const Size(86, 40),
                  ),
                  child: const Text('Tolak'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _ubahStatusPesanan(p.id!, 'Dimasak'),
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(0, 40),
                    ),
                    child: const Text('Terima & Mulai Masak'),
                  ),
                ),
              ],
            )
          else if (p.status == 'Dimasak')
            ElevatedButton(
              onPressed: () {
                if (p.metodePengambilan == 'Delivery') {
                  _ubahStatusPesanan(p.id!, 'Diantar');
                } else if (p.metodePengambilan == 'Take Away') {
                  _ubahStatusPesanan(p.id!, 'Siap Diambil');
                } else {
                  _ubahStatusPesanan(p.id!, 'Selesai');
                }
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                minimumSize: const Size(double.infinity, 40),
              ),
              child: Text(
                p.metodePengambilan == 'Delivery'
                    ? 'Kirim Pesanan (Diantar Kurir)'
                    : p.metodePengambilan == 'Take Away'
                        ? 'Tandai Siap Diambil'
                        : 'Antar ke Meja & Selesai',
              ),
            )
          else if (p.status == 'Siap Diambil' || p.status == 'Diantar')
            ElevatedButton(
              onPressed: () => _ubahStatusPesanan(p.id!, 'Selesai'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.maroon,
                minimumSize: const Size(double.infinity, 40),
              ),
              child: const Text('Tandai Pesanan Selesai'),
            ),
        ],
      ),
    );
  }
}
