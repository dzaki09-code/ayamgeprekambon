import 'package:material_ui/material_ui.dart';

import '../../../config/supabase_config.dart';
import '../../../models/store_settings_model.dart';
import '../../../models/user_model.dart';
import '../../../services/supabase_service.dart';
import '../../../utils/app_colors.dart';
import '../../../widgets/admin_header_bar.dart';
import '../../login_screen.dart';

/// Halaman Toko & Akun Admin untuk melihat info outlet, edit DANA/catatan toko, dan Keluar.
class TokoAkunAdminScreen extends StatefulWidget {
  final UserModel user;

  const TokoAkunAdminScreen({super.key, required this.user});

  @override
  State<TokoAkunAdminScreen> createState() => _TokoAkunAdminScreenState();
}

class _TokoAkunAdminScreenState extends State<TokoAkunAdminScreen> {
  StoreSettingsModel _settings = const StoreSettingsModel();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _muatSettings();
  }

  Future<void> _muatSettings() async {
    try {
      final data = await SupabaseService.instance.getStoreSettings();
      if (!mounted) return;
      setState(() {
        _settings = data;
        _loading = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loading = false);
    }
  }

  Future<void> _bukaEditSettings() async {
    final nomorCtrl = TextEditingController(text: _settings.danaNomor);
    final namaCtrl = TextEditingController(text: _settings.danaNama);
    final catatanCtrl = TextEditingController(text: _settings.catatanToko);
    bool sedangSimpan = false;

    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StatefulBuilder(
        builder: (dialogCtx, setDialogState) => AlertDialog(
          insetPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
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
                child: const Icon(
                  Icons.storefront_rounded,
                  color: AppColors.maroon,
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              const Expanded(
                child: Text(
                  'Pengaturan Toko & DANA',
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                ),
              ),
            ],
          ),
          content: SizedBox(
            width: 380,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Nomor DANA Penerima',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: nomorCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      hintText: '0812-3456-7890',
                      prefixIcon: Icon(Icons.phone_android_rounded, size: 18),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Nama Pemilik DANA',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: namaCtrl,
                    decoration: const InputDecoration(
                      hintText: 'Ayam Geprek Ambon',
                      prefixIcon: Icon(Icons.person_outline_rounded, size: 18),
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Catatan / Tagline Toko',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  TextField(
                    controller: catatanCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      hintText: 'Tampil di Beranda Pelanggan',
                    ),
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
                        : () => Navigator.pop(dialogCtx, false),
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
                            if (nomorCtrl.text.trim().isEmpty ||
                                namaCtrl.text.trim().isEmpty) {
                              return;
                            }
                            setDialogState(() => sedangSimpan = true);
                            try {
                              await SupabaseService.instance
                                  .updateStoreSettings(
                                danaNomor: nomorCtrl.text,
                                danaNama: namaCtrl.text,
                                catatanToko: catatanCtrl.text,
                              );
                              if (dialogCtx.mounted) {
                                Navigator.pop(dialogCtx, true);
                              }
                            } catch (e) {
                              setDialogState(() => sedangSimpan = false);
                              if (dialogCtx.mounted) {
                                ScaffoldMessenger.of(dialogCtx).showSnackBar(
                                  SnackBar(
                                    content: Text('Gagal menyimpan: $e'),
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
        ),
      ),
    );

    if (saved == true) {
      await _muatSettings();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pengaturan toko & DANA berhasil diperbarui'),
          backgroundColor: AppColors.success,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Column(
        children: [
          const AdminHeaderBar(
            title: 'Toko & Akun',
            subtitle: 'Admin toko · Ayam Geprek Ambon',
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 26,
                  backgroundColor: AppColors.maroonSoft,
                  child: Icon(Icons.store, color: AppColors.maroon, size: 28),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.user.nama,
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      Text(
                        widget.user.email,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        widget.user.alamat,
                        style: const TextStyle(
                          fontSize: 11,
                          color: AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 18,
                      color: AppColors.maroon,
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Info Toko & Rekening DANA',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    TextButton.icon(
                      onPressed: _loading ? null : _bukaEditSettings,
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text(
                        'Edit',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),
                if (_loading)
                  const LinearProgressIndicator(color: AppColors.maroon)
                else ...[
                  _infoRow('Nomor DANA', _settings.danaNomor),
                  const SizedBox(height: 8),
                  _infoRow('Pemilik DANA', _settings.danaNama),
                  const SizedBox(height: 8),
                  _infoRow('Catatan Toko', _settings.catatanToko),
                ],
              ],
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () async {
              if (SupabaseConfig.useMockData || SupabaseConfig.isConfigured) {
                await SupabaseService.instance.logout();
              }
              if (!context.mounted) return;
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            icon: const Icon(Icons.logout, color: AppColors.danger),
            label: const Text(
              'Keluar dari Akun Admin',
              style: TextStyle(
                color: AppColors.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
              side: const BorderSide(color: AppColors.dangerSoft),
              backgroundColor: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
            ],
          ),
        ),
      ],
    ),
  );
  }

  Widget _infoRow(String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 105,
          child: Text(
            label,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Text(
            value,
            style: const TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
