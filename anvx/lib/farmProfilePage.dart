import 'package:anvx/services/app_state.dart';
import 'package:anvx/settingsPage.dart';
import 'package:anvx/tools/colorTheme.dart';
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
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          "My Farm & Sensors",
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
                          gradient: const LinearGradient(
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
                                      const Icon(Icons.verified_rounded, size: 12, color: kSmartPrimary),
                                      const SizedBox(width: 4),
                                      Text(
                                        "Verified",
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
                              "${_state.orchardName} • ${_state.formatArea(_state.acreage)}",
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
                    "Live Climate & Orchard Telemetry",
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
                          "Air Humidity",
                          "${_state.weather.humidity}%",
                          _state.weather.humidity > 75 ? "High" : "Optimal",
                          kFreshEmerald,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSensorTile(
                          "Wind Speed",
                          "${_state.weather.windKmh.round()} km/h",
                          _state.weather.windKmh > 25 ? "Breezy" : "Calm",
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
                          "Air Temp",
                          _state.formatTemp(_state.weather.tempC),
                          "Feels ${_state.formatTemp(_state.weather.apparentTempC)}",
                          kFreshAquaDark,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildSensorTile(
                          "Precipitation",
                          "${_state.weather.precipitationMm.toStringAsFixed(1)} mm",
                          "${_state.weather.rainChance}% chance",
                          kFreshEmeraldDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                ],

                // Drip Irrigation Status
                SkeuoCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              "Smart Drip System",
                              style: GoogleFonts.josefinSans(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: kTextPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: kSmartSuccess.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: kSmartSuccess),
                            ),
                            child: Text(
                              "ONLINE",
                              style: GoogleFonts.josefinSans(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: kSmartSuccess,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _state.toggleSectorA(),
                        child: _buildDripRow(
                          "Sector A (Trees 1 - 400)",
                          _state.sectorAActive ? "Drip Active • 42 mins left" : "Paused • Tap to resume",
                          _state.sectorAActive,
                        ),
                      ),
                      Divider(color: kDivider, height: 18),
                      InkWell(
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _state.toggleSectorB(),
                        child: _buildDripRow(
                          "Sector B (Young Saplings)",
                          _state.sectorBActive ? "Drip Active • 25 mins left" : "Standby • Next at 04:30 PM",
                          _state.sectorBActive,
                        ),
                      ),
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
                        title: Text("App Settings", style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
                        subtitle: Text("Profile, Units, Live Sync & History", style: GoogleFonts.josefinSans(fontSize: 11.5, color: kTextSecondary)),
                        trailing: Icon(Icons.chevron_right_rounded, color: kPrimary),
                      ),
                      Divider(color: kDivider, height: 1),
                      ListTile(
                        onTap: () => _state.toggleLanguage(),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kSmartPrimarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.language_rounded, color: kPrimary, size: 20),
                        ),
                        title: Text("Language", style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
                        trailing: Text(
                          _state.isMarathi ? "मराठी (English)" : "English (मराठी)",
                          style: GoogleFonts.josefinSans(fontSize: 12, color: kTextSecondary, fontWeight: FontWeight.w600),
                        ),
                      ),
                      Divider(color: kDivider, height: 1),
                      ListTile(
                        onTap: () => _state.toggleAlerts(!_state.alertsEnabled),
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kSmartPrimarySoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(Icons.notifications_none_rounded, color: kPrimary, size: 20),
                        ),
                        title: Text("Alerts", style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
                        trailing: Icon(
                          _state.alertsEnabled ? Icons.toggle_on_rounded : Icons.toggle_off_rounded,
                          color: _state.alertsEnabled ? kPrimary : kTextHint,
                          size: 36,
                        ),
                      ),
                      Divider(color: kDivider, height: 1),
                      ListTile(
                        onTap: () {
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
                        title: Text("Agronomist Helpline", style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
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
                          child: const Icon(Icons.eco_rounded, color: kSmartPrimary, size: 20),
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
                        subtitle: Text("All AI Crop Models Online", style: GoogleFonts.josefinSans(fontSize: 11, color: kSmartSuccess, fontWeight: FontWeight.w600)),
                        trailing: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: kSmartPrimary.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text("Active", style: GoogleFonts.josefinSans(fontSize: 11, fontWeight: FontWeight.w700, color: kSmartPrimary)),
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

  Widget _buildDripRow(String title, String subtitle, bool isActive) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.josefinSans(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.josefinSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: isActive ? kPrimary : kTextHint,
                ),
              ),
              ],
          ),
        ),
        const SizedBox(width: 8),
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: isActive ? kSmartSuccess : const Color(0xFFCBD5E1),
            boxShadow: isActive
                ? [
                    BoxShadow(
                      color: kSmartSuccess.withValues(alpha: 0.6),
                      blurRadius: 6,
                    )
                  ]
                : [],
          ),
        ),
      ],
    );
  }
}
