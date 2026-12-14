import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class NotesPage extends StatefulWidget {
  const NotesPage({super.key});

  @override
  State<NotesPage> createState() => _NotesPageState();
}

class _NotesPageState extends State<NotesPage> {
  final AppState _state = AppState.instance;
  final TextEditingController _searchCtrl = TextEditingController();
  String _selectedFilter = 'All';

  static const List<String> _filters = [
    'All',
    'Important',
    'General',
    'Spray',
    'Irrigation',
    'Market',
  ];

  static const List<String> _categories = [
    'General',
    'Spray',
    'Irrigation',
    'Market',
  ];

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChanged);
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    _searchCtrl.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  void _openNoteEditor({OrchardNote? existing}) {
    final textCtrl = TextEditingController(text: existing?.text ?? '');
    String selectedCategory = existing?.category ?? 'General';
    bool isPinned = existing?.isPinned ?? true;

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
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    existing == null ? "New Orchard Note" : "Edit Note",
                    style: GoogleFonts.josefinSans(
                      fontSize: 18,
                      fontWeight: FontWeight.w600,
                      color: kTextPrimary,
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: textCtrl,
                    maxLines: 4,
                    autofocus: existing == null,
                    style: GoogleFonts.josefinSans(
                      color: kTextPrimary,
                      fontSize: 13.5,
                      fontWeight: FontWeight.w400,
                    ),
                    decoration: InputDecoration(
                      hintText: S.pick("Write spray dosage, buyer rate, or orchard note...", "फवारणी प्रमाण, बाजारभाव किंवा बागेची नोंद लिहा..."),
                      hintStyle: GoogleFonts.josefinSans(color: kTextHint, fontSize: 13),
                      filled: true,
                      fillColor: kSmartSurface2,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                        borderSide: BorderSide(color: kSmartBorderSubtle),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Category",
                    style: GoogleFonts.josefinSans(
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                      color: kTextSecondary,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _categories.map((cat) {
                      final active = cat == selectedCategory;
                      return GestureDetector(
                        onTap: () {
                          AppHaptics.select();
                          setModalState(() => selectedCategory = cat);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
                          decoration: BoxDecoration(
                            color: active ? kSmartPrimary : kSmartSurface2,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: active ? kSmartPrimary : kSmartBorderSubtle,
                            ),
                          ),
                          child: Text(
                            cat,
                            style: GoogleFonts.josefinSans(
                              fontSize: 11.5,
                              fontWeight: active ? FontWeight.w600 : FontWeight.w400,
                              color: active ? Colors.white : kTextPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Checkbox(
                        value: isPinned,
                        activeColor: kSmartPrimary,
                        onChanged: (v) {
                          AppHaptics.select();
                          setModalState(() => isPinned = v ?? true);
                        },
                      ),
                      Text(
                        "Pin as Important",
                        style: GoogleFonts.josefinSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          color: kTextPrimary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: SkeuoButton(
                      onPressed: () async {
                        if (textCtrl.text.trim().isEmpty) return;
                        if (existing == null) {
                          await _state.addNote(
                            textCtrl.text,
                            isPinned: isPinned,
                            category: selectedCategory,
                          );
                        } else {
                          await _state.updateNote(
                            existing.id,
                            textCtrl.text,
                            isPinned: isPinned,
                            category: selectedCategory,
                          );
                        }
                        if (ctx.mounted) Navigator.pop(ctx);
                      },
                      color: kSmartPrimary,
                      borderRadius: 12,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      child: Center(
                        child: Text(
                          existing == null ? "Save Note" : "Update Note",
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
            );
          },
        );
      },
    );
  }

  String _formatNoteTime(DateTime dt) {
    final now = DateTime.now();
    final sameDay = dt.year == now.year && dt.month == now.month && dt.day == now.day;
    if (sameDay) {
      final h = dt.hour % 12 == 0 ? 12 : dt.hour % 12;
      final m = dt.minute.toString().padLeft(2, '0');
      final ampm = dt.hour >= 12 ? 'PM' : 'AM';
      return 'Today, $h:$m $ampm';
    }
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${dt.day} ${months[dt.month - 1]}';
  }

  @override
  Widget build(BuildContext context) {
    final q = _searchCtrl.text.trim().toLowerCase();
    final filtered = _state.notes.where((n) {
      final matchesSearch = q.isEmpty ||
          n.text.toLowerCase().contains(q) ||
          n.category.toLowerCase().contains(q);
      if (!matchesSearch) return false;
      if (_selectedFilter == 'All') return true;
      if (_selectedFilter == 'Important') return n.isPinned;
      return n.category == _selectedFilter;
    }).toList();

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
          S.t('orchard_notes'),
          style: GoogleFonts.josefinSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: kTextPrimary,
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          AppHaptics.tap();
          _openNoteEditor();
        },
        backgroundColor: kSmartPrimary,
        foregroundColor: Colors.white,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: const Icon(Icons.add_rounded, size: 26),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _searchCtrl,
              onChanged: (_) => setState(() {}),
              style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 13),
              decoration: InputDecoration(
                hintText: S.pick("Search notes...", "नोंदी शोधा..."),
                hintStyle: GoogleFonts.josefinSans(color: kTextHint, fontSize: 13),
                prefixIcon: Icon(Icons.search_rounded, size: 19, color: kTextSecondary),
                filled: true,
                fillColor: kSmartSurface,
                contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: kSmartBorderSubtle),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: kSmartBorderSubtle),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              child: Row(
                children: _filters.map((f) {
                  final selected = f == _selectedFilter;
                  return GestureDetector(
                    onTap: () {
                      AppHaptics.select();
                      setState(() => _selectedFilter = f);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(right: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: selected ? kSmartPrimary : kSmartSurface,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? kSmartPrimary : kSmartBorderSubtle,
                        ),
                      ),
                      child: Text(
                        f,
                        style: GoogleFonts.josefinSans(
                          fontSize: 11.5,
                          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                          color: selected ? Colors.white : kTextSecondary,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            Expanded(
              child: filtered.isEmpty
                  ? Center(
                      child: Text(
                        S.pick("No notes match your filter.", "कोणतीही नोंद सापडली नाही."),
                        style: GoogleFonts.josefinSans(
                          fontSize: 13,
                          fontWeight: FontWeight.w400,
                          color: kTextSecondary,
                        ),
                      ),
                    )
                  : ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      itemCount: filtered.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final note = filtered[index];
                        return Dismissible(
                          key: ValueKey(note.id),
                          direction: DismissDirection.endToStart,
                          onDismissed: (_) {
                            AppHaptics.medium();
                            _state.deleteNote(note.id);
                          },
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
                            padding: const EdgeInsets.all(14),
                            borderRadius: 16,
                            onTap: () => _openNoteEditor(existing: note),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    GestureDetector(
                                      onTap: () {
                                        AppHaptics.select();
                                        _state.toggleNotePin(note.id);
                                      },
                                      child: Icon(
                                        note.isPinned ? Icons.star_rounded : Icons.star_outline_rounded,
                                        size: 18,
                                        color: note.isPinned ? const Color(0xFFD97706) : kTextHint,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                                      decoration: BoxDecoration(
                                        color: kSmartPrimarySoft,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        note.category,
                                        style: GoogleFonts.josefinSans(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w600,
                                          color: kSmartPrimary,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      _formatNoteTime(note.createdAt),
                                      style: GoogleFonts.josefinSans(
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w400,
                                        color: kTextSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  note.text,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w400,
                                    color: kTextPrimary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}
