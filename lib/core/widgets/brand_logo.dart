import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';

/// MediaConvert mark: a gradient squircle with a play triangle surrounded by
/// a circular "convert" arrow. Drawn in code (no image assets),
/// so it stays sharp at any size and can be animated.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 40, this.rotation = 0, this.glow = false});

  final double size;

  /// Gradient rotation in radians (used by the splash animation).
  final double rotation;
  final bool glow;

  @override
  Widget build(BuildContext context) => SizedBox.square(
        dimension: size,
        child: CustomPaint(painter: _LogoPainter(rotation: rotation, glow: glow)),
      );
}

class _LogoPainter extends CustomPainter {
  _LogoPainter({required this.rotation, required this.glow});
  final double rotation;
  final bool glow;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(rect, Radius.circular(s * 0.28));
    final shader = SweepGradient(
      transform: GradientRotation(rotation),
      colors: const [AppColors.primary, AppColors.secondary, AppColors.accent, AppColors.primary],
    ).createShader(rect);
    if (glow) {
      canvas.drawRRect(
        rrect.inflate(s * 0.04),
        Paint()
          ..color = AppColors.primary.withValues(alpha: 0.55)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, s * 0.18),
      );
    }
    canvas.drawRRect(rrect, Paint()..shader = shader);
    // Soft highlight
    canvas.drawRRect(
      rrect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.22), Colors.white.withValues(alpha: 0)],
        ).createShader(rect),
    );

    // Glyph geometry is shared with the Android launcher icon
    // (android/app/src/main/res/drawable/ic_launcher_foreground.xml).
    final g = s * 0.86;
    final o = (s - g) / 2;
    final white = Paint()..color = Colors.white;
    final tri = Path()
      ..moveTo(o + g * 0.42, o + g * 0.35)
      ..lineTo(o + g * 0.665, o + g * 0.5)
      ..lineTo(o + g * 0.42, o + g * 0.65)
      ..close();
    canvas.drawPath(tri, white);
    // Circular "convert" arrow around the play symbol.
    final c = Offset(o + g * 0.5, o + g * 0.5);
    final r = g * 0.30;
    const a0 = 150 * math.pi / 180;
    const a1 = 420 * math.pi / 180;
    canvas.drawArc(
      Rect.fromCircle(center: c, radius: r),
      a0,
      a1 - a0 - 0.035,
      false,
      Paint()
        ..color = Colors.white
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = g * 0.075,
    );
    final e = c + Offset(math.cos(a1), math.sin(a1)) * r;
    final t = Offset(-math.sin(a1), math.cos(a1));
    final n = Offset(math.cos(a1), math.sin(a1));
    final h = g * 0.10;
    final b = e - t * (h * 0.35);
    canvas.drawPath(
      Path()
        ..moveTo((e + t * h).dx, (e + t * h).dy)
        ..lineTo((b + n * (h * 0.9)).dx, (b + n * (h * 0.9)).dy)
        ..lineTo((b - n * (h * 0.9)).dx, (b - n * (h * 0.9)).dy)
        ..close(),
      white,
    );
  }

  @override
  bool shouldRepaint(_LogoPainter old) => old.rotation != rotation || old.glow != glow;
}

/// Logo + word mark.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, this.size = 30});
  final double size;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrandLogo(size: size),
          SizedBox(width: size * 0.32),
          Flexible(
            child: ShaderMask(
              shaderCallback: (r) => const LinearGradient(colors: [Colors.white, AppColors.accent]).createShader(r),
              blendMode: BlendMode.srcIn,
              child: Text(
                'MediaConvert',
                maxLines: 1,
                overflow: TextOverflow.fade,
                softWrap: false,
                style: TextStyle(fontSize: size * 0.62, fontWeight: FontWeight.w800, letterSpacing: -0.4,
                    color: Theme.of(context).colorScheme.onSurface),
              ),
            ),
          ),
        ],
      );
}
