import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:agrox/main.dart';
import 'package:agrox/tools/colorTheme.dart';

void main() {
  testWidgets('AgroX SmartSpend AI color theme smoke test', (WidgetTester tester) async {
    // Verify fonts
    final josefin = GoogleFonts.josefinSans();
    final moirai = GoogleFonts.moiraiOne();
    expect(josefin, isNotNull);
    expect(moirai, isNotNull);

    // Verify exact SmartSpend AI palette tokens (from https://smartspend.astronkar.in)
    expect(kSmartPrimary, const Color(0xFF447A9C));
    expect(kSmartSecondary, const Color(0xFF7DA2C8));
    expect(kSmartAccent, const Color(0xFF8DBEDE));
    expect(kSmartDanger, const Color(0xFFEF4444));
    expect(kSmartSuccess, const Color(0xFF10B981));
    expect(kSmartTextMain, const Color(0xFF2A4B61));
    expect(kSmartBgBody, const Color(0xFFF6F9FC));
    expect(kBackground, const Color(0xFFF6F9FC));
    expect(kSmartSurface, const Color(0x598DBEDE));
    expect(kSmartBorderSubtle, const Color(0x998DBEDE));
    expect(kSurface, const Color(0x598DBEDE));
    expect(kScanAction, const Color(0xFFA81D39));

    await tester.pumpWidget(const MainApp());
    expect(find.text('Agro'), findsOneWidget);
    expect(find.text('X'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });
}
