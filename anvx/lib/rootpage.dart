import 'package:anvx/ScanFruitPage.dart';
import 'package:anvx/communityChatPage.dart';
import 'package:anvx/homePage.dart';
import 'package:anvx/marketPage.dart';
import 'package:anvx/schedulePage.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/settingsPage.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:anvx/widgets/anvx_ai_sheet.dart';
import 'package:anvx/yieldExpensesPage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Rootpage extends StatefulWidget {
  final String username;

  const Rootpage({super.key, required this.username});

  @override
  State<Rootpage> createState() => _RootpageState();
}

class _RootpageState extends State<Rootpage> {
  final AppState _state = AppState.instance;
  int _currentPageIndex = 0;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChanged);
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
      const CommunityChatPage(),
      const YieldExpensesPage(embedded: true),
    ];
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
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
                onTap: () {
                  AppHaptics.tap();
                  _showAboutAnvXDialog(context);
                },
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
                fontSize: 24,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.2,
                shadows: [
                  Shadow(
                    color: kTextPrimary.withValues(alpha: 0.75),
                    offset: const Offset(0.45, 0.35),
                  ),
                ],
              ),
            ),
            Text(
              "X",
              style: GoogleFonts.moiraiOne(
                color: kSmartPrimary,
                fontSize: 25,
                fontWeight: FontWeight.w900,
                letterSpacing: -0.2,
                shadows: [
                  Shadow(
                    color: kSmartPrimary.withValues(alpha: 0.75),
                    offset: const Offset(0.45, 0.35),
                  ),
                ],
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
                  key: const Key('appbar_schedule_btn'),
                  onTap: () {
                    AppHaptics.tap();
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const SchedulePage()),
                    );
                  },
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
                    child: Icon(
                      Icons.event_note_rounded,
                      size: 19,
                      color: kSmartPrimary,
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
                        AppHaptics.tap();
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
                          gradient: LinearGradient(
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
      body: KeyedSubtree(
        key: ValueKey('${_state.colorThemeId}_${_state.isDarkMode}'),
        child: IndexedStack(
          index: _currentPageIndex,
          children: List.generate(_pages.length, (i) {
            return TickerMode(
              enabled: _currentPageIndex == i,
              child: _pages[i],
            );
          }),
        ),
      ),
      floatingActionButton: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: _currentPageIndex == 0
                ? Padding(
                    key: const ValueKey('add_expense_visible'),
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SizedBox(
                      width: 42,
                      height: 42,
                      child: FloatingActionButton.small(
                        heroTag: 'fab_add_expense',
                        key: const Key('fab_add_expense'),
                        tooltip: 'Add Log',
                        onPressed: () {
                          AppHaptics.tap();
                          YieldExpensesPage.showAddSheet(context);
                        },
                        backgroundColor: kSmartSurface,
                        foregroundColor: kSmartPrimary,
                        elevation: 2,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(13),
                          side: BorderSide(
                            color: kSmartBorderSubtle,
                            width: 1.0,
                          ),
                        ),
                        child: const Icon(Icons.add_rounded, size: 22),
                      ),
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('add_expense_hidden')),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 260),
            switchInCurve: Curves.easeOutBack,
            switchOutCurve: Curves.easeIn,
            transitionBuilder: (child, anim) => ScaleTransition(
              scale: anim,
              child: FadeTransition(opacity: anim, child: child),
            ),
            child: _currentPageIndex == 3
                ? Material(
                    key: const ValueKey('fab_ask_query'),
                    color: Colors.transparent,
                    elevation: 3,
                    shadowColor: kSmartPrimary.withValues(alpha: 0.3),
                    borderRadius: BorderRadius.circular(15),
                    child: InkWell(
                      onTap: () {
                        AppHaptics.tap();
                        CommunityChatPage.openAskSheet(context);
                      },
                      borderRadius: BorderRadius.circular(15),
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [kSmartPrimary, kSmartSecondary],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.circular(15),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.add_comment_rounded,
                              size: 18,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              S.t('ask'),
                              style: GoogleFonts.josefinSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : SizedBox(
                    key: const ValueKey('fab_ai_assistant'),
                    width: 48,
                    height: 48,
                    child: FloatingActionButton(
                      heroTag: 'fab_ai_assistant',
                      onPressed: () {
                        AppHaptics.tap();
                        _showOrchardAiSheet(context);
                      },
                      backgroundColor: kSmartPrimary,
                      foregroundColor: Colors.white,
                      elevation: 3,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      child: const BrainIcon(size: 20, color: Colors.white),
                    ),
                  ),
          ),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: kSmartSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          border: Border(
            top: BorderSide(color: kSmartBorderSubtle, width: 0.9),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 14,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: ClipRRect(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(22)),
          child: NavigationBarTheme(
            data: NavigationBarThemeData(
              height: 68,
              indicatorShape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              labelTextStyle: WidgetStateProperty.resolveWith((states) {
                final isSelected = states.contains(WidgetState.selected);
                return GoogleFonts.josefinSans(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  color: isSelected ? kSmartPrimary : kSmartTextMuted,
                  letterSpacing: -0.2,
                );
              }),
            ),
            child: NavigationBar(
              selectedIndex: _currentPageIndex,
              backgroundColor: kSmartSurface,
              surfaceTintColor: Colors.transparent,
              indicatorColor: kSmartPrimarySoft,
              elevation: 0,
              labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
              onDestinationSelected: (idx) {
                if (_currentPageIndex != idx) {
                  AppHaptics.select();
                  setState(() => _currentPageIndex = idx);
                }
              },
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.home_outlined, color: kSmartTextMuted),
                selectedIcon: Icon(Icons.home_rounded, color: kSmartPrimary),
                label: S.t('nav_home'),
              ),
              NavigationDestination(
                icon: Icon(Icons.storefront_outlined, color: kSmartTextMuted),
                selectedIcon: Icon(Icons.storefront_rounded, color: kSmartPrimary),
                label: S.t('nav_market'),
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
                  child: Icon(
                    Icons.center_focus_strong_rounded,
                    color: kSmartPrimary,
                    size: 19,
                  ),
                ),
                selectedIcon: Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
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
                label: S.t('nav_scan'),
              ),
              NavigationDestination(
                icon: Icon(Icons.groups_outlined, color: kSmartTextMuted),
                selectedIcon: Icon(Icons.groups_rounded, color: kSmartPrimary),
                label: S.t('nav_community'),
              ),
              NavigationDestination(
                icon: Icon(Icons.receipt_long_outlined, color: kSmartTextMuted),
                selectedIcon: Icon(Icons.receipt_long_rounded, color: kSmartPrimary),
                label: S.t('nav_expenses'),
              ),
            ],
          ),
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
    const facts = [
      'Spraying before 9:30 AM when wind is under 12 km/h boosts foliar absorption by up to 35%.',
      'Bhagwa pomegranate arils develop deepest ruby color when night temps dip 8–10°C below daytime highs.',
      'Tracking cost per kg across every pick helps spot hidden labor & input leaks early.',
      'Monitoring 70%+ humidity windows helps prevent bacterial blight before spots appear.',
    ];
    final fact = facts[DateTime.now().minute % facts.length];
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
                    fontWeight: FontWeight.w900,
                    color: kTextPrimary,
                  ),
                ),
                Text(
                  "X",
                  style: GoogleFonts.moiraiOne(
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    color: kSmartPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              S.t('app_tagline'),
              textAlign: TextAlign.center,
              style: GoogleFonts.josefinSans(
                fontSize: 12,
                fontWeight: FontWeight.w600,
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
                  _aboutRow("Vision AI", "Fruit Disease & Grading"),
                  const SizedBox(height: 6),
                  _aboutRow("Mandi Feed", "Live Agmarknet Rates"),
                  const SizedBox(height: 6),
                  _aboutRow("Microclimate", "Open-Meteo Telemetry"),
                  const SizedBox(height: 6),
                  _aboutRow("Ledger & Forum", "Encrypted Cloud Sync"),
                ],
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: kSmartPrimarySoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kSmartPrimary.withValues(alpha: 0.25)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.lightbulb_outline_rounded, size: 16, color: kSmartPrimary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      fact,
                      style: GoogleFonts.josefinSans(
                        fontSize: 11.5,
                        color: kTextPrimary,
                        height: 1.35,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          Center(
            child: ElevatedButton(
              onPressed: () {
                AppHaptics.tap();
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kSmartPrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Text(S.t('explore'), style: GoogleFonts.josefinSans(fontWeight: FontWeight.w700)),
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
