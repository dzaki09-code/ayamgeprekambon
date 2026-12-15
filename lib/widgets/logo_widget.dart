import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

/// Komponen logo bulat Ayam Geprek Ambon yang digambar presisi sesuai desain Figma:
/// Ring putih & emas, ring merah bertuliskan AYAM GEPREK / AMBON,
/// dan lingkaran tengah putih berisi cabai berapi + tulisan MIE PEDAS.
class LogoWidget extends StatelessWidget {
  final double size;

  const LogoWidget({super.key, this.size = 112});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.25),
            blurRadius: size * 0.16,
            offset: Offset(0, size * 0.05),
          ),
        ],
      ),
      child: CustomPaint(
        size: Size(size, size),
        painter: _LogoAyamGeprekPainter(),
      ),
    );
  }
}

class _LogoAyamGeprekPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final double w = size.width;
    final double r = w / 2;
    final Offset center = Offset(r, r);

    // 1. Ring luar transparan lembut (glow putih-pink)
    canvas.drawCircle(
      center,
      r,
      Paint()..color = Colors.white.withValues(alpha: 0.28),
    );

    // 2. Ring putih utama
    canvas.drawCircle(
      center,
      r * 0.93,
      Paint()..color = Colors.white,
    );

    // 3. Ring tipis emas/oranye
    canvas.drawCircle(
      center,
      r * 0.88,
      Paint()..color = const Color(0xFFF59E0B),
    );

    // 4. Ring merah utama tempat teks AYAM GEPREK & AMBON
    canvas.drawCircle(
      center,
      r * 0.84,
      Paint()..color = const Color(0xFFD91818),
    );

    // 5. Lingkaran putih bagian dalam
    canvas.drawCircle(
      center,
      r * 0.56,
      Paint()..color = Colors.white,
    );

    // Bayangan tipis di dalam lingkaran putih
    canvas.drawCircle(
      center,
      r * 0.56,
      Paint()
        ..color = Colors.black.withValues(alpha: 0.08)
        ..style = PaintingStyle.stroke
        ..strokeWidth = r * 0.03,
    );

    // 6. Teks melengkung & samping (tampil jika ukuran logo cukup besar)
    if (w >= 48) {
      _drawCurvedText(
        canvas: canvas,
        center: center,
        radius: r * 0.69,
        text: 'AYAM GEPREK',
        startAngle: -math.pi * 0.83,
        sweepAngle: math.pi * 0.66,
        fontSize: r * 0.165,
        color: Colors.white,
      );

      _drawCurvedText(
        canvas: canvas,
        center: center,
        radius: r * 0.72,
        text: 'AMBON',
        startAngle: math.pi * 0.67,
        sweepAngle: -math.pi * 0.34,
        fontSize: r * 0.165,
        color: Colors.white,
        isBottom: true,
      );
    }

    if (w >= 75) {
      _drawSideText(
        canvas,
        'AYAM\nPENYET',
        Offset(center.dx - r * 0.70, center.dy),
        r * 0.075,
      );
      _drawSideText(
        canvas,
        'AYAM\nBAKAR',
        Offset(center.dx + r * 0.70, center.dy),
        r * 0.075,
      );
    }

    // 7. Ilustrasi Cabai Merah + Api Oranye-Kuning di tengah
    _drawChiliFlame(canvas, center, r);

    // 8. Teks "MIE PEDAS" warna emas di bawah cabai
    if (w >= 54) {
      final tp = TextPainter(
        text: TextSpan(
          text: 'MIE PEDAS',
          style: TextStyle(
            color: const Color(0xFFEAB308),
            fontSize: r * 0.125,
            fontWeight: FontWeight.w900,
            letterSpacing: 0.4,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      tp.paint(
        canvas,
        Offset(center.dx - tp.width / 2, center.dy + r * 0.31),
      );
    }
  }

  /// Menggambar ikon cabai merah dengan tangkai hijau dan lidah api oranye-kuning.
  void _drawChiliFlame(Canvas canvas, Offset c, double r) {
    final double s = r * 0.56; // Skala terhadap radius lingkaran putih

    // Lidah api luar (Merah terang)
    final Path outerFlame = Path()
      ..moveTo(c.dx - s * 0.10, c.dy + s * 0.15)
      ..cubicTo(
        c.dx - s * 0.25,
        c.dy - s * 0.25,
        c.dx + s * 0.05,
        c.dy - s * 0.55,
        c.dx + s * 0.10,
        c.dy - s * 0.75,
      )
      ..cubicTo(
        c.dx + s * 0.22,
        c.dy - s * 0.45,
        c.dx + s * 0.48,
        c.dy - s * 0.68,
        c.dx + s * 0.42,
        c.dy - s * 0.85,
      )
      ..cubicTo(
        c.dx + s * 0.62,
        c.dy - s * 0.55,
        c.dx + s * 0.78,
        c.dy - s * 0.25,
        c.dx + s * 0.55,
        c.dy + s * 0.18,
      )
      ..cubicTo(
        c.dx + s * 0.35,
        c.dy + s * 0.45,
        c.dx - s * 0.15,
        c.dy + s * 0.45,
        c.dx - s * 0.10,
        c.dy + s * 0.15,
      )
      ..close();

    canvas.drawPath(
      outerFlame,
      Paint()
        ..shader = LinearGradient(
          colors: const [Color(0xFFDC2626), Color(0xFFB91C1C)],
          begin: Alignment.topRight,
          end: Alignment.bottomLeft,
        ).createShader(Rect.fromCircle(center: c, radius: s)),
    );

    // Lidah api dalam (Oranye -> Kuning emas)
    final Path innerFlame = Path()
      ..moveTo(c.dx + s * 0.02, c.dy + s * 0.20)
      ..cubicTo(
        c.dx - s * 0.05,
        c.dy - s * 0.10,
        c.dx + s * 0.25,
        c.dy - s * 0.32,
        c.dx + s * 0.28,
        c.dy - s * 0.52,
      )
      ..cubicTo(
        c.dx + s * 0.45,
        c.dy - s * 0.28,
        c.dx + s * 0.62,
        c.dy - s * 0.10,
        c.dx + s * 0.44,
        c.dy + s * 0.20,
      )
      ..cubicTo(
        c.dx + s * 0.30,
        c.dy + s * 0.36,
        c.dx + s * 0.06,
        c.dy + s * 0.35,
        c.dx + s * 0.02,
        c.dy + s * 0.20,
      )
      ..close();

    canvas.drawPath(
      innerFlame,
      Paint()
        ..shader = const LinearGradient(
          colors: [Color(0xFFFDE047), Color(0xFFF97316)],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ).createShader(Rect.fromCircle(center: c, radius: s)),
    );

    // Badan cabai melengkung di bagian bawah-kiri
    final Path chiliBody = Path()
      ..moveTo(c.dx - s * 0.48, c.dy + s * 0.02)
      ..cubicTo(
        c.dx - s * 0.52,
        c.dy + s * 0.42,
        c.dx + s * 0.05,
        c.dy + s * 0.58,
        c.dx + s * 0.45,
        c.dy + s * 0.32,
      )
      ..cubicTo(
        c.dx + s * 0.22,
        c.dy + s * 0.40,
        c.dx - s * 0.22,
        c.dy + s * 0.25,
        c.dx - s * 0.30,
        c.dy - s * 0.02,
      )
      ..close();

    canvas.drawPath(
      chiliBody,
      Paint()..color = const Color(0xFFB91C1C),
    );

    // Tangkai hijau cabai di kiri
    final Path stem = Path()
      ..moveTo(c.dx - s * 0.38, c.dy + s * 0.01)
      ..quadraticBezierTo(
        c.dx - s * 0.52,
        c.dy - s * 0.24,
        c.dx - s * 0.66,
        c.dy - s * 0.16,
      );

    canvas.drawPath(
      stem,
      Paint()
        ..color = const Color(0xFF15803D)
        ..style = PaintingStyle.stroke
        ..strokeWidth = (s * 0.09).clamp(1.5, 5.0)
        ..strokeCap = StrokeCap.round,
    );

    // 2 tetesan sambal/api kecil di kiri atas cabai
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx - s * 0.38, c.dy - s * 0.34),
        width: s * 0.11,
        height: s * 0.19,
      ),
      Paint()..color = const Color(0xFFDC2626),
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(c.dx - s * 0.54, c.dy - s * 0.26),
        width: s * 0.08,
        height: s * 0.13,
      ),
      Paint()..color = const Color(0xFFDC2626),
    );
  }

  /// Menggambar teks melengkung mengikuti busur lingkaran.
  void _drawCurvedText({
    required Canvas canvas,
    required Offset center,
    required double radius,
    required String text,
    required double startAngle,
    required double sweepAngle,
    required double fontSize,
    required Color color,
    bool isBottom = false,
  }) {
    final int len = text.length;
    if (len == 0) return;

    final double step = len > 1 ? sweepAngle / (len - 1) : 0;

    for (int i = 0; i < len; i++) {
      final double angle = startAngle + step * i;
      final double x = center.dx + radius * math.cos(angle);
      final double y = center.dy + radius * math.sin(angle);

      final tp = TextPainter(
        text: TextSpan(
          text: text[i],
          style: TextStyle(
            color: color,
            fontSize: fontSize,
            fontWeight: FontWeight.w900,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(isBottom ? angle - math.pi / 2 : angle + math.pi / 2);
      tp.paint(canvas, Offset(-tp.width / 2, -tp.height / 2));
      canvas.restore();
    }
  }

  void _drawSideText(
    Canvas canvas,
    String text,
    Offset pos,
    double fontSize,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          height: 1.1,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();

    tp.paint(canvas, Offset(pos.dx - tp.width / 2, pos.dy - tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
