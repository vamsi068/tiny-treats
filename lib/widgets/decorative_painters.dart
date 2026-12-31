import 'dart:math' as math;
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Renders either an HTTPS network image (e.g. Supabase Storage URL)
/// or a bundled local asset path returned from Supabase `image_url`.
class SmartImage extends StatelessWidget {
  const SmartImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
  });

  final String url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;

  @override
  Widget build(BuildContext context) {
    final isNetwork = url.startsWith('http://') || url.startsWith('https://');
    Widget img = isNetwork
        ? Image.network(
            url,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) => _placeholder(),
          )
        : Image.asset(
            url,
            width: width,
            height: height,
            fit: fit,
            errorBuilder: (_, _, _) => _placeholder(),
          );

    if (borderRadius != null) {
      img = ClipRRect(borderRadius: borderRadius!, child: img);
    }
    return img;
  }

  Widget _placeholder() => Container(
        width: width,
        height: height,
        color: AppColors.blushLight,
        alignment: Alignment.center,
        child: const Icon(
          Icons.icecream_rounded,
          color: AppColors.crimsonPrimary,
          size: 32,
        ),
      );
}

IconData mapIconKey(String key) {
  switch (key) {
    case 'heart':
      return Icons.favorite_rounded;
    case 'star':
      return Icons.star_rounded;
    case 'smile':
      return Icons.sentiment_satisfied_alt_rounded;
    case 'ice_cream':
      return Icons.icecream_rounded;
    case 'sundae':
      return Icons.local_cafe_rounded;
    case 'shake':
      return Icons.local_drink_rounded;
    case 'brownie':
      return Icons.cake_rounded;
    case 'burger':
      return Icons.lunch_dining_rounded;
    case 'sandwich':
      return Icons.bakery_dining_rounded;
    case 'fries':
      return Icons.fastfood_rounded;
    case 'games':
      return Icons.sports_esports_rounded;
    case 'sofa':
      return Icons.weekend_rounded;
    case 'location':
      return Icons.location_on_rounded;
    case 'clock':
      return Icons.access_time_filled_rounded;
    case 'phone':
      return Icons.call_rounded;
    case 'instagram':
      return Icons.camera_alt_rounded;
    case 'camera':
      return Icons.photo_camera_rounded;
    case 'store':
      return Icons.storefront_rounded;
    case 'people':
      return Icons.groups_rounded;
    default:
      return Icons.auto_awesome_rounded;
  }
}

/// Organic wavy bottom shape for the Top Header matching the exact mockup silhouette
/// (gently swooping downward under the left logo, smoothly hugging the center/right,
/// with subtle pastel sprinkles scattered across the cream bar).
class HeaderWavePainter extends CustomPainter {
  const HeaderWavePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final w = size.width;

    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h - 10)
      ..cubicTo(
        w * 0.82,
        h - 10,
        w * 0.56,
        h - 11,
        w * 0.36,
        h - 8,
      )
      ..cubicTo(
        w * 0.25,
        h - 5,
        w * 0.17,
        h + 3,
        w * 0.08,
        h + 1,
      )
      ..cubicTo(
        w * 0.03,
        h - 1,
        w * 0.01,
        h - 5,
        0,
        h - 4,
      )
      ..close();

    // Soft warm underside shadow
    canvas.drawShadow(
      path.shift(const Offset(0, 3)),
      const Color(0xFF4A1C15).withValues(alpha: 0.14),
      8,
      false,
    );

    final bgPaint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFFFFCF7), Color(0xFFFDF6EE)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(path, bgPaint);

    // Subtle soft blush rim stroke along bottom edge
    final rimPaint = Paint()
      ..color = AppColors.blushBorder.withValues(alpha: 0.55)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    final bottomLine = Path()
      ..moveTo(0, h - 4)
      ..cubicTo(w * 0.01, h - 5, w * 0.03, h - 1, w * 0.08, h + 1)
      ..cubicTo(w * 0.17, h + 3, w * 0.25, h - 5, w * 0.36, h - 8)
      ..cubicTo(w * 0.56, h - 11, w * 0.82, h - 10, w, h - 10);
    canvas.drawPath(bottomLine, rimPaint);

    // Tiny subtle sprinkles in the header (between logo and nav links, like the mockup)
    if (w > 900) {
      final dots = [
        (0.285, 0.28, -0.5, const Color(0xFFF3A7A1)),
        (0.312, 0.56, 0.6, const Color(0xFFE9C3A8)),
        (0.335, 0.38, -0.3, const Color(0xFFF4B6B2)),
      ];
      for (final d in dots) {
        canvas.save();
        canvas.translate(w * d.$1, h * d.$2);
        canvas.rotate(d.$3);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            const Rect.fromLTWH(-5, -1.8, 10, 3.6),
            const Radius.circular(2),
          ),
          Paint()..color = d.$4.withValues(alpha: 0.72),
        );
        canvas.restore();
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Glossy melted strawberry-red frosting splash for hero top-right (pin-to-pin shape).
class HeroDripPainter extends CustomPainter {
  const HeroDripPainter({this.flip = false});
  final bool flip;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    if (flip) {
      canvas.translate(size.width, 0);
      canvas.scale(-1, 1);
    }

    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.455, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.66)
      ..cubicTo(w * 0.985, h * 0.64, w * 0.968, h * 0.57, w * 0.962, h * 0.66)
      // Big luscious drip hanging down on the far right
      ..cubicTo(w * 0.955, h * 0.88, w * 0.922, h * 0.88, w * 0.916, h * 0.65)
      ..cubicTo(w * 0.908, h * 0.51, w * 0.865, h * 0.49, w * 0.835, h * 0.56)
      ..cubicTo(w * 0.74, h * 0.49, w * 0.62, h * 0.50, w * 0.565, h * 0.59)
      // Medium rounded drip on the left edge of the glaze
      ..cubicTo(w * 0.535, h * 0.70, w * 0.488, h * 0.69, w * 0.494, h * 0.52)
      ..cubicTo(w * 0.498, h * 0.34, w * 0.52, h * 0.25, w * 0.485, h * 0.16)
      ..cubicTo(w * 0.462, h * 0.10, w * 0.45, h * 0.04, w * 0.455, 0)
      ..close();

    // Rich 3D drop shadow under glaze
    canvas.drawShadow(
      path.shift(const Offset(0, 6)),
      const Color(0xFF7B0E18).withValues(alpha: 0.42),
      14,
      true,
    );

    // Glossy radial/linear strawberry syrup fill
    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [
          Color(0xFFEF4B58),
          Color(0xFFD62333),
          Color(0xFFB51624),
          Color(0xFFD72636),
        ],
        stops: [0.0, 0.38, 0.78, 1.0],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(w * 0.44, 0, w * 0.56, h * 0.9));

    canvas.drawPath(path, paint);

    // Specular glossy wet shine streaks
    final shinePaint = Paint()
      ..color = Colors.white.withValues(alpha: 0.30)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 7;
    canvas.drawArc(
      Rect.fromLTWH(w * 0.502, h * 0.44, 30, 56),
      2.3,
      1.3,
      false,
      shinePaint,
    );
    canvas.drawArc(
      Rect.fromLTWH(w * 0.922, h * 0.54, 24, 72),
      2.4,
      1.2,
      false,
      shinePaint..strokeWidth = 5,
    );
    canvas.drawArc(
      Rect.fromLTWH(w * 0.48, h * 0.05, 52, 48),
      2.8,
      1.1,
      false,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = 6,
    );

    // Crisp scattered sprinkles on the glossy glaze
    final sprinkles = [
      (0.515, 0.09, -0.5, Colors.white),
      (0.535, 0.22, 0.4, const Color(0xFFFFD1D6)),
      (0.578, 0.06, -0.7, Colors.white),
      (0.640, 0.09, 0.5, const Color(0xFFFFD8C2)),
      (0.760, 0.07, -0.4, Colors.white),
      (0.845, 0.08, 0.7, const Color(0xFFFFC5CC)),
      (0.915, 0.11, -0.6, Colors.white),
      (0.948, 0.06, 0.4, Colors.white),
      (0.955, 0.22, -0.7, const Color(0xFFFFD1D6)),
      (0.980, 0.29, 0.5, Colors.white),
      (0.935, 0.36, -0.4, Colors.white),
      (0.962, 0.47, 0.6, const Color(0xFFFFD8C2)),
      (0.928, 0.55, -0.5, Colors.white),
      (0.940, 0.74, 0.3, const Color(0xFFFFD1D6)),
      (0.512, 0.53, -0.3, Colors.white),
    ];
    for (final s in sprinkles) {
      canvas.save();
      canvas.translate(w * s.$1, h * s.$2);
      canvas.rotate(s.$3);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-7.5, -2.6, 15, 5.2),
          const Radius.circular(3),
        ),
        Paint()..color = s.$4.withValues(alpha: 0.92),
      );
      canvas.restore();
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Top-right frosting drip accent for the `Play. Eat. Repeat.` cream card.
class CardCornerDripPainter extends CustomPainter {
  const CardCornerDripPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.58, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.34)
      ..cubicTo(w * 0.96, h * 0.32, w * 0.95, h * 0.52, w * 0.91, h * 0.48)
      ..cubicTo(w * 0.88, h * 0.44, w * 0.89, h * 0.16, w * 0.84, h * 0.17)
      ..cubicTo(w * 0.80, h * 0.18, w * 0.79, h * 0.34, w * 0.75, h * 0.28)
      ..cubicTo(w * 0.72, h * 0.22, w * 0.68, h * 0.08, w * 0.58, 0)
      ..close();

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFF35B67), Color(0xFFD62535)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(w * 0.58, 0, w * 0.42, h * 0.52));
    canvas.drawPath(path, paint);

    // Specular dot
    canvas.drawCircle(
      Offset(w * 0.92, h * 0.36),
      2.4,
      Paint()..color = Colors.white.withValues(alpha: 0.45),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Sleek glossy strawberry frosting drip along the top-right border of the Place Your Order card.
class OrderCardDripPainter extends CustomPainter {
  const OrderCardDripPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final path = Path()
      ..moveTo(w * 0.20, 0)
      ..lineTo(w, 0)
      ..lineTo(w, h * 0.88)
      ..cubicTo(w * 0.97, h * 0.96, w * 0.92, h * 0.92, w * 0.92, h * 0.62)
      ..cubicTo(w * 0.92, h * 0.34, w * 0.88, h * 0.22, w * 0.82, h * 0.24)
      ..cubicTo(w * 0.77, h * 0.26, w * 0.75, h * 0.44, w * 0.70, h * 0.38)
      ..cubicTo(w * 0.65, h * 0.32, w * 0.63, h * 0.14, w * 0.56, h * 0.17)
      ..cubicTo(w * 0.50, h * 0.20, w * 0.48, h * 0.34, w * 0.42, h * 0.25)
      ..cubicTo(w * 0.36, h * 0.16, w * 0.29, h * 0.08, w * 0.20, 0)
      ..close();

    canvas.drawShadow(
      path.shift(const Offset(0, 2)),
      const Color(0xFF8E1420).withValues(alpha: 0.25),
      6,
      false,
    );

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFEF4B58), Color(0xFFD62333), Color(0xFFB51624)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ).createShader(Rect.fromLTWH(w * 0.2, 0, w * 0.8, h));
    canvas.drawPath(path, paint);

    // Subtle glossy highlights
    final shine = Paint()
      ..color = Colors.white.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(
      Rect.fromLTWH(w * 0.64, h * 0.14, 18, 20),
      0.8,
      1.3,
      false,
      shine,
    );
    canvas.drawLine(
      Offset(w * 0.94, h * 0.34),
      Offset(w * 0.94, h * 0.68),
      shine..strokeWidth = 2.6,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Subtle sprinkles + dashed curved trail with two little outline hearts on cream hero backgrounds.
class CreamSprinklesPainter extends CustomPainter {
  const CreamSprinklesPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final sprinkles = [
      (0.022, 0.26, 0.55, AppColors.crimsonPrimary),
      (0.048, 0.31, -0.65, const Color(0xFFE7525E)),
      (0.036, 0.63, -0.5, const Color(0xFFF29B96)),
      (0.056, 0.67, -0.4, const Color(0xFFF4B6B0)),
      (0.028, 0.73, 0.75, AppColors.cocoaDark),
      (0.044, 0.80, -0.55, AppColors.crimsonPrimary),
      (0.460, 0.86, 0.7, AppColors.cocoaDark),
      (0.486, 0.74, -0.45, const Color(0xFFF29B96)),
    ];

    for (final s in sprinkles) {
      canvas.save();
      canvas.translate(size.width * s.$1, size.height * s.$2);
      canvas.rotate(s.$3);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-7, -2.4, 14, 4.8),
          const Radius.circular(3),
        ),
        Paint()..color = s.$4.withValues(alpha: 0.82),
      );
      canvas.restore();
    }

    // Dashed curved heart doodle + two outline hearts between hero text and red glaze
    if (size.width > 760) {
      final dashPaint = Paint()
        ..color = AppColors.cocoaMid.withValues(alpha: 0.55)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..strokeCap = StrokeCap.round;

      final curve = Path()
        ..moveTo(size.width * 0.412, size.height * 0.14)
        ..quadraticBezierTo(
          size.width * 0.44,
          size.height * 0.28,
          size.width * 0.478,
          size.height * 0.36,
        )
        ..quadraticBezierTo(
          size.width * 0.495,
          size.height * 0.52,
          size.width * 0.455,
          size.height * 0.62,
        );

      for (final metric in curve.computeMetrics()) {
        double dist = 0;
        while (dist < metric.length) {
          final next = math.min(dist + 6.5, metric.length);
          canvas.drawPath(metric.extractPath(dist, next), dashPaint);
          dist += 13;
        }
      }

      // Two cute hand-drawn outline hearts
      _drawOutlineHeart(
        canvas,
        Offset(size.width * 0.445, size.height * 0.21),
        10.5,
        AppColors.cocoaDark,
      );
      _drawOutlineHeart(
        canvas,
        Offset(size.width * 0.476, size.height * 0.29),
        7.5,
        AppColors.cocoaDark,
      );
    }
  }

  void _drawOutlineHeart(
    Canvas canvas,
    Offset center,
    double size,
    Color color,
  ) {
    final p = Path();
    p.moveTo(center.dx, center.dy + size * 0.45);
    p.cubicTo(
      center.dx - size * 1.1,
      center.dy - size * 0.1,
      center.dx - size * 0.6,
      center.dy - size * 0.95,
      center.dx,
      center.dy - size * 0.3,
    );
    p.cubicTo(
      center.dx + size * 0.6,
      center.dy - size * 0.95,
      center.dx + size * 1.1,
      center.dy - size * 0.1,
      center.dx,
      center.dy + size * 0.45,
    );
    canvas.drawPath(
      p,
      Paint()
        ..color = color.withValues(alpha: 0.8)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..strokeJoin = StrokeJoin.round,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Organic undulating strawberry-red Footer wave matching the exact mockup silhouette,
/// with subtle glossy top highlight, tiny floating white hearts, and tilted sprinkles.
class FooterDripPainter extends CustomPainter {
  const FooterDripPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    // Organic asymmetric cream/strawberry wave crest matching the mockup:
    // rises gently over the left TINY TREATS logo, dips softly in the middle,
    // swells smoothly over the right navigation & Order Now corner.
    final path = Path()
      ..moveTo(0, 24)
      ..cubicTo(w * 0.04, 18, w * 0.07, 4, w * 0.14, 4)
      ..cubicTo(w * 0.21, 4, w * 0.25, 22, w * 0.34, 21)
      ..cubicTo(w * 0.43, 20, w * 0.48, 12, w * 0.58, 14)
      ..cubicTo(w * 0.67, 16, w * 0.74, 21, w * 0.82, 16)
      ..cubicTo(w * 0.89, 11, w * 0.93, 18, w * 0.96, 17)
      ..cubicTo(w * 0.985, 16, w * 0.995, 11, w, 9)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();

    // Soft shadow above wave
    canvas.drawShadow(
      path.shift(const Offset(0, -2)),
      const Color(0xFF7B0E18).withValues(alpha: 0.24),
      8,
      false,
    );

    final paint = Paint()
      ..shader = const LinearGradient(
        colors: [Color(0xFFC52130), Color(0xFFA91926), Color(0xFF941320)],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      ).createShader(Rect.fromLTWH(0, 0, w, h));
    canvas.drawPath(path, paint);

    // Subtle specular top rim highlight
    final rimPath = Path()
      ..moveTo(0, 26)
      ..cubicTo(w * 0.04, 20, w * 0.07, 7, w * 0.14, 7)
      ..cubicTo(w * 0.21, 7, w * 0.25, 24, w * 0.34, 23)
      ..cubicTo(w * 0.43, 22, w * 0.48, 14, w * 0.58, 16)
      ..cubicTo(w * 0.67, 18, w * 0.74, 23, w * 0.82, 18)
      ..cubicTo(w * 0.89, 13, w * 0.93, 20, w * 0.96, 19)
      ..cubicTo(w * 0.985, 18, w * 0.995, 13, w, 11);
    canvas.drawPath(
      rimPath,
      Paint()
        ..color = Colors.white.withValues(alpha: 0.18)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    // Tiny white hearts & tilted sprinkles scattered naturally like the mockup
    final heartPositions = [
      Offset(w * 0.035, h * 0.56),
      Offset(w * 0.205, h * 0.68),
      Offset(w * 0.515, h * 0.42),
      Offset(w * 0.965, h * 0.34),
    ];
    for (final pt in heartPositions) {
      _drawTinyHeart(canvas, pt, 4.2, Colors.white.withValues(alpha: 0.78));
    }

    final sprinkles = [
      (0.015, 0.78, -0.5),
      (0.185, 0.38, 0.6),
      (0.220, 0.45, -0.4),
      (0.465, 0.78, 0.4),
      (0.555, 0.82, -0.6),
      (0.945, 0.64, 0.5),
      (0.978, 0.54, -0.5),
    ];
    for (final s in sprinkles) {
      canvas.save();
      canvas.translate(w * s.$1, h * s.$2);
      canvas.rotate(s.$3);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          const Rect.fromLTWH(-4, -1.3, 8, 2.6),
          const Radius.circular(2),
        ),
        Paint()..color = const Color(0xFFFFD4D8).withValues(alpha: 0.55),
      );
      canvas.restore();
    }
  }

  void _drawTinyHeart(Canvas canvas, Offset c, double s, Color color) {
    final p = Path()
      ..moveTo(c.dx, c.dy + s * 0.55)
      ..cubicTo(c.dx - s * 1.1, c.dy - s * 0.1, c.dx - s * 0.6, c.dy - s * 0.95,
          c.dx, c.dy - s * 0.3)
      ..cubicTo(c.dx + s * 0.6, c.dy - s * 0.95, c.dx + s * 1.1, c.dy - s * 0.1,
          c.dx, c.dy + s * 0.55)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Chunky comic-outlined "TINY" + deep chocolate "TREATS" brand wordmark matching the mockup.
class OutlinedBrandWordmark extends StatelessWidget {
  const OutlinedBrandWordmark({
    super.key,
    required this.first,
    required this.second,
    this.fontSize = 27,
  });

  final String first;
  final String second;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        Stack(
          children: [
            Text(
              first,
              style: AppTypography.display(
                size: fontSize,
                weight: FontWeight.w700,
                height: 1.0,
                letterSpacing: 0.6,
              ).copyWith(
                foreground: Paint()
                  ..style = PaintingStyle.stroke
                  ..strokeWidth = 3.6
                  ..strokeJoin = StrokeJoin.round
                  ..color = AppColors.cocoaDark,
              ),
            ),
            Text(
              first,
              style: AppTypography.display(
                size: fontSize,
                weight: FontWeight.w700,
                color: const Color(0xFFEF535B),
                height: 1.0,
                letterSpacing: 0.6,
              ),
            ),
          ],
        ),
        const SizedBox(width: 6),
        Text(
          second,
          style: AppTypography.display(
            size: fontSize * 0.92,
            weight: FontWeight.w700,
            color: AppColors.cocoaDark,
            height: 1.0,
            letterSpacing: 0.4,
          ),
        ),
      ],
    );
  }
}

/// Hand-drawn crimson script text with underline swoosh and heart accent.
class ScriptAccentText extends StatelessWidget {
  const ScriptAccentText({
    super.key,
    required this.text,
    this.fontSize = 42,
    this.showHeart = true,
    this.showUnderline = true,
    this.color = AppColors.crimsonPrimary,
  });

  final String text;
  final double fontSize;
  final bool showHeart;
  final bool showUnderline;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              child: Text(
                text,
                style: AppTypography.script(
                  size: fontSize,
                  color: color,
                  height: 1.08,
                ),
              ),
            ),
            if (showHeart) ...[
              const SizedBox(width: 6),
              Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: Icon(
                  Icons.favorite_border_rounded,
                  color: color,
                  size: fontSize * 0.42,
                ),
              ),
            ],
          ],
        ),
        if (showUnderline)
          CustomPaint(
            size: Size(math.max(90, text.length * fontSize * 0.42), 8),
            painter: _SwooshUnderlinePainter(color: color),
          ),
      ],
    );
  }
}

class _SwooshUnderlinePainter extends CustomPainter {
  const _SwooshUnderlinePainter({required this.color});
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color.withValues(alpha: 0.85)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round;

    final path = Path()
      ..moveTo(2, size.height * 0.7)
      ..quadraticBezierTo(
        size.width * 0.48,
        0,
        size.width - 4,
        size.height * 0.55,
      );
    canvas.drawPath(path, p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Blush scalloped sticker badge shown in the top-right of hero photos.
class ScallopedStickerBadge extends StatelessWidget {
  const ScallopedStickerBadge({
    super.key,
    required this.lines,
    this.mascotUrl,
  });

  final List<String> lines;
  final String? mascotUrl;

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: 0.05,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.blushSticker,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.75),
            width: 2,
          ),
          boxShadow: AppColors.floatingShadow,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (mascotUrl != null)
              ClipOval(
                child: SmartImage(
                  url: mascotUrl!,
                  width: 28,
                  height: 28,
                ),
              )
            else
              const Icon(
                Icons.icecream_rounded,
                size: 22,
                color: AppColors.cocoaDark,
              ),
            const SizedBox(height: 4),
            for (final line in lines)
              Text(
                '• $line',
                style: AppTypography.body(
                  size: 11.5,
                  weight: FontWeight.w800,
                  color: AppColors.cocoaDark,
                  height: 1.25,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Floating 5-star review card overlaid on hero images.
class FloatingReviewCard extends StatelessWidget {
  const FloatingReviewCard({
    super.key,
    required this.quote,
    this.stars = 5,
  });

  final String quote;
  final int stars;

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(maxWidth: 192),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.blushBorder),
        boxShadow: AppColors.floatingShadow,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(
              stars,
              (_) => const Icon(
                Icons.star_rounded,
                size: 15,
                color: AppColors.crimsonBright,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: Text(
                  quote,
                  style: AppTypography.body(
                    size: 12,
                    weight: FontWeight.w700,
                    color: AppColors.cocoaDark,
                    height: 1.25,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              const Icon(
                Icons.sentiment_satisfied_alt_rounded,
                size: 16,
                color: AppColors.cocoaMuted,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Top pill badge above page hero titles.
class HeroPillBadge extends StatelessWidget {
  const HeroPillBadge({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.blushBorder),
        boxShadow: [
          BoxShadow(
            color: AppColors.cocoaDark.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.location_on_rounded,
            size: 15,
            color: AppColors.crimsonPrimary,
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              text,
              style: AppTypography.body(
                size: 12.5,
                weight: FontWeight.w700,
                color: AppColors.cocoaDark,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Reusable glossy crimson primary pill button.
class CrimsonPillButton extends StatelessWidget {
  const CrimsonPillButton({
    super.key,
    required this.label,
    required this.onTap,
    this.showArrow = true,
    this.compact = false,
    this.solidArrowCircle = true,
  });

  final String label;
  final VoidCallback onTap;
  final bool showArrow;
  final bool compact;
  final bool solidArrowCircle;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: EdgeInsets.symmetric(
            horizontal: compact ? 18 : 22,
            vertical: compact ? 10 : 12,
          ),
          decoration: BoxDecoration(
            gradient: AppColors.crimsonGradient,
            borderRadius: BorderRadius.circular(999),
            boxShadow: [
              BoxShadow(
                color: AppColors.crimsonPrimary.withValues(alpha: 0.34),
                blurRadius: 14,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: AppTypography.body(
                  size: compact ? 13.5 : 14.5,
                  weight: FontWeight.w800,
                  color: Colors.white,
                ),
              ),
              if (showArrow) ...[
                const SizedBox(width: 10),
                if (solidArrowCircle)
                  Container(
                    width: 24,
                    height: 24,
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.arrow_forward_rounded,
                      size: 15,
                      color: AppColors.crimsonPrimary,
                    ),
                  )
                else
                  const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: Colors.white,
                  ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

/// Outlined cream secondary pill button.
class OutlinedCreamButton extends StatelessWidget {
  const OutlinedCreamButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: AppColors.cocoaMuted.withValues(alpha: 0.45),
              width: 1.2,
            ),
            boxShadow: [
              BoxShadow(
                color: AppColors.cocoaDark.withValues(alpha: 0.04),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: AppColors.crimsonPrimary),
              const SizedBox(width: 7),
              Text(
                label,
                style: AppTypography.body(
                  size: 14,
                  weight: FontWeight.w800,
                  color: AppColors.cocoaDark,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
