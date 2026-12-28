
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../models/detail_pesanan_model.dart';
import '../../../models/pesanan_model.dart';
import '../../../models/user_model.dart';
import '../../../services/supabase_service.dart';
import '../../../utils/app_colors.dart';
import '../../../utils/formatters.dart';

/// Bottom sheet untuk menampilkan riwayat pesanan Delivery pelanggan.
class RiwayatDeliverySheet extends StatefulWidget {
  final UserModel? customerUser;
  final VoidCallback onRequestLogin;

  const RiwayatDeliverySheet({
    super.key,
    required this.customerUser,
    required this.onRequestLogin,
  });

  @override
  State<RiwayatDeliverySheet> createState() => _RiwayatDeliverySheetState();
}

class _RiwayatDeliverySheetState extends State<RiwayatDeliverySheet> {
  List<PesananModel> _orders = [];
  bool _loading = true;
  StreamSubscription<List<PesananModel>>? _sub;
  final Map<int, List<DetailPesananModel>> _detailsCache = {};
  final Set<int> _loadingDetails = {};

  @override
  void initState() {
    super.initState();
    if (widget.customerUser != null) {
      _loadOrders();
    } else {
      _loading = false;
    }
  }

  Future<void> _loadOrders() async {
    try {
      final list =
          await SupabaseService.instance.getRiwayatDeliveryPelanggan();
      if (!mounted) return;
      setState(() {
        _orders = list;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }

    _sub = SupabaseService.instance
        .streamRiwayatDeliveryPelanggan()
        .listen((list) {
      if (mounted) {
        setState(() {
          _orders = list;
          _loading = false;
        });
      }
    });
  }

  @override
  void dispose() {
    _sub?.cancel();
    super.dispose();
  }

  Future<void> _fetchDetails(int pesananId) async {
    if (_detailsCache.containsKey(pesananId) ||
        _loadingDetails.contains(pesananId)) {
      return;
    }
    setState(() => _loadingDetails.add(pesananId));
    try {
      final details =
          await SupabaseService.instance.getDetailPesanan(pesananId);
      if (mounted) {
        setState(() {
          _detailsCache[pesananId] = details;
          _loadingDetails.remove(pesananId);
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() => _loadingDetails.remove(pesananId));
      }
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Menunggu':
        return Colors.orange;
      case 'Dimasak':
        return Colors.blue;
      case 'Diantar':
        return AppColors.maroon;
      case 'Selesai':
        return Colors.green;
      case 'Ditolak':
        return AppColors.danger;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.45,
      maxChildSize: 0.94,
      expand: false,
      builder: (ctx, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
          ),
          child: Column(
            children: [
              const SizedBox(height: 10),
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey.shade300,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 14, 12, 10),
                child: Row(
                  children: [
                    const Icon(
                      Icons.history_rounded,
                      color: AppColors.maroon,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Riwayat Pesanan Delivery',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close_rounded),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: widget.customerUser == null
                    ? _buildLoginPrompt()
                    : _loading
                        ? const Center(child: CircularProgressIndicator())
                        : _orders.isEmpty
                            ? _buildEmptyState()
                            : ListView.separated(
                                controller: scrollController,
                                padding: const EdgeInsets.all(16),
                                itemCount: _orders.length,
                                separatorBuilder: (_, _) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (_, index) =>
                                    _buildOrderCard(_orders[index]),
                              ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLoginPrompt() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.lock_outline_rounded,
              size: 48,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            const Text(
              'Masuk untuk Melihat Riwayat Delivery',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Riwayat pesanan Delivery tersimpan di akun pelanggan Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                widget.onRequestLogin();
              },
              icon: const Icon(Icons.login_rounded, size: 18),
              label: const Text('Masuk Akun'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.maroon,
                foregroundColor: AppColors.white,
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.delivery_dining_rounded,
              size: 52,
              color: Colors.grey.shade400,
            ),
            const SizedBox(height: 12),
            const Text(
              'Belum Ada Pesanan Delivery',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Pesanan Delivery yang Anda buat akan muncul di sini.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, color: Colors.grey.shade600),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOrderCard(PesananModel order) {
    final statusColor = _statusColor(order.status);
    final orderId = order.id;
    final details = orderId != null ? _detailsCache[orderId] : null;
    final isLoadingDetail =
        orderId != null && _loadingDetails.contains(orderId);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
          onExpansionChanged: (expanded) {
            if (expanded && orderId != null) {
              _fetchDetails(orderId);
            }
          },
          title: Row(
            children: [
              Expanded(
                child: Text(
                  order.kodePesanan,
                  style: const TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 14,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  order.status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          subtitle: Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (order.areaPengantaran != null &&
                    order.areaPengantaran!.isNotEmpty)
                  Text(
                    order.areaPengantaran!,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey.shade700,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(
                  order.alamatPengiriman,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      '${order.metodePembayaran} • ${order.statusPembayaran}',
                      style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey.shade600,
                      ),
                    ),
                    Text(
                      formatRupiah(order.totalHarga),
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 13,
                        color: AppColors.maroon,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          children: [
            const Divider(height: 12),
            if (isLoadingDetail)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 8),
                child: Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              )
            else if (details != null && details.isNotEmpty)
              ...details.map(
                (item) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Text(
                        '${item.jumlah}x',
                        style: const TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                          color: AppColors.maroon,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          item.namaMenu,
                          style: const TextStyle(fontSize: 12),
                        ),
                      ),
                      Text(
                        formatRupiah(item.subtotal),
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Text(
                'Detail item tidak tersedia.',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade500),
              ),
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Ongkir',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
                Text(
                  formatRupiah(order.ongkir),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
