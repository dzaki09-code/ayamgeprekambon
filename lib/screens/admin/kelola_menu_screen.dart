import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../config/supabase_config.dart';
import '../../models/menu_model.dart';
import '../../services/supabase_service.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';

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
    final deskripsiCtrl =
        TextEditingController(text: menuEdit?.deskripsi ?? '');
    final hargaCtrl =
        TextEditingController(text: menuEdit?.harga.toString() ?? '');
    final stokCtrl =
        TextEditingController(text: menuEdit?.stokPorsi.toString() ?? '20');
    String kategori = _kategoriList.contains(menuEdit?.kategori)
        ? menuEdit!.kategori
        : 'Paket Ayam';
    bool isTerlaris = menuEdit?.isTerlaris ?? false;
    bool tersedia = menuEdit?.tersedia ?? true;
    XFile? pickedImage;
    Uint8List? previewBytes;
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
            });
          }

          return AlertDialog(
            title: Text(menuEdit == null ? 'Tambah Menu Baru' : 'Edit Menu'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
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
                        ? Image.memory(previewBytes!, fit: BoxFit.cover)
                        : (menuEdit?.gambarUrl != null &&
                                menuEdit!.gambarUrl!.isNotEmpty)
                            ? Image.network(
                                menuEdit.gambarUrl!,
                                fit: BoxFit.cover,
                                errorBuilder: (_, _, _) => const Center(
                                  child: Icon(
                                    Icons.restaurant,
                                    size: 40,
                                    color: AppColors.maroon,
                                  ),
                                ),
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
                          icon: const Icon(Icons.photo_library_outlined, size: 16),
                          label: const Text('Galeri', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => pilihFoto(ImageSource.camera),
                          icon: const Icon(Icons.camera_alt_outlined, size: 16),
                          label: const Text('Kamera', style: TextStyle(fontSize: 12)),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size(0, 36),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: namaCtrl,
                    decoration: const InputDecoration(labelText: 'Nama Menu'),
                  ),
                  const SizedBox(height: 10),
                  DropdownButtonFormField<String>(
                    initialValue: kategori,
                    decoration: const InputDecoration(labelText: 'Kategori'),
                    items: _kategoriList
                        .where((k) => k != 'Semua')
                        .map((k) => DropdownMenuItem(value: k, child: Text(k)))
                        .toList(),
                    onChanged: (val) {
                      if (val != null) setDialogState(() => kategori = val);
                    },
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: hargaCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Harga (Rp)'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: stokCtrl,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Stok Porsi'),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: deskripsiCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(labelText: 'Deskripsi'),
                  ),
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
                    title: const Text('Menu Tersedia'),
                    value: tersedia,
                    activeThumbColor: AppColors.maroon,
                    onChanged: (val) => setDialogState(() => tersedia = val),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: sedangSimpan ? null : () => Navigator.pop(context, false),
                child: const Text('Batal'),
              ),
              ElevatedButton(
                onPressed: sedangSimpan
                    ? null
                    : () async {
                        if (namaCtrl.text.trim().isEmpty) return;
                        setDialogState(() => sedangSimpan = true);
                        try {
                          String? gambarUrl = menuEdit?.gambarUrl;
                          if (pickedImage != null && SupabaseConfig.isConfigured) {
                            gambarUrl = await SupabaseService.instance
                                .uploadMenuImage(pickedImage!);
                          }
                          final int harga =
                              int.tryParse(hargaCtrl.text.trim()) ?? 15000;
                          final int stok =
                              int.tryParse(stokCtrl.text.trim()) ?? 0;

                          final model = MenuModel(
                            id: menuEdit?.id,
                            namaMenu: namaCtrl.text.trim(),
                            kategori: kategori,
                            deskripsi: deskripsiCtrl.text.trim().isEmpty
                                ? 'Menu spesial Ayam Geprek Ambon.'
                                : deskripsiCtrl.text.trim(),
                            harga: harga,
                            hargaCoret: menuEdit?.hargaCoret,
                            stokPorsi: stok,
                            tersedia: tersedia && stok > 0,
                            isTerlaris: isTerlaris,
                            rating: menuEdit?.rating ?? 4.8,
                            gambarUrl: gambarUrl,
                          );

                          if (menuEdit == null) {
                            await SupabaseService.instance.insertMenu(model);
                          } else {
                            await SupabaseService.instance.updateMenu(model);
                          }
                          if (context.mounted) Navigator.pop(context, true);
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
                style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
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
            ],
          );
        },
      ),
    );

<<<<<<< HEAD
    if (simpan == true && namaCtrl.text.trim().isNotEmpty) {
      final int harga = int.tryParse(hargaCtrl.text.trim()) ?? 15000;
      final int stok = int.tryParse(stokCtrl.text.trim()) ?? 0;

      final model = MenuModel(
        id: menuEdit?.id,
        namaMenu: namaCtrl.text.trim(),
        kategori: kategori,
        deskripsi: deskripsiCtrl.text.trim().isEmpty
            ? 'Menu spesial Geprek Ambon.'
            : deskripsiCtrl.text.trim(),
        harga: harga,
        hargaCoret: menuEdit?.hargaCoret,
        stokPorsi: stok,
        tersedia: stok > 0,
        isTerlaris: isTerlaris,
        rating: menuEdit?.rating ?? 4.8,
      );

      if (menuEdit == null) {
        await DatabaseHelper.instance.insertMenu(model);
      } else {
        await DatabaseHelper.instance.updateMenu(model);
      }
=======
    if (simpan == true) {
>>>>>>> dzaki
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
    final int aktifCount = _semuaMenu.where((m) => m.tersedia).length;
    final int habisCount = _semuaMenu.where((m) => !m.tersedia).length;
    final int kritisCount =
        _semuaMenu.where((m) => m.stokPorsi > 0 && m.stokPorsi <= 5).length;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Kelola Menu & Stok',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'Geprek Ambon',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
        automaticallyImplyLeading: false,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: () => _bukaFormMenu(),
              icon: const Icon(Icons.add, size: 16),
              label: const Text('+ Menu', style: TextStyle(fontSize: 12)),
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(0, 36),
                padding: const EdgeInsets.symmetric(horizontal: 12),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Ringkasan 3 Kartu & Search Bar
          Container(
            color: AppColors.white,
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
            child: Column(
              children: [
                Row(
                  children: [
                    _buildMiniStat('$aktifCount', 'Menu Aktif', AppColors.success),
                    const SizedBox(width: 8),
                    _buildMiniStat('$habisCount', 'Habis (Sold)', AppColors.danger),
                    const SizedBox(width: 8),
                    _buildMiniStat('$kritisCount', 'Stok Kritis', AppColors.warning),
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
                          color:
                              aktif ? AppColors.white : AppColors.textPrimary,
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

          // Daftar Menu Kelola Stok
          Expanded(
            child: _sedangMemuat
                ? const Center(
                    child: CircularProgressIndicator(color: AppColors.maroon),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.all(16),
                    itemCount: _menuTampil.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final menu = _menuTampil[index];
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Container(
                                  width: 48,
                                  height: 48,
                                  decoration: BoxDecoration(
                                    color: AppColors.maroonSoft,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  clipBehavior: Clip.antiAlias,
                                  child: (menu.gambarUrl != null &&
                                          menu.gambarUrl!.isNotEmpty)
                                      ? Image.network(
                                          menu.gambarUrl!,
                                          fit: BoxFit.cover,
                                          errorBuilder: (_, _, _) => const Icon(
                                            Icons.restaurant,
                                            color: AppColors.maroon,
                                          ),
                                        )
                                      : const Icon(
                                          Icons.restaurant,
                                          color: AppColors.maroon,
                                        ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        menu.namaMenu,
                                        style: const TextStyle(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w800,
                                        ),
                                      ),
                                      Text(
                                        '${formatRupiah(menu.harga)} • ${menu.kategori}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: AppColors.maroon,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      _bukaFormMenu(menuEdit: menu),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                    size: 20,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                                IconButton(
                                  onPressed: () => _hapusMenu(menu),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 20,
                                    color: AppColors.danger,
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                // Kontrol Stok - / +
                                Row(
                                  children: [
                                    const Text(
                                      'Stok: ',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: menu.stokPorsi > 0
                                          ? () async {
                                              await SupabaseService.instance
                                                  .updateStokMenu(
                                                menu.id!,
                                                menu.stokPorsi - 1,
                                              );
                                              _muatMenu();
                                            }
                                          : null,
                                      icon: const Icon(
                                        Icons.remove_circle_outline,
                                        size: 20,
                                      ),
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(4),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                      ),
                                      child: Text(
                                        '${menu.stokPorsi} porsi',
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w800,
                                          color: menu.stokPorsi <= 5
                                              ? AppColors.danger
                                              : AppColors.textPrimary,
                                        ),
                                      ),
                                    ),
                                    IconButton(
                                      onPressed: () async {
                                        await SupabaseService.instance
                                            .updateStokMenu(
                                          menu.id!,
                                          menu.stokPorsi + 1,
                                        );
                                        _muatMenu();
                                      },
                                      icon: const Icon(
                                        Icons.add_circle_outline,
                                        size: 20,
                                        color: AppColors.maroon,
                                      ),
                                      constraints: const BoxConstraints(),
                                      padding: const EdgeInsets.all(4),
                                    ),
                                  ],
                                ),

                                // Switch Bisa Dipesan
                                Row(
                                  children: [
                                    Text(
                                      menu.tersedia ? 'Aktif' : 'Habis',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: menu.tersedia
                                            ? AppColors.success
                                            : AppColors.danger,
                                      ),
                                    ),
                                    Switch(
                                      value: menu.tersedia,
                                      activeThumbColor: AppColors.maroon,
                                      onChanged: (val) async {
                                        await SupabaseService.instance
                                            .toggleTersediaMenu(menu.id!, val);
                                        _muatMenu();
                                      },
                                    ),
                                  ],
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
