import 'package:agrox/ScanFruitPage.dart';
import 'package:agrox/farmProfilePage.dart';
import 'package:agrox/homePage.dart';
import 'package:agrox/marketPage.dart';
import 'package:agrox/schedulePage.dart';
import 'package:agrox/tools/colorTheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Rootpage extends StatefulWidget {
  final String username;

  const Rootpage({super.key, required this.username});

  @override
  State<Rootpage> createState() => _RootpageState();
}

class _RootpageState extends State<Rootpage> {
  int _currentPageIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      Homepage(
        username: widget.username,
        onNavigateTab: (index) {
          setState(() {
            _currentPageIndex = index;
          });
        },
      ),
      const MarketPage(),
      const Scanfruitpage(),
      const SchedulePage(),
      FarmProfilePage(username: widget.username),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      extendBody: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 54,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0, top: 6, bottom: 6),
          child: SkeuoCard(
            padding: const EdgeInsets.all(4),
            borderRadius: 12,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                "assets/icons/Pomo_icon.png",
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.eco_rounded,
                  color: kPrimary,
                  size: 20,
                ),
              ),
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Agro",
              style: GoogleFonts.moiraiOne(
                color: kTextPrimary,
                fontSize: 22,
                letterSpacing: 0.5,
              ),
            ),
            Text(
              "X",
              style: GoogleFonts.moiraiOne(
                color: kSmartPrimary,
                fontSize: 24,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 14.0, top: 6, bottom: 6),
            child: SkeuoCard(
              padding: const EdgeInsets.all(8),
              borderRadius: 12,
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: kSurfaceElevated,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    content: Text(
                      "Language: English / मराठी",
                      style: GoogleFonts.josefinSans(
                        color: kTextPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              },
              child: const Icon(Icons.language_rounded, size: 20, color: kPrimary),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentPageIndex,
        children: _pages,
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Container(
            height: 70,
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            decoration: BoxDecoration(
              color: kSmartSurfaceSolid,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(
                color: kSmartBorderSubtle,
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.white.withValues(alpha: 0.9),
                  offset: const Offset(-2, -2),
                  blurRadius: 6,
                ),
                BoxShadow(
                  color: const Color(0xFF2A4B61).withValues(alpha: 0.10),
                  offset: const Offset(0, 8),
                  blurRadius: 18,
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavButton(0, Icons.home_rounded, "Home"),
                _buildNavButton(1, Icons.storefront_rounded, "Market"),
                _buildNavButton(2, Icons.document_scanner_rounded, "Diagnose", isPrimary: true),
                _buildNavButton(3, Icons.calendar_today_rounded, "Schedule"),
                _buildNavButton(4, Icons.sensors_rounded, "Farm"),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavButton(int index, IconData icon, String label, {bool isPrimary = false}) {
    final isSelected = _currentPageIndex == index;

    if (isPrimary) {
      return GestureDetector(
        onTap: () => setState(() => _currentPageIndex = index),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: isSelected
                ? [
                    kScanActionLight,
                    kScanAction,
                  ]
                : [
                    const Color(0xFFFBECEF),
                    const Color(0xFFF5D6DC),
                  ],
            ),
            border: Border.all(
              color: isSelected ? Colors.white : kScanAction.withValues(alpha: 0.30),
              width: 1.2,
            ),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: kScanAction.withValues(alpha: 0.40),
                      offset: const Offset(0, 4),
                      blurRadius: 10,
                    ),
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.7),
                      offset: const Offset(-2, -2),
                      blurRadius: 4,
                    ),
                  ]
                : [
                    BoxShadow(
                      color: Colors.white.withValues(alpha: 0.9),
                      offset: const Offset(-1, -1),
                      blurRadius: 2,
                    ),
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      offset: const Offset(1, 2),
                      blurRadius: 3,
                    ),
                  ],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 19,
                color: isSelected ? Colors.white : kScanAction,
              ),
              if (isSelected) ...[
                const SizedBox(width: 6),
                Text(
                  label,
                  style: GoogleFonts.josefinSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                  ),
                ),
              ],
            ],
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () => setState(() => _currentPageIndex = index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          color: isSelected ? kPrimaryLight : Colors.transparent,
          border: isSelected
              ? Border.all(
                  color: Colors.white,
                  width: 1.2,
                )
              : null,
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: kSmartAccent.withValues(alpha: 0.35),
                    offset: const Offset(0, 2),
                    blurRadius: 6,
                  ),
                  const BoxShadow(
                    color: Colors.white,
                    offset: Offset(-1, -1),
                    blurRadius: 2,
                  ),
                ]
              : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 20,
              color: isSelected ? kPrimary : kTextSecondary,
            ),
            const SizedBox(height: 2),
            Text(
              label,
              style: GoogleFonts.josefinSans(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                color: isSelected ? kPrimary : kTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
