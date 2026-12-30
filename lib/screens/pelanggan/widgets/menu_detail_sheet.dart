import 'package:material_ui/material_ui.dart';

import '../../../models/cart_item_model.dart';
import '../../../models/menu_model.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/formatters.dart';
import '../../../widgets/menu_image_widget.dart';

/// Bottom sheet untuk mengatur jumlah menu dan catatan tambahan.
class MenuDetailSheet extends StatefulWidget {
  final MenuModel menu;
  final void Function(CartItemModel item) onAddToCart;

  const MenuDetailSheet({
    super.key,
    required this.menu,
    required this.onAddToCart,
  });

  @override
  State<MenuDetailSheet> createState() => _MenuDetailSheetState();
}

class _MenuDetailSheetState extends State<MenuDetailSheet> {
  int _jumlah = 1;
  int _imagePage = 0;
  final _imageController = PageController();
  final _catatanController = TextEditingController();

  @override
  void dispose() {
    _catatanController.dispose();
    _imageController.dispose();
    super.dispose();
  }

  int get _hargaSatuan => widget.menu.harga;
  int get _subtotal => _hargaSatuan * _jumlah;

  void _submit() {
    final catatan = _catatanController.text.trim();
    final cartKey = '${widget.menu.id}-$catatan';

    widget.onAddToCart(
      CartItemModel(
        cartKey: cartKey,
        menuId: widget.menu.id ?? 0,
        namaMenu: widget.menu.namaMenu,
        gambarUrl: widget.menu.gambarUrl,
        jumlah: _jumlah,
        levelPedas: 'Normal',
        jenisSambal: '-',
        sambalDipisah: false,
        catatan: catatan,
        hargaSatuan: _hargaSatuan,
        subtotal: _subtotal,
      ),
    );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.88,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header Gambar
          Stack(
            children: [
              ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
                child: Container(
                  height: 225,
                  width: double.infinity,
                  color: AppColors.maroonSoft,
                  child: widget.menu.imageUrls.isEmpty
                      ? _imagePlaceholder()
                      : Stack(
                          children: [
                            PageView.builder(
                              controller: _imageController,
                              itemCount: widget.menu.imageUrls.length,
                              onPageChanged: (page) =>
                                  setState(() => _imagePage = page),
                              itemBuilder: (_, index) => MenuImageWidget(
                                imageUrl: widget.menu.imageUrls[index],
                                width: double.infinity,
                                height: 225,
                                fit: BoxFit.contain,
                                placeholderIconSize: 48,
                              ),
                            ),
                            if (widget.menu.imageUrls.length > 1)
                              Positioned(
                                bottom: 10,
                                left: 0,
                                right: 0,
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: List.generate(
                                    widget.menu.imageUrls.length,
                                    (index) => Container(
                                      width: _imagePage == index ? 18 : 7,
                                      height: 7,
                                      margin: const EdgeInsets.symmetric(
                                        horizontal: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: _imagePage == index
                                            ? AppColors.maroon
                                            : AppColors.white.withValues(
                                                alpha: 0.85,
                                              ),
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                ),
              ),
              Positioned(
                top: 12,
                right: 12,
                child: InkWell(
                  onTap: () => Navigator.pop(context),
                  borderRadius: BorderRadius.circular(20),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.white.withValues(alpha: 0.92),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 20),
                  ),
                ),
              ),
            ],
          ),

          // Konten Scrollable
          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          widget.menu.namaMenu,
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        formatRupiah(widget.menu.harga),
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: AppColors.maroon,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  if (widget.menu.deskripsi.trim().isNotEmpty) ...[
                    Text(
                      widget.menu.deskripsi,
                      style: const TextStyle(
                        fontSize: 13,
                        height: 1.45,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  const Text(
                    'Catatan Tambahan (Opsional)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _catatanController,
                    decoration: const InputDecoration(
                      hintText: 'Contoh: Jangan pakai timun / banyakin kremes',
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Footer Tombol Jumlah & Tambah Keranjang
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Row(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.border),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: _jumlah > 1
                              ? () => setState(() => _jumlah--)
                              : null,
                          icon: const Icon(Icons.remove, size: 18),
                          visualDensity: VisualDensity.compact,
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            '$_jumlah',
                            style: const TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() => _jumlah++),
                          icon: const Icon(
                            Icons.add,
                            size: 18,
                            color: AppColors.maroon,
                          ),
                          visualDensity: VisualDensity.compact,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: _submit,
                      child: Text('Tambah • ${formatRupiah(_subtotal)}'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _imagePlaceholder() {
    return const Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.restaurant_rounded, size: 48, color: AppColors.maroon),
        SizedBox(height: 4),
        Text(
          'Ayam Geprek Ambon',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.maroon,
          ),
        ),
      ],
    );
  }
}
