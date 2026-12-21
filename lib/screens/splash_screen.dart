import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../utils/app_colors.dart';
import '../utils/app_routes.dart';
import 'login_screen.dart';

/// Layar Splash (pembuka) bergaya modern Foodie:
/// Background krem lembut, ilustrasi vektor kurir skuter hijau meluncur dari kiri,
/// logo "Geprek Ambon." dan tagline singkat.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with TickerProviderStateMixin {
  late final AnimationController _scooterController;
  late final AnimationController _textController;
  late final AnimationController _rideController;

  late final Animation<Offset> _scooterSlide;
  late final Animation<double> _scooterFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;

  @override
  void initState() {
    super.initState();

    _scooterController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );

    _scooterSlide = Tween<Offset>(
      begin: const Offset(-2.5, 0.0),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _scooterController,
        curve: Curves.easeOutBack,
      ),
    );

    _scooterFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _scooterController,
        curve: const Interval(0.0, 0.5, curve: Curves.easeOut),
      ),
    );

    _textController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 650),
    );

    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOut),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.25),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _textController, curve: Curves.easeOutCubic),
    );

    _rideController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    )..repeat();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _mulaiInisialisasi();
    });
  }

  Future<void> _mulaiInisialisasi() async {
    if (!mounted) return;

    _scooterController.forward();
    Future.delayed(const Duration(milliseconds: 350), () {
      if (mounted) _textController.forward();
    });

    await Future.wait([
      DatabaseHelper.instance.database,
      Future.delayed(const Duration(milliseconds: 2400)),
    ]);

    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      AppRoutes.fade(const LoginScreen(), durationMs: 420),
    );
  }

  @override
  void dispose() {
    _scooterController.dispose();
    _textController.dispose();
    _rideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.cream,
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SlideTransition(
                position: _scooterSlide,
                child: FadeTransition(
                  opacity: _scooterFade,
                  child: AnimatedBuilder(
                    animation: _rideController,
                    builder: (context, _) {
                      return SizedBox(
                        width: 240,
                        height: 200,
                        child: CustomPaint(
                          painter: _ScooterIllustrationPainter(
                            rideProgress: _rideController.value,
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SlideTransition(
                position: _textSlide,
                child: FadeTransition(
                  opacity: _textFade,
                  child: Column(
                    children: [
                      RichText(
                        text: const TextSpan(
                          style: TextStyle(
                            fontSize: 34,
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.8,
                            color: Color(0xFF242B1E),
                          ),
                          children: [
                            TextSpan(text: 'Geprek '),
                            TextSpan(
                              text: 'Ambon',
                              style: TextStyle(color: AppColors.primary),
                            ),
                            TextSpan(
                              text: '.',
                              style: TextStyle(color: Color(0xFF242B1E)),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Pedasnya nampol, diantar cepat',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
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
}

/// CustomPainter untuk menggambar ilustrasi vektor kurir skuter hijau
/// bergaya flat modern seperti pada referensi desain.
class _ScooterIllustrationPainter extends CustomPainter {
  final double rideProgress;

  const _ScooterIllustrationPainter({this.rideProgress = 0.0});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Efek getaran mesin / jalan di tempat (naik-turun halus)
    final double bobY =
        (rideProgress < 0.5 ? rideProgress * 2 : (1 - rideProgress) * 2) * 3.5;

    // 0. Efek garis angin bergerak dari kanan ke kiri
    final windPaint = Paint()
      ..color = const Color(0xFFD98A98).withValues(alpha: 0.75)
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final windLines = [
      {'y': h * 0.28, 'len': w * 0.16, 'offset': 0.0},
      {'y': h * 0.52, 'len': w * 0.22, 'offset': 0.35},
      {'y': h * 0.70, 'len': w * 0.14, 'offset': 0.68},
    ];

    for (final line in windLines) {
      final t = (rideProgress + (line['offset'] as double)) % 1.0;
      final startX = w * 0.28 - (t * w * 0.26);
      final y = line['y'] as double;
      final len = line['len'] as double;
      windPaint.color = const Color(0xFFB83B50)
          .withValues(alpha: (1.0 - t).clamp(0.15, 0.85));
      canvas.drawLine(
        Offset(startX, y),
        Offset(startX - len, y),
        windPaint,
      );
    }

    canvas.save();
    canvas.translate(0, bobY);

    // 1. Blob maroon lembut di belakang
    final blobPaint = Paint()..color = const Color(0xFFFCEEEF);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.52, h * 0.48),
        width: w * 0.62,
        height: h * 0.68,
      ),
      blobPaint,
    );

    // 2. Bayangan tanah
    final groundPaint = Paint()..color = const Color(0xFFE6C2C9);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.18, h * 0.87, w * 0.64, h * 0.03),
        const Radius.circular(8),
      ),
      groundPaint,
    );

    // 3. Roda belakang & depan
    final tirePaint = Paint()..color = const Color(0xFF1F241E);
    final rimPaint = Paint()..color = const Color(0xFF697265);

    final rearWheelCenter = Offset(w * 0.34, h * 0.78);
    final frontWheelCenter = Offset(w * 0.70, h * 0.79);

    canvas.drawCircle(rearWheelCenter, w * 0.085, tirePaint);
    canvas.drawCircle(rearWheelCenter, w * 0.042, rimPaint);

    canvas.drawCircle(frontWheelCenter, w * 0.085, tirePaint);
    canvas.drawCircle(frontWheelCenter, w * 0.042, rimPaint);

    // 4. Boks pengantaran di belakang
    final boxPaint = Paint()..color = const Color(0xFF660013);
    final boxLightPaint = Paint()..color = const Color(0xFF800018);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.16, h * 0.45, w * 0.19, h * 0.18),
        const Radius.circular(6),
      ),
      boxPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.17, h * 0.45, w * 0.18, h * 0.05),
        const Radius.circular(4),
      ),
      boxLightPaint,
    );

    // 5. Bodi skuter maroon
    final scooterDark = Paint()..color = const Color(0xFF4D000E);
    final scooterMain = Paint()..color = const Color(0xFF800018);

    // Bodi belakang
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.24, h * 0.59, w * 0.28, h * 0.16),
        const Radius.circular(20),
      ),
      scooterMain,
    );

    // Dek tengah
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.40, h * 0.67, w * 0.24, h * 0.08),
        const Radius.circular(8),
      ),
      scooterDark,
    );

    // Sayap depan skuter
    final frontShield = Path()
      ..moveTo(w * 0.56, h * 0.42)
      ..quadraticBezierTo(w * 0.74, h * 0.44, w * 0.75, h * 0.72)
      ..lineTo(w * 0.58, h * 0.74)
      ..close();
    canvas.drawPath(frontShield, scooterMain);

    // Lampu depan
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.70, h * 0.53),
        width: w * 0.075,
        height: h * 0.055,
      ),
      Paint()..color = const Color(0xFFFFF3CD),
    );

    // Jok motor coklat
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.35, h * 0.56, w * 0.18, h * 0.05),
        const Radius.circular(6),
      ),
      Paint()..color = const Color(0xFF5D4037),
    );

    // 6. Kaki & celana kurir
    final pantsPaint = Paint()..color = const Color(0xFF1A1D1A);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.40, h * 0.51, w * 0.17, h * 0.08),
        const Radius.circular(8),
      ),
      pantsPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.50, h * 0.54, w * 0.07, h * 0.16),
        const Radius.circular(6),
      ),
      pantsPaint,
    );

    // 7. Jaket kurir
    final jacketPaint = Paint()..color = const Color(0xFF660013);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.37, h * 0.31, w * 0.16, h * 0.22),
        const Radius.circular(12),
      ),
      jacketPaint,
    );

    // Lengan memegang setang
    final armPaint = Paint()
      ..color = const Color(0xFFA3152B)
      ..strokeWidth = w * 0.055
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(w * 0.46, h * 0.37),
      Offset(w * 0.60, h * 0.44),
      armPaint,
    );

    // 8. Kepala & Helm maroon
    final skinPaint = Paint()..color = const Color(0xFFF3C69F);
    canvas.drawCircle(Offset(w * 0.48, h * 0.24), w * 0.068, skinPaint);

    // Helm
    final helmetPaint = Paint()..color = const Color(0xFF800018);
    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(w * 0.47, h * 0.22),
        width: w * 0.16,
        height: h * 0.15,
      ),
      3.0,
      3.4,
      true,
      helmetPaint,
    );

    // Visor helm
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(w * 0.48, h * 0.20, w * 0.08, h * 0.025),
        const Radius.circular(3),
      ),
      Paint()..color = const Color(0xFF1F241E),
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ScooterIllustrationPainter oldDelegate) =>
      oldDelegate.rideProgress != rideProgress;
}
