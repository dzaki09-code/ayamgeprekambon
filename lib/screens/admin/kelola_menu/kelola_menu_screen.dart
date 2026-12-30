import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../models/menu_model.dart';
import '../../../services/supabase_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/admin_header_bar.dart';
import '../../../widgets/menu_image_widget.dart';

/// Layar Kelola Menu & Stok Admin sesuai desain Figma:
/// Ringkasan Menu Aktif/Habis/Kritis, search bar, filter kategori,
/// kontrol stok (- / +), switch Bisa Dipesan, tambah/edit/hapus menu.
class KelolaMenuScreen extends StatefulWidget {
  const KelolaMenuScreen({super.key});

  @override
  State<KelolaMenuScreen> createState() => _KelolaMenuScreenState();
}

class _KelolaMenuScreenState extends State<KelolaMenuScreen> {
  final TextEditingController _searchController = TextEditingController();
  String _kategoriAktif = 'Semua';
  List<MenuModel> _semuaMenu = [];
  List<MenuModel> _menuTampil = [];
  bool _sedangMemuat = true;

  final List<String> _kategoriList = ['Semua', 'Makanan', 'Cemilan', 'Minuman'];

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
    try {
      final semua = await SupabaseService.instance.getAllMenu();
      final tampil = await SupabaseService.instance.getAllMenu(
        kategori: _kategoriAktif,
        keyword: _searchController.text,
      );

      if (!mounted) return;
      setState(() {
        _semuaMenu = semua;
        _menuTampil = tampil;
        _sedangMemuat = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangMemuat = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Gagal memuat menu: $e'),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  Future<void> _bukaFormMenu({MenuModel? menuEdit}) async {
    final namaCtrl = TextEditingController(text: menuEdit?.namaMenu ?? '');
    final hargaCtrl = TextEditingController(
      text: menuEdit?.harga.toString() ?? '',
    );
    final initialUrl = menuEdit?.gambarUrl ?? '';
    final initialUrl2 = menuEdit?.gambarUrl2 ?? '';
    final initialUrl3 = menuEdit?.gambarUrl3 ?? '';
    final gambarUrlCtrl = TextEditingController(
      text: initialUrl.startsWith('data:') ? '' : initialUrl,
    );
    final gambarUrl2Ctrl = TextEditingController(
      text: initialUrl2.startsWith('data:') ? '' : initialUrl2,
    );
    final gambarUrl3Ctrl = TextEditingController(
      text: initialUrl3.startsWith('data:') ? '' : initialUrl3,
    );
    String kategori = _kategoriList.contains(menuEdit?.kategori)
        ? menuEdit!.kategori
        : 'Makanan';
    bool isTerlaris = menuEdit?.isTerlaris ?? false;
    bool tersedia = menuEdit?.tersedia ?? true;
    XFile? pickedImage;
    Uint8List? previewBytes;
    XFile? pickedImage2;
    Uint8List? previewBytes2;
    XFile? pickedImage3;
    Uint8List? previewBytes3;
    bool hapusFoto = false;
    bool hapusFoto2 = false;
    bool hapusFoto3 = false;
    bool sedangSimpan = false;

    final simpan = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(
        builder: (context, setDialogState) {
          Future<void> pilihFoto(ImageSource source) async {
            final XFile? file = await ImagePicker().pickImage(
              source: source,
              imageQuality: 80,
              maxWidth: 1024,
            );
            if (file == null) return;
            final bytes = await file.readAsBytes();
            setDialogState(() {
              pickedImage = file;
              previewBytes = bytes;
              hapusFoto = false;
            });
          }

          Future<void> pilihFotoExtra(int slot) async {
            final XFile? file = await ImagePicker().pickImage(
              source: ImageSource.gallery,
              imageQuality: 80,
              maxWidth: 1024,
            );
            if (file == null) return;
            final bytes = await file.readAsBytes();
            setDialogState(() {
              if (slot == 2) {
                pickedImage2 = file;
                previewBytes2 = bytes;
                hapusFoto2 = false;
              } else {
                pickedImage3 = file;
                previewBytes3 = bytes;
                hapusFoto3 = false;
              }
            });
          }

          final String currentPreviewUrl = hapusFoto
              ? ''
              : (gambarUrlCtrl.text.trim().isNotEmpty
                    ? gambarUrlCtrl.text.trim()
                    : (menuEdit?.gambarUrl ?? ''));

          Widget buildExtraSlot(int slot) {
            final picked = slot == 2 ? pickedImage2 : pickedImage3;
            final bytes = slot == 2 ? previewBytes2 : previewBytes3;
            final ctrl = slot == 2 ? gambarUrl2Ctrl : gambarUrl3Ctrl;
            final deleted = slot == 2 ? hapusFoto2 : hapusFoto3;
            final existing = slot == 2
                ? (menuEdit?.gambarUrl2 ?? '')
                : (menuEdit?.gambarUrl3 ?? '');
            final current = deleted
                ? ''
                : (ctrl.text.trim().isNotEmpty ? ctrl.text.trim() : existing);

            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 12),
                Text(
                  'Foto Menu $slot (Opsional)',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  width: double.infinity,
                  height: 90,
                  decoration: BoxDecoration(
                    color: AppColors.inputFill,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: bytes != null
                      ? Image.memory(bytes, fit: BoxFit.contain)
                      : picked != null
                      ? const Center(
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : current.isNotEmpty
                      ? MenuImageWidget(
                          imageUrl: current,
                          fit: BoxFit.contain,
                          placeholderIconSize: 28,
                        )
                      : const Center(
                          child: Icon(
                            Icons.add_photo_alternate_outlined,
                            color: AppColors.textSecondary,
                          ),
                        ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () => pilihFotoExtra(slot),
                        icon: const Icon(
                          Icons.photo_library_outlined,
                          size: 16,
                        ),
                        label: const Text(
                          'Galeri',
                          style: TextStyle(fontSize: 12),
                        ),
                      ),
                    ),
                    if (bytes != null || current.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () {
                          setDialogState(() {
                            if (slot == 2) {
                              pickedImage2 = null;
                              previewBytes2 = null;
                              gambarUrl2Ctrl.clear();
                              hapusFoto2 = true;
                            } else {
                              pickedImage3 = null;
                              previewBytes3 = null;
                              gambarUrl3Ctrl.clear();
                              hapusFoto3 = true;
                            }
                          });
                        },
                        icon: const Icon(
                          Icons.delete_outline,
                          color: AppColors.danger,
                        ),
                        tooltip: 'Hapus Foto $slot',
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 6),
                TextField(
                  controller: ctrl,
                  onChanged: (_) => setDialogState(() {
                    if (slot == 2) {
                      hapusFoto2 = false;
                    } else {
                      hapusFoto3 = false;
                    }
                  }),
                  decoration: InputDecoration(
                    hintText: 'URL foto $slot (opsional)',
                  ),
                ),
              ],
            );
          }

          return AlertDialog(
            insetPadding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 20,
            ),
            titlePadding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
            contentPadding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
            actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
            title: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: const BoxDecoration(
                    color: AppColors.maroonSoft,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    menuEdit == null
                        ? Icons.add_circle_outline_rounded
                        : Icons.edit_note_rounded,
                    color: AppColors.maroon,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    menuEdit == null ? 'Tambah Menu Baru' : 'Edit Menu',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            content: SizedBox(
              width: 400,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Preview Foto Menu
                    Container(
                      width: double.infinity,
                      height: 130,
                      decoration: BoxDecoration(
                        color: AppColors.inputFill,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.border),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: previewBytes != null
                          ? Image.memory(previewBytes!, fit: BoxFit.contain)
                          : currentPreviewUrl.isNotEmpty
                          ? MenuImageWidget(
                              imageUrl: currentPreviewUrl,
                              fit: BoxFit.contain,
                              placeholderIconSize: 36,
                            )
                          : const Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 36,
                                  color: AppColors.textSecondary,
                                ),
                                SizedBox(height: 4),
                                Text(
                                  'Belum ada foto menu',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => pilihFoto(ImageSource.gallery),
                            icon: const Icon(
                              Icons.photo_library_outlined,
                              size: 16,
                            ),
                            label: const Text(
                              'Galeri',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: () => pilihFoto(ImageSource.camera),
                            icon: const Icon(
                              Icons.camera_alt_outlined,
                              size: 16,
                            ),
                            label: const Text(
                              'Kamera',
                              style: TextStyle(fontSize: 12),
                            ),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size(0, 36),
                            ),
                          ),
                        ),
                        if (previewBytes != null ||
                            currentPreviewUrl.isNotEmpty) ...[
                          const SizedBox(width: 6),
                          IconButton(
                            onPressed: () {
                              setDialogState(() {
                                pickedImage = null;
                                previewBytes = null;
                                gambarUrlCtrl.clear();
                                hapusFoto = true;
                              });
                            },
                            icon: const Icon(
                              Icons.delete_outline,
                              color: AppColors.danger,
                              size: 20,
                            ),
                            tooltip: 'Hapus Foto',
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 10),
                    buildExtraSlot(2),
                    buildExtraSlot(3),
                    const SizedBox(height: 10),
                    const Text(
                      'URL Gambar Manual (Opsional)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: gambarUrlCtrl,
                      onChanged: (_) => setDialogState(() => hapusFoto = false),
                      decoration: const InputDecoration(
                        hintText: 'https://contoh.com/foto-menu.jpg',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Nama Menu',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: namaCtrl,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Ayam Geprek Original',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Kategori',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: kategori,
                      items: _kategoriList
                          .where((k) => k != 'Semua')
                          .map(
                            (k) => DropdownMenuItem(value: k, child: Text(k)),
                          )
                          .toList(),
                      onChanged: (val) {
                        if (val != null) setDialogState(() => kategori = val);
                      },
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Harga (Rp)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: hargaCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(hintText: '16000'),
                    ),
                    const SizedBox(height: 8),
                    CheckboxListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Tampilkan di Menu Terlaris'),
                      value: isTerlaris,
                      activeColor: AppColors.maroon,
                      onChanged: (val) =>
                          setDialogState(() => isTerlaris = val ?? false),
                    ),
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Status Menu Aktif'),
                      subtitle: Text(
                        tersedia
                            ? 'Menu dapat dipesan pelanggan'
                            : 'Nonaktif (tampil habis di pelanggan)',
                        style: const TextStyle(fontSize: 11),
                      ),
                      value: tersedia,
                      activeThumbColor: AppColors.maroon,
                      onChanged: (val) => setDialogState(() => tersedia = val),
                    ),
                  ],
                ),
              ),
            ),
            actions: [
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: sedangSimpan
                          ? null
                          : () => Navigator.pop(context, false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                        side: const BorderSide(color: AppColors.border),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        'Batal',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: sedangSimpan
                          ? null
                          : () async {
                              if (namaCtrl.text.trim().isEmpty) return;
                              setDialogState(() => sedangSimpan = true);
                              try {
                                String? gambarUrl = hapusFoto
                                    ? null
                                    : menuEdit?.gambarUrl;
                                if (pickedImage != null) {
                                  gambarUrl = await SupabaseService.instance
                                      .uploadMenuImage(pickedImage!);
                                } else if (gambarUrlCtrl.text
                                    .trim()
                                    .isNotEmpty) {
                                  gambarUrl = gambarUrlCtrl.text.trim();
                                }
                                String? gambarUrl2 = hapusFoto2
                                    ? null
                                    : menuEdit?.gambarUrl2;
                                if (pickedImage2 != null) {
                                  gambarUrl2 = await SupabaseService.instance
                                      .uploadMenuImage(pickedImage2!);
                                } else if (gambarUrl2Ctrl.text
                                    .trim()
                                    .isNotEmpty) {
                                  gambarUrl2 = gambarUrl2Ctrl.text.trim();
                                }
                                String? gambarUrl3 = hapusFoto3
                                    ? null
                                    : menuEdit?.gambarUrl3;
                                if (pickedImage3 != null) {
                                  gambarUrl3 = await SupabaseService.instance
                                      .uploadMenuImage(pickedImage3!);
                                } else if (gambarUrl3Ctrl.text
                                    .trim()
                                    .isNotEmpty) {
                                  gambarUrl3 = gambarUrl3Ctrl.text.trim();
                                }
                                final int harga =
                                    int.tryParse(hargaCtrl.text.trim()) ??
                                    15000;

                                final model = MenuModel(
                                  id: menuEdit?.id,
                                  namaMenu: namaCtrl.text.trim(),
                                  kategori: kategori,
                                  deskripsi: menuEdit?.deskripsi ?? '',
                                  harga: harga,
                                  hargaCoret: menuEdit?.hargaCoret,
                                  stokPorsi: menuEdit?.stokPorsi ?? 99,
                                  tersedia: tersedia,
                                  isTerlaris: isTerlaris,
                                  rating: menuEdit?.rating ?? 4.8,
                                  gambarUrl: gambarUrl,
                                  gambarUrl2: gambarUrl2,
                                  gambarUrl3: gambarUrl3,
                                );

                                if (menuEdit == null) {
                                  await SupabaseService.instance.insertMenu(
                                    model,
                                  );
                                } else {
                                  await SupabaseService.instance.updateMenu(
                                    model,
                                  );
                                }
                                if (context.mounted)
                                  Navigator.pop(context, true);
                              } catch (e) {
                                setDialogState(() => sedangSimpan = false);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Gagal menyimpan menu: $e'),
                                      backgroundColor: AppColors.danger,
                                    ),
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size(0, 44),
                      ),
                      child: sedangSimpan
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : const Text('Simpan'),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );

    if (simpan == true) {
      _muatMenu();
    }
  }

  Future<void> _hapusMenu(MenuModel menu) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Menu?'),
        content: Text('Yakin ingin menghapus "${menu.namaMenu}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.danger,
              minimumSize: const Size(80, 40),
            ),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (konfirmasi == true && menu.id != null) {
      await SupabaseService.instance.deleteMenu(menu.id!);
      _muatMenu();
    }
  }

  @override
  Widget build(BuildContext context) {
    final int totalCount = _semuaMenu.length;
    final int aktifCount = _semuaMenu.where((m) => m.tersedia).length;
    final int nonaktifCount = _semuaMenu.where((m) => !m.tersedia).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          AdminHeaderBar(
            title: 'Kelola Menu',
            subtitle: 'Admin toko · Ayam Geprek Ambon',
            trailing: InkWell(
              borderRadius: BorderRadius.circular(999),
              onTap: () => _bukaFormMenu(),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 8,
                ),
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
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 16, color: AppColors.maroon),
                    SizedBox(width: 4),
                    Text(
                      'Menu',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.maroon,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          // Ringkasan 3 Kartu & Search Bar
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildMiniStat(
                      '$totalCount',
                      'Total Menu',
                      AppColors.maroon,
                    ),
                    const SizedBox(width: 8),
                    _buildMiniStat(
                      '$aktifCount',
                      'Menu Aktif',
                      AppColors.success,
                    ),
                    const SizedBox(width: 8),
                    _buildMiniStat(
                      '$nonaktifCount',
                      'Nonaktif',
                      AppColors.danger,
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _searchController,
                  onChanged: (_) => _muatMenu(),
                  decoration: const InputDecoration(
                    hintText: 'Cari nama menu...',
                    prefixIcon: Icon(Icons.search, size: 20),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  height: 34,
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
                          fontSize: 11,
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

          // Daftar Menu Responsif
          Expanded(
            child: _sedangMemuat
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.maroon),
                  )
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final maxW = constraints.maxWidth;
                      final cols = maxW >= 1040 ? 3 : 2;
                      final cardW = (maxW - 32 - (10 * (cols - 1))) / cols;

                      return SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: _menuTampil
                              .map(
                                (menu) => SizedBox(
                                  width: cardW,
                                  child: _buildMenuAdminCard(menu),
                                ),
                              )
                              .toList(),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuAdminCard(MenuModel menu) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Foto & tombol aksi cepat di sudut atas
          Stack(
            children: [
              InkWell(
                onTap: () => _bukaFormMenu(menuEdit: menu),
                child: Container(
                  width: double.infinity,
                  height: 92,
                  color: AppColors.maroonSoft,
                  child: MenuImageWidget(
                    imageUrl: menu.gambarUrl,
                    width: double.infinity,
                    height: 92,
                    placeholderIconSize: 28,
                  ),
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Row(
                  children: [
                    _miniIconBtn(
                      icon: Icons.edit_outlined,
                      color: AppColors.textPrimary,
                      onTap: () => _bukaFormMenu(menuEdit: menu),
                    ),
                    const SizedBox(width: 4),
                    _miniIconBtn(
                      icon: Icons.delete_outline,
                      color: AppColors.danger,
                      onTap: () => _hapusMenu(menu),
                    ),
                  ],
                ),
              ),
              Positioned(
                left: 6,
                bottom: 6,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 6,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.white.withValues(alpha: 0.92),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    menu.kategori,
                    style: const TextStyle(
                      fontSize: 9,
                      fontWeight: FontWeight.w700,
                      color: AppColors.maroon,
                    ),
                  ),
                ),
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 34,
                  child: Text(
                    menu.namaMenu,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w800,
                      height: 1.25,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  formatRupiah(menu.harga),
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.maroon,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const Divider(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        menu.tersedia ? 'Aktif' : 'Habis',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: menu.tersedia
                              ? AppColors.success
                              : AppColors.danger,
                        ),
                      ),
                    ),
                    Transform.scale(
                      scale: 0.8,
                      alignment: Alignment.centerRight,
                      child: Switch(
                        value: menu.tersedia,
                        activeThumbColor: AppColors.maroon,
                        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        onChanged: (val) async {
                          await SupabaseService.instance.toggleTersediaMenu(
                            menu.id!,
                            val,
                          );
                          _muatMenu();
                        },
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

  Widget _miniIconBtn({
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: 26,
        height: 26,
        decoration: BoxDecoration(
          color: AppColors.white.withValues(alpha: 0.92),
          shape: BoxShape.circle,
        ),
        child: Icon(icon, size: 15, color: color),
      ),
    );
  }

  Widget _buildMiniStat(String angka, String label, Color warna) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: AppColors.inputFill,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Text(
              angka,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
                color: warna,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 10,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
