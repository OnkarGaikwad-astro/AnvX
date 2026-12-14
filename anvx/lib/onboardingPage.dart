import 'package:anvx/rootpage.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class FarmOnboardingPage extends StatefulWidget {
  const FarmOnboardingPage({super.key});

  @override
  State<FarmOnboardingPage> createState() => _FarmOnboardingPageState();
}

class _FarmOnboardingPageState extends State<FarmOnboardingPage> {
  final AppState _state = AppState.instance;
  late final TextEditingController _orchardCtrl;
  late final TextEditingController _acreCtrl;
  late final TextEditingController _customCropCtrl;

  String _selectedCrop = 'Pomegranate';
  String _selectedIrrigation = 'Drip';
  String _selectedSoil = 'Black Cotton';
  bool _saving = false;

  static const List<String> _crops = [
    'Pomegranate',
    'Onion',
    'Tomato',
    'Grapes',
    'Banana',
    'Cotton',
    'Soybean',
  ];

  static const List<String> _irrigations = [
    'Drip',
    'Sprinkler',
    'Flood',
    'Rainfed',
  ];

  static const List<String> _soils = [
    'Black Cotton',
    'Loamy',
    'Red / Sandy',
    'Alluvial',
  ];

  @override
  void initState() {
    super.initState();
    _orchardCtrl = TextEditingController(text: _state.orchardName);
    _acreCtrl = TextEditingController(text: _state.acreage.toStringAsFixed(1));
    _customCropCtrl = TextEditingController();
    final kw = _state.primaryCropKeyword;
    if (_crops.any((c) => c.toLowerCase() == kw.toLowerCase())) {
      _selectedCrop = _crops.firstWhere((c) => c.toLowerCase() == kw.toLowerCase());
    }
    _selectedIrrigation = _state.irrigationType;
    _selectedSoil = _state.soilType;
  }

  @override
  void dispose() {
    _orchardCtrl.dispose();
    _acreCtrl.dispose();
    _customCropCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _saving = true);
    final custom = _customCropCtrl.text.trim();
    final crop = custom.isNotEmpty ? custom : _selectedCrop;
    final acres = double.tryParse(_acreCtrl.text.trim()) ?? _state.acreage;
    await _state.completeOnboarding(
      orchardName: _orchardCtrl.text.trim().isNotEmpty
          ? _orchardCtrl.text.trim()
          : _state.orchardName,
      acreage: acres > 0 ? acres : _state.acreage,
      primaryCrop: crop,
      irrigationType: _selectedIrrigation,
      soilType: _selectedSoil,
    );
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => Rootpage(username: _state.farmerName)),
      (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: kSmartPrimarySoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(Icons.agriculture_rounded, color: kPrimary, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Set Up Your Farm",
                          style: GoogleFonts.josefinSans(
                            fontSize: 21,
                            fontWeight: FontWeight.w700,
                            color: kTextPrimary,
                          ),
                        ),
                        Text(
                          "Tailors Mandi rates, AI advice & spray alerts",
                          style: GoogleFonts.josefinSans(
                            fontSize: 12.5,
                            color: kTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 22),
              SkeuoCard(
                padding: const EdgeInsets.all(18),
                borderRadius: 20,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Farm & Area",
                      style: GoogleFonts.josefinSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _orchardCtrl,
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: "Orchard / Farm Name",
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _acreCtrl,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: "Total Farm Area (Acres)",
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12.5),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      "Primary Crop (Mandi Priority)",
                      style: GoogleFonts.josefinSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _crops.map((crop) {
                        final selected = _selectedCrop == crop && _customCropCtrl.text.trim().isEmpty;
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedCrop = crop;
                              _customCropCtrl.clear();
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: selected ? kSmartPrimary : kSmartSurface2,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected ? kSmartPrimary : kSmartBorderSubtle,
                              ),
                            ),
                            child: Text(
                              crop,
                              style: GoogleFonts.josefinSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : kTextPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: _customCropCtrl,
                      onChanged: (_) => setState(() {}),
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13.5),
                      decoration: InputDecoration(
                        labelText: "Or type custom crop / variety (optional)",
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12),
                      ),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      "Irrigation System",
                      style: GoogleFonts.josefinSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _irrigations.map((irr) {
                        final selected = _selectedIrrigation == irr;
                        return GestureDetector(
                          onTap: () {
                            AppHaptics.select();
                            setState(() => _selectedIrrigation = irr);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: selected ? kSmartPrimary : kSmartSurface2,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected ? kSmartPrimary : kSmartBorderSubtle,
                              ),
                            ),
                            child: Text(
                              irr,
                              style: GoogleFonts.josefinSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : kTextPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    Text(
                      "Soil Type",
                      style: GoogleFonts.josefinSans(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _soils.map((soil) {
                        final selected = _selectedSoil == soil;
                        return GestureDetector(
                          onTap: () {
                            AppHaptics.select();
                            setState(() => _selectedSoil = soil);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                            decoration: BoxDecoration(
                              color: selected ? kSmartPrimary : kSmartSurface2,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected ? kSmartPrimary : kSmartBorderSubtle,
                              ),
                            ),
                            child: Text(
                              soil,
                              style: GoogleFonts.josefinSans(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : kTextPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              SkeuoButton(
                onPressed: _saving ? null : _submit,
                color: kSmartPrimary,
                borderRadius: 16,
                padding: const EdgeInsets.symmetric(vertical: 15),
                child: Center(
                  child: Text(
                    _saving ? "Setting up your orchard..." : "Save & Enter AnvX",
                    style: GoogleFonts.josefinSans(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
