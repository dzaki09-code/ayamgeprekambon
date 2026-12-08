import 'package:material_ui/material_ui.dart';

import '../../database/database_helper.dart';
import '../../models/detail_pesanan_model.dart';
import '../../models/pesanan_model.dart';
import '../../models/user_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';

/// Layar Detail Riwayat Pesanan sesuai desain Figma:
/// Stepper 4 tahap (Diterima -> Dimasak -> Diantar -> Sampai),
/// info outlet & penerima, rincian menu, dan rincian pembayaran.
class DetailPesananScreen extends StatefulWidget {
  final UserModel user;
  final PesananModel pesanan;

  const DetailPesananScreen({
    super.key,
    required this.user,
    required this.pesanan,
  });

  @override
  State<DetailPesananScreen> createState() => _DetailPesananScreenState();
}

class _DetailPesananScreenState extends State<DetailPesananScreen> {
  List<DetailPesananModel> _details = [];
  bool _sedangMemuat = true;

  @override
  void initState() {
    super.initState();
    _muatDetail();
  }

  Future<void> _muatDetail() async {
    final hasil =
        await DatabaseHelper.instance.getDetailPesanan(widget.pesanan.id!);
    if (!mounted) return;
    setState(() {
      _details = hasil;
      _sedangMemuat = false;
    });
  }

  int get _tahapAktif {
    switch (widget.pesanan.status) {
      case 'Menunggu':
        return 0;
      case 'Dimasak':
        return 1;
      case 'Diantar':
        return 2;
      case 'Selesai':
        return 3;
      default:
        return 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool ditolak = widget.pesanan.status == 'Ditolak';

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Detail Pesanan',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
            ),
            Text(
              widget.pesanan.kodePesanan,
              style: const TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ),
      body: _sedangMemuat
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.maroon),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // 1. Kartu Status & Stepper 4 Tahap
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: ditolak
                                    ? AppColors.dangerSoft
                                    : AppColors.successSoft,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                ditolak
                                    ? 'Pesanan Ditolak'
                                    : 'Status: ${widget.pesanan.status}',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w800,
                                  color: ditolak
                                      ? AppColors.danger
                                      : AppColors.success,
                                ),
                              ),
                            ),
                            Text(
                              widget.pesanan.metodePengambilan,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        if (!ditolak) ...[
                          const SizedBox(height: 18),
                          Row(
                            children: [
                              _buildStepDot('Diterima', 0),
                              _buildStepLine(0),
                              _buildStepDot('Dimasak', 1),
                              _buildStepLine(1),
                              _buildStepDot('Diantar', 2),
                              _buildStepLine(2),
                              _buildStepDot('Sampai', 3),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 2. Info Outlet & Alamat Pelanggan
                  _buildCard(
                    child: Column(
                      children: [
                        const ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: CircleAvatar(
                            backgroundColor: AppColors.maroonSoft,
                            child: Icon(Icons.store, color: AppColors.maroon),
                          ),
                          title: Text(
                            'Ayam Geprek Ambon - Sudirman',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            'Jl. Jend. Sudirman No. 45, Jakarta Pusat',
                            style: TextStyle(fontSize: 11),
                          ),
                        ),
                        const Divider(),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const CircleAvatar(
                            backgroundColor: AppColors.inputFill,
                            child: Icon(
                              Icons.location_on,
                              color: AppColors.maroon,
                            ),
                          ),
                          title: Text(
                            widget.pesanan.namaPemesan,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          subtitle: Text(
                            widget.pesanan.alamatPengiriman,
                            style: const TextStyle(fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3. Rincian Menu
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Rincian Menu (${_details.length} Item)',
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Divider(height: 20),
                        ..._details.map(
                          (d) => Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  width: 44,
                                  height: 44,
                                  decoration: BoxDecoration(
                                    color: AppColors.maroonSoft,
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(
                                    Icons.restaurant,
                                    color: AppColors.maroon,
                                    size: 22,
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        '${d.namaMenu} (${d.jumlah}x)',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        '${d.levelPedas} • ${d.jenisSambal}',
                                        style: const TextStyle(
                                          fontSize: 11,
                                          color: AppColors.textSecondary,
                                        ),
                                      ),
                                      if (d.catatan.isNotEmpty)
                                        Text(
                                          'Catatan: ${d.catatan}',
                                          style: const TextStyle(
                                            fontSize: 11,
                                            color: AppColors.maroon,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                                Text(
                                  formatRupiah(d.subtotal),
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 4. Rincian Pembayaran
                  _buildCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Rincian Pembayaran',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            Text(
                              widget.pesanan.metodePembayaran,
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.success,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 18),
                        _rowBiaya(
                          'Subtotal Makanan',
                          formatRupiah(widget.pesanan.subtotal),
                        ),
                        _rowBiaya(
                          'Biaya Pengiriman',
                          formatRupiah(widget.pesanan.ongkir),
                        ),
                        if (widget.pesanan.diskon > 0)
                          _rowBiaya(
                            'Diskon Kupon',
                            '-${formatRupiah(widget.pesanan.diskon)}',
                          ),
                        _rowBiaya(
                          'Biaya Layanan & Kemasan',
                          formatRupiah(widget.pesanan.biayaLayanan),
                        ),
                        const Divider(height: 18),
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
                              formatRupiah(widget.pesanan.totalHarga),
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
                  const SizedBox(height: 16),

                  ElevatedButton.icon(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.replay),
                    label: const Text('Kembali'),
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStepDot(String label, int index) {
    final bool aktif = _tahapAktif >= index;
    return Column(
      children: [
        Container(
          width: 24,
          height: 24,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: aktif ? AppColors.success : AppColors.border,
          ),
          child: Icon(
            aktif ? Icons.check : Icons.circle,
            size: 13,
            color: AppColors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: aktif ? FontWeight.w700 : FontWeight.w500,
            color: aktif ? AppColors.textPrimary : AppColors.textMuted,
          ),
        ),
      ],
    );
  }

  Widget _buildStepLine(int index) {
    final bool aktif = _tahapAktif > index;
    return Expanded(
      child: Container(
        height: 3,
        margin: const EdgeInsets.only(bottom: 16),
        color: aktif ? AppColors.success : AppColors.border,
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

  Widget _rowBiaya(String label, String nilai) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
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
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
