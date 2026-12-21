import 'package:material_ui/material_ui.dart';

import '../config/supabase_config.dart';
import '../models/user_model.dart';
import '../services/supabase_service.dart';
import '../utils/app_colors.dart';
import '../utils/app_routes.dart';
import '../widgets/logo_widget.dart';
import 'admin/admin_main_screen.dart';
import 'guest/guest_menu_screen.dart';

/// Layar Masuk (Login) khusus Admin / Pemilik Toko Ayam Geprek Ambon.
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _sembunyikanPassword = true;
  bool _sedangMemuat = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  /// Menjalankan proses login Admin menggunakan Supabase Auth.
  Future<void> _prosesLogin() async {
    if (!_formKey.currentState!.validate()) return;

    if (!SupabaseConfig.isConfigured) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Konfigurasi Supabase belum diisi di supabase_config.dart'),
          backgroundColor: AppColors.danger,
        ),
      );
      return;
    }

    setState(() => _sedangMemuat = true);

    try {
      final UserModel adminUser = await SupabaseService.instance.loginAdmin(
        _emailController.text,
        _passwordController.text,
      );
      if (!mounted) return;
      setState(() => _sedangMemuat = false);
      Navigator.pushReplacement(
        context,
        AppRoutes.fadeSlide(AdminMainScreen(user: adminUser)),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _sedangMemuat = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(e.toString().replaceFirst('Exception: ', '')),
          backgroundColor: AppColors.danger,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.white,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
          child: Column(
            children: [
              const SizedBox(height: 16),

              // Logo bulat di bagian atas
              const LogoWidget(size: 72),
              const SizedBox(height: 16),

              // Judul & Badge Admin
              const Text(
                'Ayam Geprek Ambon',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.maroonSoft,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Portal Admin & Pemilik Toko',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: AppColors.maroon,
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Kartu Form Login
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.04),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Email Admin',
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          hintText: 'admin@geprekambon.com',
                          prefixIcon: Icon(
                            Icons.person_outline,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Email admin wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'Password',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          GestureDetector(
                            onTap: () {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    'Reset password melalui Supabase Dashboard -> Authentication -> Users.',
                                  ),
                                ),
                              );
                            },
                            child: const Text(
                              'Lupa Password?',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: AppColors.maroon,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      TextFormField(
                        controller: _passwordController,
                        obscureText: _sembunyikanPassword,
                        decoration: InputDecoration(
                          hintText: 'Masukkan password',
                          prefixIcon: const Icon(
                            Icons.lock_outline,
                            color: AppColors.textSecondary,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _sembunyikanPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () {
                              setState(() {
                                _sembunyikanPassword = !_sembunyikanPassword;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Password wajib diisi';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 22),

                      ElevatedButton(
                        onPressed: _sedangMemuat ? null : _prosesLogin,
                        child: _sedangMemuat
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: AppColors.white,
                                ),
                              )
                            : const Text('Masuk'),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton.icon(
                        onPressed: _sedangMemuat
                            ? null
                            : () {
                                Navigator.pushReplacement(
                                  context,
                                  AppRoutes.fadeSlide(
                                    const GuestMenuScreen(),
                                  ),
                                );
                              },
                        icon: const Icon(
                          Icons.person_outline,
                          size: 18,
                          color: AppColors.maroon,
                        ),
                        label: const Text(
                          'Masuk sebagai Tamu',
                          style: TextStyle(
                            color: AppColors.maroon,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: AppColors.maroon),
                          minimumSize: const Size(double.infinity, 48),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Status Koneksi Supabase
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: SupabaseConfig.isConfigured
                      ? AppColors.successSoft
                      : AppColors.dangerSoft,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: (SupabaseConfig.isConfigured
                            ? AppColors.success
                            : AppColors.danger)
                        .withValues(alpha: 0.25),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      SupabaseConfig.isConfigured
                          ? Icons.cloud_done_outlined
                          : Icons.cloud_off_outlined,
                      color: SupabaseConfig.isConfigured
                          ? AppColors.success
                          : AppColors.danger,
                      size: 20,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        SupabaseConfig.isConfigured
                            ? 'Terhubung ke Supabase Online. Siap mengelola menu & pesanan.'
                            : 'Supabase belum dikonfigurasi di lib/config/supabase_config.dart.',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
