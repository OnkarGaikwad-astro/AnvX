import 'package:anvx/ScanFruitPage.dart';
import 'package:anvx/communityChatPage.dart';
import 'package:anvx/homePage.dart';
import 'package:anvx/marketPage.dart';
import 'package:anvx/schedulePage.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/settingsPage.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/widgets/anvx_ai_sheet.dart';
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
      const CommunityChatPage(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        titleSpacing: 0,
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: kSmartSurface.withValues(alpha: 0.85),
        shape: Border(
          bottom: BorderSide(
            color: kSmartBorderSubtle,
            width: 0.8,
          ),
        ),
        leadingWidth: 52,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16),
          child: Center(
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                key: const Key('appbar_logo_btn'),
                onTap: () => _showAboutAnvXDialog(context),
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: kBackground,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: kSmartPrimary.withValues(alpha: 0.35),
                      width: 1.1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: kSmartPrimary.withValues(alpha: 0.14),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(9),
                    child: Image.asset(
                      "assets/icons/Pomo_icon.png",
                      fit: BoxFit.contain,
                      cacheWidth: 96,
                      cacheHeight: 96,
                      errorBuilder: (context, error, stackTrace) => Container(
                        color: kSmartPrimary,
                        child: const Icon(
                          Icons.eco_rounded,
                          color: Colors.white,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Anv",
              style: GoogleFonts.moiraiOne(
                color: kTextPrimary,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
            Text(
              "X",
              style: GoogleFonts.moiraiOne(
                color: kSmartPrimary,
                fontSize: 23,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.5,
              ),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Center(
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  key: const Key('ai_assistant_btn'),
                  onTap: () => _showOrchardAiSheet(context),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: kSmartPrimarySoft,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: kSmartPrimary.withValues(alpha: 0.35),
                        width: 1,
                      ),
                    ),
                    child: Center(
                      child: BrainIcon(size: 20, color: kPrimary),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: ListenableBuilder(
                listenable: AppState.instance,
                builder: (context, _) {
                  final state = AppState.instance;
                  final initial = state.farmerName.isNotEmpty
                      ? state.farmerName[0].toUpperCase()
                      : 'A';
                  return Material(
                    color: Colors.transparent,
                    child: InkWell(
                      key: const Key('profile_avatar_btn'),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const SettingsPage()),
                        );
                      },
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: const LinearGradient(
                            colors: [kSmartPrimary, kSmartSecondary],
                          ),
                          border: Border.all(
                            color: kSmartBorderSubtle,
                            width: 1.2,
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: ClipOval(
                          child: state.avatarUrl.isNotEmpty
                              ? Image.network(
                                  state.avatarUrl,
                                  width: 36,
                                  height: 36,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, _, _) => Center(
                                    child: Text(
                                      initial,
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                )
                              : Center(
                                  child: Text(
                                    initial,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentPageIndex,
        children: List.generate(_pages.length, (i) {
          return TickerMode(
            enabled: _currentPageIndex == i,
            child: _pages[i],
          );
        }),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: kSmartSurface,
          border: Border(
            top: BorderSide(color: kSmartBorderSubtle, width: 0.5),
          ),
        ),
        child: NavigationBarTheme(
          data: NavigationBarThemeData(
            height: 64,
            labelTextStyle: WidgetStateProperty.resolveWith((states) {
              final isSelected = states.contains(WidgetState.selected);
              return GoogleFonts.josefinSans(
                fontSize: 10.5,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                color: isSelected ? kSmartPrimary : kSmartTextMuted,
                letterSpacing: -0.2,
              );
            }),
          ),
          child: NavigationBar(
            selectedIndex: _currentPageIndex,
            backgroundColor: kSmartSurface,
            indicatorColor: kSmartPrimarySoft,
            elevation: 0,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            onDestinationSelected: (idx) {
              if (_currentPageIndex != idx) {
                setState(() => _currentPageIndex = idx);
              }
            },
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, color: kSmartTextMuted),
                selectedIcon: Icon(Icons.home_rounded, color: kSmartPrimary),
                label: 'Home',
              ),
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined, color: kSmartTextMuted),
                selectedIcon: Icon(Icons.storefront_rounded, color: kSmartPrimary),
                label: 'Market',
              ),
              NavigationDestination(
                icon: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: kSmartPrimarySoft,
                    borderRadius: BorderRadius.circular(11),
                    border: Border.all(
                      color: kSmartPrimary.withValues(alpha: 0.4),
                      width: 1.1,
                    ),
                  ),
                  child: const Icon(
                    Icons.center_focus_strong_rounded,
                    color: kSmartPrimary,
                    size: 19,
                  ),
                ),
                selectedIcon: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [kSmartPrimary, kSmartSecondary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(11),
                    boxShadow: [
                      BoxShadow(
                        color: kSmartPrimary.withValues(alpha: 0.3),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.center_focus_strong_rounded,
                    color: Colors.white,
                    size: 19,
                  ),
                ),
                label: 'Scan',
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_today_outlined, color: kSmartTextMuted),
                selectedIcon: Icon(Icons.calendar_today_rounded, color: kSmartPrimary),
                label: 'Schedule',
              ),
              NavigationDestination(
                icon: Icon(Icons.groups_outlined, color: kSmartTextMuted),
                selectedIcon: Icon(Icons.groups_rounded, color: kSmartPrimary),
                label: 'Community',
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showOrchardAiSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const AnvXAIAssistantSheet(),
    );
  }

  void _showAboutAnvXDialog(BuildContext context) {
    final s = AppState.instance;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kSmartSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
          side: BorderSide(color: kSmartBorderSubtle),
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: kBackground,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: kSmartPrimary.withValues(alpha: 0.35)),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(17),
                child: Image.asset(
                  "assets/icons/Pomo_icon.png",
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => Icon(Icons.eco_rounded, color: kPrimary, size: 32),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Anv",
                  style: GoogleFonts.moiraiOne(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: kTextPrimary,
                  ),
                ),
                Text(
                  "X",
                  style: GoogleFonts.moiraiOne(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: kSmartPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              "Agricultural Network for Visionary eXploration",
              textAlign: TextAlign.center,
              style: GoogleFonts.josefinSans(
                fontSize: 12,
                color: kTextSecondary,
              ),
            ),
            const SizedBox(height: 14),
            SkeuoCard(
              padding: const EdgeInsets.all(12),
              borderRadius: 14,
              isSunken: true,
              child: Column(
                children: [
                  _aboutRow("Orchard", s.orchardName),
                  const SizedBox(height: 6),
                  _aboutRow("Primary Crop", s.cropVariety),
                  const SizedBox(height: 6),
                  _aboutRow("Total Farm", "${s.acreage.toStringAsFixed(1)} ac"),
                  const SizedBox(height: 6),
                  _aboutRow("Location", s.locationName),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () => Navigator.pop(ctx),
              style: ElevatedButton.styleFrom(
                backgroundColor: kSmartPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text("Done", style: GoogleFonts.josefinSans()),
            ),
          ),
        ],
      ),
    );
  }

  Widget _aboutRow(String k, String v) => Row(
        children: [
          Text(
            k,
            style: GoogleFonts.josefinSans(fontSize: 12, color: kTextSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              v,
              textAlign: TextAlign.end,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.josefinSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: kTextPrimary,
              ),
            ),
          ),
        ],
      );
}
