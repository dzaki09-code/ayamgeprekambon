import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../config/store_config.dart';
import '../../models/cart_item_model.dart';
import '../../models/menu_model.dart';
import '../../models/pesanan_model.dart';
import '../../models/store_settings_model.dart';
import '../../models/user_model.dart';
import '../../services/supabase_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../../widgets/logo_widget.dart';
import '../../widgets/menu_image_widget.dart';
import '../login_screen.dart';
import 'pelanggan_dashboard_screen.dart';
import 'widgets/auth_pelanggan_sheet.dart';
import 'widgets/cart_sheet.dart';
import 'widgets/checkout_sheet.dart';
import 'widgets/menu_detail_sheet.dart';
import 'widgets/riwayat_delivery_sheet.dart';

/// Halaman utama Pelanggan Ayam Geprek Ambon (Dine-In, Take Away, Delivery).
class PelangganHomeScreen extends StatefulWidget {
  const PelangganHomeScreen({super.key});

  @override
  State<PelangganHomeScreen> createState() => _PelangganHomeScreenState();
}

class _PelangganHomeScreenState extends State<PelangganHomeScreen> {
  List<MenuModel> _menus = [];
  bool _loadingMenu = true;
  String _kategoriAktif = 'Semua';
  String _keyword = '';
  String _selectedTipe = 'Dine-In';
  StoreSettingsModel _storeSettings = const StoreSettingsModel();

  bool get _tokoBuka => _storeSettings.isOpen;

  final List<CartItemModel> _cart = [];
  UserModel? _customerUser;

  StreamSubscription<List<MenuModel>>? _menuSub;
  StreamSubscription<StoreSettingsModel>? _tokoSub;
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _initData();
  }

  Future<void> _initData() async {
    await Future.wait([
      _fetchMenus(),
      _loadCustomerProfile(),
      _loadStatusToko(),
    ]);

    _menuSub = SupabaseService.instance.streamMenu().listen((list) {
      if (mounted) {
        setState(() {
          _menus = list;
          _loadingMenu = false;
        });
      }
    });

    _tokoSub = SupabaseService.instance.streamStoreSettings().listen((
      settings,
    ) {
      if (mounted) {
        setState(() => _storeSettings = settings);
      }
    });
  }

  Future<void> _loadStatusToko() async {
    try {
      final settings = await SupabaseService.instance.getStoreSettings();
      if (mounted) setState(() => _storeSettings = settings);
    } catch (_) {}
  }

  Future<void> _fetchMenus() async {
    try {
      final list = await SupabaseService.instance.getAllMenu();
      if (!mounted) return;
      setState(() {
        _menus = list;
        _loadingMenu = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingMenu = false);
    }
  }

  Future<void> _loadCustomerProfile() async {
    final profile = await SupabaseService.instance.getCurrentCustomerProfile();
    if (mounted) {
      setState(() => _customerUser = profile);
    }
  }

  @override
  void dispose() {
    _menuSub?.cancel();
    _tokoSub?.cancel();
    _searchController.dispose();
    super.dispose();
  }

  List<String> get _kategoriList {
    final set = <String>{};
    for (final m in _menus) {
      if (m.kategori.isNotEmpty) set.add(m.kategori);
    }
    return ['Semua', ...set];
  }

  List<MenuModel> get _filteredMenus {
    final q = _keyword.trim().toLowerCase();
    return _menus.where((m) {
      final matchKat =
          _kategoriAktif == 'Semua' || m.kategori == _kategoriAktif;
      final matchKey = q.isEmpty || m.namaMenu.toLowerCase().contains(q);
      return matchKat && matchKey;
    }).toList();
  }

  int get _totalCartQty => _cart.fold<int>(0, (s, i) => s + i.jumlah);
  int get _totalCartPrice => _cart.fold<int>(0, (s, i) => s + i.subtotal);

  void _addToCart(CartItemModel newItem) {
    setState(() {
      final idx = _cart.indexWhere((i) => i.cartKey == newItem.cartKey);
      if (idx != -1) {
        final existing = _cart[idx];
        _cart[idx] = existing.copyWith(
          jumlah: existing.jumlah + newItem.jumlah,
        );
      } else {
        _cart.add(newItem);
      }
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${newItem.namaMenu} ditambahkan ke keranjang'),
        duration: const Duration(seconds: 2),
        backgroundColor: AppColors.maroon,
      ),
    );
  }

  void _updateCartQty(String cartKey, int newQty) {
    setState(() {
      if (newQty <= 0) {
        _cart.removeWhere((i) => i.cartKey == cartKey);
      } else {
        final idx = _cart.indexWhere((i) => i.cartKey == cartKey);
        if (idx != -1) {
          _cart[idx] = _cart[idx].copyWith(jumlah: newQty);
        }
      }
    });
  }

  void _removeFromCart(String cartKey) {
    setState(() {
      _cart.removeWhere((i) => i.cartKey == cartKey);
    });
  }

  Future<UserModel?> _openAuthSheet() async {
    UserModel? result;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AuthPelangganSheet(
        onSuccess: (user) {
          result = user;
          setState(() => _customerUser = user);
        },
      ),
    );
    return result;
  }

  void _openMenuDetail(MenuModel menu) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => MenuDetailSheet(menu: menu, onAddToCart: _addToCart),
    );
  }

  void _openCart() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => StatefulBuilder(
        builder: (_, _) => CartSheet(
          items: _cart,
          onUpdateQty: (key, qty) {
            _updateCartQty(key, qty);
            if (_cart.isEmpty) {
              Navigator.pop(sheetCtx);
            } else {
              (sheetCtx as Element).markNeedsBuild();
            }
          },
          onRemove: (key) {
            _removeFromCart(key);
            if (_cart.isEmpty) {
              Navigator.pop(sheetCtx);
            } else {
              (sheetCtx as Element).markNeedsBuild();
            }
          },
          onCheckout: () {
            Navigator.pop(sheetCtx);
            if (!_tokoBuka) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Toko sedang tutup. Pemesanan belum tersedia.'),
                  backgroundColor: AppColors.danger,
                ),
              );
              return;
            }
            _openCheckout();
          },
        ),
      ),
    );
  }

  void _openRiwayatDelivery() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RiwayatDeliverySheet(
        customerUser: _customerUser,
        onRequestLogin: _openAuthSheet,
      ),
    );
  }

  void _openCheckout() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetCtx) => CheckoutSheet(
        items: List<CartItemModel>.from(_cart),
        initialTipe: _selectedTipe,
        storeSettings: _storeSettings,
        customerUser: _customerUser,
        onRequestLogin: _openAuthSheet,
        onOrderSuccess: (PesananModel pesanan) {
          Navigator.pop(sheetCtx);
          setState(() {
            _cart.clear();
          });
          _tampilkanPesananBerhasil(pesanan);
        },
      ),
    );
  }

  void _tampilkanPesananBerhasil(PesananModel pesanan) {
    showDialog<void>(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: const BoxDecoration(
                color: AppColors.successSoft,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_circle_rounded,
                color: AppColors.success,
                size: 22,
              ),
            ),
            const SizedBox(width: 10),
            const Expanded(
              child: Text(
                'Pesanan Terkirim!',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kode Pesanan: ${pesanan.kodePesanan}',
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: AppColors.maroon,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Atas nama ${pesanan.namaPemesan} (${pesanan.metodePengambilan}) • Total ${formatRupiah(pesanan.totalHarga)}.',
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 6),
            const Text(
              'Pesanan Anda sedang diteruskan ke dapur.',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Selesai'),
          ),
        ],
      ),
    );
  }

  Future<void> _logoutPelanggan() async {
    await SupabaseService.instance.logoutPelanggan();
    if (!mounted) return;
    setState(() => _customerUser = null);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Berhasil keluar dari akun pelanggan')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final maxW = constraints.maxWidth;
                  final cols = maxW >= 1040 ? 3 : 2;
                  final contentW = maxW > 1160 ? 1160.0 : maxW;
                  final cardW = (contentW - 32 - (10 * (cols - 1))) / cols;

                  return RefreshIndicator(
                    color: AppColors.maroon,
                    onRefresh: _fetchMenus,
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1160),
                        child: ListView(
                          padding: EdgeInsets.fromLTRB(
                            16,
                            12,
                            16,
                            _cart.isNotEmpty ? 96 : 24,
                          ),
                          children: [
                            if (!_tokoBuka)
                              Container(
                                margin: const EdgeInsets.only(bottom: 12),
                                padding: const EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: AppColors.dangerSoft,
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(
                                    color: AppColors.danger.withValues(
                                      alpha: 0.35,
                                    ),
                                  ),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.storefront_outlined,
                                      color: AppColors.danger,
                                    ),
                                    SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            'Toko Sedang Tutup',
                                            style: TextStyle(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w800,
                                              color: AppColors.danger,
                                            ),
                                          ),
                                          SizedBox(height: 2),
                                          Text(
                                            'Pemesanan sementara dinonaktifkan sampai toko buka kembali.',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: AppColors.textPrimary,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            _buildServiceSelector(),
                            const SizedBox(height: 14),
                            _buildSearchBar(),
                            const SizedBox(height: 12),
                            _buildCategoryChips(),
                            const SizedBox(height: 16),
                            if (_loadingMenu)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 48),
                                child: Center(
                                  child: CircularProgressIndicator(
                                    color: AppColors.maroon,
                                  ),
                                ),
                              )
                            else if (_filteredMenus.isEmpty)
                              const Padding(
                                padding: EdgeInsets.symmetric(vertical: 48),
                                child: Center(
                                  child: Text(
                                    'Menu tidak ditemukan.',
                                    style: TextStyle(
                                      color: AppColors.textSecondary,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                              )
                            else
                              Wrap(
                                spacing: 10,
                                runSpacing: 10,
                                children: _filteredMenus
                                    .map(
                                      (m) => SizedBox(
                                        width: cardW,
                                        child: _buildMenuCard(m),
                                      ),
                                    )
                                    .toList(),
                              ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _cart.isEmpty ? null : _buildFloatingCartBar(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: const BoxDecoration(
        color: AppColors.white,
        border: Border(bottom: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        children: [
          const LogoWidget(size: 40),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  StoreConfig.namaToko,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  _storeSettings.catatanToko,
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
          if (_customerUser == null)
            TextButton.icon(
              onPressed: _openAuthSheet,
              icon: const Icon(Icons.person_outline_rounded, size: 18),
              label: const Text(
                'Masuk',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
              ),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.maroon,
                padding: const EdgeInsets.symmetric(horizontal: 8),
              ),
            )
          else
            PopupMenuButton<String>(
              onSelected: (val) {
                if (val == 'dashboard') {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PelangganDashboardScreen(
                        user: _customerUser!,
                        onLogout: _logoutPelanggan,
                      ),
                    ),
                  );
                } else if (val == 'logout') {
                  _logoutPelanggan();
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  enabled: false,
                  child: Text(
                    _customerUser!.nama,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                const PopupMenuItem(
                  value: 'dashboard',
                  child: Text('Dashboard Saya'),
                ),
                const PopupMenuItem(
                  value: 'logout',
                  child: Text('Keluar Akun'),
                ),
              ],
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: AppColors.maroonSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.verified_user_rounded,
                      size: 14,
                      color: AppColors.maroon,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _customerUser!.nama.split(' ').first,
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.maroon,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          if (_customerUser == null)
            IconButton(
              onPressed: () {
                Navigator.push(
                  context,
                  AppRoutes.fadeSlide(const LoginScreen()),
                );
              },
              icon: const Icon(
                Icons.admin_panel_settings_outlined,
                color: AppColors.textSecondary,
              ),
              tooltip: 'Masuk Admin Toko',
            ),
        ],
      ),
    );
  }

  Widget _buildServiceSelector() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.maroon, AppColors.maroonDark],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mau makan di mana hari ini?',
            style: TextStyle(
              color: AppColors.white,
              fontSize: 15,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            _selectedTipe == 'Delivery'
                ? 'Khusus area sekitar toko (wajib masuk akun saat checkout)'
                : 'Dine-In & Take Away bisa langsung pesan tanpa login',
            style: TextStyle(
              color: AppColors.white.withValues(alpha: 0.85),
              fontSize: 11,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _modeButton('Dine-In', Icons.restaurant_rounded),
              const SizedBox(width: 8),
              _modeButton('Take Away', Icons.shopping_bag_rounded),
              const SizedBox(width: 8),
              _modeButton('Delivery', Icons.delivery_dining_rounded),
            ],
          ),
          if (_selectedTipe == 'Delivery') ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: _openRiwayatDelivery,
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.history_rounded,
                      size: 16,
                      color: AppColors.white,
                    ),
                    SizedBox(width: 6),
                    Text(
                      'Lihat Riwayat Pesanan Delivery',
                      style: TextStyle(
                        color: AppColors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _modeButton(String label, IconData icon) {
    final active = _selectedTipe == label;
    return Expanded(
      child: InkWell(
        onTap: () => setState(() => _selectedTipe = label),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active
                ? AppColors.white
                : AppColors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: active ? AppColors.maroon : AppColors.white,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? AppColors.maroon : AppColors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: _searchController,
      onChanged: (v) => setState(() => _keyword = v),
      decoration: InputDecoration(
        hintText: 'Cari ayam geprek, minuman, atau tambahan...',
        prefixIcon: const Icon(Icons.search_rounded),
        suffixIcon: _keyword.isNotEmpty
            ? IconButton(
                onPressed: () {
                  _searchController.clear();
                  setState(() => _keyword = '');
                },
                icon: const Icon(Icons.close, size: 18),
              )
            : null,
        fillColor: AppColors.white,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
      ),
    );
  }

  Widget _buildCategoryChips() {
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _kategoriList.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          final kat = _kategoriList[idx];
          final active = _kategoriAktif == kat;
          return ChoiceChip(
            label: Text(kat),
            selected: active,
            onSelected: (_) => setState(() => _kategoriAktif = kat),
            selectedColor: AppColors.maroon,
            backgroundColor: AppColors.white,
            side: BorderSide(
              color: active ? AppColors.maroon : AppColors.border,
            ),
            labelStyle: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: active ? AppColors.white : AppColors.textSecondary,
            ),
          );
        },
      ),
    );
  }

  Widget _buildMenuCard(MenuModel menu) {
    final habis = !menu.tersedia;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Foto Menu di bagian atas kartu
          Stack(
            children: [
              Container(
                width: double.infinity,
                height: 112,
                color: AppColors.maroonSoft,
                child: MenuImageWidget(
                  imageUrl: menu.gambarUrl,
                  width: double.infinity,
                  height: 112,
                  placeholderIconSize: 34,
                ),
              ),
              if (menu.isTerlaris)
                Positioned(
                  top: 8,
                  left: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.gold,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      'Terlaris',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        color: AppColors.maroonDark,
                      ),
                    ),
                  ),
                ),
              if (habis)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(alpha: 0.45),
                    alignment: Alignment.center,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.danger,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Text(
                        'Menu Sudah Habis',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                          color: AppColors.white,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),

          // Detail Menu
          Padding(
            padding: const EdgeInsets.all(10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 36,
                  child: Text(
                    menu.namaMenu,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      height: 1.25,
                    ),
                  ),
                ),
                if (habis) ...[
                  const SizedBox(height: 2),
                  const Text(
                    'Tidak tersedia saat ini',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: AppColors.danger,
                    ),
                  ),
                ],
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            formatRupiah(menu.harga),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.maroon,
                            ),
                          ),
                          if (menu.hargaCoret != null &&
                              menu.hargaCoret! > menu.harga)
                            Text(
                              formatRupiah(menu.hargaCoret!),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 4),
                    InkWell(
                      onTap: (habis || !_tokoBuka)
                          ? null
                          : () => _openMenuDetail(menu),
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 7,
                        ),
                        decoration: BoxDecoration(
                          color: (habis || !_tokoBuka)
                              ? AppColors.border
                              : AppColors.maroon,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          !_tokoBuka ? 'Tutup' : (habis ? 'Habis' : '+ Pesan'),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: (habis || !_tokoBuka)
                                ? AppColors.textSecondary
                                : AppColors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFloatingCartBar() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: InkWell(
          onTap: _openCart,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: AppColors.maroon,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.shopping_bag_rounded,
                  color: AppColors.white,
                  size: 20,
                ),
                const SizedBox(width: 10),
                Text(
                  '$_totalCartQty Item di Keranjang',
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 13,
                  ),
                ),
                const Spacer(),
                Text(
                  formatRupiah(_totalCartPrice),
                  style: const TextStyle(
                    color: AppColors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 15,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(
                  Icons.chevron_right_rounded,
                  color: AppColors.white,
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
