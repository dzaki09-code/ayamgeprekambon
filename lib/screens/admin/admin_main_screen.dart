import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/supabase_config.dart';
import '../../models/pesanan_model.dart';
import '../../models/user_model.dart';
import '../../services/supabase_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import 'dashboard/dashboard_admin_screen.dart';
import 'kelola_menu/kelola_menu_screen.dart';
import 'laporan/laporan_admin_screen.dart';
import 'toko_akun/toko_akun_admin_screen.dart';

/// Wadah navigasi utama untuk Admin/Penjual dengan 4 tab per fitur:
/// Pesanan (Dashboard), Kelola Menu, Laporan, dan Toko & Akun.
class AdminMainScreen extends StatefulWidget {
  final UserModel user;

  const AdminMainScreen({super.key, required this.user});

  @override
  State<AdminMainScreen> createState() => _AdminMainScreenState();
}

class _AdminMainScreenState extends State<AdminMainScreen> {
  int _tabIndex = 0;
  int _menungguCount = 0;
  final Set<int> _knownOrderIds = {};
  bool _initialOrdersLoaded = false;
  bool _popupTerbuka = false;
  StreamSubscription<List<PesananModel>>? _pesananSub;

  @override
  void initState() {
    super.initState();
    _initOrderWatcher();
  }

  Future<void> _initOrderWatcher() async {
    try {
      final initial = await SupabaseService.instance.getSemuaPesanan();
      if (!mounted) return;
      for (final p in initial) {
        if (p.id != null) _knownOrderIds.add(p.id!);
      }
      setState(() {
        _initialOrdersLoaded = true;
        _menungguCount = initial.where((p) => p.status == 'Menunggu').length;
      });
    } catch (_) {
      _initialOrdersLoaded = true;
    }

    if (SupabaseConfig.useMockData || SupabaseConfig.isConfigured) {
      _pesananSub =
          SupabaseService.instance.streamPesanan().listen(_onPesananUpdate);
    }
  }

  void _onPesananUpdate(List<PesananModel> list) {
    if (!mounted) return;
    final menungguList = list.where((p) => p.status == 'Menunggu').toList();

    setState(() {
      _menungguCount = menungguList.length;
    });

    if (!_initialOrdersLoaded) {
      for (final p in list) {
        if (p.id != null) _knownOrderIds.add(p.id!);
      }
      _initialOrdersLoaded = true;
      return;
    }

    PesananModel? pesananBaru;
    for (final p in menungguList) {
      if (p.id != null && !_knownOrderIds.contains(p.id!)) {
        pesananBaru = p;
        break;
      }
    }

    for (final p in list) {
      if (p.id != null) _knownOrderIds.add(p.id!);
    }

    if (pesananBaru != null) {
      _triggerNotifikasiPesananBaru(pesananBaru);
    }
  }

  Future<void> _triggerNotifikasiPesananBaru(PesananModel pesanan) async {
    await SystemSound.play(SystemSoundType.alert);
    await HapticFeedback.heavyImpact();

    if (!mounted || _popupTerbuka) return;
    _popupTerbuka = true;

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.maroonSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_active_rounded,
                color: AppColors.maroon,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Pesanan Baru Masuk!',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${pesanan.kodePesanan} • ${pesanan.namaPemesan}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 14,
                color: AppColors.maroon,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              pesanan.nomorMeja != null
                  ? 'Layanan: ${pesanan.metodePengambilan} (Meja ${pesanan.nomorMeja})'
                  : 'Layanan: ${pesanan.metodePengambilan}',
              style: const TextStyle(fontSize: 13),
            ),
            Text(
              'Pembayaran: ${pesanan.metodePembayaran}',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 6),
            Text(
              'Total: ${formatRupiah(pesanan.totalHarga)}',
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Nanti'),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(dialogCtx);
              setState(() => _tabIndex = 0);
            },
            style: ElevatedButton.styleFrom(minimumSize: const Size(110, 40)),
            child: const Text('Lihat Pesanan'),
          ),
        ],
      ),
    );

    _popupTerbuka = false;
  }

  @override
  void dispose() {
    _pesananSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> halaman = [
      DashboardAdminScreen(
        user: widget.user,
        onBukaKelolaMenu: () => setState(() => _tabIndex = 1),
      ),
      const KelolaMenuScreen(),
      const LaporanAdminScreen(),
      TokoAkunAdminScreen(user: widget.user),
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
        items: [
          BottomNavigationBarItem(
            icon: _PesananBadgeIcon(
              icon: Icons.receipt_long_outlined,
              count: _menungguCount,
            ),
            activeIcon: _PesananBadgeIcon(
              icon: Icons.receipt_long,
              count: _menungguCount,
            ),
            label: 'Pesanan',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu_outlined),
            activeIcon: Icon(Icons.restaurant_menu),
            label: 'Kelola Menu',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            activeIcon: Icon(Icons.bar_chart),
            label: 'Laporan',
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.storefront_outlined),
            activeIcon: Icon(Icons.storefront),
            label: 'Toko & Akun',
          ),
        ],
      ),
    );
  }
}

class _PesananBadgeIcon extends StatelessWidget {
  final IconData icon;
  final int count;

  const _PesananBadgeIcon({required this.icon, required this.count});

  @override
  Widget build(BuildContext context) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Icon(icon),
        if (count > 0)
          Positioned(
            right: -8,
            top: -4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count > 99 ? '99+' : '$count',
                style: const TextStyle(
                  color: AppColors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
