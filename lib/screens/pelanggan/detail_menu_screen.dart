import 'package:material_ui/material_ui.dart';

import '../../database/database_helper.dart';
import '../../models/keranjang_model.dart';
import '../../models/menu_model.dart';
import '../../models/user_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';

/// Layar Detail Menu & Pilihan Level Pedas, Sambal, serta Topping sesuai Figma.
class DetailMenuScreen extends StatefulWidget {
  final UserModel user;
  final MenuModel menu;

  const DetailMenuScreen({
    super.key,
    required this.user,
    required this.menu,
  });

  @override
  State<DetailMenuScreen> createState() => _DetailMenuScreenState();
}

class _DetailMenuScreenState extends State<DetailMenuScreen> {
  int _jumlah = 1;
  String _levelPedas = 'Level 3 (Sedang)';
  String _jenisSambal = 'Sambal Bawang Ori';
  bool _sambalDipisah = false;
  final Set<String> _toppingDipilih = {};
  final TextEditingController _catatanController = TextEditingController();

  final List<String> _opsiLevel = [
    'Level 0 (Original)',
    'Level 1 (Pedas Manis)',
    'Level 3 (Sedang)',
    'Level 5 (Super Pedas)',
    'Level 7 (Ekstra Pedas)',
    'Level 10 (Pedas Mampus)',
  ];

  final Map<String, int> _opsiSambal = {
    'Sambal Bawang Ori': 0,
    'Sambal Matah Bali': 3000,
    'Sambal Ijo Padang': 2000,
    'Sambal Terasi Matang': 0,
  };

  final Map<String, int> _opsiTopping = {
    'Ekstra Keju Mozarella Lumer': 6000,
    'Kulit Ayam Krispi': 5000,
    'Telur Dadar / Ceplok': 4000,
    'Tahu & Tempe Goreng': 3000,
  };

  @override
  void dispose() {
    _catatanController.dispose();
    super.dispose();
  }

  /// Menghitung harga per porsi setelah ditambah biaya sambal & topping.
  int get _hargaSatuanTotal {
    int total = widget.menu.harga + (_opsiSambal[_jenisSambal] ?? 0);
    for (final top in _toppingDipilih) {
      total += _opsiTopping[top] ?? 0;
    }
    return total;
  }

  Future<void> _simpanKeKeranjang() async {
    final item = KeranjangModel(
      userId: widget.user.id!,
      menuId: widget.menu.id!,
      namaMenu: widget.menu.namaMenu,
      jumlah: _jumlah,
      levelPedas: _levelPedas,
      jenisSambal: _jenisSambal,
      sambalDipisah: _sambalDipisah,
      topping: _toppingDipilih.join(', '),
      catatan: _catatanController.text.trim(),
      hargaSatuan: _hargaSatuanTotal,
    );

    await DatabaseHelper.instance.tambahKeKeranjang(item);

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${widget.menu.namaMenu} ditambahkan ke keranjang!'),
        backgroundColor: AppColors.success,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final int totalBayar = _hargaSatuanTotal * _jumlah;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Detail Menu',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 100),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Banner Gambar Menu
            Container(
              height: 190,
              width: double.infinity,
              color: AppColors.maroonSoft,
              child: Stack(
                children: [
                  Center(
                    child: Icon(
                      Icons.restaurant,
                      size: 86,
                      color: AppColors.maroon.withValues(alpha: 0.85),
                    ),
                  ),
                  if (widget.menu.isTerlaris)
                    Positioned(
                      top: 14,
                      left: 16,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.maroon,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Text(
                          'Terlaris',
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    bottom: 12,
                    left: 16,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.65),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.star_rounded,
                            color: AppColors.gold,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${widget.menu.rating} (1.2rb+ ulasan)',
                            style: const TextStyle(
                              color: AppColors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Informasi Judul, Harga, Deskripsi
            Container(
              color: AppColors.white,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.menu.namaMenu,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Text(
                        formatRupiah(widget.menu.harga),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.maroon,
                        ),
                      ),
                      if (widget.menu.hargaCoret != null) ...[
                        const SizedBox(width: 8),
                        Text(
                          formatRupiah(widget.menu.hargaCoret!),
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textMuted,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    widget.menu.deskripsi,
                    style: const TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Pilih Level Pedas
            _buildSection(
              title: 'Pilih Level Pedas',
              subtitle: 'Sesuaikan tingkat kepedasanmu',
              badge: 'Wajib • Pilih 1',
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _opsiLevel.map((level) {
                  final aktif = level == _levelPedas;
                  return ChoiceChip(
                    label: Text(level),
                    selected: aktif,
                    selectedColor: AppColors.maroon,
                    backgroundColor: AppColors.inputFill,
                    labelStyle: TextStyle(
                      color: aktif ? AppColors.white : AppColors.textPrimary,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                    onSelected: (_) => setState(() => _levelPedas = level),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),

            // Pilih Jenis Sambal
            _buildSection(
              title: 'Pilih Jenis Sambal',
              subtitle: 'Racikan sambal segar setiap hari',
              badge: 'Pilih 1',
              child: Column(
                children: [
                  for (final entry in _opsiSambal.entries)
                    RadioListTile<String>(
                      contentPadding: EdgeInsets.zero,
                      dense: true,
                      activeColor: AppColors.maroon,
                      title: Text(
                        entry.key,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      secondary: Text(
                        entry.value == 0
                            ? 'Gratis'
                            : '+${formatRupiah(entry.value)}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: entry.value == 0
                              ? AppColors.success
                              : AppColors.textPrimary,
                        ),
                      ),
                      value: entry.key,
                      groupValue: _jenisSambal,
                      onChanged: (val) {
                        if (val != null) setState(() => _jenisSambal = val);
                      },
                    ),
                  const Divider(),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: AppColors.maroon,
                    title: const Text(
                      'Sambal dipisah',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    value: _sambalDipisah,
                    onChanged: (val) =>
                        setState(() => _sambalDipisah = val ?? false),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),

            // Tambahan Topping
            _buildSection(
              title: 'Tambahan Topping',
              subtitle: 'Bikin makin nikmat & puas',
              badge: 'Opsional',
              child: Column(
                children: _opsiTopping.entries.map((entry) {
                  final aktif = _toppingDipilih.contains(entry.key);
                  return CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    dense: true,
                    activeColor: AppColors.maroon,
                    title: Text(
                      entry.key,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    secondary: Text(
                      '+${formatRupiah(entry.value)}',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    value: aktif,
                    onChanged: (val) {
                      setState(() {
                        if (val == true) {
                          _toppingDipilih.add(entry.key);
                        } else {
                          _toppingDipilih.remove(entry.key);
                        }
                      });
                    },
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 10),

            // Catatan Khusus ke Dapur
            _buildSection(
              title: 'Catatan Khusus ke Dapur',
              subtitle: '',
              badge: 'Opsional',
              child: TextField(
                controller: _catatanController,
                maxLines: 2,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Paha bawah, jangan terlalu gosong.',
                ),
              ),
            ),
          ],
        ),
      ),

      // Sticky Bottom Bar: Kontrol Jumlah & Tambah ke Keranjang
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
        decoration: BoxDecoration(
          color: AppColors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.08),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Row(
            children: [
              // Kontrol - 1 +
              Container(
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: _jumlah > 1
                          ? () => setState(() => _jumlah--)
                          : null,
                      icon: const Icon(Icons.remove, size: 18),
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 40,
                      ),
                    ),
                    Text(
                      '$_jumlah',
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    IconButton(
                      onPressed: () => setState(() => _jumlah++),
                      icon: const Icon(
                        Icons.add,
                        size: 18,
                        color: AppColors.maroon,
                      ),
                      constraints: const BoxConstraints(
                        minWidth: 36,
                        minHeight: 40,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _simpanKeKeranjang,
                  child: Text(
                    '+ Keranjang • ${formatRupiah(totalBayar)}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String subtitle,
    required String badge,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      color: AppColors.white,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.maroonSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  badge,
                  style: const TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: AppColors.maroon,
                  ),
                ),
              ),
            ],
          ),
          if (subtitle.isNotEmpty) ...[
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: const TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
              ),
            ),
          ],
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
