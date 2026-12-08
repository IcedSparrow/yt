import 'package:material_ui/material_ui.dart';

/// Brand palette of MediaConvert.
abstract final class AppColors {
  static const background = Color(0xFF0B0D12);
  static const surface = Color(0xFF151821);
  static const surfaceHigh = Color(0xFF1D2130);
  static const primary = Color(0xFF7C3AED);
  static const secondary = Color(0xFFEC4899);
  static const accent = Color(0xFFA78BFA);
  static const textPrimary = Color(0xFFFFFFFF);
  static const textSecondary = Color(0xFF9CA3AF);
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const error = Color(0xFFEF4444);

  // Light theme counterparts
  static const lightBackground = Color(0xFFF6F5FB);
  static const lightSurface = Color(0xFFFFFFFF);
  static const lightSurfaceHigh = Color(0xFFEFEDF7);
  static const lightText = Color(0xFF12131A);
  static const lightTextSecondary = Color(0xFF5B6070);

  static const brandGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [primary, secondary],
  );

  static const softGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x337C3AED), Color(0x22EC4899)],
  );
}

/// Theme extension with non-standard brand tokens.
@immutable
class BrandTokens extends ThemeExtension<BrandTokens> {
  const BrandTokens({
    required this.success,
    required this.warning,
    required this.textSecondary,
    required this.glassFill,
    required this.glassBorder,
    required this.surfaceHigh,
  });

  final Color success;
  final Color warning;
  final Color textSecondary;
  final Color glassFill;
  final Color glassBorder;
  final Color surfaceHigh;

  static BrandTokens of(BuildContext context) => Theme.of(context).extension<BrandTokens>()!;

  @override
  BrandTokens copyWith({
    Color? success,
    Color? warning,
    Color? textSecondary,
    Color? glassFill,
    Color? glassBorder,
    Color? surfaceHigh,
  }) =>
      BrandTokens(
        success: success ?? this.success,
        warning: warning ?? this.warning,
        textSecondary: textSecondary ?? this.textSecondary,
        glassFill: glassFill ?? this.glassFill,
        glassBorder: glassBorder ?? this.glassBorder,
        surfaceHigh: surfaceHigh ?? this.surfaceHigh,
      );

  @override
  BrandTokens lerp(ThemeExtension<BrandTokens>? other, double t) {
    if (other is! BrandTokens) return this;
    return BrandTokens(
      success: Color.lerp(success, other.success, t)!,
      warning: Color.lerp(warning, other.warning, t)!,
      textSecondary: Color.lerp(textSecondary, other.textSecondary, t)!,
      glassFill: Color.lerp(glassFill, other.glassFill, t)!,
      glassBorder: Color.lerp(glassBorder, other.glassBorder, t)!,
      surfaceHigh: Color.lerp(surfaceHigh, other.surfaceHigh, t)!,
    );
  }
}
