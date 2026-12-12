import 'package:anvx/aboutDeveloperPage.dart';
import 'package:anvx/farmProfilePage.dart';
import 'package:anvx/loginPage.dart';
import 'package:anvx/notesPage.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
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

  void _showEditProfileDialog() {
    final nameCtrl = TextEditingController(text: _state.farmerName);
    final orchardCtrl = TextEditingController(text: _state.orchardName);
    final acreCtrl = TextEditingController(text: _state.acreage.toString());
    final cropCtrl = TextEditingController(text: _state.cropVariety);
    final regionSearchCtrl = TextEditingController();
    String selectedLoc = _state.locationName;
    double? selectedLat = _state.locationLat;
    double? selectedLon = _state.locationLon;
    List<OrchardLocation> searchResults = [];
    bool searching = false;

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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        decoration: BoxDecoration(
                          color: kSmartBorderSubtle,
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Edit Orchard Profile",
                      style: GoogleFonts.josefinSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    _buildField(nameCtrl, "Farmer Name"),
                    const SizedBox(height: 10),
                    _buildField(orchardCtrl, "Orchard Name"),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _buildField(acreCtrl, "Acres", isNum: true)),
                        const SizedBox(width: 10),
                        Expanded(child: _buildField(cropCtrl, "Crop Variety")),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "Search Any Village / Taluka / City ($selectedLoc)",
                      style: GoogleFonts.josefinSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: kTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: regionSearchCtrl,
                            style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13),
                            decoration: InputDecoration(
                              hintText: "e.g. Chimbhale, Shrigonda, Belwandi...",
                              hintStyle: GoogleFonts.josefinSans(color: kTextHint, fontSize: 12),
                              filled: true,
                              fillColor: kSmartSurface2,
                              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: kSmartBorderSubtle),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        SkeuoButton(
                          onPressed: () async {
                            setModalState(() => searching = true);
                            final res = await _state.searchRegions(regionSearchCtrl.text);
                            setModalState(() {
                              searchResults = res;
                              searching = false;
                            });
                          },
                          color: kSmartPrimary,
                          borderRadius: 12,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                          child: searching
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.search_rounded, size: 18, color: Colors.white),
                        ),
                      ],
                    ),
                    if (searchResults.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: searchResults.map((loc) {
                          final selected = loc.name == selectedLoc && loc.lat == selectedLat;
                          return GestureDetector(
                            onTap: () => setModalState(() {
                              selectedLoc = loc.name;
                              selectedLat = loc.lat;
                              selectedLon = loc.lon;
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: selected ? kSmartPrimary : kSmartSurface2,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: selected ? kSmartPrimary : kSmartBorderSubtle,
                                ),
                              ),
                              child: Text(
                                "${loc.name} (${loc.apmc})",
                                style: GoogleFonts.josefinSans(
                                  fontSize: 11.5,
                                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                  color: selected ? Colors.white : kTextPrimary,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: AppState.locations.map((loc) {
                        final selected = loc.name == selectedLoc;
                        return GestureDetector(
                          onTap: () => setModalState(() {
                            selectedLoc = loc.name;
                            selectedLat = loc.lat;
                            selectedLon = loc.lon;
                          }),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                            decoration: BoxDecoration(
                              color: selected ? kSmartPrimary : kSmartSurface2,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                color: selected ? kSmartPrimary : kSmartBorderSubtle,
                              ),
                            ),
                            child: Text(
                              loc.name,
                              style: GoogleFonts.josefinSans(
                                fontSize: 11.5,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                                color: selected ? Colors.white : kTextPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: SkeuoButton(
                        onPressed: () async {
                          await _state.updateProfile(
                            farmerName: nameCtrl.text,
                            orchardName: orchardCtrl.text,
                            locationName: selectedLoc,
                            lat: selectedLat,
                            lon: selectedLon,
                            acreage: double.tryParse(acreCtrl.text),
                            cropVariety: cropCtrl.text,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        color: kSmartPrimary,
                        borderRadius: 14,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            "Save Profile",
                            style: GoogleFonts.josefinSans(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildField(TextEditingController ctrl, String label, {bool isNum = false}) {
    return TextField(
      controller: ctrl,
      keyboardType: isNum ? const TextInputType.numberWithOptions(decimal: true) : TextInputType.text,
      style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.w600),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 13),
        filled: true,
        fillColor: kSmartSurface2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: kSmartBorderSubtle),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: kSmartBorderSubtle),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kSmartSurface.withValues(alpha: 0.85),
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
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
          "Profile & Settings",
          style: GoogleFonts.josefinSans(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: kTextPrimary,
          ),
        ),
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 1. Special Farmer & Orchard Profile Hero Card
            SkeuoCard(
              padding: const EdgeInsets.all(18),
              borderRadius: 22,
              onTap: _showEditProfileDialog,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Stack(
                        children: [
                          Container(
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [kSmartPrimary, kSmartSecondary],
                              ),
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: kSmartPrimary.withValues(alpha: 0.4),
                                width: 1.8,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: ClipOval(
                              child: _state.avatarUrl.isNotEmpty
                                  ? Image.network(
                                      _state.avatarUrl,
                                      width: 60,
                                      height: 60,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, _, _) => Center(
                                        child: Text(
                                          _state.farmerName.isNotEmpty
                                              ? _state.farmerName[0].toUpperCase()
                                              : 'A',
                                          style: GoogleFonts.josefinSans(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w700,
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                    )
                                  : Center(
                                      child: Text(
                                        _state.farmerName.isNotEmpty
                                            ? _state.farmerName[0].toUpperCase()
                                            : 'A',
                                        style: GoogleFonts.josefinSans(
                                          fontSize: 24,
                                          fontWeight: FontWeight.w700,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                            ),
                          ),
                          Positioned(
                            right: 1,
                            bottom: 1,
                            child: Container(
                              width: 14,
                              height: 14,
                              decoration: BoxDecoration(
                                color: kSmartSuccess,
                                shape: BoxShape.circle,
                                border: Border.all(color: kSmartSurface, width: 2),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _state.farmerName,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.josefinSans(
                                fontSize: 19,
                                fontWeight: FontWeight.w700,
                                color: kTextPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              _state.userEmail.isNotEmpty
                                  ? _state.userEmail
                                  : "${_state.orchardName} • ${_state.locationName}",
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.josefinSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                                color: kTextSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                Icon(Icons.location_on_rounded, size: 12, color: kPrimary),
                                const SizedBox(width: 3),
                                Expanded(
                                  child: Text(
                                    "${_state.orchardName} • ${_state.locationName}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w600,
                                      color: kPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: kSmartSurface2,
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: kSmartBorderSubtle),
                        ),
                        child: Icon(Icons.edit_rounded, size: 16, color: kPrimary),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _profileStatPill(
                          "Total Farm",
                          "${_state.acreage.toStringAsFixed(1)} ac",
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _profileStatPill(
                          "Primary Crop",
                          _state.primaryCropKeyword,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _profileStatPill(
                          "Irrigation",
                          _state.irrigationType,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 12),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: ListTile(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => FarmProfilePage(username: _state.farmerName),
                    ),
                  );
                },
                leading: _iconBox(Icons.sensors_rounded, kSmartSuccess, kSmartSuccessSoft),
                title: Text("My Farm & Sensors", style: _tileTitle()),
                subtitle: Text("Drip sectors, soil telemetry & orchard overview", style: _tileSub()),
                trailing: Icon(Icons.chevron_right_rounded, color: kTextSecondary),
              ),
            ),

            const SizedBox(height: 20),
            _sectionLabel("Preferences & Units"),
            const SizedBox(height: 8),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: Column(
                children: [
                  ListTile(
                    onTap: () => _state.toggleLanguage(),
                    leading: _iconBox(Icons.language_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text("App Language", style: _tileTitle()),
                    subtitle: Text("Switch between English and Marathi", style: _tileSub()),
                    trailing: Text(
                      _state.isMarathi ? "मराठी" : "English",
                      style: GoogleFonts.josefinSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kPrimary,
                      ),
                    ),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.isDarkMode,
                    onChanged: (v) => _state.toggleDarkMode(v),
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(
                      _state.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      kPrimary,
                      kSmartPrimarySoft,
                    ),
                    title: Text("Dark Theme", style: _tileTitle()),
                    subtitle: Text(
                      _state.isDarkMode ? "Ocean Slate Dark active" : "Ocean Slate Light active",
                      style: _tileSub(),
                    ),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.useFahrenheit,
                    onChanged: (v) => _state.toggleTemperatureUnit(v),
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.thermostat_rounded, const Color(0xFFD97706), kSunAmber.withValues(alpha: 0.16)),
                    title: Text("Use Fahrenheit (°F)", style: _tileTitle()),
                    subtitle: Text(
                      _state.useFahrenheit ? "Showing °F" : "Showing °C (Metric)",
                      style: _tileSub(),
                    ),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.useHectares,
                    onChanged: (v) => _state.toggleAreaUnit(v),
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.landscape_rounded, kSmartSuccess, kSmartSuccessSoft),
                    title: Text("Area in Hectares", style: _tileTitle()),
                    subtitle: Text(
                      _state.useHectares ? "Showing Hectares (Ha)" : "Showing Acres",
                      style: _tileSub(),
                    ),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.showQuintalPrice,
                    onChanged: (v) => _state.togglePriceUnit(v),
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.currency_rupee_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text("Mandi Rate per Quintal", style: _tileTitle()),
                    subtitle: Text(
                      _state.showQuintalPrice ? "Showing ₹/Qtl (100 kg)" : "Showing ₹/kg",
                      style: _tileSub(),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            _sectionLabel("Orchard & Home"),
            const SizedBox(height: 8),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    value: _state.showDripOnHome,
                    onChanged: (v) => _state.setHomeCardVisibility('drip', v),
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.water_drop_outlined, kSmartSuccess, kSmartSuccessSoft),
                    title: Text("Show Drip Card on Home", style: _tileTitle()),
                    subtitle: Text("Quick Sector A & B irrigation controls", style: _tileSub()),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.autoDetectLocation,
                    onChanged: (v) => _state.setHomeCardVisibility('auto_location', v),
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.my_location_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text("Auto-Detect GPS Location", style: _tileTitle()),
                    subtitle: Text("Detect weather & nearby mandis automatically", style: _tileSub()),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.showSoilSensorsOnFarm,
                    onChanged: (v) => _state.setHomeCardVisibility('soil_sensors', v),
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.sensors_rounded, kSmartSuccess, kSmartSuccessSoft),
                    title: Text("Show Climate Sensors on Farm", style: _tileTitle()),
                    subtitle: Text("Display live humidity, wind & rain tiles", style: _tileSub()),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotesPage()),
                      );
                    },
                    leading: _iconBox(Icons.edit_note_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text("Manage Orchard Notes", style: _tileTitle()),
                    subtitle: Text("${_state.notes.length} saved notes", style: _tileSub()),
                    trailing: Icon(Icons.chevron_right_rounded, color: kPrimary),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            _sectionLabel("Alerts & Spray Schedule"),
            const SizedBox(height: 8),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    value: _state.alertsEnabled,
                    onChanged: (v) => _state.toggleAlerts(v),
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.notifications_active_outlined, kPrimary, kSmartPrimarySoft),
                    title: Text("Orchard Alerts", style: _tileTitle()),
                    subtitle: Text("Weather, blight risk & drip reminders", style: _tileSub()),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () async {
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 7, minute: 30),
                      );
                      if (picked != null && mounted) {
                        await _state.setReminderTime(picked.format(context));
                      }
                    },
                    leading: _iconBox(Icons.alarm_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text("Daily Spray Reminder", style: _tileTitle()),
                    subtitle: Text("Morning orchard check alert time", style: _tileSub()),
                    trailing: Text(
                      _state.reminderTime,
                      style: GoogleFonts.josefinSans(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: kPrimary,
                      ),
                    ),
                  ),
                  Divider(color: kDivider, height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Text(
                                "Rain Wash-off Alert Threshold",
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: _tileTitle(),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              "${_state.rainThreshold}%",
                              style: GoogleFonts.josefinSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: kPrimary,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: _state.rainThreshold.toDouble(),
                          min: 20,
                          max: 95,
                          divisions: 15,
                          activeColor: kSmartPrimary,
                          inactiveColor: kSmartSurface2,
                          onChanged: (v) => _state.setRainThreshold(v.round()),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            _sectionLabel("Data & Support"),
            const SizedBox(height: 8),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: Column(
                children: [
                  ListTile(
                    onTap: () async {
                      await _state.fetchLiveWeather();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: kSmartSurface,
                          behavior: SnackBarBehavior.floating,
                          content: Text(
                            _state.weatherError ?? "Live weather synced for ${_state.locationName}",
                            style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      );
                    },
                    leading: _iconBox(Icons.cloud_sync_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text("Sync Live Weather", style: _tileTitle()),
                    subtitle: Text(
                      "${_state.locationName} • ${_state.weather.isLive ? 'Live Open-Meteo' : 'Cached'}",
                      style: _tileSub(),
                    ),
                    trailing: _state.weatherLoading
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(Icons.refresh_rounded, color: kPrimary),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () async {
                      await Clipboard.setData(ClipboardData(text: _state.buildSummaryReport()));
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: kSmartSurface,
                          behavior: SnackBarBehavior.floating,
                          content: Text(
                            "Orchard summary copied to clipboard",
                            style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      );
                    },
                    leading: _iconBox(Icons.ios_share_rounded, kSmartSuccess, kSmartSuccessSoft),
                    title: Text("Export Orchard Summary", style: _tileTitle()),
                    subtitle: Text("Copy live weather, tasks & scan report", style: _tileSub()),
                    trailing: Icon(Icons.copy_rounded, size: 18, color: kPrimary),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AboutDeveloperPage()),
                      );
                    },
                    leading: _iconBox(Icons.code_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text("About Developer", style: _tileTitle()),
                    subtitle: Text("Onkar Gaikwad • IIT Gandhinagar", style: _tileSub()),
                    trailing: Icon(Icons.chevron_right_rounded, color: kTextSecondary),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () async {
                      await _state.clearScanHistory();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: kSmartSurface,
                          behavior: SnackBarBehavior.floating,
                          content: Text(
                            "Scan history cleared",
                            style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      );
                    },
                    leading: _iconBox(Icons.history_rounded, kSmartDanger, kSmartDangerSoft),
                    title: Text("Clear Scan History", style: _tileTitle()),
                    subtitle: Text("${_state.scanHistory.length} saved diagnoses", style: _tileSub()),
                    trailing: const Icon(Icons.delete_outline_rounded, color: kSmartDanger),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () async {
                      await _state.resetDemoData();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: kSmartSurface,
                          behavior: SnackBarBehavior.floating,
                          content: Text(
                            "Schedule & defaults restored",
                            style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      );
                    },
                    leading: _iconBox(Icons.restore_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text("Reset Default Schedule", style: _tileTitle()),
                    subtitle: Text("Restore orchard spray & drip plan", style: _tileSub()),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    leading: _iconBox(Icons.support_agent_rounded, const Color(0xFFD97706), kSunAmber.withValues(alpha: 0.16)),
                    title: Text("Agronomist Helpline", style: _tileTitle()),
                    subtitle: Text("Toll-free orchard support", style: _tileSub()),
                    trailing: Text(
                      "1800-ANVX",
                      style: GoogleFonts.josefinSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFFD97706),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: ListTile(
                onTap: () async {
                  await _state.signOut();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (_) => false,
                  );
                },
                leading: _iconBox(Icons.logout_rounded, kSmartDanger, kSmartDangerSoft),
                title: Text("Sign Out / Switch Account", style: _tileTitle()),
                subtitle: Text(
                  _state.isGuest
                      ? "Currently signed in as Guest"
                      : (_state.userEmail.isNotEmpty ? _state.userEmail : "Google Account"),
                  style: _tileSub(),
                ),
                trailing: const Icon(Icons.chevron_right_rounded, color: kSmartDanger),
              ),
            ),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _profileStatPill(String label, String value) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: kSmartSurface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kSmartBorderSubtle),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.josefinSans(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: kTextSecondary,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: GoogleFonts.josefinSans(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: kTextPrimary,
              ),
            ),
          ],
        ),
      );

  Widget _sectionLabel(String text) => Text(
        text.toUpperCase(),
        style: GoogleFonts.josefinSans(
          fontSize: 11,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.7,
          color: kTextSecondary,
        ),
      );

  Widget _iconBox(IconData icon, Color color, Color bg) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, color: color, size: 20),
      );

  TextStyle _tileTitle() => GoogleFonts.josefinSans(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: kTextPrimary,
      );

  TextStyle _tileSub() => GoogleFonts.josefinSans(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: kTextSecondary,
      );
}
