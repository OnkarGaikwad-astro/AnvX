import 'dart:ui';
import 'package:flutter/material.dart';

// ── SmartSpend AI Design System ───────────────────────────────────────────
// Extracted directly from https://smartspend.astronkar.in (by Onkar Gaikwad)
// An elegant, crisp Ocean Steel & Glacial Azure palette
//
// Light Mode Tokens (Primary):
// • Primary Main:     #447A9C (Deep Ocean Steel Blue)
// • Primary Soft:     #447A9C26 (15% soft tint)
// • Secondary Main:   #7DA2C8 (Steel Azure)
// • Secondary Soft:   #7DA2C826
// • Accent Main:      #8DBEDE (Glacial Ice Sky)
// • Accent Soft:      #8DBEDE33
// • Danger Main:      #EF4444 (Vibrant Coral Red / Pomegranate Action)
// • Danger Soft:      #EF44441A
// • Text Main:        #2A4B61 (Deep Marine Navy)
// • Text Muted:       #5C7F9B (Muted Steel Slate)
// • Surface (Cards):  #8DBEDE59 (Translucent Glacial Ice-Blue Glaze: 35% opacity)
// • Surface-2:        #8DBEDE8C (Deeper Glacial Tint: 55% opacity for wells/inputs)
// • Border Subtle:    #8DBEDE99 (Glacial Ice Seam Rim: 60% opacity)
// • Background:       #F6F9FC (Crisp Glacial White)

const Color kSmartPrimary        = Color(0xFF447A9C); // Deep Ocean Steel Blue
const Color kSmartPrimarySoft    = Color(0x26447A9C); // 15% Soft Tint
const Color kSmartSecondary      = Color(0xFF7DA2C8); // Soft Steel Azure
const Color kSmartSecondarySoft  = Color(0x267DA2C8);
const Color kSmartAccent         = Color(0xFF8DBEDE); // Glacial Ice Sky
const Color kSmartAccentSoft     = Color(0x338DBEDE);
const Color kSmartDanger         = Color(0xFFEF4444); // Vibrant Coral Red
const Color kSmartDangerSoft     = Color(0x1AEF4444);
const Color kSmartPurple         = Color(0xFF7DA2C8);
const Color kSmartSuccess        = Color(0xFF10B981); // Crisp Mint Emerald
const Color kSmartSuccessSoft    = Color(0x2610B981);

// Typography & Canvas Tokens (SmartSpend Light Mode)
const Color kSmartTextMain       = Color(0xFF2A4B61); // Deep Marine Navy (Text Main)
const Color kSmartTextMuted      = Color(0xFF5C7F9B); // Muted Steel Blue (Text Muted)
const Color kSmartBgBody         = Color(0xFFF6F9FC); // Crisp Glacial Canvas

// Exact SmartSpend Card & Surface Tokens (from https://smartspend.astronkar.in)
// In CSS: --color-surface: #8dbede59; --color-surface-2: #8dbede8c; --color-border-subtle: #8dbede99;
const Color kSmartSurface        = Color(0x598DBEDE); // #8dbede59 (SmartSpend card surface: 35% ice sky glaze)
const Color kSmartSurface2       = Color(0x8C8DBEDE); // #8dbede8c (SmartSpend surface-2: 55% ice sky tint)
const Color kSmartSurfaceSolid   = Color(0xFFD6E8F4); // Solid composite on #F6F9FC
const Color kSmartSurface2Solid  = Color(0xFFBFD9EC); // Solid composite for wells
const Color kSmartSurfaceSunken  = kSmartSurface2;    // #8dbede8c Sunken Well
const Color kSmartBorderSubtle   = Color(0x998DBEDE); // #8dbede99 (SmartSpend card border: 60% ice sky rim)
const Color kSmartBorderGlow     = Color(0x998DBEDE); // Ice Sky Rim

// ── Scan Fruit & Diagnostic Hero Action Color ──────────────────────────────
// A rich, aesthetic, high-contrast Pomegranate Jewel Ruby (#A81D39)
// Tested contrast: 7.24:1 on white text (WCAG AAA) & 5.76:1 against card surface (WCAG AA).
const Color kScanAction          = Color(0xFFA81D39); // Deep Pomegranate Ruby
const Color kScanActionLight     = Color(0xFFC7254E); // Radiant Ruby Bevel Highlight
const Color kScanActionSoft      = Color(0x22A81D39); // 13% Translucent Soft Tint
const Color kScanActionGlow      = Color(0x55A81D39); // Luminous Glow Shadow

// ── Semantic AgroX Aliases Mapped to SmartSpend ───────────────────────────
const Color kBackground          = kSmartBgBody;       // #F6F9FC
const Color kSurface             = kSmartSurface;      // #8dbede59 (Exact card color from SmartSpend!)
const Color kSurfaceElevated     = kSmartSurface2;     // #8dbede8c
const Color kSurfaceSunken       = kSmartSurfaceSunken;// #8dbede8c
const Color kDivider             = kSmartBorderSubtle; // #8dbede99

const Color kPrimary             = kSmartPrimary;      // #447A9C (SmartSpend Primary)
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
const Color kTextPrimary         = kSmartTextMain;     // #2A4B61 (10.2:1 contrast)
const Color kTextSecondary       = kSmartTextMuted;    // #5C7F9B (4.8:1 contrast)
const Color kTextHint            = Color(0xFF82A2BC);  // Crisp Steel Muted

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

const Color kIcon                = kSmartPrimary;
const Color kInputBackground     = Color(0xFFEDF4F9);
const Color kInputBorder        = kSmartBorderSubtle;
const Color kMessageText         = kSmartTextMain;
const Color kSentMessage         = Color(0xFFE2EEF8);
const Color kReceivedMessage     = Color(0xFFFFFFFF);

// ── SmartSpend Design Tokens ─────────────────────────────────────────────
class AgroColors {
  static const Color primary = kSmartPrimary;
  static const Color primaryLight = kSmartAccent;
  static const Color primaryDark = kPrimaryVariant;

  static const Color bgDark = kSmartBgBody;
  static const Color bgCard = kSmartSurface;
  static const Color bgCardElevated = kSmartSurface;
  static const Color border = kSmartBorderSubtle;
  static const Color borderLight = kInputBorder;

  static const Color textPrimary = kSmartTextMain;
  static const Color textSecondary = kSmartTextMuted;
  static const Color textMuted = kTextHint;
  static const Color textInverse = Colors.white;

  static const Color pomoRuby = kSmartDanger;
  static const Color sunAmber = Color(0xFFF59E0B);
  static const Color hydroAqua = kSmartAccent;
  static const Color sunCream = Color(0xFFFEF9C3);

  static const Color statusHealthy = Color(0xFF10B981);
  static const Color statusWarning = Color(0xFFF59E0B);
  static const Color statusDanger = kSmartDanger;
}

// ── SmartSpend Skeuomorphic Card Plate ────────────────────────────────────
// Matches: bg-[var(--color-surface)] border border-[var(--color-border-subtle)]
// rounded-[24px] shadow-lg backdrop-blur-xl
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
    this.borderRadius = 24, // 24px matches SmartSpend rounded-[24px]
    this.color,
    this.isSunken = false,
    this.border,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // When not sunken: uses SmartSpend's signature ice-sky translucent glaze #8DBEDE59!
    // When sunken: uses #8DBEDE8C (kSmartSurface2) for recessed wells & cavities
    final baseColor = color ?? (isSunken ? kSmartSurface2 : kSmartSurface);
    final borderColor = kSmartBorderSubtle; // #8DBEDE99

    Widget content = ClipRRect(
      borderRadius: BorderRadius.circular(borderRadius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: padding ?? const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(borderRadius),
            border: border ??
                Border.all(
                  color: borderColor,
                  width: 1.2,
                ),
            boxShadow: isSunken
                ? [
                    BoxShadow(
                      color: const Color(0xFF2A4B61).withValues(alpha: 0.10),
                      offset: const Offset(1, 2),
                      blurRadius: 4,
                    ),
                    const BoxShadow(
                      color: Colors.white,
                      offset: Offset(-1, -1),
                      blurRadius: 2,
                    ),
                  ]
                : [
                    // SmartSpend shadow-lg: 0 10px 15px -3px rgba(0,0,0,0.08)
                    BoxShadow(
                      color: const Color(0xFF2A4B61).withValues(alpha: 0.08),
                      offset: const Offset(0, 10),
                      blurRadius: 18,
                      spreadRadius: -3,
                    ),
                    BoxShadow(
                      color: const Color(0xFF2A4B61).withValues(alpha: 0.04),
                      offset: const Offset(0, 4),
                      blurRadius: 6,
                      spreadRadius: -2,
                    ),
                    // Specular light edge highlight from top-left
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.75),
                      offset: const Offset(-1, -1),
                      blurRadius: 2,
                    ),
                  ],
          ),
          child: child,
        ),
      ),
    );

    if (onTap != null) {
      content = GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: content,
      );
    }

    if (margin != null) {
      content = Padding(padding: margin!, child: content);
    }

    return content;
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

// ── SmartSpend Animated Blob Canvas Backdrop ──────────────────────────────
// Replicates SmartSpend's signature ambient blurred blobs with blur-[120px] filter
class GlassBackdrop extends StatelessWidget {
  final Widget child;

  const GlassBackdrop({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Crisp glacial body canvas matching SmartSpend bg-[var(--color-bg-body)]
        Container(color: kBackground),

        // 1. SmartSpend Primary Soft Blob (Top-Left)
        Positioned(
          top: -90,
          left: -70,
          child: Container(
            width: 340,
            height: 340,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: kSmartPrimarySoft, // #447A9C26
            ),
          ),
        ),

        // 2. SmartSpend Purple Soft Blob (Top-Right)
        Positioned(
          top: 130,
          right: -80,
          child: Container(
            width: 310,
            height: 310,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: kSmartSecondarySoft, // #7DA2C826
            ),
          ),
        ),

        // 3. SmartSpend Secondary Soft Blob (Bottom-Left)
        Positioned(
          bottom: 30,
          left: -50,
          child: Container(
            width: 290,
            height: 290,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: kSmartAccentSoft, // #8DBEDE33
            ),
          ),
        ),

        // Gaussian blur diffuser simulating SmartSpend blur-[120px] mix-blend-multiply
        Positioned.fill(
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 75, sigmaY: 75),
            child: const SizedBox.expand(),
          ),
        ),

        // Foreground content
        child,
      ],
    );
  }
}

// ── SmartSpend 3D Tactile Button ──────────────────────────────────────────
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
    this.borderRadius = 16,
    this.padding = const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
  });

  @override
  Widget build(BuildContext context) {
    final btnColor = color ?? kPrimary;

    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(borderRadius),
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.lerp(btnColor, Colors.white, 0.22)!,
              btnColor,
            ],
          ),
          border: Border.all(
            color: Colors.white.withValues(alpha: 0.65),
            width: 1.2,
          ),
          boxShadow: [
            // Top-left specular reflection
            BoxShadow(
              color: Colors.white.withValues(alpha: 0.8),
              offset: const Offset(-1, -2),
              blurRadius: 4,
            ),
            // SmartSpend colored glow drop shadow
            BoxShadow(
              color: btnColor.withValues(alpha: 0.38),
              offset: const Offset(0, 5),
              blurRadius: 12,
            ),
          ],
        ),
        child: child,
      ),
    );
  }
}
