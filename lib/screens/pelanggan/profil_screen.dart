import 'package:material_ui/material_ui.dart';

import '../../database/database_helper.dart';
import '../../models/user_model.dart';
import '../../utils/app_colors.dart';
import '../../utils/formatters.dart';
import '../login_screen.dart';

/// Layar Profil & Pengaturan Akun sesuai desain Figma:
/// Avatar, Member Emas, saldo GeprekPay & Poin Berkah, menu akun, tombol Keluar.
class ProfilScreen extends StatefulWidget {
  final UserModel user;
  final VoidCallback onBukaRiwayat;

  const ProfilScreen({
    super.key,
    required this.user,
    required this.onBukaRiwayat,
  });

  @override
  State<ProfilScreen> createState() => _ProfilScreenState();
}

class _ProfilScreenState extends State<ProfilScreen> {
  late UserModel _userTerbaru;

  @override
  void initState() {
    super.initState();
    _userTerbaru = widget.user;
    _muatUserTerbaru();
  }

  Future<void> _muatUserTerbaru() async {
    final u = await DatabaseHelper.instance.getUserById(widget.user.id!);
    if (u != null && mounted) {
      setState(() => _userTerbaru = u);
    }
  }

  Future<void> _editProfil() async {
    final namaCtrl = TextEditingController(text: _userTerbaru.nama);
    final hpCtrl = TextEditingController(text: _userTerbaru.noHp);
    final alamatCtrl = TextEditingController(text: _userTerbaru.alamat);

    final simpan = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Edit Profil'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: namaCtrl,
                decoration: const InputDecoration(labelText: 'Nama Lengkap'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: hpCtrl,
                decoration: const InputDecoration(labelText: 'No. HP'),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: alamatCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Alamat'),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(minimumSize: const Size(90, 40)),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (simpan == true) {
      await DatabaseHelper.instance.updateUserProfil(
        userId: _userTerbaru.id!,
        nama: namaCtrl.text.trim(),
        noHp: hpCtrl.text.trim(),
        alamat: alamatCtrl.text.trim(),
      );
      await _muatUserTerbaru();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text(
          'Profil',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        automaticallyImplyLeading: false,
      ),
      body: RefreshIndicator(
        color: AppColors.maroon,
        onRefresh: _muatUserTerbaru,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Kartu Profil & Saldo
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        const CircleAvatar(
                          radius: 28,
                          backgroundColor: AppColors.maroonSoft,
                          child: Icon(
                            Icons.person,
                            size: 32,
                            color: AppColors.maroon,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      _userTerbaru.nama,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w800,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: AppColors.warningSoft,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                    child: const Text(
                                      'Member Emas',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.warning,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 2),
                              Text(
                                _userTerbaru.noHp,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                        OutlinedButton(
                          onPressed: _editProfil,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.maroon,
                            side: const BorderSide(color: AppColors.border),
                            minimumSize: const Size(56, 32),
                            padding: const EdgeInsets.symmetric(horizontal: 10),
                          ),
                          child: const Text(
                            'Edit',
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildStatBox(
                            'GeprekPay',
                            formatRupiah(_userTerbaru.saldoGeprekPay),
                            AppColors.maroon,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: _buildStatBox(
                            'Poin Berkah',
                            '${_userTerbaru.poinBerkah} Poin',
                            AppColors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              const Text(
                'AKUN & KEAMANAN',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              _buildMenuGroup([
                _buildMenuTile(
                  Icons.location_on_outlined,
                  'Alamat Pengiriman',
                  _userTerbaru.alamat,
                  _editProfil,
                ),
                _buildMenuTile(
                  Icons.account_balance_wallet_outlined,
                  'Pembayaran & Saldo',
                  'GeprekPay aktif',
                  () {},
                ),
                _buildMenuTile(
                  Icons.lock_outline,
                  'Keamanan & Password',
                  _userTerbaru.email,
                  () {},
                ),
              ]),
              const SizedBox(height: 18),

              const Text(
                'AKTIVITAS',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 8),
              _buildMenuGroup([
                _buildMenuTile(
                  Icons.receipt_long_outlined,
                  'Riwayat Pesanan',
                  'Lihat status & struk pesanan',
                  widget.onBukaRiwayat,
                ),
                _buildMenuTile(
                  Icons.confirmation_number_outlined,
                  'Promo & Voucher',
                  'Kode tersedia: GEPREKJUMAT',
                  () {},
                ),
              ]),
              const SizedBox(height: 22),

              // Tombol Keluar dari Akun
              OutlinedButton.icon(
                onPressed: () {
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                    (route) => false,
                  );
                },
                icon: const Icon(Icons.logout, color: AppColors.danger),
                label: const Text(
                  'Keluar dari Akun',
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
              const SizedBox(height: 14),
              const Center(
                child: Text(
                  'Ayam Geprek Ambon v1.0.0',
                  style: TextStyle(fontSize: 11, color: AppColors.textMuted),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatBox(String label, String nilai, Color warnaNilai) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.inputFill,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 11,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            nilai,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w800,
              color: warnaNilai,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuGroup(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(children: children),
    );
  }

  Widget _buildMenuTile(
    IconData ikon,
    String judul,
    String subjudul,
    VoidCallback onTap,
  ) {
    return ListTile(
      onTap: onTap,
      leading: Icon(ikon, color: AppColors.maroon, size: 22),
      title: Text(
        judul,
        style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
      ),
      subtitle: Text(
        subjudul,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right,
        color: AppColors.textMuted,
      ),
    );
  }
}
