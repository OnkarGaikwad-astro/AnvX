import 'package:anvx/ScanFruitPage.dart';
import 'package:anvx/farmProfilePage.dart';
import 'package:anvx/notesPage.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/colorTheme.dart';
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

              // 4. Optional Drip Irrigation Card (toggled in Settings)
              if (_state.showDripOnHome) ...[
                _buildDripCard(),
                const SizedBox(height: 14),
              ],

              // 5. Scan Pomegranate Card
              if (_state.showScanOnHome) ...[
                _buildScanCard(),
                const SizedBox(height: 14),
              ],

              // 6. Overview 2x2 Grid
              if (_state.showOverviewOnHome) ...[
                _buildQuickActions(),
                const SizedBox(height: 16),
              ],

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
                _state.isMarathi ? "नमस्कार, ${_state.farmerName}" : "Hello, ${_state.farmerName}",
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
                      "${_state.cropVariety} • ${_state.locationName}",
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
      onTap: () => _state.fetchLiveWeather(),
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
                        "WEATHER • ${_state.locationName.toUpperCase()}",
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
                            ? "SYNCING"
                            : (w.isLive ? "LIVE" : "CACHED"),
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
                        w.condition,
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
                  "Feels ${_state.formatTemp(w.apparentTempC)}  •  Humidity ${w.humidity}%  •  Wind ${w.windKmh.round()} km/h",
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
                  "Precip ${w.precipitationMm.toStringAsFixed(1)} mm  •  Rain ${w.rainChance}%",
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
                      "Scan Pomegranate",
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
                      "Instant fruit disease inspection",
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
                    "Scan Fruit Now",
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
    final mandiBadge = topMandi != null ? "${topMandi.commodity} • ${topMandi.market}" : "Tap for rates";

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildOverviewStyleCard(
                title: "Mandi Rate",
                value: mandiValue,
                badgeText: mandiBadge,
                icon: Icons.storefront_rounded,
                iconColor: const Color(0xFFD97706),
                iconBg: kSunAmber.withValues(alpha: 0.16),
                badgeColor: kSmartSuccess,
                badgeIcon: Icons.trending_up_rounded,
                onTap: () => widget.onNavigateTab?.call(1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildOverviewStyleCard(
                title: "Schedule",
                value: "$pendingTasks left",
                badgeText: "$totalTasks tasks today",
                icon: Icons.calendar_today_rounded,
                iconColor: kPrimary,
                iconBg: kSmartPrimarySoft,
                badgeColor: kSmartPrimary,
                badgeIcon: Icons.schedule_rounded,
                onTap: () => widget.onNavigateTab?.call(3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: _buildOverviewStyleCard(
                title: "Drip System",
                value: _state.sectorAActive ? "Active" : "Standby",
                badgeText: _state.sectorAActive ? "Sector A running" : "Tap to manage",
                icon: Icons.water_drop_rounded,
                iconColor: _state.sectorAActive ? kSmartSuccess : kTextSecondary,
                iconBg: _state.sectorAActive ? kSmartSuccessSoft : kSmartSurface2,
                badgeColor: _state.sectorAActive ? kSmartSuccess : kTextSecondary,
                badgeIcon: Icons.sensors_rounded,
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FarmProfilePage(username: widget.username),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _buildOverviewStyleCard(
                title: "Crop Scans",
                value: "${_state.scanHistory.length} saved",
                badgeText: "AI diagnosis",
                icon: Icons.document_scanner_rounded,
                iconColor: kSmartSecondary,
                iconBg: kSmartSecondarySoft,
                badgeColor: kSmartSecondary,
                badgeIcon: Icons.biotech_rounded,
                onTap: () => widget.onNavigateTab?.call(2),
              ),
            ),
          ],
        ),
      ],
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
                  "Today's Schedule",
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
                onTap: () => widget.onNavigateTab?.call(3),
                child: Text(
                  "View All",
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
                onTap: () => _state.toggleTask(_state.todayDayKey, index),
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
                    "Add Important Note",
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
                      hintText: "Write orchard note, spray reminder, or buyer contact...",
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
                        onChanged: (v) => setModalState(() => isPinned = v ?? true),
                      ),
                      Text(
                        "Pin as Important",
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
                          "Save Note",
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
                  "Important Notes",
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
                  "View All",
                  style: GoogleFonts.josefinSans(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: kPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              GestureDetector(
                onTap: _showAddNoteSheet,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(
                    color: kSmartPrimarySoft,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.add_rounded, size: 14, color: kSmartPrimary),
                      const SizedBox(width: 3),
                      Text(
                        "Add",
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
              "No notes yet. Tap + Add to save important orchard reminders.",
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
                  onTap: () => _showNoteDetailDialog(note),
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
                          onTap: () => _state.toggleNotePin(note.id),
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
                          onTap: () => _state.deleteNote(note.id),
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
                "Saved $dateStr",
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
              "Delete",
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
            child: Text("Close", style: GoogleFonts.josefinSans()),
          ),
        ],
      ),
    );
  }

  Widget _buildDripCard() {
    return SkeuoCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 16,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Smart Drip System",
                style: GoogleFonts.josefinSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: kTextPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: kSmartSuccessSoft,
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  "ONLINE",
                  style: GoogleFonts.josefinSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: kSmartSuccess,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _state.toggleSectorA(),
            child: Row(
              children: [
                const Icon(Icons.water_drop_outlined, size: 17, color: kSmartPrimary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Sector A (Trees 1 - 400)",
                        style: GoogleFonts.josefinSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: kTextPrimary,
                        ),
                      ),
                      Text(
                        _state.sectorAActive ? "Active • Tap to pause" : "Standby • Tap to start",
                        style: GoogleFonts.josefinSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: kTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _state.sectorAActive ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
                  color: _state.sectorAActive ? kSmartSuccess : kTextHint,
                  size: 32,
                ),
              ],
            ),
          ),
          Divider(color: kDivider, height: 14),
          InkWell(
            borderRadius: BorderRadius.circular(10),
            onTap: () => _state.toggleSectorB(),
            child: Row(
              children: [
                const Icon(Icons.water_drop_outlined, size: 17, color: kSmartSecondary),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Sector B (Young Saplings)",
                        style: GoogleFonts.josefinSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: kTextPrimary,
                        ),
                      ),
                      Text(
                        _state.sectorBActive ? "Active • Tap to pause" : "Standby • Tap to start",
                        style: GoogleFonts.josefinSans(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w400,
                          color: kTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  _state.sectorBActive ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
                  color: _state.sectorBActive ? kSmartSuccess : kTextHint,
                  size: 32,
                ),
              ],
            ),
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
      onTap: () => widget.onNavigateTab?.call(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Text(
                    "Mandi Rates",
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
                        "GOV.IN",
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
                    crop: "${first.commodity} (${first.variety})",
                    mandi: first.market,
                    price: _state.formatRate(first.modalPerKg),
                    range: "₹${first.minPerKg}-${first.maxPerKg}/kg",
                  ),
                ),
              if (second != null) ...[
                Container(width: 1.0, height: 38, color: kDivider),
                Expanded(
                  child: _buildMiniMarketItem(
                    crop: "${second.commodity} (${second.variety})",
                    mandi: second.market,
                    price: _state.formatRate(second.modalPerKg),
                    range: "₹${second.minPerKg}-${second.maxPerKg}/kg",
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
