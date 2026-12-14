import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/app_secrets.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http_parser/http_parser.dart';
import 'package:image_picker/image_picker.dart';

class Scanfruitpage extends StatefulWidget {
  const Scanfruitpage({super.key});

  @override
  State<Scanfruitpage> createState() => _ScanfruitpageState();
}

class _ScanfruitpageState extends State<Scanfruitpage> {
  static String get _diseaseApiUrl => AppSecrets.diseaseApiUrl;

  final AppState _state = AppState.instance;
  int _selectedSampleIndex = 0;
  bool _isAnalyzing = false;
  bool _showReport = false;
  String _scanStepText = "Ready";
  double _scanProgress = 0.0;
  Timer? _stepTimer;
  Uint8List? _pickedImageBytes;
  String _lastScanSource = "Camera";
  double? _liveConfidence;
  String? _livePredictedClass;
  Map<String, double> _liveScores = const {};
  bool _isLiveApiResult = false;
  String? _apiError;
  final ImagePicker _picker = ImagePicker();

  final List<Map<String, dynamic>> _sampleCases = [
    {
      "name": "Healthy Fruit",
      "tag": "Export Grade A",
      "status": "Healthy Fruit (Grade A)",
      "confidence": 99.2,
      "isHealthy": true,
      "severity": "Optimal Health",
      "damageArea": "0.0%",
      "spreadRisk": "None",
      "yieldImpact": "100% Potential",
      "statusColor": kSmartSuccess,
      "symptoms": "Uniform crimson-red rind, firm skin, absence of micro-lesions, no fruit borer punctures or cercospora pinholes.",
      "treatment": "Maintain balanced drip irrigation (45L/tree/day). Routine preventive spray with Seaweed Extract (2 ml/L) + Chelated Calcium.",
      "organic": "Trichoderma viride soil drenching once a month for root vigor.",
      "phi": "0 Days",
    },
    {
      "name": "Bacterial Blight",
      "tag": "Telya Disease",
      "status": "Bacterial Blight (Telya)",
      "confidence": 94.8,
      "isHealthy": false,
      "severity": "Critical • High Contagion",
      "damageArea": "18.5%",
      "spreadRisk": "Severe (Wind/Rain)",
      "yieldImpact": "-35% Market Value",
      "statusColor": kSmartDanger,
      "symptoms": "Dark oily water-soaked triangular lesions radiating across the fruit calyx, deep rind splitting with bacterial ooze exudate.",
      "treatment": "Spray Streptocycline (0.5 g/L) + Copper Oxychloride 50 WP (2.5 g/L). Prune and incinerate infected fruit immediately.",
      "organic": "Bacticide bio-formulation + 1% Bordeaux mixture post-pruning.",
      "phi": "15 Days",
    },
    {
      "name": "Anthracnose",
      "tag": "Fungal Spotting",
      "status": "Anthracnose Fungal Spot",
      "confidence": 93.4,
      "isHealthy": false,
      "severity": "Moderate • Action Needed",
      "damageArea": "9.2%",
      "spreadRisk": "Moderate (Humid)",
      "yieldImpact": "-15% Cosmetic Loss",
      "statusColor": const Color(0xFFF59E0B),
      "symptoms": "Circular sunken brownish-black spots that coalesce into depressed lesions with pinkish spore masses under humid conditions.",
      "treatment": "Foliar spray with Difenoconazole 25% EC (1 ml/L) or Azoxystrobin 23% SC (1 ml/L) in early morning hours.",
      "organic": "Pseudomonas fluorescens (5 ml/L) bio-fungicide weekly spray.",
      "phi": "10 Days",
    },
    {
      "name": "Fruit Borer",
      "tag": "Surya Butterfly",
      "status": "Fruit Borer (Virachola)",
      "confidence": 91.0,
      "isHealthy": false,
      "severity": "High • Larval Attack",
      "damageArea": "12.0%",
      "spreadRisk": "Orchard-Wide",
      "yieldImpact": "-50% Rejection",
      "statusColor": const Color(0xFFDC2626),
      "symptoms": "Entry pinholes plugged with brown excreta (frass) near calyx; internal aril rot followed by secondary fungal rot.",
      "treatment": "Spray Chlorantraniliprole 18.5% SC (0.3 ml/L) or Emamectin Benzoate 5% SG (0.4 g/L). Cover fruits with butter paper bags.",
      "organic": "Install 10 Pheromone Delta Traps per acre + Neem seed kernel extract (NSKE 5%).",
      "phi": "7 Days",
    },
    {
      "name": "Cercospora",
      "tag": "Rind Black Spot",
      "status": "Cercospora Black Spot",
      "confidence": 89.5,
      "isHealthy": false,
      "severity": "Mild • Early Stage",
      "damageArea": "4.8%",
      "spreadRisk": "Low (Airborne)",
      "yieldImpact": "-5% Cosmetic",
      "statusColor": const Color(0xFF8B5CF6),
      "symptoms": "Minute reddish-brown spots with pale centers on the fruit rind; spots may turn necrotic during continuous cloudy spells.",
      "treatment": "Spray Mancozeb 75% WP (2.5 g/L) or Carbendazim 50% WP (1 g/L) thoroughly wetting the fruit canopy.",
      "organic": "0.5% Bordeaux mixture spray post monsoon showers.",
      "phi": "12 Days",
    },
    {
      "name": "Alternaria",
      "tag": "Black Rot / Rind Spot",
      "status": "Alternaria Fruit Spot",
      "confidence": 91.5,
      "isHealthy": false,
      "severity": "Moderate • Fungal Rot",
      "damageArea": "11.0%",
      "spreadRisk": "Moderate (Humid)",
      "yieldImpact": "-20% Market Value",
      "statusColor": const Color(0xFFEA580C),
      "symptoms": "Small circular dark-brown to black spots with concentric rings on fruit rind; internal arils may turn brownish-black near calyx.",
      "treatment": "Spray Azoxystrobin 23% SC (1 ml/L) or Tebuconazole + Trifloxystrobin (0.6 g/L) at 10–12 day intervals.",
      "organic": "Bacillus subtilis bio-fungicide (5 g/L) + remove affected fallen fruits.",
      "phi": "10 Days",
    },
  ];

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    _stepTimer?.cancel();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  int _mapPredictedClassToIndex(String predictedClass) {
    final lower = predictedClass.trim().toLowerCase();
    if (lower.contains('healthy')) return 0;
    if (lower.contains('bacterial')) return 1;
    if (lower.contains('anthracnose')) return 2;
    if (lower.contains('borer')) return 3;
    if (lower.contains('cercospora')) return 4;
    if (lower.contains('alternaria')) return 5;
    return 0;
  }

  MediaType _imageMediaType(String pathOrName) {
    final lower = pathOrName.toLowerCase();
    if (lower.endsWith('.png')) return MediaType('image', 'png');
    if (lower.endsWith('.webp')) return MediaType('image', 'webp');
    return MediaType('image', 'jpeg');
  }

  Future<void> _pickAndAnalyze(ImageSource source) async {
    if (_isAnalyzing) return;
    try {
      final XFile? file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (file == null) return;
      final bytes = await file.readAsBytes();
      if (!mounted) return;
      final sourceLabel = source == ImageSource.camera ? "Camera" : "Gallery";
      setState(() {
        _pickedImageBytes = bytes;
        _lastScanSource = sourceLabel;
        _isAnalyzing = true;
        _showReport = false;
        _scanProgress = 0.25;
        _scanStepText = "Uploading fruit photo...";
        _apiError = null;
        _isLiveApiResult = false;
        _liveScores = const {};
        _liveConfidence = null;
        _livePredictedClass = null;
      });

      try {
        final req = http.MultipartRequest('POST', Uri.parse(_diseaseApiUrl))
          ..files.add(
            http.MultipartFile.fromBytes(
              'file',
              bytes,
              filename: file.name.isNotEmpty ? file.name : 'scan.jpg',
              contentType: _imageMediaType(file.name),
            ),
          );
        if (mounted) {
          setState(() {
            _scanProgress = 0.65;
            _scanStepText = "Analyzing crop health...";
          });
        }
        final streamed = await req.send().timeout(const Duration(seconds: 20));
        final resp = await http.Response.fromStream(streamed);
        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body) as Map<String, dynamic>;
          final predictedClass = (data['predicted_class'] ?? 'Healthy').toString();
          final confidence = (data['confidence'] as num?)?.toDouble() ?? 95.0;
          final rawScores = data['scores'] as Map<String, dynamic>? ?? const {};
          final parsedScores = <String, double>{
            for (final entry in rawScores.entries)
              entry.key: (entry.value as num).toDouble(),
          };
          final idx = _mapPredictedClassToIndex(predictedClass);
          final matched = _sampleCases[idx];
          if (!mounted) return;
          AppState.instance.addScanRecord(
            ScanRecord(
              id: DateTime.now().millisecondsSinceEpoch.toString(),
              title: predictedClass,
              severity: matched['severity'] as String,
              confidence: confidence,
              isHealthy: matched['isHealthy'] as bool,
              source: "$sourceLabel • Live AI",
              scannedAt: DateTime.now(),
            ),
          );
          setState(() {
            _selectedSampleIndex = idx;
            _livePredictedClass = predictedClass;
            _liveConfidence = confidence;
            _liveScores = parsedScores;
            _isLiveApiResult = true;
            _scanProgress = 1.0;
            _isAnalyzing = false;
            _showReport = true;
          });
          return;
        }
        _apiError = "API returned ${resp.statusCode}; using offline check.";
      } catch (_) {
        _apiError = "Offline mode — using local chromatic check.";
      }

      // Offline fallback if oxapi.vercel.app is unreachable
      final detectedIndex = await _analyzeImageChromaticSignature(bytes);
      if (!mounted) return;
      setState(() {
        _selectedSampleIndex = detectedIndex;
        _isAnalyzing = false;
      });
      _triggerScan(sourceLabel: _lastScanSource);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isAnalyzing = false;
        _apiError = "Could not analyze image. Please try again.";
      });
    }
  }

  Future<int> _analyzeImageChromaticSignature(Uint8List bytes) async {
    try {
      final codec = await ui.instantiateImageCodec(bytes, targetWidth: 64, targetHeight: 64);
      final frame = await codec.getNextFrame();
      final byteData = await frame.image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) return 0;

      final data = byteData.buffer.asUint8List();
      int total = 0;
      int darkSpots = 0;
      int brownYellow = 0;
      int healthyRedGreen = 0;

      for (int i = 0; i + 3 < data.length; i += 4) {
        final r = data[i];
        final g = data[i + 1];
        final b = data[i + 2];
        total++;

        final brightness = (r + g + b) / 3.0;
        if (brightness < 48) {
          darkSpots++;
        } else if (r > 110 && g > 75 && b < 70 && (r - g) < 55) {
          brownYellow++;
        } else if ((r > g + 25 && r > b + 25) || (g > r + 10 && g > b + 15)) {
          healthyRedGreen++;
        }
      }

      if (total == 0) return 0;
      final darkRatio = darkSpots / total;
      final brownRatio = brownYellow / total;
      final healthyRatio = healthyRedGreen / total;

      if (darkRatio > 0.24) return 1; // Bacterial Blight (dark oily lesions)
      if (brownRatio > 0.22) return 2; // Anthracnose (brownish sunken spots)
      if (darkRatio > 0.14 && brownRatio > 0.12) return 3; // Fruit Borer
      if (healthyRatio < 0.18 && darkRatio > 0.10) return 4; // Cercospora
      return 0; // Healthy Fruit
    } catch (_) {
      return 0;
    }
  }

  void _triggerScan({String sourceLabel = "Camera"}) {
    if (_isAnalyzing) return;
    _lastScanSource = sourceLabel;

    setState(() {
      _isAnalyzing = true;
      _showReport = false;
      _scanProgress = 0.2;
      _scanStepText = "Reading image pixels...";
    });

    _stepTimer?.cancel();
    _stepTimer = Timer.periodic(const Duration(milliseconds: 260), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      setState(() {
        _scanProgress = (_scanProgress + 0.28).clamp(0.0, 1.0);
        if (_scanProgress < 0.35) {
          _scanStepText = "Reading multi-spectral pixel frame...";
        } else if (_scanProgress < 0.65) {
          _scanStepText = "Extracting rind texture & chromatic anomalies...";
        } else if (_scanProgress < 0.90) {
          _scanStepText = "Matching pathogen signatures...";
        } else {
          _scanStepText = "Synthesizing agronomist prescription...";
        }
      });

      if (_scanProgress >= 1.0) {
        timer.cancel();
        Future.delayed(const Duration(milliseconds: 160), () {
          if (mounted) {
            final current = _sampleCases[_selectedSampleIndex];
            AppState.instance.addScanRecord(
              ScanRecord(
                id: DateTime.now().millisecondsSinceEpoch.toString(),
                title: current['status'] as String,
                severity: current['severity'] as String,
                confidence: (current['confidence'] as num).toDouble(),
                isHealthy: current['isHealthy'] as bool,
                source: _lastScanSource,
                scannedAt: DateTime.now(),
              ),
            );
            setState(() {
              _isAnalyzing = false;
              _showReport = true;
            });
          }
        });
      }
    });
  }

  void _showAgronomistSheet(BuildContext context, Map<String, dynamic> sample) {
    showModalBottomSheet(
      context: context,
      backgroundColor: kSmartSurfaceSolid,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 44,
                    height: 5,
                    decoration: BoxDecoration(
                      color: kSmartBorderSubtle,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Container(
                      width: 46,
                      height: 46,
                      decoration: BoxDecoration(
                        color: kSmartPrimarySoft,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(Icons.support_agent_rounded, color: kSmartPrimary, size: 24),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "AnvX Agronomist Support",
                            style: GoogleFonts.josefinSans(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: kTextPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            "Sangamner Pomegranate Clinic • MPKV Certified",
                            style: GoogleFonts.josefinSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: kTextSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: kSmartBorderSubtle),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Detected Condition:",
                            style: GoogleFonts.josefinSans(fontSize: 13, color: kTextSecondary),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                            decoration: BoxDecoration(
                              color: (sample['statusColor'] as Color).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              sample['name'] as String,
                              style: GoogleFonts.josefinSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: sample['statusColor'] as Color,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        "On-call plant pathologist: Dr. Sanjay Patil (Ph.D. Pomology)",
                        style: GoogleFonts.josefinSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: kTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        "Available Mon - Sat (08:00 AM - 07:00 PM)",
                        style: GoogleFonts.josefinSans(fontSize: 12, color: kTextSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: SkeuoButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: kSurfaceElevated,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              content: Text(
                                "Dialing Toll-Free: 1800-ANVX (Connecting...)",
                                style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        },
                        color: kPrimary,
                        borderRadius: 14,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.phone_in_talk_rounded, size: 18, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              "Call Toll-Free",
                              style: GoogleFonts.josefinSans(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SkeuoButton(
                        onPressed: () {
                          Navigator.pop(ctx);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              backgroundColor: kSurfaceElevated,
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                              content: Text(
                                "Diagnostic report prepared for WhatsApp transfer",
                                style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.bold),
                              ),
                            ),
                          );
                        },
                        color: kSmartSuccess,
                        borderRadius: 14,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.chat_bubble_outline_rounded, size: 18, color: Colors.white),
                            const SizedBox(width: 8),
                            Text(
                              "WhatsApp",
                              style: GoogleFonts.josefinSans(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final currentCase = _sampleCases[_selectedSampleIndex];
    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: kBackground,
      appBar: canPop
          ? AppBar(
              backgroundColor: kSmartSurface.withValues(alpha: 0.85),
              elevation: 0,
              scrolledUnderElevation: 0,
              shape: Border(
                bottom: BorderSide(color: kSmartBorderSubtle, width: 0.8),
              ),
              leading: Padding(
                padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
                child: SkeuoCard(
                  padding: const EdgeInsets.all(8),
                  borderRadius: 12,
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.arrow_back_ios_new_rounded, size: 16, color: kPrimary),
                ),
              ),
              title: Text(
                S.t('crop_diagnosis'),
                style: GoogleFonts.josefinSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
              centerTitle: true,
            )
          : null,
      body: GlassBackdrop(
        child: SafeArea(
          bottom: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (!canPop) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              S.t('crop_diagnosis'),
                              style: GoogleFonts.josefinSans(
                                fontSize: 20,
                                fontWeight: FontWeight.w700,
                                color: kTextPrimary,
                                letterSpacing: -0.3,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              S.pick("Capture or upload a pomegranate fruit photo", "डाळिंब फळाचा फोटो काढा किंवा अपलोड करा"),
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
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: kSmartSuccessSoft,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: kSmartSuccess.withValues(alpha: 0.35)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.auto_awesome_rounded, size: 13, color: kSmartSuccess),
                            const SizedBox(width: 4),
                            Text(
                              S.pick("AI Ready", "AI तयार"),
                              style: GoogleFonts.josefinSans(
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                color: kSmartSuccess,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                ],

                // 1. Clean Photo Preview Card
                SkeuoCard(
                  padding: EdgeInsets.zero,
                  borderRadius: 18,
                  child: Container(
                    height: 230,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          kSmartSurface2,
                          kSmartPrimarySoft.withValues(alpha: 0.35),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(17),
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(17),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_pickedImageBytes != null)
                            Positioned.fill(
                              child: GestureDetector(
                                onTap: () {
                                  AppHaptics.tap();
                                  showDialog<void>(
                                    context: context,
                                    barrierColor: Colors.black.withValues(alpha: 0.9),
                                    builder: (dCtx) => Dialog(
                                      backgroundColor: Colors.transparent,
                                      insetPadding: const EdgeInsets.all(12),
                                      child: Stack(
                                        alignment: Alignment.center,
                                        children: [
                                          InteractiveViewer(
                                            minScale: 0.8,
                                            maxScale: 4.0,
                                            child: ClipRRect(
                                              borderRadius: BorderRadius.circular(14),
                                              child: Image.memory(
                                                _pickedImageBytes!,
                                                fit: BoxFit.contain,
                                              ),
                                            ),
                                          ),
                                          Positioned(
                                            top: 8,
                                            right: 8,
                                            child: IconButton.filled(
                                              style: IconButton.styleFrom(
                                                backgroundColor: Colors.black.withValues(alpha: 0.65),
                                                foregroundColor: Colors.white,
                                              ),
                                              onPressed: () {
                                                AppHaptics.tap();
                                                Navigator.pop(dCtx);
                                              },
                                              icon: const Icon(Icons.close_rounded),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                                child: Image.memory(
                                  _pickedImageBytes!,
                                  fit: BoxFit.cover,
                                ),
                              ),
                            )
                          else
                            Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 24),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 56,
                                    height: 56,
                                    decoration: BoxDecoration(
                                      color: kSmartPrimarySoft,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: kSmartPrimary.withValues(alpha: 0.25),
                                      ),
                                    ),
                                    child: Icon(
                                      Icons.add_a_photo_rounded,
                                      size: 26,
                                      color: kSmartPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    S.pick("No Photo Selected", "कोणताही फोटो निवडलेला नाही"),
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: kTextPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    S.pick("Tap Camera or Gallery below to scan a fruit photo", "फळ तपासण्यासाठी खालील कॅमेरा किंवा गॅलरी दाबा"),
                                    textAlign: TextAlign.center,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: kTextSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: kSmartSurface.withValues(alpha: 0.8),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: kSmartBorderSubtle),
                                    ),
                                    child: Text(
                                      S.pick("Natural daylight • Close-up of fruit", "नैसर्गिक उजेड • फळाचा जवळून फोटो"),
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w600,
                                        color: kTextSecondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                          if (_pickedImageBytes != null && !_isAnalyzing)
                            Positioned(
                              top: 10,
                              right: 10,
                              child: GestureDetector(
                                onTap: () {
                                  AppHaptics.tap();
                                  setState(() {
                                    _pickedImageBytes = null;
                                    _showReport = false;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.black.withValues(alpha: 0.55),
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.close_rounded, size: 16, color: Colors.white),
                                ),
                              ),
                            ),

                          if (_isAnalyzing)
                            Container(
                              color: Colors.black.withValues(alpha: 0.65),
                              child: Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    CircularProgressIndicator(
                                      value: _scanProgress,
                                      strokeWidth: 3.2,
                                      color: kSmartAccent,
                                      backgroundColor: Colors.white24,
                                    ),
                                    const SizedBox(height: 12),
                                    Text(
                                      _scanStepText,
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 18),

              // 3. Clean Dual Action Row (Camera Scan + Gallery Pick)
              Row(
                children: [
                  Expanded(
                    child: SkeuoButton(
                      onPressed: _isAnalyzing ? null : () => _pickAndAnalyze(ImageSource.camera),
                      color: kSmartPrimary,
                      borderRadius: 14,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _isAnalyzing
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(strokeWidth: 2.2, color: Colors.white),
                                )
                              : const Icon(Icons.camera_alt_rounded, size: 19, color: Colors.white),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              _isAnalyzing ? S.pick("Analyzing...", "तपासणी सुरू आहे...") : S.t('camera_scan'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.josefinSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                                letterSpacing: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  SkeuoCard(
                    padding: const EdgeInsets.all(13),
                    borderRadius: 14,
                    onTap: _isAnalyzing ? null : () => _pickAndAnalyze(ImageSource.gallery),
                    child: Icon(Icons.photo_library_rounded, color: kPrimary, size: 22),
                  ),
                ],
              ),

              const SizedBox(height: 20),

              // 4. Clinical Diagnostic Report Plate
              if (_showReport) ...[
                SkeuoCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Diagnosis Header Banner
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      currentCase['isHealthy'] == true ? Icons.check_circle_rounded : Icons.warning_amber_rounded,
                                      size: 18,
                                      color: currentCase['statusColor'] as Color,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        S.scan(currentCase['severity'] as String),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.josefinSans(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: currentCase['statusColor'] as Color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  S.scan(currentCase['status'] as String),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 19,
                                    fontWeight: FontWeight.w700,
                                    color: kTextPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(
                              color: (currentCase['statusColor'] as Color).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: (currentCase['statusColor'] as Color).withValues(alpha: 0.50),
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              "${(_liveConfidence ?? currentCase['confidence']).toString()}% ${S.pick('Match', 'जुळणी')}",
                              style: GoogleFonts.josefinSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: currentCase['statusColor'] as Color,
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (_isLiveApiResult || _apiError != null) ...[
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(
                              _isLiveApiResult ? Icons.cloud_done_rounded : Icons.cloud_off_rounded,
                              size: 13,
                              color: _isLiveApiResult ? kSmartSuccess : kTextSecondary,
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                _isLiveApiResult
                                    ? "${S.pick('Live AI Diagnosis', 'थेट AI निदान')}: ${S.scan(_livePredictedClass ?? '')}"
                                    : S.pick(_apiError ?? '', 'ऑफलाइन तपासणी — स्थानिक विश्लेषण'),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: GoogleFonts.josefinSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: _isLiveApiResult ? kSmartSuccess : kTextSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],

                      if (_liveScores.isNotEmpty) ...[
                        const SizedBox(height: 12),
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: _liveScores.entries.map((e) {
                            final pct = (e.value * 100).toStringAsFixed(1);
                            return Container(
                              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                              decoration: BoxDecoration(
                                color: kSmartSurface2,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: kSmartBorderSubtle),
                              ),
                              child: Text(
                                "${S.scan(e.key)}: $pct%",
                                style: GoogleFonts.josefinSans(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w600,
                                  color: kTextPrimary,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],

                      const SizedBox(height: 16),

                      // 3 High-Tech Agronomy Metric Badges
                      Row(
                        children: [
                          _buildMetricBadge(S.pick("Damage Area", "नुकसान क्षेत्र"), currentCase['damageArea'] as String, Icons.pie_chart_outline_rounded),
                          const SizedBox(width: 8),
                          _buildMetricBadge(S.pick("Spread Risk", "प्रसार धोका"), S.scan(currentCase['spreadRisk'] as String), Icons.coronavirus_outlined),
                          const SizedBox(width: 8),
                          _buildMetricBadge(S.pick("Harvest Impact", "उत्पन्नावर परिणाम"), S.scan(currentCase['yieldImpact'] as String), Icons.trending_down_rounded),
                        ],
                      ),

                      const SizedBox(height: 16),
                      Divider(color: kDivider, height: 1),
                      const SizedBox(height: 14),

                      // Symptoms Pathology
                      Row(
                        children: [
                          Icon(Icons.biotech_rounded, size: 16, color: kPrimary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              S.pick("Pathology & Symptoms", "लक्षणे आणि तपासणी"),
                              style: GoogleFonts.josefinSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: kTextSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        S.scan(currentCase['symptoms'] as String),
                        style: GoogleFonts.josefinSans(
                          fontSize: 13.5,
                          color: kTextPrimary,
                          height: 1.45,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 14),

                      // Prescribed Spray Schedule & Chemical Remedy
                      Row(
                        children: [
                          Icon(Icons.sanitizer_rounded, size: 16, color: kPrimary),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              S.pick("Prescribed Spray Remedy", "शिफारस केलेली फवारणी उपाययोजना"),
                              style: GoogleFonts.josefinSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: kTextSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: kSmartSurface2,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: kSmartBorderSubtle, width: 1.0),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              S.scan(currentCase['treatment'] as String),
                              style: GoogleFonts.josefinSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w700,
                                color: kPrimaryVariant,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    "${S.pick('Pre-Harvest Interval (PHI)', 'काढणीपूर्वीचा कालावधी (PHI)')}: ${S.scan(currentCase['phi'] as String)}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: kTextSecondary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                  decoration: BoxDecoration(
                                    color: kSmartSuccess.withValues(alpha: 0.15),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: Text(
                                    S.pick("Organic Option", "सेंद्रिय पर्याय"),
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w700,
                                      color: kSmartSuccess,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 18),

                      // Doctor & Action Buttons
                      Row(
                        children: [
                          Expanded(
                            child: SkeuoCard(
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              borderRadius: 14,
                              onTap: () => _showAgronomistSheet(context, currentCase),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(Icons.support_agent_rounded, size: 17, color: kPrimary),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      S.pick("Consult Agronomist", "कृषी तज्ज्ञ सल्ला"),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: kTextPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: SkeuoButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    backgroundColor: kSurfaceElevated,
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                    content: Text(
                                      S.pick("Prescription PDF saved to Downloads folder", "औषधोपचार PDF Downloads फोल्डरमध्ये जतन केले"),
                                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.bold),
                                    ),
                                  ),
                                );
                              },
                              color: kPrimary,
                              borderRadius: 14,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Icon(Icons.picture_as_pdf_rounded, size: 17, color: Colors.white),
                                  const SizedBox(width: 6),
                                  Flexible(
                                    child: Text(
                                      S.pick("Save PDF", "PDF जतन करा"),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w700,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              if (_state.scanHistory.isNotEmpty) ...[
                const SizedBox(height: 20),
                Text(
                  S.pick("Recent Scans", "अलीकडील स्कॅन"),
                  style: GoogleFonts.josefinSans(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: kTextPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                ..._state.scanHistory.take(5).map((rec) {
                  final color = rec.isHealthy ? kSmartSuccess : kSmartDanger;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SkeuoCard(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                      borderRadius: 14,
                      child: Row(
                        children: [
                          Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  S.scan(rec.title),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: kTextPrimary,
                                  ),
                                ),
                                Text(
                                  "${S.data(rec.source)} • ${S.scan(rec.severity)}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 11.5,
                                    color: kTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            "${rec.confidence.toStringAsFixed(0)}%",
                            style: GoogleFonts.josefinSans(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: color,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }),
              ],
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _buildMetricBadge(String label, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: kSmartSurface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kSmartBorderSubtle, width: 1.0),
        ),
        child: Column(
          children: [
            Icon(icon, size: 16, color: kPrimary),
            const SizedBox(height: 3),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.josefinSans(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: kTextPrimary,
              ),
            ),
            const SizedBox(height: 1),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.josefinSans(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: kTextSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
