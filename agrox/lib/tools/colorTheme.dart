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

// ── Dynamic Theme Toggle State ───────────────────────────────────────────
bool isDarkTheme = false;

const Color kSmartPrimary        = Color(0xFF447A9C); // Deep Ocean Steel Blue
Color get kSmartPrimarySoft      => isDarkTheme ? const Color(0x2E6BA6CC) : const Color(0x26447A9C);
const Color kSmartSecondary      = Color(0xFF7DA2C8); // Soft Steel Azure
const Color kSmartSecondarySoft  = Color(0x267DA2C8);
const Color kSmartAccent         = Color(0xFF8DBEDE); // Glacial Ice Sky
const Color kSmartAccentSoft     = Color(0x338DBEDE);
const Color kSmartDanger         = Color(0xFFEF4444); // Vibrant Coral Red
const Color kSmartDangerSoft     = Color(0x1AEF4444);
const Color kSmartPurple         = Color(0xFF7DA2C8);
const Color kSmartSuccess        = Color(0xFF10B981); // Crisp Mint Emerald
const Color kSmartSuccessSoft    = Color(0x2610B981);

// Light Mode Palette Constants
const Color _kLightTextMain      = Color(0xFF2A4B61);
const Color _kLightTextMuted     = Color(0xFF5C7F9B);
const Color _kLightBgBody        = Color(0xFFF0F3EC);
const Color _kLightSurface       = Color(0xFFD2E1E9);
const Color _kLightSurface2      = Color(0xFFC0D3DF);
const Color _kLightBorderSubtle  = Color(0xFFBCCDD8);

// Dark Mode AMOLED Black Palette Constants
const Color _kDarkTextMain       = Color(0xFFF1F5F9);
const Color _kDarkTextMuted      = Color(0xFF94A3B8);
const Color _kDarkBgBody         = Color(0xFF000000); // Pure AMOLED Black
const Color _kDarkSurface        = Color(0xFF0B0F14); // Deep AMOLED Card
const Color _kDarkSurface2       = Color(0xFF141A22); // Recessed AMOLED Well
const Color _kDarkBorderSubtle   = Color(0xFF222B36); // Crisp 1px AMOLED Border

// Typography & Canvas Tokens (Adaptive Light / Dark)
Color get kSmartTextMain         => isDarkTheme ? _kDarkTextMain : _kLightTextMain;
Color get kSmartTextMuted        => isDarkTheme ? _kDarkTextMuted : _kLightTextMuted;
Color get kSmartBgBody           => isDarkTheme ? _kDarkBgBody : _kLightBgBody;

// Card & Surface Tokens (Adaptive Light / Dark)
Color get kSmartSurface          => isDarkTheme ? _kDarkSurface : _kLightSurface;
Color get kSmartSurface2         => isDarkTheme ? _kDarkSurface2 : _kLightSurface2;
Color get kSmartSurfaceSolid     => kSmartSurface;
Color get kSmartSurface2Solid    => kSmartSurface2;
Color get kSmartSurfaceSunken    => kSmartSurface2;
Color get kSmartBorderSubtle     => isDarkTheme ? _kDarkBorderSubtle : _kLightBorderSubtle;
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

Color get kPrimary               => isDarkTheme ? const Color(0xFF6BA6CC) : kSmartPrimary;
const Color kPrimaryLight        = Color(0xFFD9E8F3);  // Soft Sky Wash
const Color kPrimaryVariant      = Color(0xFF335F7B);  // Deeper Ocean Steel
const Color kAccent              = kSmartDanger;       // #EF4444 (Pomegranate Ruby / Hero Button)
const Color kAccentVariant       = kSmartSecondary;    // #7DA2C8 (Steel Azure)
const Color kHighlight           = kSmartAccent;       // #8DBEDE (Ice Sky Glow)

// Produce & Climate Accents
const Color kPomoRuby            = kSmartDanger;       // #EF4444
const Color kPomoRubyLight       = Color(0xFFFFE5E5);
const Color kSunAmber            = Color(0xFFF59E0B);  // Solar Amber
const Color kSunAmberLight       = Color(0xFFFEF3C7);
const Color kWaterAqua           = kSmartAccent;       // #8DBEDE
const Color kSunlight            = Color(0xFFFEF9C3);

// Typography with WCAG AAA Contrast
Color get kTextPrimary           => kSmartTextMain;
Color get kTextSecondary         => kSmartTextMuted;
Color get kTextHint              => isDarkTheme ? const Color(0xFF6B89A0) : const Color(0xFF82A2BC);

// Legacy Aliases for Full Backward Compatibility
const Color kNordicJuniper       = kSmartPrimary;
const Color kElectricChartreuse  = kSmartAccent;
const Color kChartreuseLight     = Color(0xFFD9E8F3);
const Color kBloodOrange         = kSmartDanger;
const Color kSolarAmber          = Color(0xFFF59E0B);
const Color kGlacialAqua         = kSmartAccent;

const Color kFreshEmerald        = kSmartPrimary;
const Color kFreshEmeraldDark    = kSmartPrimary;
const Color kFreshEmeraldLight   = Color(0xFFD9E8F3);
const Color kFreshRuby           = kSmartDanger;
const Color kFreshRubyDark       = Color(0xFFDC2626);
const Color kFreshRubyLight      = Color(0xFFFFE5E5);
const Color kFreshAmber          = Color(0xFFF59E0B);
const Color kFreshAmberDark      = Color(0xFFD97706);
const Color kFreshAmberLight     = Color(0xFFFEF3C7);
const Color kFreshAqua           = kSmartAccent;
const Color kFreshAquaDark       = kSmartPrimary;
const Color kFreshAquaLight      = Color(0xFFE8F3FA);

const Color kColorTerracotta     = kSmartDanger;
const Color kColorApricot        = Color(0xFFF59E0B);
const Color kColorCream          = Color(0xFFFEF9C3);
const Color kColorSage           = kSmartPrimary;

const Color kTerracotta          = kSmartDanger;
const Color kApricot             = Color(0xFFF59E0B);
const Color kCream               = Color(0xFFFEF9C3);
const Color kSage                = kSmartPrimary;

Color get kIcon                  => kPrimary;
Color get kInputBackground       => isDarkTheme ? const Color(0xFF1B2B37) : const Color(0xFFEDF4F9);
Color get kInputBorder           => kSmartBorderSubtle;
Color get kMessageText           => kSmartTextMain;
Color get kSentMessage           => isDarkTheme ? const Color(0xFF1F3545) : const Color(0xFFE2EEF8);
Color get kReceivedMessage       => isDarkTheme ? const Color(0xFF17242E) : const Color(0xFFFFFFFF);

// ── SmartSpend Design Tokens ─────────────────────────────────────────────
class AgroColors {
  static Color get primary => kPrimary;
  static const Color primaryLight = kSmartAccent;
  static const Color primaryDark = kPrimaryVariant;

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
  static const Color hydroAqua = kSmartAccent;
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
          onTap: onTap,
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
          onTap: onPressed,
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
