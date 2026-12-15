import 'package:material_ui/material_ui.dart';

import '../../config/supabase_config.dart';
import '../../models/pesanan_model.dart';
import '../../models/user_model.dart';
import '../../services/supabase_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../login_screen.dart';
import 'dashboard_admin_screen.dart';
import 'kelola_menu_screen.dart';

/// Wadah navigasi utama untuk Admin/Penjual dengan 4 tab sesuai Figma:
/// Pesanan (Dashboard), Menu & Stok, Laporan, Toko & Akun.
class AdminMainScreen extends StatefulWidget {
  final UserModel user;

  const AdminMainScreen({super.key, required this.user});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final List<Widget> halaman = [
      DashboardAdminScreen(
        user: widget.user,
        onBukaKelolaMenu: () => setState(() => _tabIndex = 1),
      ),
      const KelolaMenuScreen(),
      const _LaporanAdminTab(),
      _TokoAkunAdminTab(user: widget.user),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 220),
        switchInCurve: Curves.easeOut,
        switchOutCurve: Curves.easeIn,
        child: KeyedSubtree(
          key: ValueKey(_tabIndex),
          child: halaman[_tabIndex],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        onTap: (index) => setState(() => _tabIndex = index),
        type: BottomNavigationBarType.fixed,
        backgroundColor: AppColors.white,
        selectedItemColor: AppColors.maroon,
        unselectedItemColor: AppColors.textMuted,
        selectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
        unselectedLabelStyle: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w500,
        ),
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.inventory_2_outlined),
            activeIcon: Icon(Icons.inventory_2),
            label: 'Menu & Stok',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Toko & Akun',
          ),
        ],
      ),
    );
  }
}

/// Tab Laporan Penjualan ringkas dari data SQLite.
class _LaporanAdminTab extends StatefulWidget {
  const _LaporanAdminTab();

  @override
  State<_LaporanAdminTab> createState() => _LaporanAdminTabState();
}

class _LaporanAdminTabState extends State<_LaporanAdminTab> {
  List<PesananModel> _semuaPesanan = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatLaporan();
  }

  Future<void> _muatLaporan() async {
    final hasil = await SupabaseService.instance.getSemuaPesanan();
    if (!mounted) return;
    setState(() {
      _semuaPesanan = hasil;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final selesai =
        _semuaPesanan.where((p) => p.status == 'Selesai').toList();
    final totalOmzet = selesai.fold(0, (sum, p) => sum + p.totalHarga);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Laporan Penjualan',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        automaticallyImplyLeading: false,
      ),
      body: _loading
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.maroon),
            )
          : RefreshIndicator(
              color: AppColors.maroon,
              onRefresh: _muatLaporan,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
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
                          'Total Pendapatan (Pesanan Selesai)',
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
                          '${selesai.length} transaksi selesai dari total ${_semuaPesanan.length} pesanan',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.9),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Riwayat Semua Transaksi',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 10),
                  ..._semuaPesanan.map(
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
                                  '${p.metodePembayaran} • ${p.status}',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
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
    );
  }
}

/// Tab Toko & Akun Admin untuk melihat info outlet dan tombol Keluar.
class _TokoAkunAdminTab extends StatelessWidget {
  final UserModel user;

  const _TokoAkunAdminTab({required this.user});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Toko & Akun Admin',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
        automaticallyImplyLeading: false,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.border),
              ),
              child: Row(
                children: [
                  const CircleAvatar(
                    radius: 26,
                    backgroundColor: AppColors.maroonSoft,
                    child: Icon(Icons.store, color: AppColors.maroon, size: 28),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          user.nama,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        Text(
                          user.email,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          user.alamat,
                          style: const TextStyle(
                            fontSize: 11,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            OutlinedButton.icon(
              onPressed: () async {
                if (SupabaseConfig.isConfigured) {
                  await SupabaseService.instance.logout();
                }
                if (!context.mounted) return;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginScreen()),
                  (route) => false,
                );
              },
              icon: const Icon(Icons.logout, color: AppColors.danger),
              label: const Text(
                'Keluar dari Akun Admin',
                style: TextStyle(
                  color: AppColors.danger,
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(double.infinity, 48),
                side: const BorderSide(color: AppColors.dangerSoft),
                backgroundColor: AppColors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
