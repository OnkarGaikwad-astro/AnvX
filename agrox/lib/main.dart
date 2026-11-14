import 'package:agrox/rootpage.dart';
import 'package:agrox/tools/colorTheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      systemNavigationBarColor: kBackground,
      systemNavigationBarIconBrightness: Brightness.dark,
    ),
  );
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AgroX',
      debugShowCheckedModeBanner: false,
      themeMode: ThemeMode.light,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.light,
        scaffoldBackgroundColor: kBackground,
        colorScheme: const ColorScheme.light(
          primary: kPrimary,
          secondary: kAccent,
          surface: kSmartSurfaceSolid,
          onPrimary: Colors.white,
          onSurface: kTextPrimary,
          outline: kDivider,
        ),
        textTheme: GoogleFonts.josefinSansTextTheme(
          ThemeData.light().textTheme,
        ).apply(
          bodyColor: kTextPrimary,
          displayColor: kTextPrimary,
        ),
      ),
      home: const Rootpage(username: "Onkar"),
    );
  }
}
