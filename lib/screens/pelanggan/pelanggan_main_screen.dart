import 'package:material_ui/material_ui.dart';

import '../../models/user_model.dart';
import '../../utils/app_colors.dart';
import 'home_screen.dart';
import 'katalog_menu_screen.dart';
import 'profil_screen.dart';
import 'riwayat_pesanan_screen.dart';

/// Wadah navigasi utama untuk Pelanggan dengan 4 tab Bottom Navigation:
/// Beranda, Menu, Pesanan, Akun.
class PelangganMainScreen extends StatefulWidget {
  final UserModel user;

  const PelangganMainScreen({super.key, required this.user});

  @override
  State<PelangganMainScreen> createState() => _PelangganMainScreenState();
}

class _PelangganMainScreenState extends State<PelangganMainScreen> {
  int _tabIndex = 0;
  String _kategoriDipilih = 'Semua';

  void _bukaTabMenuDenganKategori(String kategori) {
    setState(() {
      _kategoriDipilih = kategori;
      _tabIndex = 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> halaman = [
      HomeScreen(
        user: widget.user,
        onPilihKategori: _bukaTabMenuDenganKategori,
        onLihatSemuaMenu: () => _bukaTabMenuDenganKategori('Semua'),
      ),
      KatalogMenuScreen(
        user: widget.user,
        kategoriAwal: _kategoriDipilih,
      ),
      RiwayatPesananScreen(user: widget.user),
      ProfilScreen(
        user: widget.user,
        onBukaRiwayat: () => setState(() => _tabIndex = 2),
      ),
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
        onTap: (index) {
          setState(() {
            _tabIndex = index;
            if (index == 1 && _kategoriDipilih.isEmpty) {
              _kategoriDipilih = 'Semua';
            }
          });
        },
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
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.restaurant_menu_outlined),
            activeIcon: Icon(Icons.restaurant_menu_rounded),
            label: 'Menu',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.receipt_long_outlined),
            activeIcon: Icon(Icons.receipt_long_rounded),
            label: 'Pesanan',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.person_outline),
            activeIcon: Icon(Icons.person_rounded),
            label: 'Akun',
          ),
        ],
      ),
    );
  }
}
