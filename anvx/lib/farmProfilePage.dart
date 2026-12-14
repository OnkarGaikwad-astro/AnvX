import 'package:anvx/services/app_state.dart';
import 'package:anvx/settingsPage.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:anvx/yieldExpensesPage.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FarmProfilePage extends StatefulWidget {
  final String username;
  const FarmProfilePage({super.key, required this.username});

  @override
  State<FarmProfilePage> createState() => _FarmProfilePageState();
}

class _FarmProfilePageState extends State<FarmProfilePage> {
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
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kSmartSurface.withValues(alpha: 0.9),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: kTextPrimary),
          onPressed: () {
            AppHaptics.tap();
            Navigator.pop(context);
          },
        ),
        title: Text(
          S.t('my_farm_sensors'),
          style: GoogleFonts.josefinSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: kTextPrimary,
          ),
        ),
        centerTitle: true,
        shape: Border(
          bottom: BorderSide(color: kSmartBorderSubtle, width: 0.8),
        ),
      ),
      body: GlassBackdrop(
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
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Header
                SkeuoCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 18,
                  child: Row(
                    children: [
                      Container(
                        width: 58,
                        height: 58,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                            colors: [
                              kSmartPrimary,
                              kSmartPurple,
                            ],
                          ),
                        ),
                        child: Center(
                          child: Text(
                            _state.farmerName.isNotEmpty ? _state.farmerName[0].toUpperCase() : "A",
                            style: GoogleFonts.josefinSans(
                              fontSize: 26,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    _state.farmerName,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 18,
                                      fontWeight: FontWeight.w600,
                                      color: kTextPrimary,
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: kSmartPrimary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Icon(Icons.verified_rounded, size: 12, color: kSmartPrimary),
                                      const SizedBox(width: 4),
                                      Text(
                                        S.t('verified'),
                                        style: GoogleFonts.josefinSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: kSmartPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "${S.name(_state.orchardName)} • ${_state.formatArea(_state.acreage)}",
                              style: GoogleFonts.josefinSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: kTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                if (_state.showSoilSensorsOnFarm) ...[
                  // Soil & Climate Telemetry
                  Text(
                    S.t('live_telemetry'),
                    style: GoogleFonts.josefinSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),

                  Row(
                    children: [
                      Expanded(
                        child: _buildSensorTile(
                          S.t('air_humidity'),
                          "${_state.weather.humidity}%",
                          _state.weather.humidity > 75 ? S.pick("High", "जास्त") : S.pick("Optimal", "योग्य"),
                          kFreshEmerald,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSensorTile(
                          S.t('wind_speed'),
                          "${_state.weather.windKmh.round()} km/h",
                          _state.weather.windKmh > 25 ? S.pick("Breezy", "जोराचा") : S.pick("Calm", "शांत"),
                          kFreshAmber,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildSensorTile(
                          S.t('air_temp'),
                          _state.formatTemp(_state.weather.tempC),
                          "${S.t('feels')} ${_state.formatTemp(_state.weather.apparentTempC)}",
                          kFreshAquaDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSensorTile(
                          S.t('precipitation'),
                          "${_state.weather.precipitationMm.toStringAsFixed(1)} mm",
                          "${_state.weather.rainChance}% ${S.pick('chance', 'शक्यता')}",
                          kFreshEmeraldDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                // Yield & Expense Logs Card
                SkeuoCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 18,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const YieldExpensesPage()),
                    );
                  },
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: kSmartSuccessSoft,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(
                          Icons.receipt_long_rounded,
                          color: kSmartSuccess,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              S.t('yield_expense_logs'),
                              style: GoogleFonts.josefinSans(
                                fontSize: 15.5,
                                fontWeight: FontWeight.w700,
                                color: kTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              "${_state.totalYieldKg.round()} ${S.t('kg_yield')} • ₹${_state.totalExpensesInr.round()} ${S.t('spent')}",
                              style: GoogleFonts.josefinSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: kTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: kPrimary),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Settings
                SkeuoCard(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  borderRadius: 18,
                  child: Column(
                    children: [
                      ListTile(
                        onTap: () {
                          AppHaptics.tap();
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const SettingsPage()),
                          );
                        },
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kSmartPrimarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.tune_rounded, color: kPrimary, size: 20),
                        ),
                        title: Text(S.t('app_settings'), style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
                        subtitle: Text(S.pick("Profile, Units, Live Sync & History", "प्रोफाइल, एकके, थेट सिंक आणि इतिहास"), style: GoogleFonts.josefinSans(fontSize: 11.5, color: kTextSecondary)),
                        trailing: Icon(Icons.chevron_right_rounded, color: kPrimary),
                      ),
                      Divider(color: kDivider, height: 1),
                      ListTile(
                        onTap: () {
                          AppHaptics.select();
                          _state.toggleLanguage();
                        },
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kSmartPrimarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.language_rounded, color: kPrimary, size: 20),
                        ),
                        title: Text(S.t('language'), style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
                        trailing: Text(
                          _state.isMarathi ? "मराठी (English)" : "English (मराठी)",
                          style: GoogleFonts.josefinSans(fontSize: 12, color: kTextSecondary, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Divider(color: kDivider, height: 1),
                      ListTile(
                        onTap: () {
                          AppHaptics.select();
                          _state.toggleAlerts(!_state.alertsEnabled);
                        },
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kSmartPrimarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.notifications_none_rounded, color: kPrimary, size: 20),
                        ),
                        title: Text(S.t('alerts'), style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
                        trailing: Icon(
                          _state.alertsEnabled ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
                          color: _state.alertsEnabled ? kPrimary : kTextHint,
                          size: 36,
                        ),
                      ),
                      Divider(color: kDivider, height: 1),
                      ListTile(
                        onTap: () {
                          AppHaptics.tap();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: kSmartSurface,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(color: kSmartBorderSubtle),
                              ),
                              content: Text(
                                "Connecting to Agronomist Helpline (1800-ANVX)...",
                                style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        },
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kSunAmber.withValues(alpha: 0.16),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.headset_mic_outlined, color: Color(0xFFD97706), size: 20),
                        ),
                        title: Text(S.t('helpline'), style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
                        trailing: Text("1800-ANVX", style: GoogleFonts.josefinSans(fontSize: 12, color: const Color(0xFFD97706), fontWeight: FontWeight.w700)),
                      ),
                      Divider(color: kDivider, height: 1),
                      ListTile(
                        leading: Container(
                          width: 38,
                          height: 38,
                          decoration: BoxDecoration(
                            color: kSmartPrimarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.eco_rounded, color: kSmartPrimary, size: 20),
                        ),
                        title: RichText(
                          text: TextSpan(
                            children: [
                              TextSpan(
                                text: "Anv",
                                style: GoogleFonts.moiraiOne(
                                  fontSize: 14,
                                  color: kTextPrimary,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              TextSpan(
                                text: "X ",
                                style: GoogleFonts.moiraiOne(
                                  fontSize: 15,
                                  color: kSmartPrimary,
                                  fontWeight: FontWeight.w900,
                                ),
                              ),
                              TextSpan(
                                text: "System v1.2",
                                style: GoogleFonts.josefinSans(
                                  fontSize: 13,
                                  color: kTextPrimary,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        subtitle: Text(S.pick("All AI Crop Models Online", "सर्व AI पीक मॉडेल्स ऑनलाइन"), style: GoogleFonts.josefinSans(fontSize: 11, color: kSmartSuccess, fontWeight: FontWeight.w600)),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: kSmartPrimary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(S.pick("Active", "सक्रिय"), style: GoogleFonts.josefinSans(fontSize: 11, fontWeight: FontWeight.w700, color: kSmartPrimary)),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
          ),
        ),
      ),
    );
  }

  Widget _buildSensorTile(String label, String value, String status, Color color) {
    return SkeuoCard(
      padding: const EdgeInsets.all(12),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.josefinSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w500,
                    color: kTextSecondary,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  status,
                  style: GoogleFonts.josefinSans(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: color,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: Alignment.centerLeft,
            child: Text(
              value,
              style: GoogleFonts.josefinSans(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: kTextPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
