import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class MarketPage extends StatefulWidget {
  const MarketPage({super.key});

  @override
  State<MarketPage> createState() => _MarketPageState();
}

class _MarketPageState extends State<MarketPage> {
  final AppState _state = AppState.instance;
  int _selectedCategoryIndex = 0;

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChanged);
    final pref = _state.primaryCropKeyword.toLowerCase();
    final matchIdx = _categories.indexWhere((c) => c.toLowerCase() == pref);
    if (matchIdx > 0) {
      _selectedCategoryIndex = matchIdx;
    }
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  final List<String> _categories = ["All", "Pomegranate", "Onion", "Tomato", "Grapes"];
  static const List<String> _states = [
    "All",
    "Maharashtra",
    "Gujarat",
    "Karnataka",
    "Madhya Pradesh",
    "Rajasthan",
  ];

  String _cropEmoji(String name) {
    final n = name.toLowerCase();
    if (n.contains('onion')) return '🧅';
    if (n.contains('tomato')) return '🍅';
    if (n.contains('grape')) return '🍇';
    if (n.contains('pomegranate') || n.contains('anar')) return '🍎';
    return '🌾';
  }

  Future<void> _showRegionFilterSheet() async {
    if (_state.agStates.isEmpty) {
      _state.ensureAgmarknetFiltersLoaded();
    }

    String selectedState = _state.mandiStateFilter.isEmpty ? 'All' : _state.mandiStateFilter;
    String selectedDistrict = _state.mandiDistrictFilter.isEmpty ? 'All' : _state.mandiDistrictFilter;
    String selectedMarket = _state.mandiMarketFilter.isEmpty ? 'All' : _state.mandiMarketFilter;
    String selectedCrop = _categories[_selectedCategoryIndex];
    String selectedVariety = _state.mandiVarietyFilter.isEmpty ? 'All' : _state.mandiVarietyFilter;
    final dateCtrl = TextEditingController(text: _state.mandiDateFilter);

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
            // Build cascading option lists from agmarknet.gov.in
            final stateItems = <String>['All'];
            int? selectedStateId;
            if (_state.agStates.isNotEmpty) {
              for (final s in _state.agStates) {
                final name = (s['state_name'] ?? '').toString().trim();
                if (name.isEmpty || name.startsWith('All ')) continue;
                stateItems.add(name);
                if (name.toLowerCase() == selectedState.toLowerCase()) {
                  selectedState = name;
                  selectedStateId = (s['state_id'] as num?)?.toInt();
                }
              }
            } else {
              for (final s in _states.where((e) => e != 'All')) {
                stateItems.add(s);
              }
            }
            if (!stateItems.contains(selectedState)) selectedState = 'All';

            final districtItems = <String>['All'];
            int? selectedDistrictId;
            for (final d in _state.agDistricts) {
              final stId = (d['state_id'] as num?)?.toInt();
              if (selectedStateId != null && stId != selectedStateId) continue;
              final name = (d['district_name'] ?? '').toString().trim();
              if (name.isEmpty || name.startsWith('All ')) continue;
              if (!districtItems.contains(name)) districtItems.add(name);
              if (name.toLowerCase() == selectedDistrict.toLowerCase()) {
                selectedDistrict = name;
                selectedDistrictId = (d['id'] as num?)?.toInt();
              }
            }
            if (!districtItems.contains(selectedDistrict)) selectedDistrict = 'All';

            final marketItems = <String>['All'];
            for (final m in _state.agMarkets) {
              final stId = (m['state_id'] as num?)?.toInt();
              final distId = (m['district_id'] as num?)?.toInt();
              if (selectedDistrictId != null && distId != selectedDistrictId) continue;
              if (selectedDistrictId == null && selectedStateId != null && stId != selectedStateId) continue;
              final name = (m['mkt_name'] ?? '').toString().trim();
              if (name.isEmpty || name.startsWith('All ')) continue;
              if (!marketItems.contains(name)) marketItems.add(name);
            }
            if (!marketItems.contains(selectedMarket)) selectedMarket = 'All';

            final cropItems = <String>['All', 'Pomegranate', 'Onion', 'Tomato', 'Grapes'];
            int? selectedCmdtId;
            for (final c in _state.agCommodities) {
              final name = (c['cmdt_name'] ?? '').toString().trim();
              if (name.isEmpty) continue;
              if (!cropItems.contains(name)) cropItems.add(name);
              if (name.toLowerCase() == selectedCrop.toLowerCase()) {
                selectedCrop = name;
                selectedCmdtId = (c['cmdt_id'] as num?)?.toInt();
              }
            }
            if (!cropItems.contains(selectedCrop)) selectedCrop = 'All';

            final varietyItems = <String>['All'];
            for (final v in _state.agVarieties) {
              final name = (v['variety_name'] ?? '').toString().trim();
              if (name.isEmpty || name.startsWith('All ')) continue;
              if (selectedCmdtId != null) {
                final ids = (v['cmdt_id'] as List<dynamic>? ?? const []);
                if (!ids.contains(selectedCmdtId)) continue;
              }
              if (!varietyItems.contains(name)) varietyItems.add(name);
            }
            if (!varietyItems.contains(selectedVariety)) selectedVariety = 'All';

            InputDecoration ddDeco(String label) => InputDecoration(
                  labelText: label,
                  labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12),
                  filled: true,
                  fillColor: kSmartSurface2,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: kSmartBorderSubtle),
                  ),
                );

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
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          S.pick("Agmarknet Filters", "Agmarknet फिल्टर"),
                          style: GoogleFonts.josefinSans(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: kTextPrimary,
                          ),
                        ),
                        TextButton(
                          onPressed: () {
                            dateCtrl.clear();
                            setModalState(() {
                              selectedState = 'All';
                              selectedDistrict = 'All';
                              selectedMarket = 'All';
                              selectedCrop = 'All';
                              selectedVariety = 'All';
                            });
                          },
                          child: Text(
                            S.pick("Reset", "रीसेट"),
                            style: GoogleFonts.josefinSans(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: kPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      _state.agStates.isNotEmpty
                          ? "Live dropdown options from agmarknet.gov.in (${_state.agMarkets.length} markets)"
                          : "Select State, District, Market, Commodity & Date",
                      style: GoogleFonts.josefinSans(
                        fontSize: 11.5,
                        color: kTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: selectedState,
                      isExpanded: true,
                      dropdownColor: kSmartSurface,
                      decoration: ddDeco("State / UT"),
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13),
                      items: stateItems
                          .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                          .toList(),
                      onChanged: (v) {
                        if (v == null) return;
                        setModalState(() {
                          selectedState = v;
                          selectedDistrict = 'All';
                          selectedMarket = 'All';
                        });
                      },
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedDistrict,
                            isExpanded: true,
                            dropdownColor: kSmartSurface,
                            decoration: ddDeco("District"),
                            style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13),
                            items: districtItems
                                .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setModalState(() {
                                selectedDistrict = v;
                                selectedMarket = 'All';
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedMarket,
                            isExpanded: true,
                            dropdownColor: kSmartSurface,
                            decoration: ddDeco("Market / APMC"),
                            style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13),
                            items: marketItems
                                .take(250)
                                .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setModalState(() => selectedMarket = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedCrop,
                            isExpanded: true,
                            dropdownColor: kSmartSurface,
                            decoration: ddDeco("Commodity"),
                            style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13),
                            items: cropItems
                                .take(250)
                                .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setModalState(() {
                                selectedCrop = v;
                                selectedVariety = 'All';
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: selectedVariety,
                            isExpanded: true,
                            dropdownColor: kSmartSurface,
                            decoration: ddDeco("Variety"),
                            style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13),
                            items: varietyItems
                                .take(200)
                                .map((s) => DropdownMenuItem(value: s, child: Text(s, overflow: TextOverflow.ellipsis)))
                                .toList(),
                            onChanged: (v) {
                              if (v == null) return;
                              setModalState(() => selectedVariety = v);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: dateCtrl,
                      readOnly: true,
                      onTap: () async {
                        final picked = await showDatePicker(
                          context: ctx,
                          initialDate: DateTime.now(),
                          firstDate: DateTime(2024),
                          lastDate: DateTime.now(),
                        );
                        if (picked != null) {
                          final dStr =
                              '${picked.day.toString().padLeft(2, '0')}/${picked.month.toString().padLeft(2, '0')}/${picked.year}';
                          setModalState(() => dateCtrl.text = dStr);
                        }
                      },
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13),
                      decoration: InputDecoration(
                        labelText: S.pick("Arrival Date (optional)", "आवक तारीख (ऐच्छिक)"),
                        hintText: S.pick("Tap to pick date", "तारीख निवडण्यासाठी टॅप करा"),
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12),
                        filled: true,
                        fillColor: kSmartSurface2,
                        suffixIcon: Icon(Icons.calendar_today_rounded, size: 16, color: kPrimary),
                      ),
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: SkeuoButton(
                        onPressed: () async {
                          final cropIdx = _categories.indexOf(selectedCrop);
                          if (cropIdx >= 0) {
                            setState(() => _selectedCategoryIndex = cropIdx);
                          }
                          Navigator.pop(ctx);
                          await _state.setMandiConfig(
                            stateFilter: selectedState,
                            districtFilter: selectedDistrict == 'All' ? '' : selectedDistrict,
                            marketFilter: selectedMarket == 'All' ? '' : selectedMarket,
                            varietyFilter: selectedVariety == 'All' ? '' : selectedVariety,
                            dateFilter: dateCtrl.text,
                          );
                          await _state.fetchLiveMandiPrices(
                            commodityFilter: selectedCrop == 'All' ? null : selectedCrop,
                          );
                        },
                        color: kSmartPrimary,
                        borderRadius: 12,
                        padding: const EdgeInsets.symmetric(vertical: 13),
                        child: Center(
                          child: Text(
                            S.pick("Apply Agmarknet Filters", "फिल्टर लागू करा"),
                            style: GoogleFonts.josefinSans(
                              fontSize: 14,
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

  @override
  Widget build(BuildContext context) {
    final selectedCategory = _categories[_selectedCategoryIndex];
    final allRates = _state.mandiPrices;
    final filtered = selectedCategory == "All"
        ? allRates
        : allRates
            .where((c) =>
                c.commodity.toLowerCase().contains(selectedCategory.toLowerCase()) ||
                c.variety.toLowerCase().contains(selectedCategory.toLowerCase()))
            .toList();
    final featured = filtered.isNotEmpty
        ? filtered.first
        : (allRates.isNotEmpty ? allRates.first : null);

    return Scaffold(
      backgroundColor: kBackground,
      body: GlassBackdrop(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: kSmartPrimary,
            backgroundColor: kSmartSurface,
            onRefresh: () => _state.fetchLiveMandiPrices(
              commodityFilter: selectedCategory == "All" ? null : selectedCategory,
            ),
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            S.t('market_title'),
                            style: GoogleFonts.josefinSans(
                              fontSize: 19,
                              fontWeight: FontWeight.w600,
                              color: kTextPrimary,
                              letterSpacing: -0.3,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          const SizedBox(height: 2),
                          Text(
                            () {
                              final now = DateTime.now();
                              final dateStr = _state.mandiLastUpdated.isNotEmpty
                                  ? _state.mandiLastUpdated
                                  : '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
                              return "${S.pick('Date', 'तारीख')}: $dateStr • ${S.data(_state.mandiDistrictFilter.isNotEmpty ? _state.mandiDistrictFilter : _state.mandiStateFilter)}";
                            }(),
                            style: GoogleFonts.josefinSans(
                              fontSize: 11.5,
                              fontWeight: FontWeight.w500,
                              color: kTextSecondary,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    SkeuoCard(
                      padding: const EdgeInsets.all(9),
                      borderRadius: 12,
                      onTap: _showRegionFilterSheet,
                      child: Icon(Icons.tune_rounded, color: kPrimary, size: 18),
                    ),
                    const SizedBox(width: 8),
                    SkeuoCard(
                      padding: const EdgeInsets.all(9),
                      borderRadius: 12,
                      onTap: () async {
                        await _state.fetchLiveMandiPrices(
                          commodityFilter: selectedCategory == "All" ? null : selectedCategory,
                        );
                        if (!context.mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            backgroundColor: kSmartSurface,
                            behavior: SnackBarBehavior.floating,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                              side: BorderSide(color: kSmartBorderSubtle),
                            ),
                            content: Text(
                              _state.mandiError ?? S.pick("Live Agmarknet prices updated", "थेट Agmarknet बाजारभाव अद्ययावत झाले"),
                              style: GoogleFonts.josefinSans(
                                color: kTextPrimary,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        );
                      },
                      child: _state.mandiLoading
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Icon(Icons.refresh_rounded, color: kPrimary, size: 18),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Featured Card
                if (featured != null)
                  SkeuoCard(
                    padding: const EdgeInsets.all(16),
                    borderRadius: 16,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                children: [
                                  Text(_cropEmoji(featured.commodity),
                                      style: const TextStyle(fontSize: 18)),
                                  const SizedBox(width: 8),
                                  Flexible(
                                    child: Text(
                                      "${S.data(featured.commodity)} (${S.data(featured.variety)})",
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 15,
                                        fontWeight: FontWeight.w600,
                                        color: kTextPrimary,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                              decoration: BoxDecoration(
                                color: (featured.isLive ? kSmartSuccess : kSmartPrimary)
                                    .withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                "${S.data(featured.market)} ${S.data('APMC')}",
                                style: GoogleFonts.josefinSans(
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w600,
                                  color: featured.isLive ? kSmartSuccess : kSmartPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              _state.showQuintalPrice
                                  ? "₹${featured.modalPricePerQtl.round()}"
                                  : "₹${featured.modalPerKg}",
                              style: GoogleFonts.josefinSans(
                                fontSize: 26,
                                fontWeight: FontWeight.w600,
                                color: kTextPrimary,
                              ),
                            ),
                            Text(
                              _state.showQuintalPrice ? S.pick(" / Qtl", " / क्विंटल") : S.pick(" / kg", " / किलो"),
                              style: GoogleFonts.josefinSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w400,
                                color: kTextSecondary,
                              ),
                            ),
                            const Spacer(),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                              decoration: BoxDecoration(
                                color: kSmartPrimarySoft,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                featured.isLive ? S.data("GOV.IN LIVE") : featured.arrivalDate,
                                style: GoogleFonts.josefinSans(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w600,
                                  color: kSmartPrimary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "${S.pick('Min', 'किमान')} ${_state.formatRate(featured.minPerKg)}  •  ${S.pick('Max', 'कमाल')} ${_state.formatRate(featured.maxPerKg)}  •  ${S.data(featured.district.isNotEmpty ? featured.district : featured.state)}",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.josefinSans(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w400,
                            color: kTextSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 14),

                // Categories
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: List.generate(_categories.length, (index) {
                      final isSelected = _selectedCategoryIndex == index;
                      return GestureDetector(
                        onTap: () {
                          AppHaptics.select();
                          setState(() => _selectedCategoryIndex = index);
                          if (_state.autoRefreshMandi) {
                            final cat = _categories[index];
                            _state.fetchLiveMandiPrices(
                              commodityFilter: cat == "All" ? null : cat,
                            );
                          }
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                          decoration: BoxDecoration(
                            color: isSelected ? kSmartPrimary : kSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? kSmartPrimary : kSmartBorderSubtle,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            S.data(_categories[index]),
                            style: GoogleFonts.josefinSans(
                              fontSize: 12,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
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
                if (filtered.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Text(
                        S.pick("No mandi records for ${S.data(selectedCategory)}", "${S.data(selectedCategory)} साठी बाजारभाव नोंदी नाहीत"),
                        style: GoogleFonts.josefinSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: kTextSecondary,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    itemCount: filtered.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = filtered[index];

                      return SkeuoCard(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        borderRadius: 16,
                        child: Row(
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: kSmartSurface2,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: kSmartBorderSubtle.withValues(alpha: 0.6),
                                  width: 0.8,
                                ),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                _cropEmoji(item.commodity),
                                style: const TextStyle(fontSize: 18),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    "${S.data(item.commodity)} (${S.data(item.variety)})",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: kTextPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "${S.data(item.market)}${item.district.isNotEmpty ? ', ${S.data(item.district)}' : ''}",
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w400,
                                      color: kTextSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Text(
                                  _state.formatRate(item.modalPerKg),
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: kTextPrimary,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  "₹${item.minPerKg}-${item.maxPerKg}/${S.pick('kg', 'किलो')}",
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 10.5,
                                    fontWeight: FontWeight.w500,
                                    color: kTextSecondary,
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
      ),
    );
  }
}
