import 'package:agrox/tools/colorTheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FarmProfilePage extends StatelessWidget {
  final String username;
  const FarmProfilePage({super.key, required this.username});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: GlassBackdrop(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile Header
                SkeuoCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 22,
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
                          boxShadow: [
                            BoxShadow(
                              color: kSmartPrimary.withValues(alpha: 0.35),
                              offset: const Offset(0, 4),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            username.isNotEmpty ? username[0].toUpperCase() : "A",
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
                                Text(
                                  username,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w700,
                                    color: kTextPrimary,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: kSmartPrimary.withValues(alpha: 0.12),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(3),
                                        child: Image.asset("assets/icons/Pomo_icon.png", width: 12, height: 12),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        "Verified",
                                        style: GoogleFonts.josefinSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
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
                              "Green Valley Orchards • 4.8 Acres",
                              style: GoogleFonts.josefinSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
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

                // Soil & Climate Telemetry
                Text(
                  "Soil & Field Sensors",
                  style: GoogleFonts.josefinSans(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: _buildSensorTile("Moisture", "68%", "Optimal", kFreshEmerald),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSensorTile("Soil pH", "6.8", "Balanced", kFreshAmber),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _buildSensorTile("Root Temp", "25.4°C", "Normal", kFreshAquaDark),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildSensorTile("NPK Ratio", "180:95:210", "Good", kFreshEmeraldDark),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                // Drip Irrigation Status
                SkeuoCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Smart Drip System",
                            style: GoogleFonts.josefinSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: kTextPrimary,
                            ),
                          ),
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
                      _buildDripRow("Sector A (Trees 1 - 400)", "Drip Active • 42 mins left", true),
                      Divider(color: kDivider, height: 18),
                      _buildDripRow("Sector B (Young Saplings)", "Standby • Next at 04:30 PM", false),
                    ],
                  ),
                ),

                const SizedBox(height: 20),

                // Settings
                SkeuoCard(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  borderRadius: 22,
                  child: Column(
                    children: [
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kColorSage.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.language_rounded, color: kPrimary, size: 20),
                        ),
                        title: Text("Language", style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
                        trailing: Text("English (मराठी)", style: GoogleFonts.josefinSans(fontSize: 12, color: kTextSecondary, fontWeight: FontWeight.w600)),
                      ),
                      Divider(color: kDivider, height: 1),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kColorSage.withValues(alpha: 0.4),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.notifications_none_rounded, color: kPrimary, size: 20),
                        ),
                        title: Text("Alerts", style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
                        trailing: const Icon(Icons.toggle_on_rounded, color: kPrimary, size: 36),
                      ),
                      Divider(color: kDivider, height: 1),
                      ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: kColorApricot.withValues(alpha: 0.3),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Icon(Icons.headset_mic_outlined, color: Color(0xFFB45309), size: 20),
                        ),
                        title: Text("Agronomist Helpline", style: GoogleFonts.josefinSans(fontSize: 14, color: kTextPrimary, fontWeight: FontWeight.w700)),
                        trailing: Text("1800-AGRO-X", style: GoogleFonts.josefinSans(fontSize: 12, color: const Color(0xFFB45309), fontWeight: FontWeight.w700)),
                      ),
                      Divider(color: kDivider, height: 1),
                      ListTile(
                        leading: Container(
                          width: 38,
                          height: 38,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: kSmartSurfaceSolid,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: kSmartBorderSubtle, width: 1.2),
                          ),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset("assets/icons/Pomo_icon.png", fit: BoxFit.cover),
                          ),
                        ),
                        title: Row(
                          children: [
                            Text("Agro", style: GoogleFonts.moiraiOne(fontSize: 14, color: kTextPrimary)),
                            Text("X", style: GoogleFonts.moiraiOne(fontSize: 15, color: kSmartPrimary)),
                            const SizedBox(width: 8),
                            Text("System v1.2", style: GoogleFonts.josefinSans(fontSize: 13, color: kTextPrimary, fontWeight: FontWeight.w700)),
                          ],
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
    );
  }

  Widget _buildSensorTile(String label, String value, String status, Color color) {
    return SkeuoCard(
      padding: const EdgeInsets.all(16),
      borderRadius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                label,
                style: GoogleFonts.josefinSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: kTextSecondary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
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
          Text(
            value,
            style: GoogleFonts.josefinSans(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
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
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: GoogleFonts.josefinSans(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              subtitle,
              style: GoogleFonts.josefinSans(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isActive ? kPrimary : kTextHint,
              ),
            ),
          ],
        ),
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
