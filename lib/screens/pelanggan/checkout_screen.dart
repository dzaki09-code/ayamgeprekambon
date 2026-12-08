import 'package:material_ui/material_ui.dart';

import '../../database/database_helper.dart';
import '../../models/keranjang_model.dart';
import '../../models/pesanan_model.dart';
import '../../models/user_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import 'detail_pesanan_screen.dart';

/// Layar Checkout & Pembayaran sesuai desain Figma:
/// Alamat pengiriman / ambil di tempat, daftar pesanan, voucher GEPREKJUMAT,
/// metode pembayaran (GeprekPay, QRIS, VA, COD), rincian biaya, dan Bayar Sekarang.
class CheckoutScreen extends StatefulWidget {
  final UserModel user;

  const CheckoutScreen({super.key, required this.user});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  List<KeranjangModel> _items = [];
  late UserModel _userTerbaru;
  String _metodePengambilan = 'Delivery';
  late String _alamatPengiriman;
  String _metodePembayaran = 'GeprekPay';
  bool _pakaiVoucher = false;
  bool _sedangMemuat = true;
  bool _sedangProses = false;

  @override
  void initState() {
    super.initState();
    _userTerbaru = widget.user;
    _alamatPengiriman = widget.user.alamat;
    _muatKeranjang();
  }

  Future<void> _muatKeranjang() async {
    final items =
        await DatabaseHelper.instance.getKeranjangByUser(widget.user.id!);
    final userDb = await DatabaseHelper.instance.getUserById(widget.user.id!);

    if (!mounted) return;
    setState(() {
      _items = items;
      if (userDb != null) _userTerbaru = userDb;
      _sedangMemuat = false;
    });
  }

  int get _subtotal =>
      _items.fold(0, (total, item) => total + item.subtotal);

  int get _ongkir =>
      _items.isEmpty || _metodePengambilan == 'Ambil di Tempat' ? 0 : 12000;

  int get _biayaLayanan => _items.isEmpty ? 0 : 3000;

  int get _diskon => (_pakaiVoucher && _subtotal >= 30000) ? 15000 : 0;

  int get _totalPembayaran {
    final total = _subtotal + _ongkir + _biayaLayanan - _diskon;
    return total < 0 ? 0 : total;
  }

  Future<void> _ubahAlamat() async {
    final controller = TextEditingController(text: _alamatPengiriman);
    final hasil = await showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Ubah Alamat Pengiriman'),
        content: TextField(
          controller: controller,
          maxLines: 3,
          decoration: const InputDecoration(hintText: 'Masukkan alamat lengkap'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (hasil != null && hasil.isNotEmpty) {
      setState(() => _alamatPengiriman = hasil);
    }
  }

  Future<void> _buatPesanan() async {
    if (_items.isEmpty) return;

    if (_metodePembayaran == 'GeprekPay' &&
        _userTerbaru.saldoGeprekPay < _totalPembayaran) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Saldo GeprekPay tidak cukup! Pilih metode lain.'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _sedangProses = true);

    final String kodeUnik =
        '#AGA-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}';

    final pesanan = PesananModel(
      kodePesanan: kodeUnik,
      userId: widget.user.id!,
      namaPemesan: _userTerbaru.nama,
      metodePengambilan: _metodePengambilan,
      alamatPengiriman: _metodePengambilan == 'Ambil di Tempat'
          ? 'Outlet Sudirman (Ambil Sendiri)'
          : _alamatPengiriman,
      metodePembayaran: _metodePembayaran,
      kodeVoucher: _diskon > 0 ? 'GEPREKJUMAT' : '',
      diskon: _diskon,
      subtotal: _subtotal,
      ongkir: _ongkir,
      biayaLayanan: _biayaLayanan,
      totalHarga: _totalPembayaran,
      status: 'Menunggu',
      createdAt: DateTime.now().toIso8601String(),
    );

    final int pesananId = await DatabaseHelper.instance.buatPesanan(
      pesanan: pesanan,
      items: _items,
    );

    if (!mounted) return;
    setState(() => _sedangProses = false);

    final pesananTersimpan = PesananModel(
      id: pesananId,
      kodePesanan: pesanan.kodePesanan,
      userId: pesanan.userId,
      namaPemesan: pesanan.namaPemesan,
      metodePengambilan: pesanan.metodePengambilan,
      alamatPengiriman: pesanan.alamatPengiriman,
      metodePembayaran: pesanan.metodePembayaran,
      kodeVoucher: pesanan.kodeVoucher,
      diskon: pesanan.diskon,
      subtotal: pesanan.subtotal,
      ongkir: pesanan.ongkir,
      biayaLayanan: pesanan.biayaLayanan,
      totalHarga: pesanan.totalHarga,
      status: pesanan.status,
      createdAt: pesanan.createdAt,
    );

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => DetailPesananScreen(
          user: _userTerbaru,
          pesanan: pesananTersimpan,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Checkout & Pembayaran',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              'Ayam Geprek Ambon',
              style: TextStyle(fontSize: 11, color: AppColors.textSecondary),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 14),
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.successSoft,
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Row(
              children: [
                Icon(Icons.verified_user, size: 13, color: AppColors.success),
                SizedBox(width: 4),
                Text(
                  'AMAN',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: AppColors.success,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      body: _sedangMemuat
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.maroon),
            )
          : _items.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.shopping_cart_outlined,
                        size: 72,
                        color: AppColors.textMuted,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Keranjang kamu masih kosong',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'Yuk pilih menu Ayam Geprek favoritmu dulu!',
                        style: TextStyle(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => Navigator.pop(context),
                        style: ElevatedButton.styleFrom(
                          minimumSize: const Size(180, 44),
                        ),
                        child: const Text('Lihat Menu'),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      // 1. Kartu Alamat & Metode Pengambilan
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Pengambilan & Alamat',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                if (_metodePengambilan == 'Delivery')
                                  GestureDetector(
                                    onTap: _ubahAlamat,
                                    child: const Text(
                                      'Ubah Alamat',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.maroon,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Text('Delivery (Antar)'),
                                    selected: _metodePengambilan == 'Delivery',
                                    selectedColor: AppColors.maroon,
                                    labelStyle: TextStyle(
                                      color: _metodePengambilan == 'Delivery'
                                          ? AppColors.white
                                          : AppColors.textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    onSelected: (_) => setState(
                                      () => _metodePengambilan = 'Delivery',
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: ChoiceChip(
                                    label: const Text('Ambil di Tempat'),
                                    selected:
                                        _metodePengambilan == 'Ambil di Tempat',
                                    selectedColor: AppColors.maroon,
                                    labelStyle: TextStyle(
                                      color: _metodePengambilan ==
                                              'Ambil di Tempat'
                                          ? AppColors.white
                                          : AppColors.textPrimary,
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                    onSelected: (_) => setState(
                                      () => _metodePengambilan =
                                          'Ambil di Tempat',
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              '${_userTerbaru.nama} • ${_userTerbaru.noHp}',
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              _metodePengambilan == 'Ambil di Tempat'
                                  ? 'Outlet Sudirman No. 45, Jakarta Pusat (Estimasi siap 15 menit)'
                                  : _alamatPengiriman,
                              style: const TextStyle(
                                fontSize: 12,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 2. Daftar Item Keranjang
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Pesanan Menu (${_items.length} Menu)',
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const Divider(height: 20),
                            ..._items.map((item) => _buildItemKeranjang(item)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 3. Voucher & Diskon
                      _buildCard(
                        child: SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeThumbColor: AppColors.maroon,
                          title: const Text(
                            'Voucher: GEPREKJUMAT',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: AppColors.maroon,
                            ),
                          ),
                          subtitle: Text(
                            _subtotal >= 30000
                                ? 'Hemat potongan Rp 15.000'
                                : 'Minimal belanja Rp 30.000',
                            style: const TextStyle(fontSize: 12),
                          ),
                          value: _pakaiVoucher && _subtotal >= 30000,
                          onChanged: _subtotal >= 30000
                              ? (val) => setState(() => _pakaiVoucher = val)
                              : null,
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 4. Metode Pembayaran
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Metode Pembayaran',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 8),
                            _buildMetodeTile(
                              'GeprekPay',
                              'Saldo: ${formatRupiah(_userTerbaru.saldoGeprekPay)}',
                              Icons.account_balance_wallet,
                            ),
                            _buildMetodeTile(
                              'QRIS Instant',
                              'GoPay, OVO, DANA, ShopeePay',
                              Icons.qr_code_2,
                            ),
                            _buildMetodeTile(
                              'BCA Virtual Account',
                              'Verifikasi otomatis',
                              Icons.account_balance,
                            ),
                            _buildMetodeTile(
                              'Bayar di Tempat (COD)',
                              'Siapkan uang pas kepada kurir',
                              Icons.payments_outlined,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // 5. Rincian Pembayaran
                      _buildCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Rincian Pembayaran',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 10),
                            _buildRowBiaya(
                              'Subtotal Makanan',
                              formatRupiah(_subtotal),
                            ),
                            _buildRowBiaya(
                              'Ongkos Kirim',
                              _ongkir == 0 ? 'Gratis' : formatRupiah(_ongkir),
                            ),
                            _buildRowBiaya(
                              'Biaya Layanan & Kemasan',
                              formatRupiah(_biayaLayanan),
                            ),
                            if (_diskon > 0)
                              _buildRowBiaya(
                                'Diskon Voucher',
                                '-${formatRupiah(_diskon)}',
                                warnaNilai: AppColors.success,
                              ),
                            const Divider(height: 20),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Total Pembayaran',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                Text(
                                  formatRupiah(_totalPembayaran),
                                  style: const TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.maroon,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                  ),
                ),
      bottomNavigationBar: _items.isEmpty
          ? null
          : Container(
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
                    Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Total Pembayaran',
                          style: TextStyle(
                            fontSize: 11,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          formatRupiah(_totalPembayaran),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.maroon,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: _sedangProses ? null : _buatPesanan,
                        child: _sedangProses
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : const Text('Bayar Sekarang'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildCard({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }

  Widget _buildItemKeranjang(KeranjangModel item) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: AppColors.maroonSoft,
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(Icons.restaurant, color: AppColors.maroon),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.namaMenu,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  '${item.levelPedas} • ${item.jenisSambal}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (item.topping.isNotEmpty)
                  Text(
                    'Topping: ${item.topping}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                const SizedBox(height: 4),
                Text(
                  formatRupiah(item.subtotal),
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w800,
                    color: AppColors.maroon,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              IconButton(
                onPressed: () async {
                  await DatabaseHelper.instance.updateJumlahKeranjang(
                    item.id!,
                    item.jumlah - 1,
                  );
                  _muatKeranjang();
                },
                icon: const Icon(Icons.remove_circle_outline, size: 20),
                color: AppColors.maroon,
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
              ),
              Text(
                '${item.jumlah}',
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
              IconButton(
                onPressed: () async {
                  await DatabaseHelper.instance.updateJumlahKeranjang(
                    item.id!,
                    item.jumlah + 1,
                  );
                  _muatKeranjang();
                },
                icon: const Icon(Icons.add_circle_outline, size: 20),
                color: AppColors.maroon,
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(4),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetodeTile(String judul, String subjudul, IconData ikon) {
    return RadioListTile<String>(
      contentPadding: EdgeInsets.zero,
      dense: true,
      activeColor: AppColors.maroon,
      secondary: Icon(ikon, color: AppColors.maroon),
      title: Text(
        judul,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(subjudul, style: const TextStyle(fontSize: 11)),
      value: judul,
      groupValue: _metodePembayaran,
      onChanged: (val) {
        if (val != null) setState(() => _metodePembayaran = val);
      },
    );
  }

  Widget _buildRowBiaya(String label, String nilai, {Color? warnaNilai}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          Text(
            nilai,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: warnaNilai ?? AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
