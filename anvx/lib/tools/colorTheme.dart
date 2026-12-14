import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';

// ── SmartSpend-flutter Design System ──────────────────────────────────────
// Exact Light Mode ('ocean') palette & container tokens from SmartSpend-flutter
//
// • Background:       #F0F3EC (Warm-Glacial Alabaster Canvas)
// • Surface (Cards):  #D2E1E9 (Glacial Steel-Blue Card Surface)
// • Surface-2 (Well): #C0D3DF (Recessed Glacial Steel-Blue Well/Input)
// • Border Subtle:    #BCCDD8 (Crisp 1.0px Card Border)
// • Primary Main:     #447A9C (Deep Ocean Steel Blue)
// • Primary Soft:     #447A9C26 (15% soft tint)
// • Secondary Main:   #7DA2C8 (Soft Steel Azure)
// • Secondary Soft:   #7DA2C826
// • Accent Main:      #8DBEDE (Glacial Ice Sky)
// • Accent Soft:      #8DBEDE33
// • Danger Main:      #EF4444 (Vibrant Coral Red)
// • Danger Soft:      #EF44441A
// • Success Main:     #10B981 (Crisp Mint Emerald)
// • Success Soft:     #10B98126
// • Text Main:        #2A4B61 (Deep Marine Navy)
// • Text Muted:       #5C7F9B (Muted Steel Slate)

class AppColorTheme {
  final String id;
  final String name;
  final String subtitle;
  final Color primary;
  final Color darkPrimary;
  final Color secondary;
  final Color accent;
  final Color lightBg;
  final Color lightSurface;
  final Color lightSurface2;
  final Color lightBorder;
  final Color lightTextMain;
  final Color lightTextMuted;
  final Color darkBg;
  final Color darkSurface;
  final Color darkSurface2;
  final Color darkBorder;

  const AppColorTheme({
    required this.id,
    required this.name,
    required this.subtitle,
    required this.primary,
    required this.darkPrimary,
    required this.secondary,
    required this.accent,
    required this.lightBg,
    required this.lightSurface,
    required this.lightSurface2,
    required this.lightBorder,
    required this.lightTextMain,
    required this.lightTextMuted,
    required this.darkBg,
    required this.darkSurface,
    required this.darkSurface2,
    required this.darkBorder,
  });
}

const List<AppColorTheme> kAppColorThemes = [
  AppColorTheme(
    id: 'ocean',
    name: 'Glacial Ocean',
    subtitle: 'Default steel-blue slate',
    primary: Color(0xFF447A9C),
    darkPrimary: Color(0xFF7DA4BF),
    secondary: Color(0xFF7DA2C8),
    accent: Color(0xFF8DBEDE),
    lightBg: Color(0xFFF0F3EC),
    lightSurface: Color(0xFFD2E1E9),
    lightSurface2: Color(0xFFC0D3DF),
    lightBorder: Color(0xFFBCCDD8),
    lightTextMain: Color(0xFF2A4B61),
    lightTextMuted: Color(0xFF5C7F9B),
    darkBg: Color(0xFF000000),
    darkSurface: Color(0xFF0B0F14),
    darkSurface2: Color(0xFF141A22),
    darkBorder: Color(0xFF222B36),
  ),
  AppColorTheme(
    id: 'emerald_forest',
    name: 'Emerald Dew',
    subtitle: 'Eucalyptus & deep pine',
    primary: Color(0xFF3E8E7E),
    darkPrimary: Color(0xFF7AA899),
    secondary: Color(0xFF285950),
    accent: Color(0xFFA9CDB8),
    lightBg: Color(0xFFE4EEEA),
    lightSurface: Color(0xFFC5DDD0),
    lightSurface2: Color(0xFFA9CDB8),
    lightBorder: Color(0xFF96B9A6),
    lightTextMain: Color(0xFF123B36),
    lightTextMuted: Color(0xFF35635B),
    darkBg: Color(0xFF0B1C19),
    darkSurface: Color(0xFF122C28),
    darkSurface2: Color(0xFF1A3D37),
    darkBorder: Color(0xFF28554E),
  ),
  AppColorTheme(
    id: 'orchard_harvest',
    name: 'Ruby Harvest',
    subtitle: 'Muted sage, oat & crimson',
    primary: Color(0xFFB34747),
    darkPrimary: Color(0xFFC27A7A),
    secondary: Color(0xFF5C2323),
    accent: Color(0xFFB7DABB),
    lightBg: Color(0xFFC9DFCB),
    lightSurface: Color(0xFFEBF0D3),
    lightSurface2: Color(0xFFD7E2BE),
    lightBorder: Color(0xFFAEC5AE),
    lightTextMain: Color(0xFF421616),
    lightTextMuted: Color(0xFF6E3B3B),
    darkBg: Color(0xFF190C0C),
    darkSurface: Color(0xFF271313),
    darkSurface2: Color(0xFF381C1C),
    darkBorder: Color(0xFF522A2A),
  ),
  AppColorTheme(
    id: 'coastal_coral',
    name: 'Coastal Coral',
    subtitle: 'Slate teal & soft terracotta',
    primary: Color(0xFF194350),
    darkPrimary: Color(0xFFC98B86),
    secondary: Color(0xFFD97D77),
    accent: Color(0xFF9DBEB8),
    lightBg: Color(0xFFB7CECA),
    lightSurface: Color(0xFFF0DDD6),
    lightSurface2: Color(0xFFE3C6BC),
    lightBorder: Color(0xFF9AB4AF),
    lightTextMain: Color(0xFF194350),
    lightTextMuted: Color(0xFF3B626E),
    darkBg: Color(0xFF0E2127),
    darkSurface: Color(0xFF16323B),
    darkSurface2: Color(0xFF1F4551),
    darkBorder: Color(0xFF2F5E6D),
  ),
  AppColorTheme(
    id: 'desert_wheat',
    name: 'Desert Wheat',
    subtitle: 'Warm parchment, ochre & slate',
    primary: Color(0xFFB07243),
    darkPrimary: Color(0xFFC49A76),
    secondary: Color(0xFF729AA7),
    accent: Color(0xFF86B0BD),
    lightBg: Color(0xFFF3E6D4),
    lightSurface: Color(0xFFE3D8CA),
    lightSurface2: Color(0xFFC8D3D6),
    lightBorder: Color(0xFFC2B7A8),
    lightTextMain: Color(0xFF3D291C),
    lightTextMuted: Color(0xFF665143),
    darkBg: Color(0xFF16120F),
    darkSurface: Color(0xFF231D18),
    darkSurface2: Color(0xFF302821),
    darkBorder: Color(0xFF45392F),
  ),
  AppColorTheme(
    id: 'warm_terracotta',
    name: 'Warm Clay',
    subtitle: 'Stone, alabaster & clay',
    primary: Color(0xFFA66C50),
    darkPrimary: Color(0xFFBA8C74),
    secondary: Color(0xFF4A4947),
    accent: Color(0xFFD8D2C2),
    lightBg: Color(0xFFE0DBD0),
    lightSurface: Color(0xFFF6F2E9),
    lightSurface2: Color(0xFFD2CCBE),
    lightBorder: Color(0xFFBEB7A6),
    lightTextMain: Color(0xFF3E3D3B),
    lightTextMuted: Color(0xFF68625C),
    darkBg: Color(0xFF191817),
    darkSurface: Color(0xFF262523),
    darkSurface2: Color(0xFF34322F),
    darkBorder: Color(0xFF4A4743),
  ),
  AppColorTheme(
    id: 'sage_mist',
    name: 'Sage Mist',
    subtitle: 'Oat, eucalyptus & slate',
    primary: Color(0xFF688385),
    darkPrimary: Color(0xFF8FA899),
    secondary: Color(0xFF83A38E),
    accent: Color(0xFFB4CFB0),
    lightBg: Color(0xFFE5E3C9),
    lightSurface: Color(0xFFC8D7C1),
    lightSurface2: Color(0xFFB0C5AD),
    lightBorder: Color(0xFF9BB29B),
    lightTextMain: Color(0xFF263638),
    lightTextMuted: Color(0xFF4B6264),
    darkBg: Color(0xFF131A1B),
    darkSurface: Color(0xFF1D2729),
    darkSurface2: Color(0xFF283638),
    darkBorder: Color(0xFF3B4D50),
  ),
];

// ── Dynamic Theme Toggle State ───────────────────────────────────────────
bool isDarkTheme = false;
String activeThemeId = 'sage_mist';

AppColorTheme get activeColorTheme => kAppColorThemes.firstWhere(
      (t) => t.id == activeThemeId,
      orElse: () => kAppColorThemes.last,
    );

Color get kSmartPrimary        => isDarkTheme ? activeColorTheme.darkPrimary : activeColorTheme.primary;
Color get kSmartPrimarySoft    => kSmartPrimary.withValues(alpha: isDarkTheme ? 0.14 : 0.15);
Color get kSmartSecondary      => isDarkTheme ? const Color(0xFF7C8794) : activeColorTheme.secondary;
Color get kSmartSecondarySoft  => kSmartSecondary.withValues(alpha: isDarkTheme ? 0.12 : 0.16);
Color get kSmartAccent         => isDarkTheme ? activeColorTheme.darkPrimary.withValues(alpha: 0.75) : activeColorTheme.accent;
Color get kSmartAccentSoft     => kSmartAccent.withValues(alpha: isDarkTheme ? 0.14 : 0.22);
const Color kSmartDanger         = Color(0xFFEF4444); // Vibrant Coral Red
const Color kSmartDangerSoft     = Color(0x1AEF4444);
Color get kSmartPurple         => kSmartSecondary;
const Color kSmartSuccess        = Color(0xFF10B981); // Crisp Mint Emerald
const Color kSmartSuccessSoft    = Color(0x2610B981);

// Dark Mode True AMOLED Palette Constants
const Color _kDarkTextMain       = Color(0xFFECEFF4);
const Color _kDarkTextMuted      = Color(0xFF8B95A5);
const Color _kAmoledBg           = Color(0xFF000000);
const Color _kAmoledSurface      = Color(0xFF0B0D0F);
const Color _kAmoledSurface2     = Color(0xFF14171B);
const Color _kAmoledBorder       = Color(0xFF21262D);

// Typography & Canvas Tokens (Adaptive Light / True AMOLED Dark)
Color get kSmartTextMain         => isDarkTheme ? _kDarkTextMain : activeColorTheme.lightTextMain;
Color get kSmartTextMuted        => isDarkTheme ? _kDarkTextMuted : activeColorTheme.lightTextMuted;
Color get kSmartBgBody           => isDarkTheme ? _kAmoledBg : activeColorTheme.lightBg;

// Card & Surface Tokens (Adaptive Light / True AMOLED Dark)
Color get kSmartSurface          => isDarkTheme ? _kAmoledSurface : activeColorTheme.lightSurface;
Color get kSmartSurface2         => isDarkTheme ? _kAmoledSurface2 : activeColorTheme.lightSurface2;
Color get kSmartSurfaceSolid     => kSmartSurface;
Color get kSmartSurface2Solid    => kSmartSurface2;
Color get kSmartSurfaceSunken    => kSmartSurface2;
Color get kSmartBorderSubtle     => isDarkTheme ? _kAmoledBorder : activeColorTheme.lightBorder;
Color get kSmartBorderGlow       => kSmartBorderSubtle;

// ── Scan Fruit & Diagnostic Hero Action Color ──────────────────────────────
// A rich, aesthetic, high-contrast Pomegranate Jewel Ruby (#A81D39)
// Tested contrast: 7.24:1 on white text (WCAG AAA) & 5.76:1 against card surface (WCAG AA).
const Color kScanAction          = Color(0xFFA81D39); // Deep Pomegranate Ruby
const Color kScanActionLight     = Color(0xFFC7254E); // Radiant Ruby Bevel Highlight
const Color kScanActionSoft      = Color(0x22A81D39); // 13% Translucent Soft Tint
const Color kScanActionGlow      = Color(0x55A81D39); // Luminous Glow Shadow

// ── Semantic AnvX Aliases Mapped to SmartSpend ───────────────────────────
Color get kBackground            => kSmartBgBody;
Color get kSurface               => kSmartSurface;
Color get kSurfaceElevated       => kSmartSurface2;
Color get kSurfaceSunken         => kSmartSurfaceSunken;
Color get kDivider               => kSmartBorderSubtle;

Color get kPrimary               => isDarkTheme ? activeColorTheme.darkPrimary : kSmartPrimary;
Color get kPrimaryLight          => activeColorTheme.lightSurface;
Color get kPrimaryVariant        => activeColorTheme.primary;
const Color kAccent              = kSmartDanger;       // #EF4444 (Pomegranate Ruby / Hero Button)
Color get kAccentVariant         => kSmartSecondary;    // Steel Azure
Color get kHighlight             => kSmartAccent;       // Ice Sky Glow

// Produce & Climate Accents
const Color kPomoRuby            = kSmartDanger;       // #EF4444
const Color kPomoRubyLight       = Color(0xFFFFE5E5);
const Color kSunAmber            = Color(0xFFF59E0B);  // Solar Amber
const Color kSunAmberLight       = Color(0xFFFEF3C7);
Color get kWaterAqua             => kSmartAccent;
const Color kSunlight            = Color(0xFFFEF9C3);

// Typography with WCAG AAA Contrast
Color get kTextPrimary           => kSmartTextMain;
Color get kTextSecondary         => kSmartTextMuted;
Color get kTextHint              => isDarkTheme ? const Color(0xFF6B89A0) : activeColorTheme.lightTextMuted.withValues(alpha: 0.72);

// Legacy Aliases for Full Backward Compatibility
Color get kNordicJuniper         => kSmartPrimary;
Color get kElectricChartreuse    => kSmartAccent;
const Color kChartreuseLight     = Color(0xFFD9E8F3);
const Color kBloodOrange         = kSmartDanger;
const Color kSolarAmber          = Color(0xFFF59E0B);
Color get kGlacialAqua           => kSmartAccent;

Color get kFreshEmerald          => kSmartPrimary;
Color get kFreshEmeraldDark      => kSmartPrimary;
const Color kFreshEmeraldLight   = Color(0xFFD9E8F3);
const Color kFreshRuby           = kSmartDanger;
const Color kFreshRubyDark       = Color(0xFFDC2626);
const Color kFreshRubyLight      = Color(0xFFFFE5E5);
const Color kFreshAmber          = Color(0xFFF59E0B);
const Color kFreshAmberDark      = Color(0xFFD97706);
const Color kFreshAmberLight     = Color(0xFFFEF3C7);
Color get kFreshAqua             => kSmartAccent;
Color get kFreshAquaDark         => kSmartPrimary;
const Color kFreshAquaLight      = Color(0xFFE8F3FA);

const Color kColorTerracotta     = kSmartDanger;
const Color kColorApricot        = Color(0xFFF59E0B);
const Color kColorCream          = Color(0xFFFEF9C3);
Color get kColorSage             => kSmartPrimary;

const Color kTerracotta          = kSmartDanger;
const Color kApricot             = Color(0xFFF59E0B);
const Color kCream               = Color(0xFFFEF9C3);
Color get kSage                  => kSmartPrimary;

Color get kIcon                  => kPrimary;
Color get kInputBackground       => isDarkTheme ? const Color(0xFF1B2B37) : const Color(0xFFEDF4F9);
Color get kInputBorder           => kSmartBorderSubtle;
Color get kMessageText           => kSmartTextMain;
Color get kSentMessage           => isDarkTheme ? const Color(0xFF1F3545) : const Color(0xFFE2EEF8);
Color get kReceivedMessage       => isDarkTheme ? const Color(0xFF17242E) : const Color(0xFFFFFFFF);

// ── SmartSpend Design Tokens ─────────────────────────────────────────────
class AgroColors {
  static Color get primary => kPrimary;
  static Color get primaryLight => kSmartAccent;
  static Color get primaryDark => kPrimaryVariant;

  static Color get bgDark => kSmartBgBody;
  static Color get bgCard => kSmartSurface;
  static Color get bgCardElevated => kSmartSurface;
  static Color get border => kSmartBorderSubtle;
  static Color get borderLight => kInputBorder;

  static Color get textPrimary => kSmartTextMain;
  static Color get textSecondary => kSmartTextMuted;
  static Color get textMuted => kTextHint;
  static const Color textInverse = Colors.white;

  static const Color pomoRuby = kSmartDanger;
  static const Color sunAmber = Color(0xFFF59E0B);
  static Color get hydroAqua => kSmartAccent;
  static const Color sunCream = Color(0xFFFEF9C3);

  static const Color statusHealthy = Color(0xFF10B981);
  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusDanger = kSmartDanger;
}

// ── SmartSpend-flutter Flat Glacial Card Container ────────────────────────
// Matches SmartSpend-flutter: solid colors.surface (#D2E1E9) or surface2 (#C0D3DF)
// with crisp 1px colors.borderSubtle (#BCCDD8) border and zero shadow clutter.
class SkeuoCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final Color? color;
  final bool isSunken;
  final Border? border;
  final VoidCallback? onTap;

  const SkeuoCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 16,
    this.color,
    this.isSunken = false,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final baseColor = color ?? (isSunken ? kSmartSurface2 : kSmartSurface);
    final borderColor = kSmartBorderSubtle; // #BCCDD8

    Widget inner = Container(
      padding: padding ?? const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: baseColor,
        borderRadius: BorderRadius.circular(borderRadius),
        border: border ??
            Border.all(
              color: borderColor,
              width: 1.0,
            ),
      ),
      child: child,
    );

    if (onTap != null) {
      inner = Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () {
            AppHaptics.select();
            onTap!();
          },
          borderRadius: BorderRadius.circular(borderRadius),
          child: inner,
        ),
      );
    }

    if (margin != null) {
      inner = Padding(padding: margin!, child: inner);
    }

    return inner;
  }
}

// ── Drop-In Compatibility Adapter (GlassCard -> SkeuoCard) ────────────────
class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double borderRadius;
  final double blur;
  final Color? tint;
  final double opacity;
  final Border? border;
  final VoidCallback? onTap;

  const GlassCard({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.borderRadius = 24,
    this.blur = 20,
    this.tint,
    this.opacity = 0.72,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return SkeuoCard(
      padding: padding,
      margin: margin,
      borderRadius: borderRadius,
      color: tint?.withValues(alpha: opacity),
      border: border,
      onTap: onTap,
      child: child,
    );
  }
}

// ── SmartSpend-flutter Clean Canvas Backdrop ──────────────────────────────
// Matches SmartSpend-flutter's crisp #F0F3EC background canvas
class GlassBackdrop extends StatelessWidget {
  final Widget child;

  const GlassBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: kBackground,
      child: child,
    );
  }
}

// ── SmartSpend-flutter Tactile Action Button ──────────────────────────────
class SkeuoButton extends StatelessWidget {
  final Widget child;
  final VoidCallback? onPressed;
  final Color? color;
  final double borderRadius;
  final EdgeInsetsGeometry padding;

  const SkeuoButton({
    super.key,
    required this.child,
    this.onPressed,
    this.color,
    this.borderRadius = 14,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  });

  @override
  Widget build(BuildContext context) {
    final btnColor = color ?? kPrimary;

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: btnColor,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius),
        child: InkWell(
          onTap: onPressed == null
              ? null
              : () {
                  AppHaptics.tap();
                  onPressed!();
                },
          borderRadius: BorderRadius.circular(borderRadius),
          child: Padding(
            padding: padding,
            child: child,
          ),
        ),
      ),
    );
  }
}
