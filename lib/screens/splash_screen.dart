import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../utils/app_colors.dart';
import '../utils/app_routes.dart';
import '../widgets/logo_widget.dart';
import 'login_screen.dart';

/// Layar Splash (pembuka) dengan animasi halus 60fps:
/// Dimulai setelah frame pertama tampil agar progress bar selalu berjalan mulus dari 0% ke 100%.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entranceController;
  late final AnimationController _progressController;
  late final AnimationController _pulseController;

  late final Animation<double> _logoScale;
  late final Animation<double> _logoOpacity;
  late final Animation<double> _textOpacity;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _pillOpacity;
  late final Animation<double> _progressAnim;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    // 1. Animasi masuk logo, teks, dan badge kategori (1.1 detik)
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.6, curve: Curves.easeOutBack),
      ),
    );

    _logoOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
      ),
    );

    _textOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.3, 0.75, curve: Curves.easeOut),
      ),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.18),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.3, 0.75, curve: Curves.easeOutCubic),
      ),
    );

    _pillOpacity = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _entranceController,
        curve: const Interval(0.55, 1.0, curve: Curves.easeOut),
      ),
    );

    // 2. Animasi napas lembut (pulse) pada logo
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _pulseAnim = Tween<double>(begin: 0.97, end: 1.05).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    // 3. Animasi progress bar kontinu & mulus dari 0% ke 100% (2.8 detik)
    _progressController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    );

    _progressAnim = CurvedAnimation(
      parent: _progressController,
      curve: Curves.easeInOutCubic,
    );

    // Jalankan animasi HANYA setelah frame pertama benar-benar tergambar di layar HP
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mulaiInisialisasi();
    });
  }

  Future<void> _mulaiInisialisasi() async {
    if (!mounted) return;

    _entranceController.forward();
    _pulseController.repeat(reverse: true);

    // Jalankan inisialisasi database dan animasi progress 0% -> 100% secara bersamaan
    await Future.wait([
      DatabaseHelper.instance.database,
      _progressController.forward().orCancel.catchError((_) {}),
    ]);

    // Jeda singkat 250ms di 100% agar user sempat melihat loading penuh
    await Future.delayed(const Duration(milliseconds: 250));

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      AppRoutes.fade(const LoginScreen(), durationMs: 450),
    );
  }

  @override
  void dispose() {
    _entranceController.dispose();
    _progressController.dispose();
    _pulseController.dispose();
    super.dispose();
  }

  String _statusText(double val) {
    if (val < 0.45) return 'Meracik bumbu rempah pilihan...';
    if (val < 0.85) return 'Menyiapkan menu favorit Anda...';
    return 'Siap disajikan!';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [
              AppColors.maroon,
              AppColors.maroonDark,
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 28),
            child: Column(
              children: [
                const Spacer(flex: 2),

                // Logo bulat dengan animasi scale, fade, dan pulse lembut
                FadeTransition(
                  opacity: _logoOpacity,
                  child: ScaleTransition(
                    scale: _logoScale,
                    child: ScaleTransition(
                      scale: _pulseAnim,
                      child: const LogoWidget(size: 116),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Judul & Subjudul dengan fade + slide halus
                FadeTransition(
                  opacity: _textOpacity,
                  child: SlideTransition(
                    position: _textSlide,
                    child: Column(
                      children: [
                        const Text(
                          'AYAM GEPREK AMBON',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.white,
                            fontSize: 23,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Makanan Berat & Jajanan Viral',
                          style: TextStyle(
                            color: AppColors.white.withValues(alpha: 0.85),
                            fontSize: 13,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // 4 Pill Badge Menu
                FadeTransition(
                  opacity: _pillOpacity,
                  child: Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    alignment: WrapAlignment.center,
                    children: [
                      _buildCategoryPill(Icons.whatshot, 'Ayam Geprek'),
                      _buildCategoryPill(Icons.ramen_dining, 'Mie Pedas'),
                      _buildCategoryPill(Icons.restaurant, 'Ayam Penyet'),
                      _buildCategoryPill(
                        Icons.local_fire_department,
                        'Ayam Bakar',
                      ),
                    ],
                  ),
                ),

                const Spacer(flex: 3),

                // Progress bar kontinu 0% -> 100%
                AnimatedBuilder(
                  animation: _progressAnim,
                  builder: (context, _) {
                    final double val = _progressAnim.value.clamp(0.0, 1.0);
                    final int persen = (val * 100).round();
                    final String teksStatus = _statusText(val);

                    return Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: LinearProgressIndicator(
                            value: val,
                            minHeight: 6,
                            backgroundColor:
                                AppColors.white.withValues(alpha: 0.22),
                            valueColor: const AlwaysStoppedAnimation<Color>(
                              AppColors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            AnimatedSwitcher(
                              duration: const Duration(milliseconds: 250),
                              child: Text(
                                teksStatus,
                                key: ValueKey(teksStatus),
                                style: TextStyle(
                                  color: AppColors.white.withValues(alpha: 0.9),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              '$persen%',
                              style: const TextStyle(
                                color: AppColors.gold,
                                fontSize: 12,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(height: 12),

                Text(
                  'Versi 1.0.0 • 100% Cita Rasa Indonesia',
                  style: TextStyle(
                    color: AppColors.white.withValues(alpha: 0.6),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCategoryPill(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: AppColors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: AppColors.white.withValues(alpha: 0.22),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: AppColors.gold, size: 15),
          const SizedBox(width: 6),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.white,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }
}
