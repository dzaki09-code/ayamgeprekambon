import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../config/store_config.dart';
import '../../../models/area_delivery_model.dart';
import '../../../models/cart_item_model.dart';
import '../../../models/pesanan_model.dart';
import '../../../models/store_settings_model.dart';
import '../../../models/user_model.dart';
import '../../../services/supabase_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/formatters.dart';

/// Bottom sheet konfirmasi & checkout pesanan (Dine-In, Take Away, Delivery).
class CheckoutSheet extends StatefulWidget {
  final List<CartItemModel> items;
  final String initialTipe;
  final StoreSettingsModel storeSettings;
  final UserModel? customerUser;
  final Future<UserModel?> Function() onRequestLogin;
  final void Function(PesananModel pesanan) onOrderSuccess;

  const CheckoutSheet({
    super.key,
    required this.items,
    required this.initialTipe,
    this.storeSettings = const StoreSettingsModel(),
    required this.customerUser,
    required this.onRequestLogin,
    required this.onOrderSuccess,
  });

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  late String _tipePesanan;
  int? _nomorMeja;
  late String _waktuAmbil;
  late String _metodePembayaran;
  late String _catatanKembalian;

  UserModel? _user;
  List<AreaDeliveryModel> _areas = [];
  int? _selectedAreaId;
  bool _loadingAreas = true;

  XFile? _buktiFile;
  bool _copiedDana = false;
  bool _submitting = false;
  String? _error;

  final _namaController = TextEditingController();
  final _noHpController = TextEditingController();
  final _alamatController = TextEditingController();
  final _patokanController = TextEditingController();
  final _catatanController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tipePesanan = widget.initialTipe;
    _waktuAmbil = StoreConfig.waktuAmbilOptions.first;
    _metodePembayaran =
        _tipePesanan == 'Delivery' ? 'COD' : 'Bayar di Kasir';
    _catatanKembalian = StoreConfig.opsiKembalianCod.first;
    _user = widget.customerUser;
    _prefillFromUser(_user);
    _loadAreas();
  }

  void _prefillFromUser(UserModel? user) {
    if (user == null) return;
    if (_namaController.text.isEmpty) _namaController.text = user.nama;
    if (_noHpController.text.isEmpty) _noHpController.text = user.noHp;
    if (_alamatController.text.isEmpty) _alamatController.text = user.alamat;
  }

  Future<void> _loadAreas() async {
    try {
      final list = await SupabaseService.instance.getAreaDelivery();
      if (!mounted) return;
      setState(() {
        _areas = list;
        if (list.isNotEmpty) _selectedAreaId = list.first.id;
        _loadingAreas = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingAreas = false);
    }
  }

  @override
  void dispose() {
    _namaController.dispose();
    _noHpController.dispose();
    _alamatController.dispose();
    _patokanController.dispose();
    _catatanController.dispose();
    super.dispose();
  }

  void _changeTipe(String tipe) {
    setState(() {
      _tipePesanan = tipe;
      _error = null;
      if (tipe == 'Dine-In' || tipe == 'Take Away') {
        _metodePembayaran = 'Bayar di Kasir';
        _buktiFile = null;
      } else if (tipe == 'Delivery') {
        if (_metodePembayaran == 'Bayar di Kasir') _metodePembayaran = 'COD';
      }
    });
  }

  AreaDeliveryModel? get _selectedArea {
    for (final a in _areas) {
      if (a.id == _selectedAreaId) return a;
    }
    return null;
  }

  int get _subtotal => widget.items.fold<int>(0, (s, i) => s + i.subtotal);
  int get _ongkir =>
      _tipePesanan == 'Delivery' ? (_selectedArea?.ongkir ?? 0) : 0;
  int get _totalHarga => _subtotal + _ongkir;

  Future<void> _pickBukti() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );
    if (picked != null && mounted) {
      setState(() {
        _buktiFile = picked;
        _error = null;
      });
    }
  }

  Future<void> _copyDana() async {
    await Clipboard.setData(
      ClipboardData(text: widget.storeSettings.danaNomor.replaceAll('-', '')),
    );
    if (!mounted) return;
    setState(() => _copiedDana = true);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() => _copiedDana = false);
    });
  }

  Future<void> _handleLogin() async {
    final loggedIn = await widget.onRequestLogin();
    if (loggedIn != null && mounted) {
      setState(() {
        _user = loggedIn;
        _prefillFromUser(loggedIn);
        _error = null;
      });
    }
  }

  Future<void> _submit() async {
    setState(() => _error = null);

    if (_tipePesanan == 'Delivery' && _user == null) {
      setState(() =>
          _error = 'Untuk pesanan Delivery, silakan masuk / daftar terlebih dahulu.');
      return;
    }
    if (_tipePesanan == 'Dine-In' && _nomorMeja == null) {
      setState(
          () => _error = 'Silakan pilih nomor meja Anda (Meja 1, 2, atau 3).');
      return;
    }
    if (_namaController.text.trim().isEmpty) {
      setState(() => _error = 'Nama pemesan wajib diisi.');
      return;
    }
    if (_tipePesanan == 'Delivery' && _noHpController.text.trim().isEmpty) {
      setState(() => _error = 'Nomor HP / WhatsApp wajib diisi.');
      return;
    }
    if (_tipePesanan == 'Delivery' && _alamatController.text.trim().isEmpty) {
      setState(() => _error = 'Alamat pengiriman wajib diisi.');
      return;
    }
    if (_metodePembayaran == 'DANA' && _buktiFile == null) {
      setState(() =>
          _error = 'Silakan upload screenshot bukti transfer DANA terlebih dahulu.');
      return;
    }

    setState(() => _submitting = true);

    try {
      String? buktiUrl;
      if (_metodePembayaran == 'DANA' && _buktiFile != null) {
        buktiUrl =
            await SupabaseService.instance.uploadPaymentProof(_buktiFile!);
      }

      final String statusPembayaran =
          _metodePembayaran == 'DANA' ? 'Menunggu Verifikasi' : 'Belum Lunas';

      final String alamatPengiriman = _tipePesanan == 'Delivery'
          ? _alamatController.text.trim()
          : (_tipePesanan == 'Dine-In'
              ? 'Meja $_nomorMeja'
              : 'Ambil di Warung');

      final pesanan = await SupabaseService.instance.buatPesanan(
        namaPemesan: _namaController.text,
        noHp: _tipePesanan == 'Delivery' ? _noHpController.text : '',
        tipePesanan: _tipePesanan,
        nomorMeja: _tipePesanan == 'Dine-In' ? _nomorMeja : null,
        waktuAmbil: _tipePesanan == 'Take Away' ? _waktuAmbil : null,
        areaPengantaran:
            _tipePesanan == 'Delivery' ? _selectedArea?.namaArea : null,
        alamatPengiriman: alamatPengiriman,
        patokan: _tipePesanan == 'Delivery' ? _patokanController.text : '',
        metodePembayaran: _metodePembayaran,
        statusPembayaran: statusPembayaran,
        buktiBayarUrl: buktiUrl,
        catatanKembalian:
            _metodePembayaran == 'COD' ? _catatanKembalian : '',
        catatanPesanan: _catatanController.text,
        subtotal: _subtotal,
        ongkir: _ongkir,
        totalHarga: _totalHarga,
        items: widget.items,
      );

      if (!mounted) return;
      widget.onOrderSuccess(pesanan);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.92,
      ),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'Konfirmasi Pesanan',
                    style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          Flexible(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 16 + bottomInset),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'PILIH LAYANAN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _ServiceOption(
                        label: 'Dine-In',
                        icon: Icons.restaurant_rounded,
                        active: _tipePesanan == 'Dine-In',
                        onTap: () => _changeTipe('Dine-In'),
                      ),
                      const SizedBox(width: 8),
                      _ServiceOption(
                        label: 'Take Away',
                        icon: Icons.shopping_bag_rounded,
                        active: _tipePesanan == 'Take Away',
                        onTap: () => _changeTipe('Take Away'),
                      ),
                      const SizedBox(width: 8),
                      _ServiceOption(
                        label: 'Delivery',
                        icon: Icons.delivery_dining_rounded,
                        active: _tipePesanan == 'Delivery',
                        onTap: () => _changeTipe('Delivery'),
                      ),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Banner Login Delivery jika belum masuk
                  if (_tipePesanan == 'Delivery' && _user == null)
                    Container(
                      padding: const EdgeInsets.all(14),
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: AppColors.warningSoft,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.warning.withValues(alpha: 0.4),
                        ),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.warning,
                          ),
                          const SizedBox(width: 10),
                          const Expanded(
                            child: Text(
                              'Khusus Delivery wajib masuk akun agar alamat & pengantaran tercatat.',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          TextButton(
                            onPressed: _handleLogin,
                            style: TextButton.styleFrom(
                              backgroundColor: AppColors.maroon,
                              foregroundColor: AppColors.white,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                            ),
                            child: const Text(
                              'Masuk',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Nomor Meja (Dine-In)
                  if (_tipePesanan == 'Dine-In') ...[
                    const Text(
                      'Pilih Nomor Meja',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: StoreConfig.mejaList.map((meja) {
                        final selected = _nomorMeja == meja;
                        return Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(
                              right: meja == StoreConfig.mejaList.last ? 0 : 8,
                            ),
                            child: InkWell(
                              onTap: () => setState(() => _nomorMeja = meja),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: selected
                                      ? AppColors.maroon
                                      : AppColors.inputFill,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: selected
                                        ? AppColors.maroon
                                        : AppColors.border,
                                  ),
                                ),
                                child: Text(
                                  'Meja $meja',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                    color: selected
                                        ? AppColors.white
                                        : AppColors.textPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                  ],

                  // Identitas Pemesan
                  const Text(
                    'Nama Pemesan',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _namaController,
                    decoration: const InputDecoration(
                      hintText: 'Masukkan nama Anda',
                    ),
                  ),

                  if (_tipePesanan == 'Delivery') ...[
                    const SizedBox(height: 12),
                    const Text(
                      'No. HP / WhatsApp',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _noHpController,
                      keyboardType: TextInputType.phone,
                      decoration: const InputDecoration(
                        hintText: '0812xxxxxxxx',
                      ),
                    ),
                  ],

                  if (_tipePesanan == 'Take Away') ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Waktu Pengambilan',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _waktuAmbil,
                      items: StoreConfig.waktuAmbilOptions
                          .map((w) => DropdownMenuItem(
                                value: w,
                                child: Text(w, style: const TextStyle(fontSize: 13)),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _waktuAmbil = v);
                      },
                    ),
                  ],

                  if (_tipePesanan == 'Delivery') ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Area Pengantaran',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    if (_loadingAreas)
                      const LinearProgressIndicator(color: AppColors.maroon)
                    else
                      DropdownButtonFormField<int>(
                        initialValue: _selectedAreaId,
                        items: _areas
                            .map((a) => DropdownMenuItem(
                                  value: a.id,
                                  child: Text(
                                    '${a.namaArea} (+${formatRupiah(a.ongkir)})',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _selectedAreaId = v);
                        },
                      ),
                    const SizedBox(height: 12),
                    const Text(
                      'Alamat Lengkap',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _alamatController,
                      maxLines: 2,
                      decoration: const InputDecoration(
                        hintText: 'Jl. / Gang / Nomor Rumah / Kos',
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Patokan (Opsional)',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    TextField(
                      controller: _patokanController,
                      decoration: const InputDecoration(
                        hintText: 'Contoh: Depan Indomaret / Pagar Biru',
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),
                  const Text(
                    'METODE PEMBAYARAN',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textSecondary,
                      letterSpacing: 0.6,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (_tipePesanan != 'Delivery')
                        Expanded(
                          child: _PaymentChip(
                            label: 'Bayar di Kasir (Bayar di Tempat)',
                            active: _metodePembayaran == 'Bayar di Kasir',
                            onTap: () => setState(
                                () => _metodePembayaran = 'Bayar di Kasir'),
                          ),
                        ),
                      if (_tipePesanan == 'Delivery') ...[
                        Expanded(
                          child: _PaymentChip(
                            label: 'COD (Bayar di Tempat)',
                            active: _metodePembayaran == 'COD',
                            onTap: () =>
                                setState(() => _metodePembayaran = 'COD'),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: _PaymentChip(
                            label: 'Transfer DANA',
                            active: _metodePembayaran == 'DANA',
                            onTap: () =>
                                setState(() => _metodePembayaran = 'DANA'),
                          ),
                        ),
                      ],
                    ],
                  ),

                  if (_metodePembayaran == 'COD') ...[
                    const SizedBox(height: 12),
                    const Text(
                      'Uang Kembalian COD',
                      style:
                          TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: _catatanKembalian,
                      items: StoreConfig.opsiKembalianCod
                          .map((o) => DropdownMenuItem(
                                value: o,
                                child: Text(o, style: const TextStyle(fontSize: 13)),
                              ))
                          .toList(),
                      onChanged: (v) {
                        if (v != null) setState(() => _catatanKembalian = v);
                      },
                    ),
                  ],

                  if (_metodePembayaran == 'DANA') ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: AppColors.maroonSoft.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.maroon.withValues(alpha: 0.2),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Transfer ke DANA Toko',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.maroon,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.storeSettings.danaNomor,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    Text(
                                      'a.n. ${widget.storeSettings.danaNama}',
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: _copyDana,
                                icon: Icon(
                                  _copiedDana ? Icons.check : Icons.copy,
                                  size: 16,
                                ),
                                label: Text(_copiedDana ? 'Disalin' : 'Salin'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.maroon,
                                  side: const BorderSide(
                                    color: AppColors.maroon,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          InkWell(
                            onTap: _pickBukti,
                            borderRadius: BorderRadius.circular(12),
                            child: Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _buktiFile != null
                                      ? AppColors.success
                                      : AppColors.border,
                                ),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    _buktiFile != null
                                        ? Icons.check_circle_rounded
                                        : Icons.upload_file_rounded,
                                    color: _buktiFile != null
                                        ? AppColors.success
                                        : AppColors.maroon,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      _buktiFile != null
                                          ? 'Bukti dipilih: ${_buktiFile!.name}'
                                          : 'Upload Screenshot Bukti Transfer DANA',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: _buktiFile != null
                                            ? AppColors.success
                                            : AppColors.textPrimary,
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
                  ],

                  const SizedBox(height: 14),
                  const Text(
                    'Catatan Pesanan (Opsional)',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: _catatanController,
                    decoration: const InputDecoration(
                      hintText: 'Catatan khusus untuk dapur / kurir',
                    ),
                  ),

                  if (_error != null) ...[
                    const SizedBox(height: 14),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.dangerSoft,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        _error!,
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Ringkasan & Tombol Pesan
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            decoration: const BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.border)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Subtotal Menu',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        formatRupiah(_subtotal),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  if (_tipePesanan == 'Delivery') ...[
                    const SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Ongkos Kirim',
                          style: TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        Text(
                          formatRupiah(_ongkir),
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total Bayar',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        formatRupiah(_totalHarga),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.maroon,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: _submitting ? null : _submit,
                    child: _submitting
                        ? const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2.5,
                              color: AppColors.white,
                            ),
                          )
                        : const Text('Kirim Pesanan Sekarang'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ServiceOption extends StatelessWidget {
  final String label;
  final IconData icon;
  final bool active;
  final VoidCallback onTap;

  const _ServiceOption({
    required this.label,
    required this.icon,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: active ? AppColors.maroonSoft : AppColors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: active ? AppColors.maroon : AppColors.border,
              width: active ? 1.5 : 1,
            ),
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 20,
                color: active ? AppColors.maroon : AppColors.textSecondary,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: active ? AppColors.maroon : AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentChip extends StatelessWidget {
  final String label;
  final bool active;
  final VoidCallback onTap;

  const _PaymentChip({
    required this.label,
    required this.active,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? AppColors.maroon : AppColors.inputFill,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: active ? AppColors.maroon : AppColors.border,
          ),
        ),
        child: Text(
          label,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: active ? AppColors.white : AppColors.textPrimary,
          ),
        ),
      ),
    );
  }
}
