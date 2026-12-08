import 'package:material_ui/material_ui.dart';

import '../../database/database_helper.dart';
import '../../models/menu_model.dart';
import '../../models/user_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../widgets/logo_widget.dart';
import '../../widgets/menu_card.dart';
import 'checkout_screen.dart';
import 'detail_menu_screen.dart';

/// Layar Katalog Menu Lengkap sesuai desain Figma:
/// Search bar, filter chip kategori, urutkan harga/rating, dan grid 2 kolom.
class KatalogMenuScreen extends StatefulWidget {
  final UserModel user;
  final String kategoriAwal;

  const KatalogMenuScreen({
    super.key,
    required this.user,
    this.kategoriAwal = 'Semua',
  });

  @override
  State<KatalogMenuScreen> createState() => _KatalogMenuScreenState();
}

class _KatalogMenuScreenState extends State<KatalogMenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  late String _kategoriAktif;
  String _urutan = 'Default';
  List<MenuModel> _daftarMenu = [];
  int _jumlahKeranjang = 0;
  bool _sedangMemuat = true;

  final List<String> _kategoriList = [
    'Semua',
    'Paket Ayam',
    'Mie Pedas',
    'Burger & Kebab',
    'Minuman Segar',
    'Cemilan',
  ];

  @override
  void initState() {
    super.initState();
    _kategoriAktif = widget.kategoriAwal;
    _muatMenu();
  }

  @override
  void didUpdateWidget(covariant KatalogMenuScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.kategoriAwal != widget.kategoriAwal) {
      _kategoriAktif = widget.kategoriAwal;
      _muatMenu();
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _muatMenu() async {
    final hasil = await DatabaseHelper.instance.getAllMenu(
      kategori: _kategoriAktif,
      keyword: _searchController.text,
    );
    final jumlahKeranjang =
        await DatabaseHelper.instance.getJumlahItemKeranjang(widget.user.id!);

    // Urutkan sesuai pilihan
    if (_urutan == 'Termurah') {
      hasil.sort((a, b) => a.harga.compareTo(b.harga));
    } else if (_urutan == 'Termahal') {
      hasil.sort((a, b) => b.harga.compareTo(a.harga));
    } else if (_urutan == 'Rating') {
      hasil.sort((a, b) => b.rating.compareTo(a.rating));
    }

    if (!mounted) return;
    setState(() {
      _daftarMenu = hasil;
      _jumlahKeranjang = jumlahKeranjang;
      _sedangMemuat = false;
    });
  }

  void _pilihUrutan() {
    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Urutkan Menu',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
            ),
            for (final opsi in ['Default', 'Termurah', 'Termahal', 'Rating'])
              ListTile(
                title: Text(opsi),
                trailing: _urutan == opsi
                    ? const Icon(Icons.check, color: AppColors.maroon)
                    : null,
                onTap: () {
                  Navigator.pop(context);
                  setState(() => _urutan = opsi);
                  _muatMenu();
                },
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            // Header Katalog
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                children: [
                  Row(
                    children: [
                      const LogoWidget(size: 36),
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
                              'Menu Makanan & Minuman',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Stack(
                        children: [
                          IconButton(
                            onPressed: () async {
                              await Navigator.push(
                                context,
                                AppRoutes.fadeSlide(
                                  CheckoutScreen(user: widget.user),
                                ),
                              );
                              _muatMenu();
                            },
                            icon: const Icon(Icons.shopping_cart_outlined),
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
                  const SizedBox(height: 10),

                  // Search Bar
                  TextField(
                    controller: _searchController,
                    onChanged: (_) => _muatMenu(),
                    decoration: InputDecoration(
                      hintText: 'Cari ayam geprek, mie pedas, burger...',
                      prefixIcon: const Icon(Icons.search, size: 20),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                _muatMenu();
                              },
                            )
                          : null,
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Filter Chip Kategori Horizontal
                  SizedBox(
                    height: 36,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _kategoriList.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 8),
                      itemBuilder: (context, index) {
                        final kat = _kategoriList[index];
                        final aktif = kat == _kategoriAktif;
                        return ChoiceChip(
                          label: Text(kat),
                          selected: aktif,
                          selectedColor: AppColors.maroon,
                          backgroundColor: AppColors.inputFill,
                          labelStyle: TextStyle(
                            color: aktif
                                ? AppColors.white
                                : AppColors.textPrimary,
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                          onSelected: (_) {
                            setState(() => _kategoriAktif = kat);
                            _muatMenu();
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Baris Jumlah Menu & Tombol Urutkan
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Daftar Menu (${_daftarMenu.length} pilihan lezat)',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  OutlinedButton.icon(
                    onPressed: _pilihUrutan,
                    icon: const Icon(Icons.sort, size: 16),
                    label: Text(
                      _urutan == 'Default' ? 'Urutkan' : _urutan,
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.textPrimary,
                      side: const BorderSide(color: AppColors.border),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      minimumSize: const Size(0, 32),
                    ),
                  ),
                ],
              ),
            ),

            // Grid Daftar Menu
            Expanded(
              child: _sedangMemuat
                  ? const Center(
                      child: CircularProgressIndicator(color: AppColors.maroon),
                    )
                  : _daftarMenu.isEmpty
                      ? const Center(
                          child: Text(
                            'Menu tidak ditemukan.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : GridView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                          itemCount: _daftarMenu.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            mainAxisSpacing: 12,
                            crossAxisSpacing: 12,
                            childAspectRatio: 0.70,
                          ),
                          itemBuilder: (context, index) {
                            final menu = _daftarMenu[index];
                            return MenuCard(
                              menu: menu,
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  AppRoutes.fadeSlide(
                                    DetailMenuScreen(
                                      user: widget.user,
                                      menu: menu,
                                    ),
                                  ),
                                );
                                _muatMenu();
                              },
                            );
                          },
                        ),
            ),
          ],
        ),
      ),
    );
  }
}
