import 'package:anvx/ScanFruitPage.dart';
import 'package:anvx/notesPage.dart';
import 'package:anvx/schedulePage.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Homepage extends StatefulWidget {
  final String username;
  final Function(int)? onNavigateTab;

  const Homepage({super.key, required this.username, this.onNavigateTab});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final AppState _state = AppState.instance;

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChanged);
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
    return GlassBackdrop(
      child: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          color: kSmartPrimary,
          backgroundColor: kSmartSurface,
          onRefresh: () => _state.refreshAll(),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18.0),
            child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // 1. Farmer Greeting
              _buildGreeting(),

              const SizedBox(height: 16),

              // 2. Live Weather Card
              if (_state.showWeatherOnHome) ...[
                _buildWeatherCard(),
                const SizedBox(height: 14),
              ],

              // 3. Important Notes (right after Weather card)
              if (_state.showNotesOnHome) ...[
                _buildNotesCard(),
                const SizedBox(height: 14),
              ],

              // 4. Scan Pomegranate Card
              if (_state.showScanOnHome) ...[
                _buildScanCard(),
                const SizedBox(height: 14),
              ],

              // 6. Overview 2x2 Grid
              if (_state.showOverviewOnHome) ...[
                _buildQuickActions(),
                const SizedBox(height: 14),
              ],

              // 6b. Yield & Expense Logs Summary Card
              _buildYieldExpensesCard(),
              const SizedBox(height: 16),

              // 7. Today's Tasks
              if (_state.showScheduleOnHome) ...[
                _buildScheduleCard(),
                const SizedBox(height: 16),
              ],

              // 8. Market Rates
              if (_state.showMarketOnHome) ...[
                _buildMarketCard(),
              ],

              const SizedBox(height: 100),
            ],
          ),
        ),
        ),
      ),
    );
  }

  Widget _buildGreeting() {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                "${S.t('hello')}, ${_state.farmerName}",
                style: GoogleFonts.josefinSans(
                  fontSize: 19,
                  fontWeight: FontWeight.w600,
                  color: kTextPrimary,
                  letterSpacing: -0.3,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 2),
              Row(
                children: [
                  Icon(Icons.location_on_rounded, size: 13, color: kPrimary),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      "${S.data(_state.cropVariety)} • ${S.data(_state.locationName)}",
                      style: GoogleFonts.josefinSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: kTextSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  IconData _weatherIcon(WeatherSnapshot w) {
    final c = w.condition.toLowerCase();
    if (c.contains('thunder')) return Icons.thunderstorm_outlined;
    if (c.contains('rain') || c.contains('shower')) return Icons.water_drop_outlined;
    if (c.contains('cloud') || c.contains('mist')) return Icons.cloud_outlined;
    final hour = DateTime.now().hour;
    if (hour >= 18 || hour < 6) return Icons.nights_stay_outlined;
    return Icons.light_mode_outlined;
  }

  Widget _buildWeatherCard() {
    final w = _state.weather;
    return SkeuoCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      onTap: () {
        AppHaptics.tap();
        _state.fetchLiveWeather();
      },
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        "${S.t('weather')} • ${S.mr ? S.data(_state.locationName) : _state.locationName.toUpperCase()}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.josefinSans(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w600,
                          color: kTextSecondary,
                          letterSpacing: 0.6,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: (w.isLive ? kSmartSuccess : kSmartPrimary).withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        _state.weatherLoading
                            ? S.t('syncing')
                            : (w.isLive ? S.t('live_caps') : S.t('cached_caps')),
                        style: GoogleFonts.josefinSans(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: w.isLive ? kSmartSuccess : kSmartPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      _state.formatTemp(w.tempC),
                      style: GoogleFonts.josefinSans(
                        fontSize: 26,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        S.data(w.condition),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.josefinSans(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w500,
                          color: kPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  "${S.t('feels')} ${_state.formatTemp(w.apparentTempC)}  •  ${S.t('humidity')} ${w.humidity}%  •  ${S.t('wind')} ${w.windKmh.round()} ${S.pick('km/h', 'किमी/तास')}",
                  style: GoogleFonts.josefinSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                    color: kTextSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  "${S.t('precipitation')} ${w.precipitationMm.toStringAsFixed(1)} mm  •  ${S.t('rain_chance')} ${w.rainChance}%",
                  style: GoogleFonts.josefinSans(
                    fontSize: 11.5,
                    fontWeight: FontWeight.w400,
                    color: kTextSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: kSmartSurface2,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: kSmartBorderSubtle,
                width: 1.0,
              ),
            ),
            child: Icon(
              _weatherIcon(w),
              size: 22,
              color: kSmartPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanCard() {
    return SkeuoCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: kSmartSurface2,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kSmartBorderSubtle, width: 1.0),
                ),
                alignment: Alignment.center,
                child: const Text('🍎', style: TextStyle(fontSize: 20)),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      S.t('scan_pomegranate'),
                      style: GoogleFonts.josefinSans(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      S.t('scan_subtitle'),
                      style: GoogleFonts.josefinSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: kTextSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                decoration: BoxDecoration(
                  color: kSmartPrimarySoft,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  "AI",
                  style: GoogleFonts.josefinSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: kSmartPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: SkeuoButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Scanfruitpage()),
                );
              },
              color: kSmartPrimary,
              borderRadius: 12,
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.camera_alt_rounded, size: 17, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    S.t('start_scan'),
                    style: GoogleFonts.josefinSans(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    final pendingTasks = _state.todayTasks.where((t) => t['done'] != true).length;
    final totalTasks = _state.todayTasks.length;
    final topMandi = _state.mandiPrices.isNotEmpty ? _state.mandiPrices.first : null;
    final mandiValue = topMandi != null ? _state.formatRate(topMandi.modalPerKg) : _state.formatRate(145);
    final mandiBadge = topMandi != null ? "${S.data(topMandi.commodity)} • ${S.data(topMandi.market)}" : S.t('tap_for_rates');

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildOverviewStyleCard(
                title: S.t('mandi_rate'),
                value: mandiValue,
                badgeText: mandiBadge,
                icon: Icons.storefront_rounded,
                iconColor: const Color(0xFFD97706),
                iconBg: kSunAmber.withValues(alpha: 0.16),
                badgeColor: kSmartSuccess,
                badgeIcon: Icons.trending_up_rounded,
                onTap: () {
        AppHaptics.select();
        widget.onNavigateTab?.call(1);
      },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildOverviewStyleCard(
                title: S.t('schedule'),
                value: "$pendingTasks ${S.t('left')}",
                badgeText: "$totalTasks ${S.t('tasks_today')}",
                icon: Icons.calendar_today_rounded,
                iconColor: kPrimary,
                iconBg: kSmartPrimarySoft,
                badgeColor: kSmartPrimary,
                badgeIcon: Icons.schedule_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SchedulePage()),
                  );
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildYieldExpensesCard() {
    final net = _state.netYieldProfitInr;
    final isProfit = net >= 0;
    return SkeuoCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      onTap: () => widget.onNavigateTab?.call(4),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: isProfit ? kSmartSuccessSoft : kSmartDangerSoft,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.receipt_long_rounded,
              color: isProfit ? kSmartSuccess : kSmartDanger,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  S.t('yield_expense_logs'),
                  style: GoogleFonts.josefinSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "${_state.totalYieldKg.round()} ${S.t('kg_yield')} • ₹${_state.totalExpensesInr.round()} ${S.t('spent')}",
                  style: GoogleFonts.josefinSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: kTextSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "${isProfit ? '+' : '-'}₹${net.abs().round()}",
                style: GoogleFonts.josefinSans(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: isProfit ? kSmartSuccess : kSmartDanger,
                ),
              ),
              Text(
                S.t('net'),
                style: GoogleFonts.josefinSans(
                  fontSize: 10.5,
                  fontWeight: FontWeight.w600,
                  color: kTextHint,
                ),
              ),
            ],
          ),
          const SizedBox(width: 4),
          Icon(Icons.chevron_right_rounded, color: kPrimary, size: 20),
        ],
      ),
    );
  }

  Widget _buildOverviewStyleCard({
    required String title,
    required String value,
    required String badgeText,
    required IconData icon,
    required Color iconColor,
    required Color iconBg,
    required Color badgeColor,
    required IconData badgeIcon,
    required VoidCallback onTap,
  }) {
    return SkeuoCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      borderRadius: 16,
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: iconBg,
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(icon, size: 17, color: iconColor),
          ),
          const SizedBox(height: 10),
          Text(
            title.toUpperCase(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.josefinSans(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.6,
              color: kTextSecondary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.josefinSans(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
            decoration: BoxDecoration(
              color: badgeColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(badgeIcon, size: 12, color: badgeColor),
                const SizedBox(width: 4),
                Flexible(
                  child: Text(
                    badgeText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.josefinSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard() {
    return SkeuoCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  S.t('todays_tasks'),
                  style: GoogleFonts.josefinSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: kTextPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () {
                  AppHaptics.tap();
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SchedulePage()),
                  );
                },
                child: Text(
                  S.t('view_all'),
                  style: GoogleFonts.josefinSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: kPrimary,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListView.separated(
            itemCount: _state.todayTasks.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (context, index) => Container(
              height: 1,
              margin: const EdgeInsets.symmetric(vertical: 8),
              color: kDivider,
            ),
            itemBuilder: (context, index) {
              final task = _state.todayTasks[index];
              final isDone = task['done'] as bool? ?? false;

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  AppHaptics.select();
                  _state.toggleTask(_state.todayDayKey, index);
                },
                child: Row(
                  children: [
                    // SmartSpend Ocean Steel checkbox
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? kSmartPrimary : kSmartSurface2,
                        border: Border.all(
                          color: isDone ? kSmartPrimary : kSmartBorderSubtle,
                          width: 1.5,
                        ),
                      ),
                      child: isDone
                          ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                          : null,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task['title'] as String? ?? '',
                            style: GoogleFonts.josefinSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: isDone ? kTextHint : kTextPrimary,
                              decoration: isDone ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          Text(
                            (task['desc'] ?? task['subtitle'] ?? '') as String,
                            style: GoogleFonts.josefinSans(
                              fontSize: 12,
                              color: isDone ? kTextHint : kTextSecondary,
                              fontWeight: FontWeight.w400,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isDone ? kSurfaceSunken : kSmartPrimarySoft,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDone ? const Color(0xFFD2E2ED) : kSmartPrimary.withValues(alpha: 0.3),
                        ),
                      ),
                      child: Text(
                        task['time'] as String,
                        style: GoogleFonts.josefinSans(
                          fontSize: 11,
                          color: isDone ? kTextHint : kSmartPrimary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  void _showAddNoteSheet() {
    final noteController = TextEditingController();
    bool isPinned = true;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSmartSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                left: 20,
                right: 20,
                top: 20,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.pick("Add Important Note", "महत्त्वाची नोंद जोडा"),
                    style: GoogleFonts.josefinSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: noteController,
                    maxLines: 3,
                    style: GoogleFonts.josefinSans(
                      color: kTextPrimary,
                      fontWeight: FontWeight.w400,
                    ),
                    decoration: InputDecoration(
                      hintText: S.pick("Write orchard note, spray reminder, or buyer contact...", "बागेची नोंद, फवारणी आठवण किंवा व्यापारी संपर्क लिहा..."),
                      hintStyle: GoogleFonts.josefinSans(color: kTextHint, fontSize: 13),
                      filled: true,
                      fillColor: kSmartSurface2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: kSmartBorderSubtle),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Checkbox(
                        value: isPinned,
                        activeColor: kSmartPrimary,
                        onChanged: (v) {
                          AppHaptics.select();
                          setModalState(() => isPinned = v ?? true);
                        },
                      ),
                      Text(
                        S.pick("Pin as Important", "महत्त्वाचे म्हणून पिन करा"),
                        style: GoogleFonts.josefinSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: kTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SkeuoButton(
                      onPressed: () async {
                        if (noteController.text.trim().isNotEmpty) {
                          await _state.addNote(noteController.text, isPinned: isPinned);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                      color: kSmartPrimary,
                      borderRadius: 14,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Center(
                        child: Text(
                          S.pick("Save Note", "नोंद जतन करा"),
                          style: GoogleFonts.josefinSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildNotesCard() {
    final notes = _state.notes;
    return SkeuoCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  S.t('important_notes'),
                  style: GoogleFonts.josefinSans(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: kTextPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const NotesPage()),
                  );
                },
                child: Text(
                  S.t('view_all'),
                  style: GoogleFonts.josefinSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: kPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: () {
                  AppHaptics.tap();
                  _showAddNoteSheet();
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: kSmartPrimarySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, size: 14, color: kSmartPrimary),
                      const SizedBox(width: 3),
                      Text(
                        S.t('add'),
                        style: GoogleFonts.josefinSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w600,
                          color: kSmartPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (notes.isEmpty)
            Text(
              S.t('no_notes_home'),
              style: GoogleFonts.josefinSans(
                fontSize: 12,
                fontWeight: FontWeight.w400,
                color: kTextSecondary,
              ),
            )
          else
            ListView.separated(
              itemCount: notes.take(3).length,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              separatorBuilder: (context, index) => const SizedBox(height: 8),
              itemBuilder: (context, index) {
                final note = notes[index];
                final accentColor = note.isPinned ? const Color(0xFFD97706) : kSmartPrimary;
                return GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    AppHaptics.tap();
                    _showNoteDetailDialog(note);
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: kSmartSurface2,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: kSmartBorderSubtle),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 3.5,
                          height: 34,
                          decoration: BoxDecoration(
                            color: accentColor,
                            borderRadius: BorderRadius.circular(4),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                note.text,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.josefinSans(
                                  fontSize: 13,
                                  fontWeight: note.isPinned ? FontWeight.w600 : FontWeight.w500,
                                  color: kTextPrimary,
                                  height: 1.35,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                decoration: BoxDecoration(
                                  color: accentColor.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  note.category,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 10,
                                    fontWeight: FontWeight.w600,
                                    color: accentColor,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 6),
                        GestureDetector(
                          onTap: () {
                            AppHaptics.select();
                            _state.toggleNotePin(note.id);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              note.isPinned ? Icons.star_rounded : Icons.star_outline_rounded,
                              size: 18,
                              color: note.isPinned ? const Color(0xFFD97706) : kTextHint,
                            ),
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            AppHaptics.medium();
                            _state.deleteNote(note.id);
                          },
                          child: Padding(
                            padding: const EdgeInsets.all(4),
                            child: Icon(
                              Icons.close_rounded,
                              size: 16,
                              color: kTextHint,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  void _showNoteDetailDialog(OrchardNote note) {
    final dt = note.createdAt;
    final dateStr =
        '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year} • ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: kSmartSurface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: kSmartBorderSubtle),
        ),
        titlePadding: const EdgeInsets.fromLTRB(20, 18, 12, 8),
        title: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: kSmartPrimarySoft,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                note.category,
                style: GoogleFonts.josefinSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: kPrimary,
                ),
              ),
            ),
            IconButton(
              icon: Icon(
                note.isPinned ? Icons.star_rounded : Icons.star_outline_rounded,
                color: note.isPinned ? const Color(0xFFD97706) : kTextSecondary,
              ),
              onPressed: () {
                _state.toggleNotePin(note.id);
                Navigator.pop(ctx);
              },
            ),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                note.text,
                style: GoogleFonts.josefinSans(
                  fontSize: 15,
                  height: 1.45,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "${S.pick('Saved', 'जतन')} $dateStr",
                style: GoogleFonts.josefinSans(
                  fontSize: 11.5,
                  color: kTextSecondary,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () {
              _state.deleteNote(note.id);
              Navigator.pop(ctx);
            },
            child: Text(
              S.t('delete'),
              style: GoogleFonts.josefinSans(
                color: kSmartDanger,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx),
            style: ElevatedButton.styleFrom(
              backgroundColor: kSmartPrimary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(S.pick("Close", "बंद करा"), style: GoogleFonts.josefinSans()),
          ),
        ],
      ),
    );
  }

  Widget _buildMarketCard() {
    final rates = _state.mandiPrices;
    final first = rates.isNotEmpty ? rates[0] : null;
    final second = rates.length > 1 ? rates[1] : null;

    return SkeuoCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      onTap: () {
        AppHaptics.select();
        widget.onNavigateTab?.call(1);
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    S.t('market_rates'),
                    style: GoogleFonts.josefinSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: kTextPrimary,
                    ),
                  ),
                  if (first != null && first.isLive) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: kSmartSuccess.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        S.pick("GOV.IN", "शासकीय दर"),
                        style: GoogleFonts.josefinSans(
                          fontSize: 9.5,
                          fontWeight: FontWeight.w600,
                          color: kSmartSuccess,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 13, color: kPrimary),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              if (first != null)
                Expanded(
                  child: _buildMiniMarketItem(
                    crop: "${S.data(first.commodity)} (${S.data(first.variety)})",
                    mandi: S.data(first.market),
                    price: _state.formatRate(first.modalPerKg),
                    range: "₹${first.minPerKg}-${first.maxPerKg}/${S.pick('kg', 'किलो')}",
                  ),
                ),
              if (second != null) ...[
                Container(width: 1.0, height: 38, color: kDivider),
                Expanded(
                  child: _buildMiniMarketItem(
                    crop: "${S.data(second.commodity)} (${S.data(second.variety)})",
                    mandi: S.data(second.market),
                    price: _state.formatRate(second.modalPerKg),
                    range: "₹${second.minPerKg}-${second.maxPerKg}/${S.pick('kg', 'किलो')}",
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMiniMarketItem({
    required String crop,
    required String mandi,
    required String price,
    required String range,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            crop,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.josefinSans(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            mandi,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.josefinSans(
              fontSize: 11,
              fontWeight: FontWeight.w400,
              color: kTextSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.josefinSans(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: kTextPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Text(
                range,
                style: GoogleFonts.josefinSans(
                  fontSize: 10,
                  fontWeight: FontWeight.w500,
                  color: kSmartPrimary,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
