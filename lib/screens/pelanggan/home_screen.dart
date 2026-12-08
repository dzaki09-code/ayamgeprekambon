import 'package:material_ui/material_ui.dart';

import '../../database/database_helper.dart';
import '../../models/menu_model.dart';
import '../../models/user_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../../widgets/logo_widget.dart';
import '../../widgets/menu_card.dart';
import 'checkout_screen.dart';
import 'detail_menu_screen.dart';

/// Layar Beranda Pelanggan sesuai desain Figma:
/// Header lokasi, search bar, banner promo maroon, 5 kategori ikon,
/// Menu Terlaris, Rekomendasi Hemat, dan info Outlet.
class HomeScreen extends StatefulWidget {
  final UserModel user;
  final Function(String kategori) onPilihKategori;
  final VoidCallback onLihatSemuaMenu;

  const HomeScreen({
    super.key,
    required this.user,
    required this.onPilihKategori,
    required this.onLihatSemuaMenu,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<MenuModel> _menuTerlaris = [];
  List<MenuModel> _rekomendasiHemat = [];
  int _jumlahKeranjang = 0;
  bool _sedangMemuat = true;

  @override
  void initState() {
    super.initState();
    _muatDataBeranda();
  }

  Future<void> _muatDataBeranda() async {
    final terlaris = await DatabaseHelper.instance.getMenuTerlaris();
    final semua = await DatabaseHelper.instance.getAllMenu();
    final jumlahKeranjang =
        await DatabaseHelper.instance.getJumlahItemKeranjang(widget.user.id!);

    if (!mounted) return;
    setState(() {
      _menuTerlaris = terlaris.take(4).toList();
      _rekomendasiHemat =
          semua.where((m) => m.harga <= 15000 && m.tersedia).take(4).toList();
      _jumlahKeranjang = jumlahKeranjang;
      _sedangMemuat = false;
    });
  }

  Future<void> _bukaDetailMenu(MenuModel menu) async {
    await Navigator.push(
      context,
      AppRoutes.fadeSlide(DetailMenuScreen(user: widget.user, menu: menu)),
    );
    _muatDataBeranda();
  }

  Future<void> _bukaKeranjang() async {
    await Navigator.push(
      context,
      AppRoutes.fadeSlide(CheckoutScreen(user: widget.user)),
    );
    _muatDataBeranda();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.maroon,
          onRefresh: _muatDataBeranda,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. Header Atas (Logo, Nama Toko, Jam Buka, Keranjang, Alamat)
                _buildHeader(),

                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),

                      // 2. Search Bar (ketuk untuk menuju Katalog Menu)
                      GestureDetector(
                        onTap: widget.onLihatSemuaMenu,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: const Row(
                            children: [
                              Icon(
                                Icons.search,
                                color: AppColors.textMuted,
                                size: 20,
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Cari ayam geprek, mie pedas, es teh...',
                                style: TextStyle(
                                  color: AppColors.textMuted,
                                  fontSize: 13,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),

                      // 3. Banner Promo Maroon
                      _buildBannerPromo(),
                      const SizedBox(height: 20),

                      // 4. Kategori Menu (5 Ikon)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Kategori Menu',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          GestureDetector(
                            onTap: widget.onLihatSemuaMenu,
                            child: const Text(
                              'Pilihan Terlengkap',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.maroon,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildKategoriRow(),
                      const SizedBox(height: 22),

                      // 5. Menu Terlaris
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Menu Terlaris',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.textPrimary,
                                ),
                              ),
                              Text(
                                'Paling sering dipesan hari ini',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                          GestureDetector(
                            onTap: widget.onLihatSemuaMenu,
                            child: const Text(
                              'Lihat Semua',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.maroon,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      if (_sedangMemuat)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.all(24),
                            child: CircularProgressIndicator(
                              color: AppColors.maroon,
                            ),
                          ),
                        )
                      else
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: _menuTerlaris.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.70,
                          ),
                          itemBuilder: (context, index) {
                            final menu = _menuTerlaris[index];
                            return MenuCard(
                              menu: menu,
                              onTap: () => _bukaDetailMenu(menu),
                            );
                          },
                        ),

                      const SizedBox(height: 22),

                      // 6. Rekomendasi Hemat & Cemilan
                      const Text(
                        'Rekomendasi Hemat & Cemilan',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const Text(
                        'Pelengkap pas untuk santapan Anda',
                        style: TextStyle(
                          fontSize: 11,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _rekomendasiHemat.length,
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 2.15,
                        ),
                        itemBuilder: (context, index) {
                          final item = _rekomendasiHemat[index];
                          return _buildHematCard(item);
                        },
                      ),
                      const SizedBox(height: 22),

                      // 7. Kartu Tentang Ayam Geprek Ambon
                      _buildTentangCard(),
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

  Widget _buildHeader() {
    return Container(
      color: AppColors.white,
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
      child: Column(
        children: [
          Row(
            children: [
              const LogoWidget(size: 38),
              const SizedBox(width: 10),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Ayam Geprek Ambon',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '• Buka • 10:00 - 21:00',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppColors.success,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
              // Tombol Keranjang dengan badge jumlah item
              Stack(
                children: [
                  IconButton(
                    onPressed: _bukaKeranjang,
                    icon: const Icon(
                      Icons.shopping_cart_outlined,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  if (_jumlahKeranjang > 0)
                    Positioned(
                      right: 6,
                      top: 6,
                      child: Container(
                        padding: const EdgeInsets.all(4),
                        decoration: const BoxDecoration(
                          color: AppColors.maroon,
                          shape: BoxShape.circle,
                        ),
                        child: Text(
                          '$_jumlahKeranjang',
                          style: const TextStyle(
                            color: AppColors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
            decoration: BoxDecoration(
              color: AppColors.inputFill,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.location_on,
                  size: 16,
                  color: AppColors.maroon,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Kirim ke: ${widget.user.alamat}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textPrimary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBannerPromo() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [AppColors.maroon, AppColors.maroonDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.gold,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Text(
              'Promo Pedas Hemat',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Paket Geprek Nampol\nLevel 1–5',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 20,
              fontWeight: FontWeight.w800,
              height: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Ayam krispi renyah sambal rawit segar + Es Teh Jumbo cuma Rp 20.000!',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.9),
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 14),
          ElevatedButton(
            onPressed: widget.onLihatSemuaMenu,
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.gold,
              foregroundColor: AppColors.textPrimary,
              minimumSize: const Size(150, 38),
              padding: const EdgeInsets.symmetric(horizontal: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Pesan Sekarang',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800),
                ),
                SizedBox(width: 6),
                Icon(Icons.arrow_forward, size: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKategoriRow() {
    final List<Map<String, dynamic>> kategoriList = [
      {'nama': 'Paket Ayam', 'ikon': Icons.restaurant},
      {'nama': 'Mie Pedas', 'ikon': Icons.ramen_dining},
      {'nama': 'Burger & Kebab', 'ikon': Icons.lunch_dining},
      {'nama': 'Minuman Segar', 'ikon': Icons.local_drink},
      {'nama': 'Cemilan', 'ikon': Icons.bakery_dining},
    ];

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: kategoriList.map((kat) {
        final bool isFirst = kat['nama'] == 'Paket Ayam';
        return GestureDetector(
          onTap: () => widget.onPilihKategori(kat['nama'] as String),
          child: SizedBox(
            width: 64,
            child: Column(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    color: isFirst ? AppColors.maroon : AppColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: isFirst ? AppColors.maroon : AppColors.border,
                    ),
                  ),
                  child: Icon(
                    kat['ikon'] as IconData,
                    color: isFirst ? AppColors.white : AppColors.maroon,
                    size: 24,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  kat['nama'] as String,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHematCard(MenuModel item) {
    return GestureDetector(
      onTap: () => _bukaDetailMenu(item),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.border),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    item.namaMenu,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    formatRupiah(item.harga),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      color: AppColors.maroon,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.maroonSoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.add,
                size: 18,
                color: AppColors.maroon,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTentangCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.maroonSoft,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.maroon.withValues(alpha: 0.15)),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              LogoWidget(size: 36),
              SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Tentang Ayam Geprek Ambon',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    'Cabang Sudirman',
                    style: TextStyle(
                      fontSize: 11,
                      color: AppColors.maroon,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 10),
          Text(
            'Menyajikan hidangan ayam geprek, penyet, dan mie pedas dengan rempah pilihan dan cabai rawit asli segar setiap hari.',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              height: 1.4,
            ),
          ),
          SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _InfoBadge(icon: Icons.verified, label: 'Halal 100%'),
              _InfoBadge(icon: Icons.delivery_dining, label: 'Siap Kirim'),
              _InfoBadge(icon: Icons.access_time_filled, label: 'Buka Tiap Hari'),
            ],
          ),
        ],
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final IconData icon;
  final String label;

  const _InfoBadge({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 15, color: AppColors.maroon),
        const SizedBox(width: 4),
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w700,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}
