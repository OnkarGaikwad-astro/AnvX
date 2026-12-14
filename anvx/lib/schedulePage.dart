import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  final AppState _state = AppState.instance;
  DateTime _selectedDate = DateTime.now();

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

  String _formatDateLabel(DateTime d) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    final todayKey = AppState.dateKey(DateTime.now());
    final key = AppState.dateKey(d);
    if (key == todayKey) return "Today • ${d.day} ${months[d.month - 1]}";
    return "${AppState.weekDays[d.weekday - 1]}, ${d.day} ${months[d.month - 1]} ${d.year}";
  }

  Future<void> _pickCalendarDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2032),
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: ColorScheme.light(
              primary: kSmartPrimary,
              onPrimary: Colors.white,
              surface: kSmartSurface,
              onSurface: kTextPrimary,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _selectedDate = picked);
    }
  }

  void _showAddSheet() {
    final titleController = TextEditingController();
    final descController = TextEditingController();
    DateTime taskDate = _selectedDate;
    TimeOfDay taskTime = const TimeOfDay(hour: 8, minute: 0);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSurface,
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
                top: 22,
                bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    S.pick("Schedule Farm Task", "शेत काम वेळापत्रक"),
                    style: GoogleFonts.josefinSans(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextField(
                    controller: titleController,
                    style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      hintText: S.pick("Task Name (e.g. Zinc Spray)", "कामाचे नाव (उदा. झिंक फवारणी)"),
                      hintStyle: GoogleFonts.josefinSans(color: kTextHint),
                      filled: true,
                      fillColor: kSmartSurface2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: kSmartBorderSubtle),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: descController,
                    style: GoogleFonts.josefinSans(color: kTextPrimary, fontWeight: FontWeight.w500),
                    decoration: InputDecoration(
                      hintText: S.pick("Notes / Block (optional)", "टीप / प्लॉट (ऐच्छिक)"),
                      hintStyle: GoogleFonts.josefinSans(color: kTextHint),
                      filled: true,
                      fillColor: kSmartSurface2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: kSmartBorderSubtle),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: SkeuoCard(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          borderRadius: 12,
                          color: kSmartSurface2,
                          onTap: () async {
                            final d = await showDatePicker(
                              context: ctx,
                              initialDate: taskDate,
                              firstDate: DateTime(2024),
                              lastDate: DateTime(2032),
                            );
                            if (d != null) setModalState(() => taskDate = d);
                          },
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today_rounded, size: 16, color: kPrimary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  "${taskDate.day}/${taskDate.month}/${taskDate.year}",
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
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
                        child: SkeuoCard(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
                          borderRadius: 12,
                          color: kSmartSurface2,
                          onTap: () async {
                            final t = await showTimePicker(
                              context: ctx,
                              initialTime: taskTime,
                            );
                            if (t != null) setModalState(() => taskTime = t);
                          },
                          child: Row(
                            children: [
                              Icon(Icons.access_time_rounded, size: 16, color: kPrimary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  taskTime.format(ctx),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w600,
                                    color: kTextPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    width: double.infinity,
                    child: SkeuoButton(
                      onPressed: () async {
                        if (titleController.text.trim().isNotEmpty) {
                          final key = AppState.dateKey(taskDate);
                          await _state.addTask(
                            key,
                            titleController.text,
                            taskTime.format(ctx),
                            descController.text.trim().isNotEmpty
                                ? descController.text
                                : "${_state.cropVariety} • ${_state.locationName}",
                          );
                          if (mounted) setState(() => _selectedDate = taskDate);
                          if (ctx.mounted) Navigator.pop(ctx);
                        }
                      },
                      color: kPrimary,
                      child: Center(
                        child: Text(
                          S.pick("Save Task", "काम जतन करा"),
                          style: GoogleFonts.josefinSans(fontSize: 15, fontWeight: FontWeight.w600, color: Colors.white),
                        ),
                      ),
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

  @override
  Widget build(BuildContext context) {
    final activeKey = AppState.dateKey(_selectedDate);
    final activeLabel = _formatDateLabel(_selectedDate);
    final dayTasks = _state.schedules[activeKey] ?? [];
    final completedCount = dayTasks.where((t) => t['done'] == true).length;
    final totalCount = dayTasks.length;
    final progress = totalCount > 0 ? (completedCount / totalCount) : 0.0;

    final canPop = Navigator.canPop(context);

    return Scaffold(
      backgroundColor: kBackground,
      appBar: canPop
          ? AppBar(
              backgroundColor: kSmartSurface.withValues(alpha: 0.9),
              elevation: 0,
              scrolledUnderElevation: 0,
              shape: Border(
                bottom: BorderSide(color: kSmartBorderSubtle, width: 0.8),
              ),
              leading: IconButton(
                icon: Icon(Icons.arrow_back_ios_new_rounded, size: 19, color: kTextPrimary),
                onPressed: () {
                  AppHaptics.tap();
                  Navigator.pop(context);
                },
              ),
              title: Text(
                S.t('farm_schedule'),
                style: GoogleFonts.josefinSans(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: kTextPrimary,
                ),
              ),
              centerTitle: true,
            )
          : null,
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          AppHaptics.tap();
          _showAddSheet();
        },
        backgroundColor: kPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        child: const Icon(Icons.add_rounded, size: 26),
      ),
      body: GlassBackdrop(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: kSmartPrimary,
            backgroundColor: kSmartSurface,
            onRefresh: () => _state.refreshAll(),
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
                            S.t('farm_schedule'),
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
                            activeLabel,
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
                    const SizedBox(width: 8),
                    SkeuoCard(
                      padding: const EdgeInsets.all(9),
                      borderRadius: 12,
                      onTap: _pickCalendarDate,
                      child: Icon(Icons.calendar_month_rounded, color: kPrimary, size: 20),
                    ),
                  ],
                ),

                const SizedBox(height: 14),

                // Interactive Month Calendar with Date Task Indicators
                _buildMonthCalendarCard(activeKey),

                const SizedBox(height: 16),

                // Progress Card
                SkeuoCard(
                  padding: const EdgeInsets.all(14),
                  borderRadius: 16,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              S.pick("Day Progress", "दिवसाची प्रगती"),
                              style: GoogleFonts.josefinSans(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: kTextPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            "$completedCount of $totalCount done",
                            style: GoogleFonts.josefinSans(
                              fontSize: 12,
                              color: kPrimary,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Container(
                        height: 6,
                        decoration: BoxDecoration(
                          color: kSmartSurface2,
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.transparent,
                            valueColor: AlwaysStoppedAnimation<Color>(kPrimary),
                            minHeight: 6,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 16),

                // Task List
                if (dayTasks.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Center(
                      child: Text(
                        S.pick("No tasks scheduled for this date", "या तारखेसाठी कोणतेही काम नाही"),
                        style: GoogleFonts.josefinSans(
                          color: kTextSecondary,
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  )
                else
                  ListView.separated(
                    itemCount: dayTasks.length,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    separatorBuilder: (context, index) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final task = dayTasks[index];
                      final isDone = task['done'] as bool;

                      return Dismissible(
                        key: ValueKey("${activeKey}_${index}_${task['title']}"),
                        direction: DismissDirection.endToStart,
                        onDismissed: (_) => _state.deleteTask(activeKey, index),
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          decoration: BoxDecoration(
                            color: kSmartDangerSoft,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Icon(Icons.delete_outline_rounded, color: kSmartDanger),
                        ),
                        child: SkeuoCard(
                          padding: const EdgeInsets.all(16),
                          borderRadius: 16,
                          color: isDone ? kSmartSurface2.withValues(alpha: 0.65) : null,
                          onTap: () {
                            AppHaptics.select();
                            _state.toggleTask(activeKey, index);
                          },
                          child: Row(
                          children: [
                            // SmartSpend Checkbox
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDone ? kSmartPrimary : kSmartSurface2,
                                border: Border.all(
                                  color: isDone ? kSmartPrimary : kSmartBorderSubtle,
                                  width: 1.5,
                                ),
                              ),
                              child: isDone
                                  ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                                  : null,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task['title'] as String,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 13.5,
                                      fontWeight: FontWeight.w600,
                                      color: isDone ? kTextHint : kTextPrimary,
                                      decoration: isDone ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    task['desc'] as String,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w400,
                                      color: isDone ? kTextHint : kTextSecondary,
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
                                  color: isDone ? kSmartBorderSubtle : kSmartAccent.withValues(alpha: 0.45),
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

  Widget _buildMonthCalendarCard(String activeKey) {
    const months = [
      'January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December',
    ];
    final year = _selectedDate.year;
    final month = _selectedDate.month;
    final firstDay = DateTime(year, month, 1);
    final daysInMonth = DateTime(year, month + 1, 0).day;
    final leadingEmpty = firstDay.weekday - 1; // Mon = 0 .. Sun = 6
    final todayKey = AppState.dateKey(DateTime.now());

    final cells = <DateTime?>[
      ...List<DateTime?>.filled(leadingEmpty, null),
      ...List<DateTime?>.generate(daysInMonth, (i) => DateTime(year, month, i + 1)),
    ];
    while (cells.length % 7 != 0) {
      cells.add(null);
    }

    return SkeuoCard(
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
      borderRadius: 18,
      child: Column(
        children: [
          Row(
            children: [
              Text(
                "${months[month - 1]} $year",
                style: GoogleFonts.josefinSans(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
              const Spacer(),
              InkWell(
                onTap: () {
                  AppHaptics.select();
                  setState(() {
                    _selectedDate = DateTime(year, month - 1, 1);
                  });
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.chevron_left_rounded, size: 20, color: kPrimary),
                ),
              ),
              const SizedBox(width: 4),
              InkWell(
                onTap: () {
                  AppHaptics.select();
                  setState(() {
                    _selectedDate = DateTime(year, month + 1, 1);
                  });
                },
                borderRadius: BorderRadius.circular(8),
                child: Padding(
                  padding: const EdgeInsets.all(4),
                  child: Icon(Icons.chevron_right_rounded, size: 20, color: kPrimary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: AppState.weekDays
                .map(
                  (d) => Expanded(
                    child: Center(
                      child: Text(
                        d.substring(0, 1),
                        style: GoogleFonts.josefinSans(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: kTextSecondary,
                        ),
                      ),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: cells.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisSpacing: 4,
              crossAxisSpacing: 4,
              childAspectRatio: 1.05,
            ),
            itemBuilder: (context, idx) {
              final d = cells[idx];
              if (d == null) return const SizedBox.shrink();
              final key = AppState.dateKey(d);
              final isSelected = key == activeKey;
              final isToday = key == todayKey;
              final hasTasks = (_state.schedules[key] ?? []).isNotEmpty;

              return GestureDetector(
                onTap: () {
                  AppHaptics.select();
                  setState(() => _selectedDate = d);
                },
                child: Container(
                  decoration: BoxDecoration(
                    color: isSelected ? kSmartPrimary : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                    border: isToday && !isSelected
                        ? Border.all(color: kSmartPrimary, width: 1.2)
                        : null,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "${d.day}",
                        style: GoogleFonts.josefinSans(
                          fontSize: 12.5,
                          fontWeight: isSelected || isToday ? FontWeight.w700 : FontWeight.w500,
                          color: isSelected ? Colors.white : kTextPrimary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        width: 4,
                        height: 4,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: hasTasks
                              ? (isSelected ? Colors.white : kSmartPrimary)
                              : Colors.transparent,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
