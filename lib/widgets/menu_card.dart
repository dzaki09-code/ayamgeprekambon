import 'package:material_ui/material_ui.dart';

import '../models/menu_model.dart';
import '../utils/app_colors.dart';
import '../utils/formatters.dart';

/// Kartu menu 2-kolom yang dipakai ulang di Beranda dan Katalog Menu,
/// dilengkapi animasi tekan (scale) yang halus.
class MenuCard extends StatefulWidget {
  final MenuModel menu;
  final VoidCallback onTap;

  const MenuCard({
    super.key,
    required this.menu,
    required this.onTap,
  });

  @override
  State<MenuCard> createState() => _MenuCardState();
}

class _MenuCardState extends State<MenuCard> {
  bool _ditekan = false;

  /// Memilih ikon yang sesuai dengan kategori menu.
  IconData _ikonKategori(String kategori) {
    switch (kategori) {
      case 'Mie Pedas':
        return Icons.ramen_dining;
      case 'Burger & Kebab':
        return Icons.lunch_dining;
      case 'Minuman Segar':
        return Icons.local_drink;
      case 'Cemilan':
        return Icons.bakery_dining;
      default:
        return Icons.restaurant;
    }
  }

  @override
  Widget build(BuildContext context) {
    final menu = widget.menu;
    return GestureDetector(
      onTapDown: menu.tersedia ? (_) => setState(() => _ditekan = true) : null,
      onTapUp: menu.tersedia ? (_) => setState(() => _ditekan = false) : null,
      onTapCancel: () => setState(() => _ditekan = false),
      onTap: menu.tersedia ? widget.onTap : null,
      child: AnimatedScale(
        scale: _ditekan ? 0.96 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOutCubic,
        child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.border),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.03),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Area gambar/ilustrasi menu + badge status
            Stack(
              children: [
                Container(
                  height: 105,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: menu.tersedia
                        ? AppColors.maroonSoft
                        : AppColors.inputFill,
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(13),
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        _ikonKategori(menu.kategori),
                        size: 42,
                        color: menu.tersedia
                            ? AppColors.maroon
                            : AppColors.textMuted,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        menu.kategori,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w600,
                          color: menu.tersedia
                              ? AppColors.maroon.withValues(alpha: 0.75)
                              : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),

                // Badge Terlaris / Habis di pojok kiri atas
                if (!menu.tersedia)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _buildBadge('Habis', AppColors.textSecondary),
                  )
                else if (menu.isTerlaris)
                  Positioned(
                    top: 8,
                    left: 8,
                    child: _buildBadge('Terlaris', AppColors.maroon),
                  ),

                // Rating di pojok kanan bawah area gambar
                Positioned(
                  bottom: 6,
                  right: 8,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 6,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          size: 13,
                          color: AppColors.goldDark,
                        ),
                        const SizedBox(width: 2),
                        Text(
                          menu.rating.toStringAsFixed(1),
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // Informasi nama, deskripsi singkat, harga, dan tombol + Tambah
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      menu.namaMenu,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        height: 1.2,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      menu.deskripsi,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Text(
                          formatRupiah(menu.harga),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: AppColors.maroon,
                          ),
                        ),
                        if (menu.hargaCoret != null) ...[
                          const SizedBox(width: 4),
                          Flexible(
                            child: Text(
                              formatRupiah(menu.hargaCoret!),
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 10,
                                color: AppColors.textMuted,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      height: 32,
                      child: ElevatedButton(
                        onPressed: menu.tersedia ? widget.onTap : null,
                        style: ElevatedButton.styleFrom(
                          padding: EdgeInsets.zero,
                          backgroundColor: AppColors.maroon,
                          disabledBackgroundColor: AppColors.border,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(
                          menu.tersedia ? '+ Tambah' : 'Stok Habis',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: AppColors.white,
          fontSize: 10,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
