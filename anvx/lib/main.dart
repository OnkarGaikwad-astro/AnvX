import 'package:anvx/loginPage.dart';
import 'package:anvx/rootpage.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  AppState.instance.init(initialFarmerName: "Onkar");
  SystemChrome.setSystemUIOverlayStyle(
    SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: kBackground,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  final bool skipLogin;
  const MainApp({super.key, this.skipLogin = false});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: AppState.instance,
      builder: (context, _) {
        final isDark = AppState.instance.isDarkMode;
        isDarkTheme = isDark;
        activeThemeId = AppState.instance.colorThemeId;
        SystemChrome.setSystemUIOverlayStyle(
          SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
            systemNavigationBarColor: kBackground,
            systemNavigationBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          ),
        );

        final baseTheme = ThemeData(
          useMaterial3: true,
          brightness: isDark ? Brightness.dark : Brightness.light,
          fontFamily: GoogleFonts.josefinSans().fontFamily,
          scaffoldBackgroundColor: kBackground,
          primaryColor: kPrimary,
          colorScheme: isDark
              ? ColorScheme.dark(
                  primary: kPrimary,
                  secondary: kSmartSecondary,
                  surface: kSmartSurface,
                  error: kSmartDanger,
                  onPrimary: Colors.white,
                  onSurface: kTextPrimary,
                  outline: kSmartBorderSubtle,
                )
              : ColorScheme.light(
                  primary: kPrimary,
                  secondary: kSmartSecondary,
                  surface: kSmartSurface,
                  error: kSmartDanger,
                  onPrimary: Colors.white,
                  onSurface: kTextPrimary,
                  outline: kSmartBorderSubtle,
                ),
          textTheme: GoogleFonts.josefinSansTextTheme(
            isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
          ).apply(
            bodyColor: kTextPrimary,
            displayColor: kTextPrimary,
          ),
          cardTheme: CardThemeData(
            color: kSmartSurface,
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
              side: BorderSide(
                color: kSmartBorderSubtle,
                width: 1.0,
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: kSmartSurface2,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: kSmartBorderSubtle, width: 1.0),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: kSmartBorderSubtle, width: 1.0),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: kPrimary, width: 2.0),
            ),
          ),
        );

        return MaterialApp(
          title: 'AnvX',
          debugShowCheckedModeBanner: false,
          themeMode: isDark ? ThemeMode.dark : ThemeMode.light,
          theme: baseTheme,
          darkTheme: baseTheme,
          home: (skipLogin || AppState.instance.isAuthenticated)
              ? Rootpage(username: AppState.instance.farmerName)
              : const LoginPage(),
        );
      },
    );
  }
}
