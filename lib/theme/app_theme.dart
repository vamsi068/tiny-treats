import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

class AppColors {
  static const Color creamBg = Color(0xFFFDF7F0);
  static const Color creamSoft = Color(0xFFFFFBF7);
  static const Color creamStrip = Color(0xFFF9EFE6);
  static const Color white = Color(0xFFFFFFFF);

  static const Color blushLight = Color(0xFFFDECE9);
  static const Color blushPill = Color(0xFFFCE0DC);
  static const Color blushSticker = Color(0xFFFBC4C0);
  static const Color blushBorder = Color(0xFFF4D6D0);

  static const Color crimsonBright = Color(0xFFE63946);
  static const Color crimsonPrimary = Color(0xFFD62839);
  static const Color crimsonDeep = Color(0xFFB31B2A);
  static const Color crimsonFooter = Color(0xFFA91926);

  static const Color cocoaDark = Color(0xFF4A1C15);
  static const Color cocoaMid = Color(0xFF6B3E35);
  static const Color cocoaMuted = Color(0xFF8C665E);

  static const Color goldStar = Color(0xFFF5A623);
  static const Color badgeGoldBg = Color(0xFFFDF0CA);
  static const Color badgeGoldText = Color(0xFF8A570E);
  static const Color badgePinkBg = Color(0xFFFCD6DC);
  static const Color badgePinkText = Color(0xFFC21E3A);

  static const Color whatsappGreen = Color(0xFF21A64D);
  static const Color whatsappDark = Color(0xFF178B3D);
  static const Color openGreen = Color(0xFF22A94F);

  static LinearGradient get crimsonGradient => const LinearGradient(
        colors: [crimsonBright, crimsonPrimary],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      );

  static LinearGradient get whatsappGradient => const LinearGradient(
        colors: [Color(0xFF27B657), whatsappDark],
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
      );

  static List<BoxShadow> get softCardShadow => [
        BoxShadow(
          color: const Color(0xFF4A1C15).withValues(alpha: 0.07),
          blurRadius: 18,
          offset: const Offset(0, 6),
        ),
      ];

  static List<BoxShadow> get floatingShadow => [
        BoxShadow(
          color: const Color(0xFF4A1C15).withValues(alpha: 0.13),
          blurRadius: 20,
          offset: const Offset(0, 8),
        ),
      ];
}

class AppTypography {
  static TextStyle display({
    double size = 32,
    FontWeight weight = FontWeight.w700,
    Color color = AppColors.cocoaDark,
    double height = 1.15,
    double? letterSpacing,
  }) =>
      GoogleFonts.fredoka(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
        letterSpacing: letterSpacing,
      );

  static TextStyle script({
    double size = 36,
    Color color = AppColors.crimsonPrimary,
    double height = 1.15,
  }) =>
      GoogleFonts.pacifico(
        fontSize: size,
        color: color,
        height: height,
      );

  static TextStyle body({
    double size = 14,
    FontWeight weight = FontWeight.w600,
    Color color = AppColors.cocoaMid,
    double height = 1.4,
  }) =>
      GoogleFonts.nunito(
        fontSize: size,
        fontWeight: weight,
        color: color,
        height: height,
      );

  static TextStyle serifCredit({
    double size = 12.5,
    Color color = const Color(0xFFF0CE7A),
  }) =>
      GoogleFonts.playfairDisplay(
        fontSize: size,
        fontWeight: FontWeight.w700,
        color: color,
        letterSpacing: 0.2,
      );

  static ThemeData get themeData => ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.creamBg,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.crimsonPrimary,
          surface: AppColors.creamBg,
        ),
        fontFamily: GoogleFonts.nunito().fontFamily,
      );
}

Color parseHexColor(String hex, {Color fallback = AppColors.crimsonPrimary}) {
  final cleaned = hex.replaceAll('#', '').trim();
  if (cleaned.length == 6) {
    final val = int.tryParse('FF$cleaned', radix: 16);
    if (val != null) return Color(val);
  }
  return fallback;
}

String formatPrice(double price, String symbol) {
  final isWhole = price == price.roundToDouble();
  return '$symbol${isWhole ? price.toInt() : price.toStringAsFixed(2)}';
}
