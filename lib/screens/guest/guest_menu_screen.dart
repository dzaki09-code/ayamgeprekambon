import 'package:material_ui/material_ui.dart';

import '../../services/supabase_service.dart';
import '../../models/menu_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/app_routes.dart';
import '../../utils/formatters.dart';
import '../login_screen.dart';

/// Layar Menu untuk Tamu (Guest Mode) tanpa perlu login.
/// Tamu dapat melihat daftar menu, mencari, memfilter kategori,
/// menambahkan ke keranjang, dan membuat pesanan cepat.
class GuestMenuScreen extends StatefulWidget {
  const GuestMenuScreen({super.key});

  @override
  State<GuestMenuScreen> createState() => _GuestMenuScreenState();
}

class _GuestMenuScreenState extends State<GuestMenuScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<MenuModel> _semuaMenu = [];
  bool _sedangMemuat = true;
  String _kategoriDipilih = 'Semua';
  String _kataKunci = '';

  /// Keranjang sementara tamu: key = menu.id (atau index), value = jumlah porsi
  final Map<int, int> _keranjang = {};

  @override
  void initState() {
    super.initState();
    _muatMenu();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _muatMenu() async {
    setState(() => _sedangMemuat = true);
    try {
      final daftar = await SupabaseService.instance.getAllMenu();
      if (!mounted) return;
      setState(() {
        _semuaMenu = daftar;
        _sedangMemuat = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _sedangMemuat = false);
    }
  }

  List<String> get _daftarKategori {
    final setKategori = <String>{'Semua'};
    for (final m in _semuaMenu) {
      if (m.kategori.trim().isNotEmpty) {
        setKategori.add(m.kategori.trim());
      }
    }
    return setKategori.toList();
  }

  List<MenuModel> get _menuTersaring {
    return _semuaMenu.where((m) {
      final cocokKategori =
          _kategoriDipilih == 'Semua' || m.kategori == _kategoriDipilih;
      final cocokCari = _kataKunci.isEmpty ||
          m.namaMenu.toLowerCase().contains(_kataKunci.toLowerCase()) ||
          m.deskripsi.toLowerCase().contains(_kataKunci.toLowerCase());
      return cocokKategori && cocokCari;
    }).toList();
  }

  int _getJumlah(MenuModel menu) {
    final key = menu.id ?? menu.namaMenu.hashCode;
    return _keranjang[key] ?? 0;
  }

  void _ubahJumlah(MenuModel menu, int delta) {
    final key = menu.id ?? menu.namaMenu.hashCode;
    setState(() {
      final baru = (_keranjang[key] ?? 0) + delta;
      if (baru <= 0) {
        _keranjang.remove(key);
      } else {
        _keranjang[key] = baru;
      }
    });
  }

  int get _totalItem {
    return _keranjang.values.fold(0, (sum, qty) => sum + qty);
  }

  int get _totalHarga {
    int total = 0;
    for (final menu in _semuaMenu) {
      final key = menu.id ?? menu.namaMenu.hashCode;
      final qty = _keranjang[key] ?? 0;
      if (qty > 0) {
        total += menu.harga * qty;
      }
    }
    return total;
  }

  void _kembaliKeLogin() {
    Navigator.pushReplacement(
      context,
      AppRoutes.fadeSlide(const LoginScreen()),
    );
  }

  void _tampilkanDialogPesan() {
    final namaController = TextEditingController();
    final hpController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
          ),
          child: Form(
            key: formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Pesanan Tamu',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(ctx),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  'Total $_totalItem item • ${formatRupiah(_totalHarga)}',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.maroon,
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: namaController,
                  decoration: const InputDecoration(
                    labelText: 'Nama Pemesan',
                    hintText: 'Masukkan nama Anda',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Nama wajib diisi'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: hpController,
                  keyboardType: TextInputType.phone,
                  decoration: const InputDecoration(
                    labelText: 'No. HP / WhatsApp',
                    hintText: 'Contoh: 081234567890',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'No. HP wajib diisi'
                      : null,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      Navigator.pop(ctx);
                      setState(() => _keranjang.clear());
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Pesanan atas nama ${namaController.text.trim()} berhasil dicatat!',
                          ),
                          backgroundColor: AppColors.success,
                        ),
                      );
                    },
                    child: const Text('Konfirmasi Pesanan'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final menus = _menuTersaring;

    return Scaffold(
      backgroundColor: const Color(0xFFFBFBF8),
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        titleSpacing: 16,
        title: Row(
          children: [
            const Text(
              'Geprek ',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const Text(
              'Ambon.',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w800,
                color: AppColors.maroon,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.maroonSoft,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Tamu',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.maroon,
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: _kembaliKeLogin,
            icon: const Icon(Icons.login, size: 18, color: AppColors.maroon),
            label: const Text(
              'Masuk Admin',
              style: TextStyle(
                color: AppColors.maroon,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // Kolom Pencarian
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (val) => setState(() => _kataKunci = val),
              decoration: InputDecoration(
                hintText: 'Cari ayam geprek, paket, atau minuman...',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: _kataKunci.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear, size: 18),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _kataKunci = '');
                        },
                      )
                    : null,
                filled: true,
                fillColor: AppColors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
              ),
            ),
          ),

          // Filter Kategori
          SizedBox(
            height: 42,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _daftarKategori.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final kat = _daftarKategori[index];
                final aktif = kat == _kategoriDipilih;
                return ChoiceChip(
                  label: Text(kat),
                  selected: aktif,
                  onSelected: (_) => setState(() => _kategoriDipilih = kat),
                  selectedColor: AppColors.maroon,
                  backgroundColor: AppColors.white,
                  labelStyle: TextStyle(
                    color: aktif ? AppColors.white : AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12.5,
                  ),
                  side: BorderSide(
                    color: aktif ? AppColors.maroon : AppColors.border,
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),

          // Daftar Menu
          Expanded(
            child: _sedangMemuat
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.maroon),
                  )
                : menus.isEmpty
                    ? const Center(
                        child: Text(
                          'Menu tidak ditemukan.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                        itemCount: menus.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final menu = menus[index];
                          final qty = _getJumlah(menu);
                          return Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 64,
                                  height: 64,
                                  decoration: BoxDecoration(
                                    color: AppColors.maroonSoft,
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: const Icon(
                                    Icons.fastfood_rounded,
                                    color: AppColors.maroon,
                                    size: 30,
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        menu.namaMenu,
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.textPrimary,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        menu.deskripsi,
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      const SizedBox(height: 6),
                                      Text(
                                        formatRupiah(menu.harga),
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                          color: AppColors.maroon,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 8),
                                if (!menu.tersedia)
                                  const Text(
                                    'Habis',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.danger,
                                    ),
                                  )
                                else if (qty == 0)
                                  IconButton.filled(
                                    onPressed: () => _ubahJumlah(menu, 1),
                                    style: IconButton.styleFrom(
                                      backgroundColor: AppColors.maroon,
                                      foregroundColor: AppColors.white,
                                    ),
                                    icon: const Icon(Icons.add, size: 20),
                                  )
                                else
                                  Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      IconButton(
                                        onPressed: () => _ubahJumlah(menu, -1),
                                        icon: const Icon(
                                          Icons.remove_circle_outline,
                                          color: AppColors.maroon,
                                        ),
                                      ),
                                      Text(
                                        '$qty',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 14,
                                        ),
                                      ),
                                      IconButton(
                                        onPressed: () => _ubahJumlah(menu, 1),
                                        icon: const Icon(
                                          Icons.add_circle,
                                          color: AppColors.maroon,
                                        ),
                                      ),
                                    ],
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      bottomNavigationBar: _totalItem > 0
          ? SafeArea(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  border: Border(top: BorderSide(color: AppColors.border)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '$_totalItem item dipilih',
                            style: const TextStyle(
                              fontSize: 12,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          Text(
                            formatRupiah(_totalHarga),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.maroon,
                            ),
                          ),
                        ],
                      ),
                    ),
                    ElevatedButton(
                      onPressed: _tampilkanDialogPesan,
                      child: const Text('Pesan Sekarang'),
                    ),
                  ],
                ),
              ),
            )
          : null,
    );
  }
}
