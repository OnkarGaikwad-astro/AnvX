import 'package:agrox/tools/colorTheme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  int _selectedDayIndex = 0;
  final List<String> _days = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

  late Map<String, List<Map<String, dynamic>>> _schedules;

  @override
  void initState() {
    super.initState();
    _schedules = {
      "Mon": [
        {
          "time": "07:30 AM",
          "title": "Weedicide Spray",
          "desc": "Bhagwa Sector 1 • Inter-row weeds",
          "done": true,
        },
        {
          "time": "01:00 PM",
          "title": "Fungicide Spray",
          "desc": "Bordeaux mixture 0.5%",
          "done": false,
        },
        {
          "time": "04:30 PM",
          "title": "Watering Plants",
          "desc": "Drip line 4 • 60 mins",
          "done": false,
        },
        {
          "time": "07:30 PM",
          "title": "NPK 19:19:19 Fertilizer",
          "desc": "Fertigation tank 2 mix",
          "done": false,
        },
      ],
      "Tue": [
        {
          "time": "06:30 AM",
          "title": "Weedicide Spray",
          "desc": "Peripheral bunds",
          "done": false,
        },
        {
          "time": "12:00 PM",
          "title": "Fungicide Spray",
          "desc": "Difenoconazole 25% EC",
          "done": false,
        },
        {
          "time": "03:30 PM",
          "title": "Watering Plants",
          "desc": "Sector 4 young block",
          "done": false,
        },
      ],
      "Wed": [
        {
          "time": "07:00 AM",
          "title": "Fruit Bagging",
          "desc": "Bag mature fruits",
          "done": false,
        },
        {
          "time": "05:00 PM",
          "title": "Evening Drip",
          "desc": "Moisture balancing",
          "done": false,
        },
      ],
      "Thu": [
        {
          "time": "08:00 AM",
          "title": "Neem Oil Spray",
          "desc": "1500 PPM organic bio-spray",
          "done": false,
        },
      ],
      "Fri": [
        {
          "time": "07:00 AM",
          "title": "Canopy Pruning",
          "desc": "Thin water sprouts",
          "done": false,
        },
      ],
      "Sat": [
        {
          "time": "09:00 AM",
          "title": "Sensor Calibration",
          "desc": "Check soil moisture probes",
          "done": false,
        },
      ],
      "Sun": [
        {
          "time": "08:00 AM",
          "title": "Weekly Health Walk",
          "desc": "Pomegranate orchard inspection",
          "done": false,
        },
      ],
    };
  }

  void _showAddSheet() {
    final titleController = TextEditingController();
    final timeController = TextEditingController(text: "08:00 AM");

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: kSurface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 22,
            bottom: MediaQuery.of(context).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Add Farm Task",
                style: GoogleFonts.josefinSans(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: kTextPrimary,
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: titleController,
                style: GoogleFonts.josefinSans(color: kTextPrimary),
                decoration: InputDecoration(
                  hintText: "Task Name (e.g. Zinc Spray)",
                  hintStyle: GoogleFonts.josefinSans(color: kTextHint),
                  filled: true,
                  fillColor: kSurfaceSunken,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: timeController,
                style: GoogleFonts.josefinSans(color: kTextPrimary),
                decoration: InputDecoration(
                  hintText: "Time (e.g. 08:30 AM)",
                  hintStyle: GoogleFonts.josefinSans(color: kTextHint),
                  filled: true,
                  fillColor: kSurfaceSunken,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: SkeuoButton(
                  onPressed: () {
                    if (titleController.text.trim().isNotEmpty) {
                      final currentDay = _days[_selectedDayIndex];
                      setState(() {
                        _schedules[currentDay]?.add({
                          "time": timeController.text.trim(),
                          "title": titleController.text.trim(),
                          "desc": "Farmer added task",
                          "done": false,
                        });
                      });
                      Navigator.pop(context);
                    }
                  },
                  color: kPrimary,
                  child: Center(
                    child: Text(
                      "Save Task",
                      style: GoogleFonts.josefinSans(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final activeDay = _days[_selectedDayIndex];
    final dayTasks = _schedules[activeDay] ?? [];
    final completedCount = dayTasks.where((t) => t['done'] == true).length;
    final totalCount = dayTasks.length;
    final progress = totalCount > 0 ? (completedCount / totalCount) : 0.0;

    return Scaffold(
      backgroundColor: kBackground,
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 74),
        child: Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: kPrimary.withValues(alpha: 0.35),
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
          child: FloatingActionButton(
            onPressed: _showAddSheet,
            backgroundColor: kPrimary,
            foregroundColor: Colors.white,
            elevation: 0,
            mini: true,
            child: const Icon(Icons.add_rounded, size: 24),
          ),
        ),
      ),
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
                          "Farm Schedule",
                          style: GoogleFonts.josefinSans(
                            fontSize: 25,
                            fontWeight: FontWeight.w700,
                            color: kTextPrimary,
                            letterSpacing: -0.5,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          "Pomegranate Orchard • Bhagwa Block",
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

                const SizedBox(height: 16),

                // Days Row (Tactile Calendar Tiles)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: List.generate(_days.length, (index) {
                      final day = _days[index];
                      final isSelected = _selectedDayIndex == index;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedDayIndex = index),
                        child: Container(
                          margin: const EdgeInsets.only(right: 10),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 11),
                          decoration: BoxDecoration(
                            color: isSelected ? kSmartPrimary : kSurface,
                            borderRadius: BorderRadius.circular(18),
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
                                      color: Colors.white.withValues(alpha: 0.95),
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
                          child: Column(
                            children: [
                              Text(
                                day,
                                style: GoogleFonts.josefinSans(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? Colors.white : kTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                "${index + 16}",
                                style: GoogleFonts.josefinSans(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: isSelected ? Colors.white : kTextPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ),
                ),

                const SizedBox(height: 16),

                // Progress Card with Sunken Track
                SkeuoCard(
                  padding: const EdgeInsets.all(18),
                  borderRadius: 20,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "$activeDay Progress",
                            style: GoogleFonts.josefinSans(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: kTextPrimary,
                            ),
                          ),
                          Text(
                            "$completedCount of $totalCount Done",
                            style: GoogleFonts.josefinSans(
                              fontSize: 13,
                              color: kPrimary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      // Sunken recessed groove for progress
                      Container(
                        height: 8,
                        decoration: BoxDecoration(
                          color: kSurfaceSunken,
                          borderRadius: BorderRadius.circular(4),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.1),
                              offset: const Offset(1, 1),
                              blurRadius: 2,
                            ),
                            const BoxShadow(
                              color: Colors.white,
                              offset: Offset(-1, -1),
                              blurRadius: 1,
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: progress,
                            backgroundColor: Colors.transparent,
                            valueColor: const AlwaysStoppedAnimation<Color>(kPrimary),
                            minHeight: 8,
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
                        "No tasks scheduled for $activeDay",
                        style: GoogleFonts.josefinSans(
                          color: kTextSecondary,
                          fontWeight: FontWeight.w600,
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

                      return SkeuoCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: 18,
                        color: isDone ? const Color(0xFFF0F3ED) : null,
                        onTap: () {
                          setState(() => task['done'] = !isDone);
                        },
                        child: Row(
                          children: [
                            // Tactile Checkbox
                            Container(
                              width: 24,
                              height: 24,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: isDone ? kSmartPrimary : kSurfaceSunken,
                                border: Border.all(
                                  color: isDone ? kSmartPrimary : kSmartBorderSubtle,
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
                                          color: Colors.black.withValues(alpha: 0.08),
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
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    task['title'] as String,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                      color: isDone ? kTextHint : kTextPrimary,
                                      decoration: isDone ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    task['desc'] as String,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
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
