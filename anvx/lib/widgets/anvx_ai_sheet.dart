import 'dart:convert';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/app_secrets.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;

/// Neural Circuit Brain AI icon matching SmartSpend-flutter's custom asset.
class BrainIcon extends StatelessWidget {
  final double size;
  final Color color;

  const BrainIcon({
    super.key,
    this.size = 20,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final pixelRatio = MediaQuery.maybeOf(context)?.devicePixelRatio ?? 3.0;
    final targetPixels = (size * pixelRatio).round().clamp(32, 256);

    return Image.asset(
      'assets/icons/ai_brain.png',
      width: size,
      height: size,
      cacheWidth: targetPixels,
      cacheHeight: targetPixels,
      color: color,
      colorBlendMode: BlendMode.srcIn,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) => Icon(
        Icons.psychology_rounded,
        size: size,
        color: color,
      ),
    );
  }
}

class AnvXAIAssistantSheet extends StatefulWidget {
  const AnvXAIAssistantSheet({super.key});

  @override
  State<AnvXAIAssistantSheet> createState() => _AnvXAIAssistantSheetState();
}

class _AnvXAIAssistantSheetState extends State<AnvXAIAssistantSheet> {
  static const String _geminiModel = 'gemini-2.5-flash';
  static String get _geminiApiKey => AppSecrets.geminiApiKey;

  final AppState _state = AppState.instance;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  final List<Map<String, String>> _messages = [
    {
      'role': 'ai',
      'content':
          'Hi! I am AnvX AI. I can check blight risk, mandi rates & tasks — and I can also log expenses/yield, post to the community forum, add notes/tasks, or update your settings!',
    },
  ];

  final List<String> _quickPrompts = [
    'Check today\'s blight risk',
    'Log expense 1500 for fertilizer',
    'Nearby mandi rates',
    'Enable dark mode',
    'Post spray tip to forum',
  ];

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage(String text) async {
    final clean = text.trim();
    if (clean.isEmpty || _isLoading) return;
    _textController.clear();
    setState(() {
      _messages.add({'role': 'user', 'content': clean});
      _isLoading = true;
    });
    _scrollToBottom();

    String reply = await _handleLocalCommandOrInsight(clean);
    try {
      if (_geminiApiKey.isNotEmpty) {
        final w = _state.weather;
        final topMandi = _state.mandiPrices.isNotEmpty
            ? '${_state.mandiPrices.first.commodity} at ${_state.mandiPrices.first.market}: ₹${_state.mandiPrices.first.modalPerKg}/kg'
            : 'No mandi data';
        final sysPrompt =
            'You are AnvX AI, an expert agronomist & app-control assistant for Indian orchard farmers. '
            'Farmer: ${_state.farmerName}, Orchard: ${_state.orchardName} (${_state.acreage} acres), '
            'Orchards/Plots: ${_state.orchards.join(", ")}, '
            'Primary Crop: ${_state.cropVariety}, Soil: ${_state.soilType}, Location: ${_state.locationName}. '
            'Live Weather: ${w.tempC.toStringAsFixed(1)}°C, ${w.condition}, Humidity ${w.humidity}%, Wind ${w.windKmh.toStringAsFixed(0)} km/h, Rain ${w.rainChance}%. '
            'Top Mandi Rate: $topMandi. '
            'Yield/Expenses: ${_state.totalYieldKg.round()} kg yield, ₹${_state.totalRevenueInr.round()} revenue, ₹${_state.totalExpensesInr.round()} expenses. '
            'Settings: darkMode=${_state.isDarkMode}, marathi=${_state.isMarathi}, alerts=${_state.alertsEnabled}, fahrenheit=${_state.useFahrenheit}, hectares=${_state.useHectares}, quintal=${_state.showQuintalPrice}. '
            'If the user asks you to perform an action, append one or more action blocks at the end of your reply using exact format [[ACTION:{...}]]: '
            '1) {"action":"add_expense","title":"...","amount":1500,"category":"Fertilizer|Spray & Pest|Labor|Irrigation|Other","sector":"Full Orchard"} '
            '2) {"action":"add_yield","title":"...","amount":50000,"kg":400,"category":"Grade A","sector":"Sector A"} '
            '3) {"action":"post_forum","title":"...","body":"...","category":"Pests & Disease|Mandi & Prices|General"} '
            '4) {"action":"add_task","title":"...","desc":"...","time":"08:00 AM"} '
            '5) {"action":"add_note","text":"...","pinned":true,"category":"General"} '
            '6) {"action":"add_orchard","name":"..."} '
            '7) {"action":"update_setting","key":"darkMode|marathi|alerts|fahrenheit|hectares|quintal","value":true} '
            '8) {"action":"update_profile","farmerName":"...","orchardName":"...","cropVariety":"...","acreage":5.0} '
            'Respond in ${_state.isMarathi ? "Marathi (मराठी)" : "English"}. Keep answers concise, practical, and friendly.';

        final contents = _messages.map((m) => {
              'role': m['role'] == 'ai' ? 'model' : 'user',
              'parts': [{'text': m['content'] ?? ''}],
            }).toList();

        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$_geminiModel:generateContent?key=$_geminiApiKey',
        );
        final resp = await http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'system_instruction': {
                  'parts': [{'text': sysPrompt}],
                },
                'contents': contents,
                'generationConfig': {'temperature': 0.5, 'maxOutputTokens': 700},
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List<dynamic>? ?? const [];
          if (candidates.isNotEmpty) {
            final parts = (candidates.first['content']?['parts'] as List<dynamic>?) ?? const [];
            final aiText = parts.map((p) => (p['text'] ?? '').toString()).join().trim();
            if (aiText.isNotEmpty) {
              reply = await _processActionBlocks(aiText);
            }
          }
        }
      }
    } catch (_) {
      // Fallback to local grounded insight/command
    }

    if (!mounted) return;
    setState(() {
      _messages.add({'role': 'ai', 'content': reply});
      _isLoading = false;
    });
    _scrollToBottom();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  Future<String> _processActionBlocks(String text) async {
    final regex = RegExp(r'\[\[ACTION:(\{.*?\})\]\]', dotAll: true);
    final matches = regex.allMatches(text).toList();
    for (final m in matches) {
      try {
        final map = jsonDecode(m.group(1)!) as Map<String, dynamic>;
        await _executeAiAction(map);
      } catch (_) {}
    }
    final cleaned = text.replaceAll(regex, '').trim();
    return cleaned.isEmpty ? 'Done! I updated that for you.' : cleaned;
  }

  Future<void> _executeAiAction(Map<String, dynamic> map) async {
    final action = (map['action'] ?? '').toString();
    AppHaptics.heavy();
    switch (action) {
      case 'add_expense':
        await _state.addYieldExpenseEntry(
          type: YieldExpenseType.expense,
          title: (map['title'] ?? 'Orchard Expense').toString(),
          category: (map['category'] ?? 'Other').toString(),
          amountInr: (map['amount'] as num?)?.toDouble() ?? 0.0,
          sector: (map['sector'] ?? _state.orchards.first).toString(),
          note: (map['note'] ?? 'Added by AnvX AI').toString(),
        );
        break;
      case 'add_yield':
        await _state.addYieldExpenseEntry(
          type: YieldExpenseType.harvest,
          title: (map['title'] ?? 'Harvest Yield').toString(),
          category: (map['category'] ?? 'Grade A').toString(),
          amountInr: (map['amount'] as num?)?.toDouble() ?? 0.0,
          quantityKg: (map['kg'] as num?)?.toDouble() ?? 0.0,
          sector: (map['sector'] ?? _state.orchards.first).toString(),
          note: (map['note'] ?? 'Added by AnvX AI').toString(),
        );
        break;
      case 'post_forum':
        await _state.createForumPost(
          category: (map['category'] ?? 'General').toString(),
          title: (map['title'] ?? 'Orchard Update').toString(),
          body: (map['body'] ?? '').toString(),
        );
        break;
      case 'add_task':
        await _state.addTask(
          _state.todayDayKey,
          (map['title'] ?? 'Orchard Task').toString(),
          (map['desc'] ?? 'Scheduled by AnvX AI').toString(),
          (map['time'] ?? '08:00 AM').toString(),
        );
        break;
      case 'add_note':
        await _state.addNote(
          (map['text'] ?? '').toString(),
          isPinned: map['pinned'] as bool? ?? true,
          category: (map['category'] ?? 'General').toString(),
        );
        break;
      case 'add_orchard':
        await _state.addOrchard((map['name'] ?? '').toString());
        break;
      case 'update_setting':
        final key = (map['key'] ?? '').toString();
        final val = map['value'] == true;
        if (key == 'darkMode') await _state.toggleDarkMode(val);
        if (key == 'marathi' && _state.isMarathi != val) await _state.toggleLanguage();
        if (key == 'alerts') await _state.toggleAlerts(val);
        if (key == 'fahrenheit') await _state.toggleTemperatureUnit(val);
        if (key == 'hectares') await _state.toggleAreaUnit(val);
        if (key == 'quintal') await _state.togglePriceUnit(val);
        break;
      case 'update_profile':
        await _state.updateProfile(
          farmerName: map['farmerName'] as String?,
          orchardName: map['orchardName'] as String?,
          cropVariety: map['cropVariety'] as String?,
          acreage: (map['acreage'] as num?)?.toDouble(),
        );
        break;
    }
  }

  Future<String> _handleLocalCommandOrInsight(String topic) async {
    final q = topic.toLowerCase();

    // 1. Settings commands
    if (q.contains('dark mode') || q.contains('dark theme')) {
      final enable = !q.contains('off') && !q.contains('disable') && !q.contains('light');
      await _state.toggleDarkMode(enable);
      AppHaptics.select();
      return "Updated Dark Mode: ${enable ? 'Enabled' : 'Disabled'} in Settings.";
    }
    if (q.contains('marathi') || q.contains('english')) {
      final wantMarathi = q.contains('marathi');
      if (_state.isMarathi != wantMarathi) await _state.toggleLanguage();
      AppHaptics.select();
      return "Language switched to ${wantMarathi ? 'Marathi (मराठी)' : 'English'}.";
    }
    if (q.contains('alert')) {
      final enable = !q.contains('off') && !q.contains('disable');
      await _state.toggleAlerts(enable);
      AppHaptics.select();
      return "Orchard Alerts ${enable ? 'enabled' : 'disabled'} in Settings.";
    }

    // 2. Add Orchard Plot
    if ((q.contains('add orchard') || q.contains('add plot')) && topic.length > 12) {
      final name = topic.replaceAll(RegExp(r'^(add orchard|add plot)\s*', caseSensitive: false), '').trim();
      if (name.isNotEmpty) {
        await _state.addOrchard(name);
        AppHaptics.heavy();
        return "Added '$name' to your Orchards & Plots in Settings!";
      }
    }

    // 3. Log Expense / Yield
    if (q.contains('expense') || q.contains('spent') || (q.contains('log') && !q.contains('yield'))) {
      final numMatch = RegExp(r'(\d+(?:\.\d+)?)').firstMatch(topic);
      if (numMatch != null) {
        final amount = double.tryParse(numMatch.group(1)!) ?? 0;
        if (amount > 0) {
          final cat = q.contains('fertilizer') || q.contains('npk')
              ? 'Fertilizer'
              : q.contains('spray') || q.contains('pest')
                  ? 'Spray & Pest'
                  : q.contains('labor') || q.contains('worker')
                      ? 'Labor'
                      : 'Other';
          final cleanTitle = topic
              .replaceAll(RegExp(r'\b(add|log|expense|spent|for|rs|inr|₹)\b', caseSensitive: false), '')
              .replaceAll(numMatch.group(1)!, '')
              .trim();
          final title = cleanTitle.isNotEmpty ? cleanTitle : '$cat Expense';
          await _state.addYieldExpenseEntry(
            type: YieldExpenseType.expense,
            title: title,
            category: cat,
            amountInr: amount,
            sector: _state.orchards.first,
            note: 'Logged via AnvX AI',
          );
          AppHaptics.heavy();
          return "Logged expense: '$title' (₹${amount.round()}) under $cat.";
        }
      }
    }

    // 4. Post to Community Forum
    if (q.contains('forum') || q.contains('community')) {
      final body = topic
          .replaceAll(RegExp(r'^(post|send|ask|message)\s*(to|on|in)?\s*(the)?\s*(community|forum)\s*:?\s*', caseSensitive: false), '')
          .trim();
      final msg = body.isNotEmpty ? body : 'Sharing an orchard update from ${_state.orchardName} (${_state.locationName}).';
      await _state.createForumPost(
        category: q.contains('spray') || q.contains('blight') ? 'Pests & Disease' : 'General',
        title: msg.length > 52 ? '${msg.substring(0, 52)}...' : msg,
        body: msg,
      );
      AppHaptics.heavy();
      return "Posted your message to the Community Forum!";
    }

    // 5. Add Note / Task
    if (q.startsWith('add note') || q.startsWith('note:')) {
      final txt = topic.replaceAll(RegExp(r'^(add note|note:)\s*', caseSensitive: false), '').trim();
      if (txt.isNotEmpty) {
        await _state.addNote(txt, isPinned: true);
        AppHaptics.heavy();
        return "Saved pinned orchard note: '$txt'.";
      }
    }
    if (q.startsWith('add task') || q.startsWith('schedule ')) {
      final txt = topic.replaceAll(RegExp(r'^(add task|schedule)\s*', caseSensitive: false), '').trim();
      if (txt.isNotEmpty) {
        await _state.addTask(_state.todayDayKey, txt, 'Added via AnvX AI', '08:00 AM');
        AppHaptics.heavy();
        return "Added '$txt' to today's schedule.";
      }
    }

    // 6. Standard grounded insights
    final w = _state.weather;
    if (q.contains('blight') || q.contains('disease')) {
      final risk = w.humidity >= 70 || w.rainChance >= 50 ? 'Moderate-High' : 'Low';
      return "Blight Risk ($risk) in ${_state.locationName}: Humidity is ${w.humidity}% with ${w.rainChance}% rain chance at ${w.tempC.toStringAsFixed(1)}°C. Keep canopy airy and inspect fruit clusters if humidity rises above 70%.";
    }
    if (q.contains('spray')) {
      final ok = w.windKmh <= 15 && w.rainChance < 40;
      return ok
          ? "Good spray window in ${_state.locationName}: Wind is ${w.windKmh.toStringAsFixed(0)} km/h and rain chance is ${w.rainChance}%. Ideal before 9:30 AM or after 4:30 PM."
          : "Hold spraying in ${_state.locationName}: Wind (${w.windKmh.toStringAsFixed(0)} km/h) or rain chance (${w.rainChance}%) is elevated.";
    }
    if (q.contains('mandi') || q.contains('price') || q.contains('market') || q.contains('rate')) {
      if (_state.mandiPrices.isEmpty) {
        return "No live mandi records cached yet. Pull down on the Market tab to fetch Agmarknet rates.";
      }
      final top = _state.mandiPrices.first;
      return "Top nearby rate: ${top.commodity} at ${top.market} is ₹${top.modalPerKg}/kg (₹${top.modalPricePerQtl.round()}/Qtl).";
    }
    if (q.contains('task') || q.contains('schedule') || q.contains('today')) {
      final todayKey = AppState.weekDays[DateTime.now().weekday - 1];
      final tasks = _state.schedules[todayKey] ?? const [];
      final pending = tasks.where((t) => t['done'] != true).length;
      return "Schedule ($todayKey): $pending of ${tasks.length} orchard tasks remaining today for ${_state.orchardName}.";
    }
    return "Orchard Pulse for ${_state.orchardName} (${_state.locationName}): ${w.tempC.toStringAsFixed(1)}°C • ${w.condition} • Humidity ${w.humidity}%. Try 'Log expense 1500 for fertilizer', 'Enable dark mode', or 'Post to forum ...'!";
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      margin: EdgeInsets.only(bottom: bottomInset),
      decoration: BoxDecoration(
        color: kSmartSurface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        border: Border.all(color: kSmartBorderSubtle, width: 1),
      ),
      child: Column(
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 12, 12),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kSmartPrimarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: BrainIcon(
                    color: kPrimary,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'AnvX AI Assistant',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.josefinSans(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: kTextPrimary,
                        ),
                      ),
                      Text(
                        'Always here to help your orchard',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.josefinSans(
                          fontSize: 12,
                          color: kTextSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.close_rounded, color: kTextSecondary),
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    Navigator.pop(context);
                  },
                ),
              ],
            ),
          ),
          Divider(height: 1, color: kSmartBorderSubtle),

          // Grounded Status Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 2),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: kSmartPrimarySoft,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(Icons.eco_rounded, size: 13, color: kPrimary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      '${_state.locationName} • ${_state.cropVariety} (${_state.mandiPrices.length} rates)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.josefinSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: kPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 6,
                    height: 6,
                    decoration: const BoxDecoration(
                      color: kSmartSuccess,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 5),
                  Text(
                    'AI Grounded',
                    style: GoogleFonts.josefinSans(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: kTextSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Quick Prompt Chips
          Container(
            height: 44,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _quickPrompts.length,
              separatorBuilder: (_, _) => const SizedBox(width: 8),
              itemBuilder: (context, index) {
                final prompt = _quickPrompts[index];
                return ActionChip(
                  label: Text(prompt),
                  labelStyle: GoogleFonts.josefinSans(
                    fontSize: 12,
                    color: kTextPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                  backgroundColor: kSmartSurface2,
                  side: BorderSide(color: kSmartBorderSubtle),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  onPressed: () => _sendMessage(prompt),
                );
              },
            ),
          ),

          // Chat Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              itemCount: _messages.length + (_isLoading ? 1 : 0),
              itemBuilder: (context, index) {
                if (_isLoading && index == _messages.length) {
                  return Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        color: kSmartSurface2,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: kSmartBorderSubtle),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: 14,
                            height: 14,
                            child: CircularProgressIndicator(strokeWidth: 2, color: kPrimary),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Thinking...',
                            style: GoogleFonts.josefinSans(fontSize: 13, color: kTextSecondary),
                          ),
                        ],
                      ),
                    ),
                  );
                }
                final msg = _messages[index];
                final isUser = msg['role'] == 'user';
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.78,
                    ),
                    decoration: BoxDecoration(
                      color: isUser ? kSmartPrimary : kSmartSurface2,
                      borderRadius: BorderRadius.circular(16),
                      border: isUser ? null : Border.all(color: kSmartBorderSubtle),
                    ),
                    child: Text(
                      msg['content'] ?? '',
                      style: GoogleFonts.josefinSans(
                        fontSize: 13.5,
                        height: 1.4,
                        color: isUser ? Colors.white : kTextPrimary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          // Input Bar
          Container(
            padding: EdgeInsets.fromLTRB(
              14,
              10,
              14,
              MediaQuery.of(context).padding.bottom + 12,
            ),
            decoration: BoxDecoration(
              color: kSmartSurface,
              border: Border(top: BorderSide(color: kSmartBorderSubtle, width: 0.8)),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _textController,
                    style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 14),
                    onSubmitted: _sendMessage,
                    decoration: InputDecoration(
                      hintText: S.t('ask_anything'),
                      hintStyle: GoogleFonts.josefinSans(color: kTextHint, fontSize: 13),
                      filled: true,
                      fillColor: kSmartSurface2,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                  onPressed: () => _sendMessage(_textController.text),
                  style: IconButton.styleFrom(
                    backgroundColor: kSmartPrimary,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.send_rounded, size: 19),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
