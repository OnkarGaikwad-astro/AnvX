import 'dart:convert';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/tools/colorTheme.dart';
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
  static const String _geminiApiKey = String.fromEnvironment(
    'GEMINI_API_KEY',
    defaultValue: '',
  );

  final AppState _state = AppState.instance;
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  bool _isLoading = false;

  final List<Map<String, String>> _messages = [
    {
      'role': 'ai',
      'content':
          'Hi there! I am AnvX AI, your orchard assistant. Ask anything about blight risk, spray windows, mandi prices, drip irrigation, or today\'s tasks!',
    },
  ];

  final List<String> _quickPrompts = [
    'Check today\'s blight risk',
    'Best spray window?',
    'Nearby mandi rates',
    'Drip irrigation advice',
    'Today\'s orchard tasks',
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

    String reply = _buildInsight(clean);
    try {
      if (_geminiApiKey.isNotEmpty) {
        final w = _state.weather;
        final topMandi = _state.mandiPrices.isNotEmpty
            ? '${_state.mandiPrices.first.commodity} at ${_state.mandiPrices.first.market}: ₹${_state.mandiPrices.first.modalPerKg}/kg'
            : 'No mandi data';
        final sysPrompt =
            'You are AnvX AI, an expert agronomist assistant for Indian orchard farmers. '
            'Farmer: ${_state.farmerName}, Orchard: ${_state.orchardName} (${_state.acreage} acres), '
            'Primary Crop: ${_state.cropVariety}, Irrigation: ${_state.irrigationType}, Soil: ${_state.soilType}, '
            'Location: ${_state.locationName}. '
            'Live Weather: ${w.tempC.toStringAsFixed(1)}°C, ${w.condition}, Humidity ${w.humidity}%, Wind ${w.windKmh.toStringAsFixed(0)} km/h, Rain ${w.rainChance}%. '
            'Top Mandi Rate: $topMandi. Keep answers concise, practical, and friendly.';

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
                'generationConfig': {'temperature': 0.6, 'maxOutputTokens': 600},
              }),
            )
            .timeout(const Duration(seconds: 15));

        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List<dynamic>? ?? const [];
          if (candidates.isNotEmpty) {
            final parts = (candidates.first['content']?['parts'] as List<dynamic>?) ?? const [];
            final aiText = parts.map((p) => (p['text'] ?? '').toString()).join().trim();
            if (aiText.isNotEmpty) reply = aiText;
          }
        }
      }
    } catch (_) {
      // Fallback to local grounded insight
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

  String _buildInsight(String topic) {
    final q = topic.toLowerCase();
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
    if (q.contains('drip') || q.contains('water') || q.contains('irrigat')) {
      return "Drip Status: Sector A is ${_state.sectorAActive ? 'Active' : 'Standby'}, Sector B is ${_state.sectorBActive ? 'Active' : 'Standby'}. At ${w.tempC.toStringAsFixed(1)}°C and ${w.humidity}% RH, pulse irrigation in early morning avoids moisture stress.";
    }
    if (q.contains('task') || q.contains('schedule') || q.contains('today')) {
      final todayKey = AppState.weekDays[DateTime.now().weekday - 1];
      final tasks = _state.schedules[todayKey] ?? const [];
      final pending = tasks.where((t) => t['done'] != true).length;
      return "Schedule ($todayKey): $pending of ${tasks.length} orchard tasks remaining today for ${_state.orchardName}.";
    }
    return "Orchard Pulse for ${_state.orchardName} (${_state.locationName}): ${w.tempC.toStringAsFixed(1)}°C • ${w.condition} • Humidity ${w.humidity}%. Ask about blight, spray, mandi, drip, or tasks!";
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
                      hintText: 'Ask AnvX AI...',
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
