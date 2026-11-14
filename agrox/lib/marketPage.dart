import 'package:agrox/tools/colorTheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  int _selectedCategoryIndex = 0;
  final List<String> _categories = ["All", "Pomegranate", "Onion", "Tomato", "Grapes"];

  final List<Map<String, dynamic>> _commodities = [
    {
      "name": "Pomegranate (Bhagwa)",
      "variety": "Grade A Export",
      "mandi": "Solapur APMC",
      "price": 145,
      "change": "+8.4%",
      "isPositive": true,
      "arrivals": "140 Qtl",
    },
    {
      "name": "Pomegranate (Arakta)",
      "variety": "Domestic Quality",
      "mandi": "Sangamner APMC",
      "price": 95,
      "change": "+3.2%",
      "isPositive": true,
      "arrivals": "85 Qtl",
    },
    {
      "name": "Red Onion",
      "variety": "Garva Special",
      "mandi": "Lasalgaon APMC",
      "price": 28,
      "change": "-2.1%",
      "isPositive": false,
      "arrivals": "1,250 Qtl",
    },
    {
      "name": "Tomato (Hybrid)",
      "variety": "Abhinav",
      "mandi": "Narayangaon APMC",
      "price": 36,
      "change": "+12.5%",
      "isPositive": true,
      "arrivals": "620 Qtl",
    },
    {
      "name": "Grapes (Thompson)",
      "variety": "Seedless Table",
      "mandi": "Nashik APMC",
      "price": 82,
      "change": "+1.8%",
      "isPositive": true,
      "arrivals": "310 Qtl",
    },
  ];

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
                // Header
                Row(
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
                              "Mandi Prices",
                              style: GoogleFonts.josefinSans(
                                fontSize: 25,
                                fontWeight: FontWeight.w700,
                                color: kTextPrimary,
                                letterSpacing: -0.5,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              "Live rates across APMCs",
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
                    SkeuoCard(
                      padding: const EdgeInsets.all(9),
                      borderRadius: 14,
                      onTap: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: kSurfaceElevated,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            content: Text("Rates updated", style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.bold)),
                          ),
                        );
                      },
                      child: const Icon(Icons.refresh_rounded, color: kPrimary, size: 20),
                    ),
                  ],
                ),

                const SizedBox(height: 16),

                // Featured Card (Bhagwa Pomegranate)
                SkeuoCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Bhagwa Pomegranate",
                            style: GoogleFonts.josefinSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: kTextPrimary,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: kSmartPrimarySoft,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: kSmartPrimary.withValues(alpha: 0.3)),
                            ),
                            child: Text(
                              "Solapur APMC",
                              style: GoogleFonts.josefinSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: kSmartPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            "₹145",
                            style: GoogleFonts.josefinSans(
                              fontSize: 36,
                              fontWeight: FontWeight.w700,
                              color: kTextPrimary,
                            ),
                          ),
                          Text(
                            " / kg",
                            style: GoogleFonts.josefinSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: kTextSecondary,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                            decoration: BoxDecoration(
                              color: kSmartSuccess.withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              "+8.4%",
                              style: GoogleFonts.josefinSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: kSmartSuccess,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        "Min ₹120/kg  •  Max ₹172/kg  •  Arrivals 140 Qtl",
                        style: GoogleFonts.josefinSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: kTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Categories
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: List.generate(_categories.length, (index) {
                      final isSelected = _selectedCategoryIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedCategoryIndex = index),
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
                          decoration: BoxDecoration(
                            color: isSelected ? kSmartPrimary : kSurface,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? kSmartPrimary : kSmartBorderSubtle,
                              width: 1.2,
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: kSmartPrimary.withValues(alpha: 0.35),
                                      offset: const Offset(0, 3),
                                      blurRadius: 6,
                                    ),
                                    const BoxShadow(
                                      color: Colors.white,
                                      offset: Offset(-2, -2),
                                      blurRadius: 4,
                                    ),
                                  ]
                                : [
                                    BoxShadow(
                                      color: Colors.white.withValues(alpha: 0.9),
                                      offset: const Offset(-2, -2),
                                      blurRadius: 4,
                                    ),
                                    BoxShadow(
                                      color: Colors.black.withValues(alpha: 0.05),
                                      offset: const Offset(2, 3),
                                      blurRadius: 6,
                                    ),
                                  ],
                          ),
                          child: Text(
                            _categories[index],
                            style: GoogleFonts.josefinSans(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                              color: isSelected ? Colors.white : kTextSecondary,
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 14),

                // Commodity List
                ListView.separated(
                  itemCount: _commodities.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  separatorBuilder: (context, index) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final item = _commodities[index];
                    final isPositive = item['isPositive'] as bool;

                    return SkeuoCard(
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
                      borderRadius: 18,
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item['name'] as String,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w700,
                                    color: kTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  "${item['variety']} • ${item['mandi']}",
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: kTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text(
                                "₹${item['price']}/kg",
                                style: GoogleFonts.josefinSans(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: kTextPrimary,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: isPositive ? kSmartSuccess.withValues(alpha: 0.15) : kSmartDanger.withValues(alpha: 0.15),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: Text(
                                  item['change'] as String,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w700,
                                    color: isPositive ? kSmartSuccess : kSmartDanger,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
