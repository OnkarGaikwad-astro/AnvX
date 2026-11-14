import 'package:agrox/ScanFruitPage.dart';
import 'package:agrox/tools/colorTheme.dart';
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
  final List<Map<String, dynamic>> _todayTasks = [
    {
      "time": "07:30 AM",
      "title": "Weedicide Spray",
      "subtitle": "Sector 1 (Bhagwa)",
      "done": true,
    },
    {
      "time": "01:00 PM",
      "title": "Fungicide Spray",
      "subtitle": "Bordeaux mixture 0.5%",
      "done": false,
    },
    {
      "time": "04:30 PM",
      "title": "Watering Plants",
      "subtitle": "Drip Line 4 • 60 mins",
      "done": false,
    },
    {
      "time": "07:30 PM",
      "title": "NPK 19:19:19 Fertilizer",
      "subtitle": "Fertigation Tank 2",
      "done": false,
    },
  ];

  @override
  Widget build(BuildContext context) {
    return GlassBackdrop(
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 12),

              // 1. Farmer Greeting
              _buildGreeting(),

              const SizedBox(height: 18),

              // 2. Weather Plate (Tactile Ceramic & Sunlight Cream)
              _buildWeatherCard(),

              const SizedBox(height: 16),

              // 3. AI Scan Fruit Hero Card (Tactile Terracotta Button)
              _buildScanCard(),

              const SizedBox(height: 18),

              // 4. Quick Action Hub (3 Tactile 3D Plates)
              _buildQuickActions(),

              const SizedBox(height: 20),

              // 5. Today's Tasks (Skeuomorphic Checklist with Sunken Wells)
              _buildScheduleCard(),

              const SizedBox(height: 20),

              // 6. Market Rates Plate
              _buildMarketCard(),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGreeting() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            Container(
              width: 44,
              height: 44,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: kSmartSurfaceSolid,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: kSmartBorderSubtle, width: 1.2),
                boxShadow: [
                  BoxShadow(
                    color: kPrimary.withValues(alpha: 0.12),
                    offset: const Offset(0, 3),
                    blurRadius: 6,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset("assets/icons/Pomo_icon.png", fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Hello, ${widget.username}",
                  style: GoogleFonts.josefinSans(
                    fontSize: 25,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.location_on_rounded, size: 15, color: kPrimary),
                    const SizedBox(width: 4),
                    Text(
                      "Pomegranate Orchard • Sangamner",
                      style: GoogleFonts.josefinSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kTextSecondary,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
        SkeuoCard(
          padding: const EdgeInsets.all(10),
          borderRadius: 14,
          child: const Icon(
            Icons.notifications_none_rounded,
            size: 20,
            color: kPrimary,
          ),
        ),
      ],
    );
  }

  Widget _buildWeatherCard() {
    return SkeuoCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Today's Weather",
                style: GoogleFonts.josefinSans(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: kTextSecondary,
                  letterSpacing: 0.3,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    "32°",
                    style: GoogleFonts.josefinSans(
                      fontSize: 38,
                      fontWeight: FontWeight.w700,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Sunny & Dry",
                    style: GoogleFonts.josefinSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: kPrimary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                "Humidity 42%  •  Wind 14 km/h  •  Rain 5%",
                style: GoogleFonts.josefinSans(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: kTextSecondary,
                ),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  kColorCream,
                  kColorApricot,
                ],
              ),
              border: Border.all(
                color: Colors.white,
                width: 2,
              ),
              boxShadow: [
                BoxShadow(
                  color: kColorApricot.withValues(alpha: 0.5),
                  offset: const Offset(0, 4),
                  blurRadius: 10,
                ),
                const BoxShadow(
                  color: Colors.white,
                  offset: Offset(-2, -2),
                  blurRadius: 4,
                ),
              ],
            ),
            child: const Icon(
              Icons.wb_sunny_rounded,
              size: 34,
              color: Color(0xFFB45309), // Warm rich amber sun
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScanCard() {
    return SkeuoCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 38,
                height: 38,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: kSmartSurfaceSolid,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: kScanAction.withValues(alpha: 0.35), width: 1.2),
                  boxShadow: [
                    BoxShadow(
                      color: kScanAction.withValues(alpha: 0.15),
                      offset: const Offset(0, 3),
                      blurRadius: 6,
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(9),
                  child: Image.asset("assets/icons/Pomo_icon.png", fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 12),
              Text(
                "Scan Pomegranate",
                style: GoogleFonts.josefinSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            "Take a photo of fruit or leaves to inspect for bacterial blight, anthracnose, or fruit borers.",
            style: GoogleFonts.josefinSans(
              fontSize: 13,
              color: kTextSecondary,
              height: 1.4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: SkeuoButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const Scanfruitpage()),
                );
              },
              color: kScanAction, // High-contrast Pomegranate Jewel Ruby #A81D39!
              borderRadius: 16,
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.camera_alt_rounded, size: 19, color: Colors.white),
                  const SizedBox(width: 8),
                  Text(
                    "Scan Fruit Now",
                    style: GoogleFonts.josefinSans(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                      letterSpacing: 0.5,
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
    return Row(
      children: [
        Expanded(
          child: _buildActionGlassTile(
            icon: Icons.storefront_rounded,
            title: "Market",
            subtitle: "Bhagwa ₹145",
            iconColor: const Color(0xFFD97706),
            onTap: () => widget.onNavigateTab?.call(1),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionGlassTile(
            icon: Icons.calendar_month_rounded,
            title: "Schedule",
            subtitle: "4 tasks",
            iconColor: kPrimary,
            onTap: () => widget.onNavigateTab?.call(3),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildActionGlassTile(
            icon: Icons.water_drop_rounded,
            title: "Drip",
            subtitle: "68% moist",
            iconColor: kSmartSuccess,
            onTap: () => widget.onNavigateTab?.call(4),
          ),
        ),
      ],
    );
  }

  Widget _buildActionGlassTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color? iconColor,
  }) {
    return SkeuoCard(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      borderRadius: 18,
      onTap: onTap,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              color: (iconColor ?? kPrimary).withValues(alpha: 0.16),
              border: Border.all(
                color: (iconColor ?? kPrimary).withValues(alpha: 0.35),
                width: 1.2,
              ),
            ),
            child: Icon(icon, color: iconColor ?? kPrimary, size: 22),
          ),
          const SizedBox(height: 10),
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
              fontWeight: FontWeight.w600,
              color: kTextSecondary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScheduleCard() {
    return SkeuoCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Today's Schedule",
                style: GoogleFonts.josefinSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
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
            itemCount: _todayTasks.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            separatorBuilder: (context, index) => Container(
              height: 1,
              margin: const EdgeInsets.symmetric(vertical: 8),
              color: kDivider,
            ),
            itemBuilder: (context, index) {
              final task = _todayTasks[index];
              final isDone = task['done'] as bool;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    task['done'] = !isDone;
                  });
                },
                child: Row(
                  children: [
                    // SmartSpend Ocean Steel tactile checkbox
                    Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDone ? kSmartPrimary : kSurfaceSunken,
                        border: Border.all(
                          color: isDone ? kSmartPrimary : const Color(0xFFD5E4EE),
                          width: 1.5,
                        ),
                        boxShadow: isDone
                            ? [
                                BoxShadow(
                                  color: kSmartPrimary.withValues(alpha: 0.4),
                                  offset: const Offset(0, 2),
                                  blurRadius: 5,
                                ),
                              ]
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  offset: const Offset(1, 1),
                                  blurRadius: 2,
                                ),
                                const BoxShadow(
                                  color: Colors.white,
                                  offset: Offset(-1, -1),
                                  blurRadius: 2,
                                ),
                              ],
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
                            task['title'] as String,
                            style: GoogleFonts.josefinSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: isDone ? kTextHint : kTextPrimary,
                              decoration: isDone ? TextDecoration.lineThrough : null,
                            ),
                          ),
                          Text(
                            task['subtitle'] as String,
                            style: GoogleFonts.josefinSans(
                              fontSize: 12,
                              color: isDone ? kTextHint : kTextSecondary,
                              fontWeight: FontWeight.w500,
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

  Widget _buildMarketCard() {
    return SkeuoCard(
      padding: const EdgeInsets.all(20),
      borderRadius: 22,
      onTap: () => widget.onNavigateTab?.call(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Mandi Rates",
                style: GoogleFonts.josefinSans(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
              const Icon(Icons.arrow_forward_ios_rounded, size: 14, color: kPrimary),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildMiniMarketItem(
                  crop: "Pomegranate (Bhagwa)",
                  mandi: "Solapur APMC",
                  price: "₹145/kg",
                  change: "+8.4%",
                  isUp: true,
                ),
              ),
              Container(width: 1.2, height: 42, color: kDivider),
              Expanded(
                child: _buildMiniMarketItem(
                  crop: "Onion (Nashik)",
                  mandi: "Lasalgaon",
                  price: "₹28/kg",
                  change: "-2.1%",
                  isUp: false,
                ),
              ),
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
    required String change,
    required bool isUp,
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
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: kTextPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                price,
                style: GoogleFonts.josefinSans(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: isUp ? kSmartSuccess.withValues(alpha: 0.15) : kSmartDanger.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  change,
                  style: GoogleFonts.josefinSans(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    color: isUp ? kSmartSuccess : kSmartDanger,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
