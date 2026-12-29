import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../config/supabase_config.dart';
import '../../../models/detail_pesanan_model.dart';
import '../../../models/menu_model.dart';
import '../../../models/pesanan_model.dart';
import '../../../models/user_model.dart';
import '../../../services/supabase_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/admin_header_bar.dart';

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
  String _filterLayananDimasak = 'Semua';
  List<PesananModel> _semuaPesanan = [];
  List<MenuModel> _menuNonaktif = [];
  Map<int, List<DetailPesananModel>> _detailMap = {};
  bool _sedangMemuat = true;
  StreamSubscription<List<PesananModel>>? _pesananSub;

  @override
  void initState() {
    super.initState();
    _muatDashboard();
    _muatStatusToko();
    if (SupabaseConfig.useMockData || SupabaseConfig.isConfigured) {
      _pesananSub = SupabaseService.instance.streamPesanan().listen((
        list,
      ) async {
        await _muatDetailDanStok(list);
      });
    }
  }

  Future<void> _muatStatusToko() async {
    try {
      final isOpen = await SupabaseService.instance.getStatusToko();
      if (mounted) setState(() => _outletBuka = isOpen);
    } catch (_) {}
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
        mapDetail[p.id!] = await SupabaseService.instance.getDetailPesanan(
          p.id!,
        );
      }
    }

    if (!mounted) return;
    setState(() {
      _semuaPesanan = pesananList;
      _menuNonaktif = menuList.where((m) => !m.tersedia).toList();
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
    if (!SupabaseConfig.useMockData && !SupabaseConfig.isConfigured) return;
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

  Future<void> _bukaWhatsApp(PesananModel p) async {
    String digits = p.noHp.replaceAll(RegExp(r'[^0-9]'), '');
    if (digits.isEmpty) return;
    if (digits.startsWith('0')) {
      digits = '62${digits.substring(1)}';
    } else if (!digits.startsWith('62')) {
      digits = '62$digits';
    }

    final pesan =
        'Halo ${p.namaPemesan}, kami dari Ayam Geprek Ambon terkait pesanan *${p.kodePesanan}* (${p.metodePengambilan} - ${p.status}).';
    final uri = Uri.parse(
      'https://wa.me/$digits?text=${Uri.encodeComponent(pesan)}',
    );

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tidak dapat membuka WhatsApp di perangkat ini.'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  void _lihatBuktiBayar(String url) {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Bukti Transfer DANA'),
        content: url.startsWith('mock://')
            ? _buildMockBuktiDana(url)
            : ClipRRect(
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

  Widget _buildMockBuktiDana(String url) {
    final bool isOrder104 = url.contains('104');
    return Container(
      width: 280,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F7FF),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF118EEA).withValues(alpha: 0.35),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.verified, color: Color(0xFF118EEA), size: 22),
              SizedBox(width: 6),
              Text(
                'DANA • Transfer Berhasil',
                style: TextStyle(
                  color: Color(0xFF118EEA),
                  fontWeight: FontWeight.w800,
                  fontSize: 14,
                ),
              ),
            ],
          ),
          const Divider(height: 20),
          Text(
            isOrder104 ? 'Rp 36.000' : 'Rp 48.000',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            isOrder104
                ? 'Pengirim: Dewi Lestari\nTujuan: Ayam Geprek Ambon\nKode: AGA-2026-0104'
                : 'Pengirim: Siti Aminah\nTujuan: Ayam Geprek Ambon\nKode: AGA-2026-0102',
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            '(Contoh bukti transfer mode mock)',
            style: TextStyle(fontSize: 10, color: AppColors.textMuted),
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
        .where(
          (p) =>
              p.status == 'Menunggu' ||
              p.status == 'Dimasak' ||
              p.status == 'Siap Diambil' ||
              p.status == 'Diantar',
        )
        .length;

    final int pesananSelesaiCount = _semuaPesanan
        .where((p) => p.status == 'Selesai')
        .length;

    final now = DateTime.now();
    final int totalPesananHariIni = _semuaPesanan.where((p) {
      final dt = DateTime.tryParse(p.createdAt)?.toLocal();
      if (dt == null) return false;
      return dt.year == now.year && dt.month == now.month && dt.day == now.day;
    }).length;

    final List<PesananModel> pesananTampil = _semuaPesanan.where((p) {
      if (p.status != _tabStatus) return false;
      if (_tabStatus == 'Dimasak' && _filterLayananDimasak != 'Semua') {
        return p.metodePengambilan == _filterLayananDimasak;
      }
      return true;
    }).toList();

    final int dimasakCount = _semuaPesanan
        .where((p) => p.status == 'Dimasak')
        .length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AdminHeaderBar(
            title: 'Pesanan',
            subtitle: 'Admin toko · Ayam Geprek Ambon',
            trailing: _buildOutletStatusButton(),
          ),
          Expanded(
            child: RefreshIndicator(
              color: AppColors.maroon,
              onRefresh: _muatDashboard,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryCard(
                      totalPenjualan: totalPenjualan,
                      pesananAktifCount: pesananAktifCount,
                      pesananSelesaiCount: pesananSelesaiCount,
                      totalPesananHariIni: totalPesananHariIni,
                    ),

                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // 2. Banner Alert Menu Nonaktif
                          if (_menuNonaktif.isNotEmpty)
                            _buildMenuNonaktifBanner(),

                          // 3. Segmented Tab Status Pesanan (Baru, Dimasak, Siap, Diantar)
                          _buildSegmentedStatusBar(),

                          // Info jika sedang melihat tab Selesai (dari kartu Selesai)
                          if (_tabStatus == 'Selesai') ...[
                            const SizedBox(height: 12),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.successSoft,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.check_circle_outline_rounded,
                                    size: 16,
                                    color: AppColors.success,
                                  ),
                                  const SizedBox(width: 8),
                                  const Expanded(
                                    child: Text(
                                      'Menampilkan riwayat pesanan selesai',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.success,
                                      ),
                                    ),
                                  ),
                                  GestureDetector(
                                    onTap: () =>
                                        setState(() => _tabStatus = 'Menunggu'),
                                    child: const Text(
                                      'Kembali',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.maroon,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],

                          if (_tabStatus == 'Dimasak') ...[
                            const SizedBox(height: 12),
                            SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  _buildLayananDimasakChip('Semua', 'Semua'),
                                  const SizedBox(width: 8),
                                  _buildLayananDimasakChip(
                                    'Dine-In',
                                    'Dine-In',
                                  ),
                                  const SizedBox(width: 8),
                                  _buildLayananDimasakChip(
                                    'Take Away',
                                    'Take Away',
                                  ),
                                  const SizedBox(width: 8),
                                  _buildLayananDimasakChip(
                                    'Delivery',
                                    'Delivery',
                                  ),
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 16),

                          // 4. Daftar Kartu Pesanan
                          if (_sedangMemuat)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.all(32),
                                child: CircularProgressIndicator(
                                  color: AppColors.maroon,
                                ),
                              ),
                            )
                          else if (pesananTampil.isEmpty)
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                                vertical: 32,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.receipt_long_outlined,
                                    size: 36,
                                    color: AppColors.textMuted.withValues(
                                      alpha: 0.7,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  const Text(
                                    'Belum ada pesanan di status ini.',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            ...pesananTampil.map((p) => _buildOrderCard(p)),

                          // 5. Banner cepat "X pesanan sedang dimasak >"
                          if (_tabStatus != 'Dimasak' && dimasakCount > 0) ...[
                            const SizedBox(height: 4),
                            _buildDimasakQuickBanner(dimasakCount),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryCard({
    required int totalPenjualan,
    required int pesananAktifCount,
    required int pesananSelesaiCount,
    required int totalPesananHariIni,
  }) {
    return Container(
      margin: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Penjualan selesai hari ini',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            formatRupiah(totalPenjualan),
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w800,
              color: AppColors.textPrimary,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildMiniStatBox(
                  count: '$pesananAktifCount',
                  label: 'pesanan aktif',
                  bgColor: const Color(0xFFFFF4DC),
                  countColor: const Color(0xFFB45309),
                  isSelected:
                      _tabStatus == 'Menunggu' ||
                      _tabStatus == 'Dimasak' ||
                      _tabStatus == 'Siap Diambil' ||
                      _tabStatus == 'Diantar',
                  showBorder: false,
                  onTap: () => setState(() => _tabStatus = 'Menunggu'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMiniStatBox(
                  count: '$pesananSelesaiCount',
                  label: 'pesanan selesai',
                  bgColor: const Color(0xFFE7F6EC),
                  countColor: AppColors.success,
                  isSelected: _tabStatus == 'Selesai',
                  showBorder: _tabStatus == 'Selesai',
                  onTap: () => setState(() {
                    _tabStatus = _tabStatus == 'Selesai'
                        ? 'Menunggu'
                        : 'Selesai';
                  }),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _buildMiniStatBox(
                  count: '$totalPesananHariIni',
                  label: 'Total Pesanan masuk',
                  bgColor: const Color(0xFFF3F4F6),
                  countColor: AppColors.textPrimary,
                  isSelected: false,
                  showBorder: false,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildOutletStatusButton() {
    return InkWell(
      borderRadius: BorderRadius.circular(999),
      onTap: () => _toggleStatusToko(!_outletBuka),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(999),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.12),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: _outletBuka ? AppColors.success : AppColors.danger,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 7),
            Text(
              _outletBuka ? 'Buka' : 'Tutup',
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _toggleStatusToko(bool val) async {
    setState(() => _outletBuka = val);
    try {
      await SupabaseService.instance.updateStatusToko(val);
    } catch (e) {
      if (!mounted) return;
      setState(() => _outletBuka = !val);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal mengubah status toko: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Widget _buildMiniStatBox({
    required String count,
    required String label,
    required Color bgColor,
    required Color countColor,
    required bool isSelected,
    required bool showBorder,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(14),
          border: showBorder ? Border.all(color: countColor, width: 1.5) : null,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              count,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: countColor,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              maxLines: 3,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuNonaktifBanner() {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.warningSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.warning.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              '${_menuNonaktif.length} Menu Nonaktif (Habis): ${_menuNonaktif.map((e) => e.namaMenu).join(', ')}',
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
          TextButton(
            onPressed: widget.onBukaKelolaMenu,
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            child: const Text(
              'Kelola',
              style: TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.maroon,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSegmentedStatusBar() {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          _buildSegmentItem('Menunggu', 'Baru'),
          _buildSegmentItem('Dimasak', 'Dimasak'),
          _buildSegmentItem('Siap Diambil', 'Siap'),
          _buildSegmentItem('Diantar', 'Diantar'),
        ],
      ),
    );
  }

  Widget _buildSegmentItem(String statusKey, String label) {
    final int count = _semuaPesanan.where((p) => p.status == statusKey).length;
    final bool aktif = _tabStatus == statusKey;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tabStatus = statusKey),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
          decoration: BoxDecoration(
            color: aktif ? AppColors.maroon : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$count',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: aktif ? AppColors.white : AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
                  color: aktif ? AppColors.white : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDimasakQuickBanner(int dimasakCount) {
    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => setState(() => _tabStatus = 'Dimasak'),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF3D1),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                '$dimasakCount pesanan sedang dimasak',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF78350F),
                ),
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: Color(0xFF78350F),
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLayananDimasakChip(String key, String label) {
    final dimasakList = _semuaPesanan.where((p) => p.status == 'Dimasak');
    final int count = key == 'Semua'
        ? dimasakList.length
        : dimasakList.where((p) => p.metodePengambilan == key).length;
    final bool aktif = _filterLayananDimasak == key;

    return ChoiceChip(
      label: Text('$label ($count)'),
      selected: aktif,
      selectedColor: AppColors.maroonSoft,
      backgroundColor: AppColors.white,
      side: BorderSide(color: aktif ? AppColors.maroon : AppColors.border),
      labelStyle: TextStyle(
        color: aktif ? AppColors.maroon : AppColors.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      ),
      onSelected: (_) => setState(() => _filterLayananDimasak = key),
    );
  }

  Widget _buildOrderCard(PesananModel p) {
    final details = _detailMap[p.id] ?? [];
    final bool isLunas = p.statusPembayaran == 'Lunas';

    String headline = p.metodePengambilan;
    String subInfo = '${p.namaPemesan} · ${p.metodePengambilan}';
    if (p.metodePengambilan == 'Dine-In' && p.nomorMeja != null) {
      headline = 'Meja ${p.nomorMeja}';
      subInfo = '${p.namaPemesan} · Dine-In';
    } else if (p.metodePengambilan == 'Take Away') {
      headline = 'Take Away';
      subInfo = p.waktuAmbil != null
          ? '${p.namaPemesan} · ${p.waktuAmbil}'
          : p.namaPemesan;
    } else if (p.metodePengambilan == 'Delivery') {
      headline = 'Delivery';
      subInfo = p.areaPengantaran != null
          ? '${p.namaPemesan} · ${p.areaPengantaran}'
          : p.namaPemesan;
    }

    final String metodeBayarLabel =
        (p.metodePembayaran.toLowerCase() == 'tunai' ||
            p.metodePembayaran.toLowerCase() == 'kasir')
        ? 'Bayar di kasir'
        : 'Bayar via ${p.metodePembayaran}';

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header kartu: Judul (Meja / Layanan) + Badge Lunas & Kode Pesanan
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headline,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subInfo,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: isLunas
                          ? const Color(0xFFDCFCE7)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      isLunas ? 'Lunas' : 'Belum lunas',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: isLunas
                            ? AppColors.success
                            : const Color(0xFF92400E),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    p.kodePesanan,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Info tambahan Delivery / COD / Bukti DANA
          if (p.metodePengambilan == 'Delivery' && p.noHp.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(
                  child: Text(
                    'No. HP/WA: ${p.noHp}',
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _bukaWhatsApp(p),
                  icon: const Icon(
                    Icons.chat_rounded,
                    size: 14,
                    color: AppColors.success,
                  ),
                  label: const Text(
                    'WhatsApp',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: AppColors.success,
                    ),
                  ),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                ),
              ],
            ),
          ],
          if (p.metodePengambilan == 'Delivery' &&
              p.alamatPengiriman.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Text(
                '${p.alamatPengiriman}${p.patokan.isNotEmpty ? ' (Patokan: ${p.patokan})' : ''}',
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ),
          if (p.metodePembayaran == 'COD' && p.catatanKembalian.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                'Info Kembalian COD: ${p.catatanKembalian}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.maroon,
                ),
              ),
            ),
          if (p.metodePengambilan == 'Delivery' &&
              p.metodePembayaran == 'DANA' &&
              (p.buktiBayarUrl != null && p.buktiBayarUrl!.isNotEmpty)) ...[
            const SizedBox(height: 10),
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
                    minimumSize: const Size(0, 34),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                if (!isLunas && p.id != null) ...[
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () => _konfirmasiBayarDana(p.id!),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.success,
                      minimumSize: const Size(0, 34),
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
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

          const SizedBox(height: 16),

          // Daftar Item Pesanan dengan badge jumlah pink/maroon lembut
          ...details.map((d) {
            final List<String> varianParts = [];
            if (d.levelPedas.isNotEmpty && d.levelPedas != '-') {
              varianParts.add(d.levelPedas);
            }
            if (d.jenisSambal.isNotEmpty && d.jenisSambal != '-') {
              varianParts.add(
                d.sambalDipisah ? '${d.jenisSambal} (Pisah)' : d.jenisSambal,
              );
            }
            if (d.catatan.isNotEmpty) {
              varianParts.add('"${d.catatan}"');
            }
            final String varianText = varianParts.join(' · ');

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.maroonSoft,
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Text(
                      '${d.jumlah}×',
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                        color: AppColors.maroon,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.namaMenu,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        if (varianText.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            varianText,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: AppColors.maroon,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            );
          }),

          Divider(
            height: 20,
            thickness: 1,
            color: AppColors.border.withValues(alpha: 0.7),
          ),

          // Metode Pembayaran & Total Harga
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                metodeBayarLabel,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                ),
              ),
              Text(
                formatRupiah(p.totalHarga),
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  color: AppColors.maroon,
                  letterSpacing: -0.3,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Tombol Aksi sesuai status & tipe pesanan
          if (p.status == 'Menunggu')
            Row(
              children: [
                OutlinedButton(
                  onPressed: () => _ubahStatusPesanan(p.id!, 'Ditolak'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.maroon,
                    side: BorderSide(
                      color: AppColors.maroon.withValues(alpha: 0.3),
                    ),
                    minimumSize: const Size(88, 46),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  child: const Text(
                    'Tolak',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _ubahStatusPesanan(p.id!, 'Dimasak'),
                    icon: const Icon(Icons.check_rounded, size: 18),
                    label: const Text(
                      'Terima & Masak',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.maroon,
                      foregroundColor: AppColors.white,
                      minimumSize: const Size(0, 46),
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                ),
              ],
            )
          else if (p.status == 'Dimasak')
            ElevatedButton.icon(
              onPressed: () {
                if (p.metodePengambilan == 'Delivery') {
                  _ubahStatusPesanan(p.id!, 'Diantar');
                } else if (p.metodePengambilan == 'Take Away') {
                  _ubahStatusPesanan(p.id!, 'Siap Diambil');
                } else {
                  _ubahStatusPesanan(p.id!, 'Selesai');
                }
              },
              icon: Icon(
                p.metodePengambilan == 'Delivery'
                    ? Icons.delivery_dining_rounded
                    : Icons.check_circle_outline_rounded,
                size: 18,
              ),
              label: Text(
                p.metodePengambilan == 'Delivery'
                    ? 'Kirim Pesanan (Diantar Kurir)'
                    : p.metodePengambilan == 'Take Away'
                    ? 'Tandai Siap Diambil'
                    : 'Antar ke Meja & Selesai',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.success,
                foregroundColor: AppColors.white,
                minimumSize: const Size(double.infinity, 46),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            )
          else if (p.status == 'Siap Diambil' || p.status == 'Diantar')
            ElevatedButton.icon(
              onPressed: () => _ubahStatusPesanan(p.id!, 'Selesai'),
              icon: const Icon(Icons.done_all_rounded, size: 18),
              label: const Text(
                'Tandai Pesanan Selesai',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.maroon,
                foregroundColor: AppColors.white,
                minimumSize: const Size(double.infinity, 46),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
