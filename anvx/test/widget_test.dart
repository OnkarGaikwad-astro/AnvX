import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:anvx/main.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/colorTheme.dart';

void main() {
  testWidgets('AnvX SmartSpend AI color theme smoke test', (WidgetTester tester) async {
    // Verify fonts
    final josefin = GoogleFonts.josefinSans();
    final moirai = GoogleFonts.moiraiOne();
    expect(josefin, isNotNull);
    expect(moirai, isNotNull);

    // Verify exact SmartSpend-flutter 'ocean' palette tokens
    expect(kSmartPrimary, const Color(0xFF447A9C));
    expect(kSmartSecondary, const Color(0xFF7DA2C8));
    expect(kSmartAccent, const Color(0xFF8DBEDE));
    expect(kSmartDanger, const Color(0xFFEF4444));
    expect(kSmartSuccess, const Color(0xFF10B981));
    expect(kSmartTextMain, const Color(0xFF2A4B61));
    expect(kSmartBgBody, const Color(0xFFF0F3EC));
    expect(kBackground, const Color(0xFFF0F3EC));
    expect(kSmartSurface, const Color(0xFFD2E1E9));
    expect(kSmartSurface2, const Color(0xFFC0D3DF));
    expect(kSmartBorderSubtle, const Color(0xFFBCCDD8));
    expect(kSurface, const Color(0xFFD2E1E9));
    expect(kScanAction, const Color(0xFFA81D39));

    await tester.pumpWidget(const MainApp());
    expect(find.text('Anv'), findsOneWidget);
    expect(find.text('X'), findsOneWidget);
    expect(find.text('Sign In / Register with Email'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue as Guest'), findsOneWidget);
    expect(find.byType(Image), findsWidgets);
  });

  testWidgets('AnvX narrow screen layout - Home tab', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(348, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MainApp(skipLogin: true));
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('AnvX narrow screen layout - Market tab', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(348, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MainApp(skipLogin: true));
    await tester.pump(const Duration(milliseconds: 100));
    tester.takeException(); // clear initial

    await tester.tap(find.text('Market').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('AnvX narrow screen layout - Schedule tab', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(348, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MainApp(skipLogin: true));
    await tester.pump(const Duration(milliseconds: 100));
    tester.takeException();

    await tester.tap(find.text('Schedule').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('AnvX narrow screen layout - Diagnose tab', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(348, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MainApp(skipLogin: true));
    await tester.pump(const Duration(milliseconds: 100));
    tester.takeException();

    await tester.tap(find.text('Scan').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
  });

  testWidgets('AnvX narrow screen layout - Farm via Settings', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(348, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MainApp(skipLogin: true));
    await tester.pump(const Duration(milliseconds: 100));
    tester.takeException();

    await tester.tap(find.byKey(const Key('profile_avatar_btn')));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('My Farm & Sensors'), findsOneWidget);
    await tester.tap(find.text('My Farm & Sensors'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
  });

  testWidgets('Home drip card visibility toggles via AppState', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp(skipLogin: true));
    await tester.pump(const Duration(milliseconds: 200));

    await AppState.instance.setHomeCardVisibility('drip', true);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Smart Drip System'), findsOneWidget);

    await AppState.instance.setHomeCardVisibility('drip', false);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Smart Drip System'), findsNothing);
  });

  testWidgets('Dark theme toggles between Light and Dark Ocean Slate palettes', (WidgetTester tester) async {
    await tester.pumpWidget(const MainApp(skipLogin: true));
    await tester.pump(const Duration(milliseconds: 200));

    expect(kBackground, const Color(0xFFF0F3EC));

    await AppState.instance.toggleDarkMode(true);
    await tester.pump(const Duration(milliseconds: 200));
    expect(isDarkTheme, isTrue);
    expect(kBackground, const Color(0xFF000000));
    expect(kSmartSurface, const Color(0xFF0B0F14));
    expect(tester.takeException(), isNull);

    await AppState.instance.toggleDarkMode(false);
    await tester.pump(const Duration(milliseconds: 200));
    expect(isDarkTheme, isFalse);
    expect(kBackground, const Color(0xFFF0F3EC));
  });

  testWidgets('Community Chat tab and thread reply flow', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MainApp(skipLogin: true));
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Community').last);
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Community Forum'), findsOneWidget);

    await tester.tap(find.text('Open Thread').first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Thread'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Helpful tip from test!');
    await tester.tap(find.byIcon(Icons.send_rounded));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.drag(find.byType(ListView), const Offset(0, -400));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Helpful tip from test!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Protected forum post action prompts Guest to sign in', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await AppState.instance.signInAsGuest();
    await tester.pumpWidget(const MainApp());
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Community').last);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Ask'));
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Sign In Required'), findsOneWidget);
    await AppState.instance.signOut();
  });

  testWidgets('Home note popup, About AnvX logo dialog, and AI Assistant sheet work cleanly', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(348, 800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.resetPhysicalSize());

    await tester.pumpWidget(const MainApp(skipLogin: true));
    await tester.pump(const Duration(milliseconds: 300));

    // 1. Tap note on Home -> full note popup
    await tester.tap(find.textContaining('Check Sector 1 drip pressure').first);
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Close'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pump(const Duration(milliseconds: 200));

    // 2. Tap AppBar logo -> About AnvX dialog
    await tester.tap(find.byKey(const Key('appbar_logo_btn')));
    await tester.pump(const Duration(milliseconds: 250));
    expect(find.text('Agricultural Network for Visionary eXploration'), findsOneWidget);
    await tester.tap(find.text('Done'));
    await tester.pump(const Duration(milliseconds: 200));

    // 3. Tap AI Brain icon -> AnvX AI Assistant sheet
    await tester.tap(find.byKey(const Key('ai_assistant_btn')));
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('AnvX AI Assistant'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  test('Supabase Google OAuth authorize URI targets project with agrox deep link', () {
    final uri = AppState.instance.googleOAuthUri;
    expect(uri.host, 'yqywvwdrixiaswrgnqly.supabase.co');
    expect(uri.path, '/auth/v1/authorize');
    expect(uri.queryParameters['provider'], 'google');
    expect(uri.queryParameters['redirect_to'], 'anvx://login-callback');
  });
}
