import 'package:anvx/aboutDeveloperPage.dart';
import 'package:anvx/farmProfilePage.dart';
import 'package:anvx/loginPage.dart';
import 'package:anvx/notesPage.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';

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

  void _showManageOrchardsDialog() {
    final addCtrl = TextEditingController();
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
            final orchards = _state.orchards;
            return Padding(
              padding: EdgeInsets.fromLTRB(
                20,
                16,
                20,
                MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.pick("Orchards & Plots", "बागा आणि प्लॉट्स"),
                    style: GoogleFonts.josefinSans(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    S.pick("Add or rename plots shown in Expense & Yield logs.", "खर्च आणि उत्पन्न नोंदींमध्ये दिसणारे प्लॉट जोडा किंवा बदला."),
                    style: GoogleFonts.josefinSans(
                      fontSize: 12,
                      color: kTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: addCtrl,
                          style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13.5),
                          decoration: InputDecoration(
                            hintText: S.pick("New orchard / plot name...", "नवीन बाग / प्लॉटचे नाव..."),
                            hintStyle: GoogleFonts.josefinSans(color: kTextHint, fontSize: 12.5),
                            isDense: true,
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
                          if (addCtrl.text.trim().isEmpty) return;
                          AppHaptics.heavy();
                          await _state.addOrchard(addCtrl.text);
                          addCtrl.clear();
                          setModalState(() {});
                        },
                        color: kSmartPrimary,
                        borderRadius: 12,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                        child: Text(
                          S.t('add'),
                          style: GoogleFonts.josefinSans(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 240),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: orchards.length,
                      separatorBuilder: (_, _) => Divider(color: kDivider, height: 1),
                      itemBuilder: (context, idx) {
                        final name = orchards[idx];
                        return ListTile(
                          dense: true,
                          contentPadding: EdgeInsets.zero,
                          leading: Icon(Icons.park_outlined, size: 18, color: kPrimary),
                          title: Text(
                            name,
                            style: GoogleFonts.josefinSans(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w600,
                              color: kTextPrimary,
                            ),
                          ),
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                icon: Icon(Icons.edit_outlined, size: 17, color: kPrimary),
                                onPressed: () async {
                                  AppHaptics.tap();
                                  final editCtrl = TextEditingController(text: name);
                                  final renamed = await showDialog<String>(
                                    context: ctx,
                                    builder: (dCtx) => AlertDialog(
                                      backgroundColor: kSmartSurface,
                                      title: Text(
                                        S.pick("Rename Orchard", "बागेचे नाव बदला"),
                                        style: GoogleFonts.josefinSans(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                          color: kTextPrimary,
                                        ),
                                      ),
                                      content: TextField(
                                        controller: editCtrl,
                                        autofocus: true,
                                        style: GoogleFonts.josefinSans(color: kTextPrimary),
                                      ),
                                      actions: [
                                        TextButton(
                                          onPressed: () => Navigator.pop(dCtx),
                                          child: Text(S.pick("Cancel", "रद्द करा"), style: GoogleFonts.josefinSans()),
                                        ),
                                        TextButton(
                                          onPressed: () => Navigator.pop(dCtx, editCtrl.text),
                                          child: Text(
                                            S.pick("Save", "जतन करा"),
                                            style: GoogleFonts.josefinSans(
                                              fontWeight: FontWeight.w700,
                                              color: kSmartPrimary,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                  if (renamed != null && renamed.trim().isNotEmpty) {
                                    await _state.renameOrchard(idx, renamed);
                                    setModalState(() {});
                                  }
                                },
                              ),
                              if (orchards.length > 1)
                                IconButton(
                                  icon: const Icon(Icons.delete_outline_rounded, size: 17, color: kSmartDanger),
                                  onPressed: () async {
                                    AppHaptics.medium();
                                    await _state.removeOrchard(idx);
                                    setModalState(() {});
                                  },
                                ),
                            ],
                          ),
                        );
                      },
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
                    _buildField(nameCtrl, S.pick("Farmer Name", "शेतकऱ्याचे नाव")),
                    const SizedBox(height: 10),
                    _buildField(orchardCtrl, S.pick("Orchard Name", "बागेचे नाव")),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(child: _buildField(acreCtrl, S.pick("Acres", "एकर"), isNum: true)),
                        const SizedBox(width: 10),
                        Expanded(child: _buildField(cropCtrl, S.pick("Crop Variety", "पीक वाण"))),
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
                            S.pick("Save Profile", "प्रोफाइल जतन करा"),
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
                              gradient: LinearGradient(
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
                                  : "${S.name(_state.orchardName)} • ${S.data(_state.locationName)}",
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
                                    "${S.name(_state.orchardName)} • ${S.data(_state.locationName)}",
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
                          "Orchards",
                          "${_state.orchards.length} plots",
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
                title: Text(S.t('my_farm_sensors'), style: _tileTitle()),
                subtitle: Text(S.pick("Climate telemetry & orchard overview", "हवामान माहिती आणि बाग सारांश"), style: _tileSub()),
                trailing: Icon(Icons.chevron_right_rounded, color: kTextSecondary),
              ),
            ),

            const SizedBox(height: 20),
            _sectionLabel(S.t('preferences_display')),
            const SizedBox(height: 8),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: Column(
                children: [
                  ListTile(
                    onTap: () {
                      AppHaptics.select();
                      _state.toggleLanguage();
                    },
                    leading: _iconBox(Icons.language_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text(S.t('app_language'), style: _tileTitle()),
                    subtitle: Text(S.t('switch_lang_sub'), style: _tileSub()),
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
                    onChanged: (v) {
                      AppHaptics.select();
                      _state.toggleDarkMode(v);
                    },
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(
                      _state.isDarkMode ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                      kPrimary,
                      kSmartPrimarySoft,
                    ),
                    title: Text(S.t('dark_theme'), style: _tileTitle()),
                    subtitle: Text(
                      "${activeColorTheme.name} ${_state.isDarkMode ? 'Dark' : 'Light'} active",
                      style: _tileSub(),
                    ),
                  ),
                  Divider(color: kDivider, height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            _iconBox(Icons.palette_outlined, kPrimary, kSmartPrimarySoft),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(S.t('color_theme'), style: _tileTitle()),
                                  Text(
                                    "${activeColorTheme.name} • ${activeColorTheme.subtitle}",
                                    style: _tileSub(),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          physics: const BouncingScrollPhysics(),
                          child: Row(
                            children: kAppColorThemes.map((theme) {
                              final selected = _state.colorThemeId == theme.id;
                              return GestureDetector(
                                onTap: () {
                                  AppHaptics.select();
                                  _state.setColorTheme(theme.id);
                                },
                                child: AnimatedContainer(
                                  duration: const Duration(milliseconds: 200),
                                  margin: const EdgeInsets.only(right: 10),
                                  padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: selected
                                        ? theme.primary.withValues(alpha: 0.14)
                                        : kSmartSurface2,
                                    borderRadius: BorderRadius.circular(13),
                                    border: Border.all(
                                      color: selected ? theme.primary : kSmartBorderSubtle,
                                      width: selected ? 1.6 : 1.0,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 24,
                                        height: 24,
                                        decoration: BoxDecoration(
                                          shape: BoxShape.circle,
                                          color: theme.lightBg,
                                          border: Border.all(color: theme.primary, width: 2.2),
                                        ),
                                        child: Center(
                                          child: Container(
                                            width: 11,
                                            height: 11,
                                            decoration: BoxDecoration(
                                              shape: BoxShape.circle,
                                              gradient: LinearGradient(
                                                colors: [theme.primary, theme.secondary],
                                                begin: Alignment.topLeft,
                                                end: Alignment.bottomRight,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ),
                                      const SizedBox(width: 7),
                                      Text(
                                        theme.name,
                                        style: GoogleFonts.josefinSans(
                                          fontSize: 12,
                                          fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
                                          color: selected ? kPrimary : kTextPrimary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.useFahrenheit,
                    onChanged: (v) {
                      AppHaptics.select();
                      _state.toggleTemperatureUnit(v);
                    },
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.thermostat_rounded, const Color(0xFFD97706), kSunAmber.withValues(alpha: 0.16)),
                    title: Text(S.t('use_fahrenheit'), style: _tileTitle()),
                    subtitle: Text(
                      _state.useFahrenheit
                          ? S.pick("Showing °F", "°F दाखवत आहे")
                          : S.pick("Showing °C (Metric)", "°C (मेट्रिक) दाखवत आहे"),
                      style: _tileSub(),
                    ),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.useHectares,
                    onChanged: (v) {
                      AppHaptics.select();
                      _state.toggleAreaUnit(v);
                    },
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.landscape_rounded, kSmartSuccess, kSmartSuccessSoft),
                    title: Text(S.t('area_hectares'), style: _tileTitle()),
                    subtitle: Text(
                      _state.useHectares
                          ? S.pick("Showing Hectares (Ha)", "हेक्टर (Ha) दाखवत आहे")
                          : S.pick("Showing Acres", "एकर दाखवत आहे"),
                      style: _tileSub(),
                    ),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.showQuintalPrice,
                    onChanged: (v) {
                      AppHaptics.select();
                      _state.togglePriceUnit(v);
                    },
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.currency_rupee_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text(S.t('mandi_quintal'), style: _tileTitle()),
                    subtitle: Text(
                      _state.showQuintalPrice
                          ? S.pick("Showing ₹/Qtl (100 kg)", "₹/क्विंटल (100 किलो) दाखवत आहे")
                          : S.pick("Showing ₹/kg", "₹/किलो दाखवत आहे"),
                      style: _tileSub(),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            _sectionLabel(S.t('orchard_home')),
            const SizedBox(height: 8),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: Column(
                children: [
                  ListTile(
                    onTap: () {
                      AppHaptics.tap();
                      _showManageOrchardsDialog();
                    },
                    leading: _iconBox(Icons.park_rounded, kSmartSuccess, kSmartSuccessSoft),
                    title: Text(S.t('manage_orchards'), style: _tileTitle()),
                    subtitle: Text(
                      _state.orchards.join(" • "),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: _tileSub(),
                    ),
                    trailing: Icon(Icons.chevron_right_rounded, color: kPrimary),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.autoDetectLocation,
                    onChanged: (v) {
                      AppHaptics.select();
                      _state.setHomeCardVisibility('auto_location', v);
                    },
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.my_location_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text(S.t('auto_gps'), style: _tileTitle()),
                    subtitle: Text(S.pick("Detect weather & nearby mandis automatically", "हवामान आणि जवळचे बाजार आपोआप शोधा"), style: _tileSub()),
                  ),
                  Divider(color: kDivider, height: 1),
                  SwitchListTile.adaptive(
                    value: _state.showSoilSensorsOnFarm,
                    onChanged: (v) {
                      AppHaptics.select();
                      _state.setHomeCardVisibility('soil_sensors', v);
                    },
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.sensors_rounded, kSmartSuccess, kSmartSuccessSoft),
                    title: Text(S.t('show_sensors'), style: _tileTitle()),
                    subtitle: Text(S.pick("Display live humidity, wind & rain tiles", "आर्द्रता, वारा आणि पावसाची माहिती दाखवा"), style: _tileSub()),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () {
                      AppHaptics.tap();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const NotesPage()),
                      );
                    },
                    leading: _iconBox(Icons.edit_note_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text(S.t('manage_notes'), style: _tileTitle()),
                    subtitle: Text("${_state.notes.length} ${S.pick('saved notes', 'जतन केलेल्या नोंदी')}", style: _tileSub()),
                    trailing: Icon(Icons.chevron_right_rounded, color: kPrimary),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            _sectionLabel(S.t('alerts_spray')),
            const SizedBox(height: 8),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: Column(
                children: [
                  SwitchListTile.adaptive(
                    value: _state.alertsEnabled,
                    onChanged: (v) {
                      AppHaptics.select();
                      _state.toggleAlerts(v);
                    },
                    activeTrackColor: kSmartPrimary,
                    secondary: _iconBox(Icons.notifications_active_outlined, kPrimary, kSmartPrimarySoft),
                    title: Text(S.t('orchard_alerts'), style: _tileTitle()),
                    subtitle: Text(S.pick("Weather, blight risk & spray reminders", "हवामान, करपा धोका आणि फवारणी सूचना"), style: _tileSub()),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () async {
                      AppHaptics.tap();
                      final picked = await showTimePicker(
                        context: context,
                        initialTime: const TimeOfDay(hour: 7, minute: 30),
                      );
                      if (picked != null && context.mounted) {
                        await _state.setReminderTime(picked.format(context));
                      }
                    },
                    leading: _iconBox(Icons.alarm_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text(S.t('daily_reminder'), style: _tileTitle()),
                    subtitle: Text(S.pick("Morning orchard check alert time", "सकाळच्या बाग तपासणीची वेळ"), style: _tileSub()),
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
                                S.pick("Rain Wash-off Alert Threshold", "पावसामुळे फवारणी धुतली जाण्याचा इशारा"),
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
                          onChanged: (v) {
                            AppHaptics.select();
                            _state.setRainThreshold(v.round());
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),
            _sectionLabel(S.t('data_support')),
            const SizedBox(height: 8),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: Column(
                children: [
                  ListTile(
                    onTap: () async {
                      AppHaptics.tap();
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
                    title: Text(S.t('sync_weather'), style: _tileTitle()),
                    subtitle: Text(
                      "${S.data(_state.locationName)} • ${_state.weather.isLive ? S.pick('Live Open-Meteo', 'थेट Open-Meteo') : S.t('cached')}",
                      style: _tileSub(),
                    ),
                    trailing: _state.weatherLoading
                        ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
                        : Icon(Icons.refresh_rounded, color: kPrimary),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () async {
                      AppHaptics.tap();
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
                    title: Text(S.t('export_summary'), style: _tileTitle()),
                    subtitle: Text(S.pick("Copy live weather, tasks & scan report", "हवामान, कामे आणि स्कॅन अहवाल कॉपी करा"), style: _tileSub()),
                    trailing: Icon(Icons.copy_rounded, size: 18, color: kPrimary),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () {
                      AppHaptics.tap();
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const AboutDeveloperPage()),
                      );
                    },
                    leading: _iconBox(Icons.code_rounded, kPrimary, kSmartPrimarySoft),
                    title: Text(S.t('about_dev'), style: _tileTitle()),
                    subtitle: Text(S.pick("Onkar Gaikwad • IIT Gandhinagar", "ओंकार गायकवाड • IIT गांधीनगर"), style: _tileSub()),
                    trailing: Icon(Icons.chevron_right_rounded, color: kTextSecondary),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () async {
                      AppHaptics.medium();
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
                    title: Text(S.t('clear_scans'), style: _tileTitle()),
                    subtitle: Text("${_state.scanHistory.length} ${S.pick('saved diagnoses', 'जतन निदाने')}", style: _tileSub()),
                    trailing: const Icon(Icons.delete_outline_rounded, color: kSmartDanger),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    onTap: () async {
                      AppHaptics.medium();
                      await _state.resetDemoData();
                      if (!context.mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          backgroundColor: kSmartSurface,
                          behavior: SnackBarBehavior.floating,
                          content: Text(
                            "Local schedules, notes & logs cleared",
                            style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      );
                    },
                    leading: _iconBox(Icons.cleaning_services_rounded, kSmartDanger, kSmartDangerSoft),
                    title: Text(S.t('clear_local'), style: _tileTitle()),
                    subtitle: Text(S.pick("Clear local tasks, notes, scans & logs", "स्थानिक कामे, नोंदी, स्कॅन आणि खर्च पुसा"), style: _tileSub()),
                  ),
                  Divider(color: kDivider, height: 1),
                  ListTile(
                    leading: _iconBox(Icons.support_agent_rounded, const Color(0xFFD97706), kSunAmber.withValues(alpha: 0.16)),
                    title: Text(S.t('helpline'), style: _tileTitle()),
                    subtitle: Text(S.pick("Toll-free orchard support", "टोल-फ्री बाग मदत केंद्र"), style: _tileSub()),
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
            _sectionLabel(S.pick("Creator & Developer", "निर्माता आणि विकसक")),
            const SizedBox(height: 8),
            _buildCreatorCard(context),
            const SizedBox(height: 20),
            SkeuoCard(
              padding: const EdgeInsets.symmetric(vertical: 4),
              borderRadius: 18,
              child: ListTile(
                onTap: () async {
                  AppHaptics.medium();
                  await _state.signOut();
                  if (!context.mounted) return;
                  Navigator.pushAndRemoveUntil(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginPage()),
                    (_) => false,
                  );
                },
                leading: _iconBox(Icons.logout_rounded, kSmartDanger, kSmartDangerSoft),
                title: Text(S.t('sign_out'), style: _tileTitle()),
                subtitle: Text(
                  _state.isGuest
                      ? S.pick("Currently signed in as Guest", "सध्या अतिथी म्हणून साइन इन")
                      : (_state.userEmail.isNotEmpty ? _state.userEmail : S.pick("Google Account", "Google खाते")),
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

  Widget _buildCreatorCard(BuildContext context) {
    return SkeuoCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(18),
                  gradient: LinearGradient(
                    colors: [kSmartPrimary, kSmartSecondary, kSmartPurple],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: kSmartPrimary.withValues(alpha: 0.28),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(2.5),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Image.asset(
                    'assets/icons/Onkar_Proff.png',
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) => Icon(
                      Icons.person_rounded,
                      color: kPrimary,
                      size: 30,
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
                            'Onkar Gaikwad',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: GoogleFonts.josefinSans(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: kTextPrimary,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                          decoration: BoxDecoration(
                            color: kSmartPrimarySoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'IIT Gandhinagar',
                            style: GoogleFonts.josefinSans(
                              fontSize: 9.5,
                              fontWeight: FontWeight.w700,
                              color: kPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      S.pick('Developer · AI Student', 'विकसक · AI विद्यार्थी'),
                      style: GoogleFonts.josefinSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: kTextSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            S.pick(
              "Hey! I'm Onkar 👋 AI student at IIT Gandhinagar who loves building apps, experimenting with AI, and turning random ideas into actual projects.",
              "नमस्कार! मी ओंकार 👋 IIT गांधीनगरचा AI विद्यार्थी — नवीन अ‍ॅप्स तयार करणे, AI प्रयोग करणे आणि कल्पनांना प्रत्यक्षात आणणे मला आवडते.",
            ),
            style: GoogleFonts.josefinSans(
              fontSize: 12.5,
              height: 1.45,
              color: kTextSecondary,
            ),
          ),
          const SizedBox(height: 14),
          InkWell(
            onTap: () {
              AppHaptics.tap();
              Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => const AboutDeveloperPage()),
              );
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              decoration: BoxDecoration(
                color: kSmartPrimarySoft,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: kPrimary.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.badge_outlined, size: 16, color: kPrimary),
                  const SizedBox(width: 6),
                  Text(
                    S.pick('About Developer & Full Story', 'विकसक आणि संपूर्ण माहिती'),
                    style: GoogleFonts.josefinSans(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w700,
                      color: kPrimary,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Icon(Icons.arrow_forward_rounded, size: 14, color: kPrimary),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _buildCreatorLinkBtn(
                  context: context,
                  icon: Icons.code_rounded,
                  label: 'GitHub',
                  url: 'https://github.com/OnkarGaikwad-astro',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCreatorLinkBtn(
                  context: context,
                  icon: Icons.language_rounded,
                  label: 'Portfolio',
                  url: 'https://astronkar.in',
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildCreatorLinkBtn(
                  context: context,
                  icon: Icons.work_outline_rounded,
                  label: 'LinkedIn',
                  url: 'https://www.linkedin.com/in/onk4r/',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCreatorLinkBtn({
    required BuildContext context,
    required IconData icon,
    required String label,
    required String url,
  }) {
    return InkWell(
      onTap: () async {
        AppHaptics.tap();
        final uri = Uri.parse(url);
        try {
          await launchUrl(uri, mode: LaunchMode.externalApplication);
        } catch (_) {}
      },
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: kSmartSurface2,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: kSmartBorderSubtle, width: 0.8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: kPrimary),
            const SizedBox(width: 5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.josefinSans(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
            ),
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
