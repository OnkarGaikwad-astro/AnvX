import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class YieldExpensesPage extends StatefulWidget {
  final bool embedded;

  const YieldExpensesPage({super.key, this.embedded = false});

  static void showAddSheet(
    BuildContext context, {
    YieldExpenseEntry? existing,
  }) {
    _YieldExpensesPageState._openAddEntrySheet(context, existing: existing);
  }

  @override
  State<YieldExpensesPage> createState() => _YieldExpensesPageState();
}

class _YieldExpensesPageState extends State<YieldExpensesPage> {
  final AppState _state = AppState.instance;
  String _filter = 'All'; // 'All' | 'Expenses' | 'Yield'

  static const List<String> _expenseCategories = [
    'Fertilizer',
    'Spray & Pest',
    'Labor',
    'Irrigation',
    'Pruning & Mulch',
    'Equipment & Fuel',
    'Packaging & Transport',
    'Other',
  ];

  static const List<String> _yieldCategories = [
    'Grade A',
    'Grade B',
    'Export',
    'Local Mandi',
    'Juice / Reject',
    'Other',
  ];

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

  String _formatInr(double value) {
    final abs = value.abs().round();
    final str = abs.toString();
    if (str.length <= 3) return '${value < 0 ? '-' : ''}₹$str';
    final last3 = str.substring(str.length - 3);
    final rest = str.substring(0, str.length - 3);
    final buf = StringBuffer();
    for (int i = 0; i < rest.length; i++) {
      if (i > 0 && (rest.length - i) % 2 == 0) buf.write(',');
      buf.write(rest[i]);
    }
    return '${value < 0 ? '-' : ''}₹$buf,$last3';
  }

  static String _formatDate(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }

  static String _formatTime(DateTime d) {
    final h = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final m = d.minute.toString().padLeft(2, '0');
    final period = d.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $period';
  }

  IconData _categoryIcon(YieldExpenseEntry entry) {
    if (entry.isYield) return Icons.agriculture_rounded;
    switch (entry.category) {
      case 'Fertilizer':
        return Icons.science_rounded;
      case 'Spray & Pest':
        return Icons.bug_report_rounded;
      case 'Labor':
        return Icons.groups_rounded;
      case 'Irrigation':
        return Icons.water_drop_rounded;
      case 'Pruning & Mulch':
        return Icons.content_cut_rounded;
      case 'Equipment & Fuel':
        return Icons.build_rounded;
      case 'Packaging & Transport':
        return Icons.local_shipping_rounded;
      default:
        return Icons.receipt_long_rounded;
    }
  }

  Color _categoryColor(YieldExpenseEntry entry) {
    if (entry.isYield) return kSmartSuccess;
    switch (entry.category) {
      case 'Fertilizer':
        return kSmartPrimary;
      case 'Spray & Pest':
        return kSmartDanger;
      case 'Labor':
        return const Color(0xFFD97706);
      case 'Irrigation':
        return kFreshAquaDark;
      case 'Pruning & Mulch':
        return const Color(0xFF0D9488);
      case 'Equipment & Fuel':
        return const Color(0xFF6366F1);
      case 'Packaging & Transport':
        return kSmartSecondary;
      default:
        return kTextSecondary;
    }
  }

  @override
  Widget build(BuildContext context) {
    final allLogs = _state.yieldExpenseLogs;
    final filteredLogs = allLogs.where((e) {
      if (_filter == 'Expenses') return e.isExpense;
      if (_filter == 'Yield') return e.isYield;
      return true;
    }).toList();

    final netProfit = _state.netYieldProfitInr;
    final isProfit = netProfit >= 0;

    final bodyContent = GlassBackdrop(
      child: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          padding: const EdgeInsets.fromLTRB(18, 14, 18, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Summary KPI Card
              SkeuoCard(
                padding: const EdgeInsets.all(18),
                borderRadius: 18,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              S.t('net_orchard_return'),
                              style: GoogleFonts.josefinSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: kTextSecondary,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _formatInr(netProfit),
                              style: GoogleFonts.josefinSans(
                                fontSize: 26,
                                fontWeight: FontWeight.w800,
                                color: isProfit ? kSmartSuccess : kSmartDanger,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: isProfit ? kSmartSuccessSoft : kSmartDangerSoft,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isProfit ? Icons.trending_up_rounded : Icons.trending_down_rounded,
                                size: 15,
                                color: isProfit ? kSmartSuccess : kSmartDanger,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _state.totalYieldKg > 0
                                    ? '${_formatInr(_state.costPerKgInr)}/kg'
                                    : S.t('no_yield_yet'),
                                style: GoogleFonts.josefinSans(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                  color: isProfit ? kSmartSuccess : kSmartDanger,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Divider(color: kDivider, height: 1),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _buildKpiMetric(
                            S.t('total_yield'),
                            '${_state.totalYieldKg.round()} kg',
                            kSmartPrimary,
                          ),
                        ),
                        Expanded(
                          child: _buildKpiMetric(
                            S.t('revenue'),
                            _formatInr(_state.totalRevenueInr),
                            kSmartSuccess,
                          ),
                        ),
                        Expanded(
                          child: _buildKpiMetric(
                            S.t('expenses'),
                            _formatInr(_state.totalExpensesInr),
                            kSmartDanger,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              // Filter Chips
              Row(
                children: [
                  for (final tab in const ['All', 'Expenses', 'Yield']) ...[
                    Expanded(
                      child: GestureDetector(
                        onTap: () {
                          AppHaptics.select();
                          setState(() => _filter = tab);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 10),
                          decoration: BoxDecoration(
                            color: _filter == tab ? kSmartPrimary : kSmartSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: _filter == tab ? kSmartPrimary : kSmartBorderSubtle,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              tab == 'All'
                                  ? S.t('all')
                                  : (tab == 'Expenses' ? S.t('expenses') : S.t('yield')),
                              style: GoogleFonts.josefinSans(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: _filter == tab ? Colors.white : kTextPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (tab != 'Yield') const SizedBox(width: 8),
                  ],
                ],
              ),

              const SizedBox(height: 16),

              // Entries Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${filteredLogs.length} ${S.pick(filteredLogs.length == 1 ? 'Entry' : 'Entries', 'नोंदी')}',
                    style: GoogleFonts.josefinSans(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: kTextPrimary,
                    ),
                  ),
                  GestureDetector(
                    onTap: () {
                      AppHaptics.tap();
                      _openAddEntrySheet(context);
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: kSmartPrimarySoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: kSmartPrimary.withValues(alpha: 0.35)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.add_rounded, size: 15, color: kSmartPrimary),
                          const SizedBox(width: 3),
                          Text(
                            S.t('add'),
                            style: GoogleFonts.josefinSans(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: kSmartPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              if (filteredLogs.isEmpty)
                SkeuoCard(
                  padding: const EdgeInsets.all(24),
                  borderRadius: 16,
                  child: Center(
                    child: Column(
                      children: [
                        Icon(Icons.receipt_long_rounded, size: 36, color: kTextHint),
                        const SizedBox(height: 10),
                        Text(
                          S.t('no_logs_yet'),
                          style: GoogleFonts.josefinSans(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: kTextSecondary,
                          ),
                        ),
                        const SizedBox(height: 12),
                        SkeuoButton(
                          onPressed: () => _openAddEntrySheet(context),
                          color: kSmartPrimary,
                          borderRadius: 12,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                              const SizedBox(width: 5),
                              Text(
                                S.t('add_expense_yield'),
                                style: GoogleFonts.josefinSans(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.w700,
                                  color: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  itemCount: filteredLogs.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final entry = filteredLogs[index];
                    final color = _categoryColor(entry);
                    return SkeuoCard(
                      padding: const EdgeInsets.all(14),
                      borderRadius: 16,
                      onTap: () => _openAddEntrySheet(context, existing: entry),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: color.withValues(alpha: 0.14),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(_categoryIcon(entry), color: color, size: 20),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        entry.title,
                                        style: GoogleFonts.josefinSans(
                                          fontSize: 14,
                                          fontWeight: FontWeight.w700,
                                          color: kTextPrimary,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      '${entry.isYield ? '+' : '-'}${_formatInr(entry.amountInr)}',
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w800,
                                        color: entry.isYield ? kSmartSuccess : kSmartDanger,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    _buildMiniTag(S.data(entry.category), color),
                                    _buildMiniTag(S.data(entry.sector), kTextSecondary),
                                    if (entry.isYield && entry.quantityKg > 0)
                                      _buildMiniTag(
                                        '${entry.quantityKg.round()} kg • ${_formatInr(entry.ratePerKg)}/kg',
                                        kSmartSuccess,
                                      ),
                                  ],
                                ),
                                if (entry.partyName.isNotEmpty) ...[
                                  const SizedBox(height: 5),
                                  Row(
                                    children: [
                                      Icon(Icons.storefront_outlined, size: 12, color: kTextSecondary),
                                      const SizedBox(width: 4),
                                      Flexible(
                                        child: Text(
                                          entry.partyName,
                                          style: GoogleFonts.josefinSans(
                                            fontSize: 11.5,
                                            fontWeight: FontWeight.w600,
                                            color: kTextSecondary,
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                                if (entry.note.isNotEmpty) ...[
                                  const SizedBox(height: 5),
                                  Text(
                                    entry.note,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 12,
                                      color: kTextSecondary,
                                    ),
                                  ),
                                ],
                                const SizedBox(height: 6),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${_formatDate(entry.date)} • ${_formatTime(entry.date)}',
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 11,
                                        color: kTextHint,
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        GestureDetector(
                                          onTap: () {
                                            AppHaptics.tap();
                                            _openAddEntrySheet(context, existing: entry);
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.edit_outlined, size: 14, color: kPrimary),
                                                const SizedBox(width: 3),
                                                Text(
                                                  S.t('edit'),
                                                  style: GoogleFonts.josefinSans(
                                                    fontSize: 11,
                                                    color: kPrimary,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        GestureDetector(
                                          onTap: () async {
                                            AppHaptics.medium();
                                            await _state.deleteYieldExpenseEntry(entry.id);
                                          },
                                          child: Padding(
                                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                            child: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Icon(Icons.delete_outline_rounded, size: 15, color: kSmartDanger),
                                                const SizedBox(width: 2),
                                                Text(
                                                  S.t('delete'),
                                                  style: GoogleFonts.josefinSans(
                                                    fontSize: 11,
                                                    color: kSmartDanger,
                                                    fontWeight: FontWeight.w600,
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
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ),
    );

    if (widget.embedded) return bodyContent;

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kSmartSurface.withValues(alpha: 0.9),
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: kTextPrimary),
          onPressed: () {
            AppHaptics.tap();
            Navigator.pop(context);
          },
        ),
        title: Text(
          'Yield & Expense Logs',
          style: GoogleFonts.josefinSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: kTextPrimary,
          ),
        ),
        centerTitle: true,
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: GestureDetector(
              onTap: () {
                AppHaptics.tap();
                _openAddEntrySheet(context);
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: kSmartPrimarySoft,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: kSmartPrimary.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 16, color: kSmartPrimary),
                    const SizedBox(width: 4),
                    Text(
                      'Log',
                      style: GoogleFonts.josefinSans(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w700,
                        color: kSmartPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
        shape: Border(
          bottom: BorderSide(color: kSmartBorderSubtle, width: 0.8),
        ),
      ),
      body: bodyContent,
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kSmartPrimary,
        foregroundColor: Colors.white,
        onPressed: () {
          AppHaptics.tap();
          _openAddEntrySheet(context);
        },
        icon: const Icon(Icons.add_rounded),
        label: Text(
          'Add Log',
          style: GoogleFonts.josefinSans(fontWeight: FontWeight.w700),
        ),
      ),
    );
  }

  Widget _buildKpiMetric(String label, String value, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: GoogleFonts.josefinSans(
            fontSize: 11,
            fontWeight: FontWeight.w500,
            color: kTextSecondary,
          ),
        ),
        const SizedBox(height: 3),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: GoogleFonts.josefinSans(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMiniTag(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: GoogleFonts.josefinSans(
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
    );
  }

  static void _openAddEntrySheet(
    BuildContext context, {
    YieldExpenseEntry? existing,
  }) {
    final state = AppState.instance;
    final isEdit = existing != null;

    final orchards = state.orchards.isNotEmpty
        ? state.orchards
        : const ['Full Orchard', 'Sector A', 'Sector B'];
    var selectedType = existing?.type ?? YieldExpenseType.expense;
    var selectedCategory = existing?.category ?? _expenseCategories.first;
    var selectedSector = existing?.sector ?? orchards.first;
    var selectedDateTime = existing?.date ?? DateTime.now();

    final titleController = TextEditingController(text: existing?.title ?? '');
    final amountController = TextEditingController(
      text: existing != null ? existing.amountInr.round().toString() : '',
    );
    final kgController = TextEditingController(
      text: (existing != null && existing.quantityKg > 0)
          ? existing.quantityKg.round().toString()
          : '',
    );
    final rateController = TextEditingController(
      text: (existing != null && existing.ratePerKg > 0)
          ? existing.ratePerKg.round().toString()
          : '',
    );
    final partyController = TextEditingController(text: existing?.partyName ?? '');
    final noteController = TextEditingController(text: existing?.note ?? '');

    void syncTotalFromRate() {
      final kg = double.tryParse(kgController.text.trim()) ?? 0;
      final rate = double.tryParse(rateController.text.trim()) ?? 0;
      if (kg > 0 && rate > 0) {
        amountController.text = (kg * rate).round().toString();
      }
    }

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
            final categories = selectedType == YieldExpenseType.expense
                ? _expenseCategories
                : _yieldCategories;
            if (!categories.contains(selectedCategory)) {
              selectedCategory = categories.first;
            }
            if (!orchards.contains(selectedSector)) {
              selectedSector = orchards.first;
            }

            return ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(ctx).size.height * 0.72,
              ),
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  18,
                  12,
                  18,
                  MediaQuery.of(ctx).viewInsets.bottom + 18,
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
                        margin: const EdgeInsets.only(bottom: 14),
                        decoration: BoxDecoration(
                          color: kSmartBorderSubtle,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                    Text(
                      isEdit ? S.t('edit_log') : S.t('new_log'),
                      style: GoogleFonts.josefinSans(
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Type Switcher
                    Row(
                      children: [
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              AppHaptics.select();
                              setModalState(() {
                                selectedType = YieldExpenseType.expense;
                                selectedCategory = _expenseCategories.first;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selectedType == YieldExpenseType.expense
                                    ? kSmartDanger
                                    : kSmartSurface2,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: kSmartBorderSubtle),
                              ),
                              child: Center(
                                child: Text(
                                  S.t('expense'),
                                  style: GoogleFonts.josefinSans(
                                    fontWeight: FontWeight.w700,
                                    color: selectedType == YieldExpenseType.expense
                                        ? Colors.white
                                        : kTextPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: GestureDetector(
                            onTap: () {
                              AppHaptics.select();
                              setModalState(() {
                                selectedType = YieldExpenseType.harvest;
                                selectedCategory = _yieldCategories.first;
                              });
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: selectedType == YieldExpenseType.harvest
                                    ? kSmartSuccess
                                    : kSmartSurface2,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: kSmartBorderSubtle),
                              ),
                              child: Center(
                                child: Text(
                                  S.t('yield_harvest'),
                                  style: GoogleFonts.josefinSans(
                                    fontWeight: FontWeight.w700,
                                    color: selectedType == YieldExpenseType.harvest
                                        ? Colors.white
                                        : kTextPrimary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Title
                    TextField(
                      controller: titleController,
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: selectedType == YieldExpenseType.expense
                            ? S.pick('Expense Title (e.g. NPK Fertigation)', 'खर्चाचे नाव (उदा. NPK खत)')
                            : S.pick('Harvest Title (e.g. Bhagwa Pick #2)', 'काढणीचे नाव (उदा. भगवा तोडा #२)'),
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12.5),
                        filled: true,
                        fillColor: kSmartSurface2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: kSmartBorderSubtle),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Yield Kg + Rate/kg (auto-calculates Total) or Amount
                    if (selectedType == YieldExpenseType.harvest) ...[
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: kgController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (_) => syncTotalFromRate(),
                              style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 14),
                              decoration: InputDecoration(
                                labelText: S.pick('Yield (kg)', 'उत्पन्न (किलो)'),
                                labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12.5),
                                filled: true,
                                fillColor: kSmartSurface2,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: kSmartBorderSubtle),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: TextField(
                              controller: rateController,
                              keyboardType: const TextInputType.numberWithOptions(decimal: true),
                              onChanged: (_) => syncTotalFromRate(),
                              style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 14),
                              decoration: InputDecoration(
                                labelText: S.pick('Rate (₹/kg)', 'दर (₹/किलो)'),
                                labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12.5),
                                filled: true,
                                fillColor: kSmartSurface2,
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide(color: kSmartBorderSubtle),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                    ],

                    TextField(
                      controller: amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: selectedType == YieldExpenseType.expense
                            ? S.pick('Amount (₹)', 'रक्कम (₹)')
                            : S.pick('Total Revenue (₹)', 'एकूण उत्पन्न (₹)'),
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12.5),
                        filled: true,
                        fillColor: kSmartSurface2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: kSmartBorderSubtle),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Date & Time Pickers
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () async {
                              AppHaptics.tap();
                              final picked = await showDatePicker(
                                context: ctx,
                                initialDate: selectedDateTime,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2035),
                              );
                              if (picked != null) {
                                AppHaptics.select();
                                setModalState(() {
                                  selectedDateTime = DateTime(
                                    picked.year,
                                    picked.month,
                                    picked.day,
                                    selectedDateTime.hour,
                                    selectedDateTime.minute,
                                  );
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                              decoration: BoxDecoration(
                                color: kSmartSurface2,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: kSmartBorderSubtle),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.calendar_today_rounded, size: 15, color: kPrimary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _formatDate(selectedDateTime),
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: kTextPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(12),
                            onTap: () async {
                              AppHaptics.tap();
                              final picked = await showTimePicker(
                                context: ctx,
                                initialTime: TimeOfDay.fromDateTime(selectedDateTime),
                              );
                              if (picked != null) {
                                AppHaptics.select();
                                setModalState(() {
                                  selectedDateTime = DateTime(
                                    selectedDateTime.year,
                                    selectedDateTime.month,
                                    selectedDateTime.day,
                                    picked.hour,
                                    picked.minute,
                                  );
                                });
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
                              decoration: BoxDecoration(
                                color: kSmartSurface2,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: kSmartBorderSubtle),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.access_time_rounded, size: 15, color: kPrimary),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      _formatTime(selectedDateTime),
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 12.5,
                                        fontWeight: FontWeight.w600,
                                        color: kTextPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    Text(
                      S.t('category'),
                      style: GoogleFonts.josefinSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final cat in categories)
                          ChoiceChip(
                            label: Text(
                              S.data(cat),
                              style: GoogleFonts.josefinSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: selectedCategory == cat ? Colors.white : kTextPrimary,
                              ),
                            ),
                            selected: selectedCategory == cat,
                            selectedColor: kSmartPrimary,
                            backgroundColor: kSmartSurface2,
                            onSelected: (_) {
                              AppHaptics.select();
                              setModalState(() => selectedCategory = cat);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Text(
                      S.t('orchard_plot'),
                      style: GoogleFonts.josefinSans(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: kTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: [
                        for (final sec in orchards)
                          ChoiceChip(
                            visualDensity: VisualDensity.compact,
                            label: Text(
                              S.data(sec),
                              style: GoogleFonts.josefinSans(
                                fontSize: 11.5,
                                fontWeight: FontWeight.w600,
                                color: selectedSector == sec ? Colors.white : kTextPrimary,
                              ),
                            ),
                            selected: selectedSector == sec,
                            selectedColor: kSmartSecondary,
                            backgroundColor: kSmartSurface2,
                            onSelected: (_) {
                              AppHaptics.select();
                              setModalState(() => selectedSector = sec);
                            },
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    TextField(
                      controller: partyController,
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        labelText: selectedType == YieldExpenseType.expense
                            ? S.pick('Vendor / Shop (optional)', 'विक्रेता / दुकान (ऐच्छिक)')
                            : S.pick('Buyer / Mandi (optional)', 'खरेदीदार / बाजार (ऐच्छिक)'),
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12),
                        filled: true,
                        fillColor: kSmartSurface2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: kSmartBorderSubtle),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),

                    TextField(
                      controller: noteController,
                      maxLines: 1,
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13),
                      decoration: InputDecoration(
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                        labelText: S.t('notes_optional'),
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 12),
                        filled: true,
                        fillColor: kSmartSurface2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: kSmartBorderSubtle),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    SizedBox(
                      width: double.infinity,
                      child: SkeuoButton(
                        onPressed: () async {
                          final title = titleController.text.trim();
                          final amount = double.tryParse(amountController.text.trim()) ?? 0.0;
                          final kg = double.tryParse(kgController.text.trim()) ?? 0.0;
                          if (title.isEmpty || amount <= 0) {
                            AppHaptics.vibrate();
                            return;
                          }
                          AppHaptics.heavy();
                          if (isEdit) {
                            await state.updateYieldExpenseEntry(
                              id: existing.id,
                              type: selectedType,
                              title: title,
                              category: selectedCategory,
                              amountInr: amount,
                              quantityKg: selectedType == YieldExpenseType.harvest ? kg : 0.0,
                              sector: selectedSector,
                              partyName: partyController.text.trim(),
                              note: noteController.text.trim(),
                              date: selectedDateTime,
                            );
                          } else {
                            await state.addYieldExpenseEntry(
                              type: selectedType,
                              title: title,
                              category: selectedCategory,
                              amountInr: amount,
                              quantityKg: selectedType == YieldExpenseType.harvest ? kg : 0.0,
                              sector: selectedSector,
                              partyName: partyController.text.trim(),
                              note: noteController.text.trim(),
                              date: selectedDateTime,
                            );
                          }
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        color: kSmartPrimary,
                        borderRadius: 14,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        child: Center(
                          child: Text(
                            isEdit ? S.t('update_log') : S.t('save_log'),
                            style: GoogleFonts.josefinSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ),
            );
          },
        );
      },
    );
  }
}
