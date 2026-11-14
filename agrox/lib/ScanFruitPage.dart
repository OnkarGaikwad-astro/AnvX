import 'package:agrox/tools/colorTheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class Scanfruitpage extends StatefulWidget {
  const Scanfruitpage({super.key});

  @override
  State<Scanfruitpage> createState() => _ScanfruitpageState();
}

class _ScanfruitpageState extends State<Scanfruitpage>
    with SingleTickerProviderStateMixin {
  late AnimationController _laserController;
  int _selectedSampleIndex = 0;
  bool _isAnalyzing = false;
  bool _showReport = true;

  final List<Map<String, dynamic>> _sampleCases = [
    {
      "name": "Healthy Fruit",
      "status": "Healthy Fruit (Grade A)",
      "confidence": 99,
      "isHealthy": true,
      "statusColor": kSmartSuccess,
      "symptoms": "Uniform rind color, clear skin, no fungal lesions or borer damage.",
      "treatment": "Routine preventive maintenance. Maintain regular drip schedule.",
    },
    {
      "name": "Anthracnose",
      "status": "Anthracnose Fungal Spot",
      "confidence": 94,
      "isHealthy": false,
      "statusColor": Color(0xFFF59E0B),
      "symptoms": "Circular brownish sunken spots on fruit surface.",
      "treatment": "Spray Difenoconazole 25% EC (1 ml/L) in early morning.",
    },
    {
      "name": "Bacterial Blight",
      "status": "Bacterial Blight (Telya)",
      "confidence": 92,
      "isHealthy": false,
      "statusColor": kSmartDanger,
      "symptoms": "Dark oily water-soaked spots with rind cracking.",
      "treatment": "Spray Streptocycline (0.5 g/L) + Copper Oxychloride (2.5 g/L).",
    },
    {
      "name": "Fruit Borer",
      "status": "Fruit Borer Damage",
      "confidence": 90,
      "isHealthy": false,
      "statusColor": Color(0xFFDC2626),
      "symptoms": "Pinholes on rind with entry frass and internal damage risk.",
      "treatment": "Apply Emamectin Benzoate 5% SG (0.4 g/L). Install pheromone traps.",
    },
  ];

  @override
  void initState() {
    super.initState();
    _laserController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _laserController.dispose();
    super.dispose();
  }

  void _triggerScan() {
    setState(() {
      _isAnalyzing = true;
      _showReport = false;
    });

    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
          _showReport = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final currentCase = _sampleCases[_selectedSampleIndex];

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: Padding(
          padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
          child: SkeuoCard(
            padding: const EdgeInsets.all(8),
            borderRadius: 12,
            onTap: () => Navigator.pop(context),
            child: const Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: kPrimary),
          ),
        ),
        title: Text(
          "Crop Diagnosis",
          style: GoogleFonts.josefinSans(
            fontSize: 19,
            fontWeight: FontWeight.w700,
            color: kTextPrimary,
          ),
        ),
        centerTitle: true,
      ),
      body: GlassBackdrop(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Sample Chips (Skeuomorphic Raised vs Sunken)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                child: Row(
                  children: List.generate(_sampleCases.length, (index) {
                    final item = _sampleCases[index];
                    final isSelected = _selectedSampleIndex == index;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedSampleIndex = index);
                        _triggerScan();
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 10),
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
                                    color: kSmartPrimary.withValues(alpha: 0.3),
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
                          item['name'] as String,
                          style: GoogleFonts.josefinSans(
                            fontSize: 13,
                            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w600,
                            color: isSelected ? Colors.white : kTextSecondary,
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),

              const SizedBox(height: 16),

              // Viewfinder Enclosure
              SkeuoCard(
                padding: EdgeInsets.zero,
                borderRadius: 24,
                child: Container(
                  height: 270,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFFCBE0EE),
                        Color(0xFFDCEAF4),
                      ],
                    ),
                  ),
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      // Simulated fruit preview with 3D gradient
                      Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            center: const Alignment(-0.3, -0.3),
                            colors: [
                              Colors.white,
                              (currentCase['statusColor'] as Color).withValues(alpha: 0.8),
                              currentCase['statusColor'] as Color,
                            ],
                          ),
                          border: Border.all(
                            color: Colors.white,
                            width: 3,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: (currentCase['statusColor'] as Color).withValues(alpha: 0.45),
                              offset: const Offset(0, 8),
                              blurRadius: 20,
                            ),
                          ],
                        ),
                        child: Center(
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(16),
                            child: Image.asset(
                              "assets/icons/Pomo_icon.png",
                              width: 60,
                              height: 60,
                              fit: BoxFit.contain,
                            ),
                          ),
                        ),
                      ),

                      // AgroX Lens Badge
                      Positioned(
                        top: 16,
                        left: 16,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.88),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: kSmartBorderSubtle, width: 1.2),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.06),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.asset("assets/icons/Pomo_icon.png", width: 18, height: 18, fit: BoxFit.cover),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "AgroX Lens",
                                style: GoogleFonts.josefinSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: kPrimaryVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),

                      // Corner brackets
                      Positioned(
                        top: 24,
                        left: 24,
                        child: _buildCorner(top: true, left: true),
                      ),
                      Positioned(
                        top: 24,
                        right: 24,
                        child: _buildCorner(top: true, left: false),
                      ),
                      Positioned(
                        bottom: 24,
                        left: 24,
                        child: _buildCorner(top: false, left: true),
                      ),
                      Positioned(
                        bottom: 24,
                        right: 24,
                        child: _buildCorner(top: false, left: false),
                      ),

                      // Animated Laser Line
                      AnimatedBuilder(
                        animation: _laserController,
                        builder: (context, child) {
                          return Positioned(
                            top: 30 + (_laserController.value * 210),
                            left: 30,
                            right: 30,
                            child: Container(
                              height: 3,
                              decoration: BoxDecoration(
                                color: kScanAction, // Pomegranate Ruby Laser
                                borderRadius: BorderRadius.circular(2),
                                boxShadow: [
                                  BoxShadow(
                                    color: kScanAction.withValues(alpha: 0.85),
                                    blurRadius: 10,
                                    spreadRadius: 1,
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),

                      Positioned(
                        bottom: 12,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.8),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            "Position fruit inside target brackets",
                            style: GoogleFonts.josefinSans(
                              color: kTextSecondary,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 18),

              // Tactile Scan Action Button
              SizedBox(
                width: double.infinity,
                child: SkeuoButton(
                  onPressed: _isAnalyzing ? null : _triggerScan,
                  color: kScanAction, // High-contrast Pomegranate Jewel Ruby #A81D39!
                  borderRadius: 18,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _isAnalyzing
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                            )
                          : const Icon(Icons.document_scanner_rounded, size: 21, color: Colors.white),
                      const SizedBox(width: 8),
                      Text(
                        _isAnalyzing ? "Analyzing Pomegranate..." : "Scan & Inspect",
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

              const SizedBox(height: 18),

              // Diagnostic Report Plate
              if (_showReport) ...[
                SkeuoCard(
                  padding: const EdgeInsets.all(20),
                  borderRadius: 22,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              currentCase['status'] as String,
                              style: GoogleFonts.josefinSans(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: kTextPrimary,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: (currentCase['statusColor'] as Color).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: (currentCase['statusColor'] as Color).withValues(alpha: 0.5),
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              "${currentCase['confidence']}% match",
                              style: GoogleFonts.josefinSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: currentCase['statusColor'] as Color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 14),
                      Text(
                        "Symptoms",
                        style: GoogleFonts.josefinSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: kTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        currentCase['symptoms'] as String,
                        style: GoogleFonts.josefinSans(
                          fontSize: 13,
                          color: kTextPrimary,
                          height: 1.4,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        "Action / Spray Remedy",
                        style: GoogleFonts.josefinSans(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: kTextSecondary,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        currentCase['treatment'] as String,
                        style: GoogleFonts.josefinSans(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: kPrimary,
                          height: 1.4,
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: SkeuoCard(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              borderRadius: 14,
                              onTap: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: kSurfaceElevated,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    content: Text("Agronomist consultation booked", style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.bold)),
                                  ),
                                );
                              },
                              child: Center(
                                child: Text("Talk to Expert", style: GoogleFonts.josefinSans(fontSize: 13, fontWeight: FontWeight.w700, color: kTextPrimary)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: SkeuoButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: kSurfaceElevated,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    content: Text("Diagnosis PDF saved", style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.bold)),
                                  ),
                                );
                              },
                              color: kPrimary,
                              borderRadius: 14,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Center(
                                child: Text("Save Report", style: GoogleFonts.josefinSans(fontSize: 13, fontWeight: FontWeight.w700, color: Colors.white)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 40),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCorner({required bool top, required bool left}) {
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        border: Border(
          top: top ? const BorderSide(color: kPrimary, width: 3.5) : BorderSide.none,
          bottom: !top ? const BorderSide(color: kPrimary, width: 3.5) : BorderSide.none,
          left: left ? const BorderSide(color: kPrimary, width: 3.5) : BorderSide.none,
          right: !left ? const BorderSide(color: kPrimary, width: 3.5) : BorderSide.none,
        ),
      ),
    );
  }
}
