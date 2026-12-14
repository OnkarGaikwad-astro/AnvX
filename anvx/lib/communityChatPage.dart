import 'dart:convert';
import 'package:anvx/loginPage.dart';
import 'package:anvx/services/app_state.dart';
import 'package:anvx/services/supabase_service.dart';
import 'package:anvx/tools/app_strings.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:anvx/tools/haptics.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

class CommunityChatPage extends StatefulWidget {
  const CommunityChatPage({super.key});

  static void openAskSheet(BuildContext context) {
    _CommunityChatPageState._showNewPostSheet(context);
  }

  @override
  State<CommunityChatPage> createState() => _CommunityChatPageState();
}

class _CommunityChatPageState extends State<CommunityChatPage> {
  final AppState _state = AppState.instance;
  String _selectedCategory = 'All';

  static const List<String> _categories = [
    'All',
    'Pests & Disease',
    'Irrigation',
    'Mandi & Prices',
    'General',
  ];

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _state.fetchForumPosts();
    });
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  static bool _guardProtectedAction(BuildContext context, String actionName) {
    final state = AppState.instance;
    if (state.isGuest && !state.hasSupabaseSession) {
      showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
          backgroundColor: kSmartSurface,
          title: Text(
            "Sign In Required",
            style: GoogleFonts.josefinSans(
              fontWeight: FontWeight.w600,
              color: kTextPrimary,
            ),
          ),
          content: Text(
            "Please sign in with your AnvX email account to $actionName and sync with the community.",
            style: GoogleFonts.josefinSans(
              fontSize: 13.5,
              color: kTextSecondary,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: Text(S.pick("Cancel", "रद्द करा"), style: GoogleFonts.josefinSans(color: kTextSecondary)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(ctx);
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (_) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: kSmartPrimary,
                foregroundColor: Colors.white,
              ),
              child: Text(S.pick("Sign In", "साइन इन"), style: GoogleFonts.josefinSans()),
            ),
          ],
        ),
      );
      return false;
    }
    return true;
  }

  static Future<String?> _pickForumImage(ImageSource source) async {
    try {
      final picker = ImagePicker();
      final picked = await picker.pickImage(
        source: source,
        maxWidth: 900,
        imageQuality: 70,
      );
      if (picked == null) return null;
      final bytes = await picked.readAsBytes();
      return 'data:image/jpeg;base64,${base64Encode(bytes)}';
    } catch (_) {
      return null;
    }
  }

  static Widget _buildForumImage(
    BuildContext context,
    String imageUrl, {
    double height = 160,
  }) {
    if (imageUrl.isEmpty) return const SizedBox.shrink();
    Widget buildImg({BoxFit fit = BoxFit.cover, double? h}) {
      if (imageUrl.startsWith('data:image')) {
        final commaIdx = imageUrl.indexOf(',');
        if (commaIdx == -1) return const SizedBox.shrink();
        final bytes = base64Decode(imageUrl.substring(commaIdx + 1));
        return Image.memory(bytes, height: h, width: double.infinity, fit: fit);
      }
      return Image.network(
        imageUrl,
        height: h,
        width: double.infinity,
        fit: fit,
        errorBuilder: (_, _, _) => const SizedBox.shrink(),
      );
    }

    return GestureDetector(
      onTap: () {
        AppHaptics.tap();
        showDialog<void>(
          context: context,
          barrierColor: Colors.black.withValues(alpha: 0.9),
          builder: (dCtx) => Dialog(
            backgroundColor: Colors.transparent,
            insetPadding: const EdgeInsets.all(12),
            child: Stack(
              alignment: Alignment.center,
              children: [
                InteractiveViewer(
                  minScale: 0.8,
                  maxScale: 4.0,
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: buildImg(fit: BoxFit.contain),
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: IconButton.filled(
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.black.withValues(alpha: 0.65),
                      foregroundColor: Colors.white,
                    ),
                    onPressed: () {
                      AppHaptics.tap();
                      Navigator.pop(dCtx);
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                ),
              ],
            ),
          ),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: buildImg(h: height),
      ),
    );
  }

  static void _showNewPostSheet(BuildContext context) {
    if (!_guardProtectedAction(context, "post a question")) return;
    final state = AppState.instance;
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    String category = 'Pests & Disease';
    String attachedImage = '';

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
                top: 18,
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
                      S.pick("Ask the Community", "समुदायाला विचारा"),
                      style: GoogleFonts.josefinSans(
                        fontSize: 19,
                        fontWeight: FontWeight.w600,
                        color: kTextPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      S.pick("Share an orchard issue or question — others can reply in a thread.", "बागेची समस्या किंवा प्रश्न विचारा — इतर शेतकरी उत्तर देतील."),
                      style: GoogleFonts.josefinSans(
                        fontSize: 12,
                        color: kTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _categories
                          .where((c) => c != 'All')
                          .map((cat) {
                        final selected = category == cat;
                        return GestureDetector(
                          onTap: () {
                            AppHaptics.select();
                            setModalState(() => category = cat);
                          },
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: selected ? kSmartPrimary : kSmartSurface2,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected ? kSmartPrimary : kSmartBorderSubtle,
                              ),
                            ),
                            child: Text(
                              S.data(cat),
                              style: GoogleFonts.josefinSans(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: selected ? Colors.white : kTextPrimary,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleCtrl,
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: S.pick("Topic / Short Question", "विषय / छोटा प्रश्न"),
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 13),
                        filled: true,
                        fillColor: kSmartSurface2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: kSmartBorderSubtle),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: kSmartBorderSubtle),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: bodyCtrl,
                      maxLines: 4,
                      style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 14),
                      decoration: InputDecoration(
                        labelText: S.pick("Describe symptoms, crop stage, or question...", "लक्षणे, पीक अवस्था किंवा प्रश्न लिहा..."),
                        alignLabelWithHint: true,
                        labelStyle: GoogleFonts.josefinSans(color: kTextSecondary, fontSize: 13),
                        filled: true,
                        fillColor: kSmartSurface2,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: kSmartBorderSubtle),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide(color: kSmartBorderSubtle),
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        OutlinedButton.icon(
                          onPressed: () async {
                            AppHaptics.tap();
                            final img = await _pickForumImage(ImageSource.gallery);
                            if (img != null) {
                              AppHaptics.select();
                              setModalState(() => attachedImage = img);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kSmartPrimary,
                            side: BorderSide(color: kSmartPrimary.withValues(alpha: 0.4)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.photo_library_outlined, size: 17),
                          label: Text(S.pick("Gallery", "गॅलरी"), style: GoogleFonts.josefinSans(fontSize: 12.5, fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 8),
                        OutlinedButton.icon(
                          onPressed: () async {
                            AppHaptics.tap();
                            final img = await _pickForumImage(ImageSource.camera);
                            if (img != null) {
                              AppHaptics.select();
                              setModalState(() => attachedImage = img);
                            }
                          },
                          style: OutlinedButton.styleFrom(
                            foregroundColor: kSmartPrimary,
                            side: BorderSide(color: kSmartPrimary.withValues(alpha: 0.4)),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                          icon: const Icon(Icons.camera_alt_outlined, size: 17),
                          label: Text(S.pick("Camera", "कॅमेरा"), style: GoogleFonts.josefinSans(fontSize: 12.5, fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                    if (attachedImage.isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Stack(
                        children: [
                          _buildForumImage(ctx, attachedImage, height: 140),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: GestureDetector(
                              onTap: () {
                                AppHaptics.tap();
                                setModalState(() => attachedImage = '');
                              },
                              child: Container(
                                padding: const EdgeInsets.all(5),
                                decoration: BoxDecoration(
                                  color: Colors.black.withValues(alpha: 0.6),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.close_rounded, size: 15, color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          if (titleCtrl.text.trim().isEmpty ||
                              (bodyCtrl.text.trim().isEmpty && attachedImage.isEmpty)) {
                            AppHaptics.vibrate();
                            return;
                          }
                          AppHaptics.heavy();
                          await state.createForumPost(
                            category: category,
                            title: titleCtrl.text,
                            body: bodyCtrl.text,
                            imageUrl: attachedImage,
                          );
                          if (ctx.mounted) Navigator.pop(ctx);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: kSmartPrimary,
                          foregroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                        ),
                        icon: const Icon(Icons.send_rounded, size: 18),
                        label: Text(
                          S.pick("Post to Forum", "फोरमवर पोस्ट करा"),
                          style: GoogleFonts.josefinSans(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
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
    final posts = _selectedCategory == 'All'
        ? _state.forumPosts
        : _state.forumPosts.where((p) => p.category == _selectedCategory).toList();

    return Scaffold(
      backgroundColor: kBackground,
      body: GlassBackdrop(
        child: SafeArea(
          bottom: false,
          child: RefreshIndicator(
            color: kSmartPrimary,
            backgroundColor: kSmartSurface,
            onRefresh: () => _state.fetchForumPosts(),
            child: ListView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              children: [
                // Header
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            S.t('community_forum'),
                            style: GoogleFonts.josefinSans(
                              fontSize: 22,
                              fontWeight: FontWeight.w600,
                              color: kTextPrimary,
                              letterSpacing: -0.3,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Row(
                            children: [
                              Icon(
                                Icons.question_answer_outlined,
                                size: 13,
                                color: kPrimary,
                              ),
                              const SizedBox(width: 5),
                              Flexible(
                                child: Text(
                                  S.t('community_sub'),
                                  overflow: TextOverflow.ellipsis,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: kTextSecondary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Category Chips
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  child: Row(
                    children: _categories.map((cat) {
                      final isSelected = _selectedCategory == cat;
                      return GestureDetector(
                        onTap: () {
                          AppHaptics.select();
                          setState(() => _selectedCategory = cat);
                        },
                        child: Container(
                          margin: const EdgeInsets.only(right: 8),
                          padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
                          decoration: BoxDecoration(
                            color: isSelected ? kSmartPrimary : kSmartSurface,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: isSelected ? kSmartPrimary : kSmartBorderSubtle,
                              width: 1.0,
                            ),
                          ),
                          child: Text(
                            S.data(cat),
                            style: GoogleFonts.josefinSans(
                              fontSize: 12.5,
                              fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                              color: isSelected ? Colors.white : kTextPrimary,
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),

                if (_state.forumLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 20),
                    child: Center(child: CircularProgressIndicator()),
                  ),

                if (posts.isEmpty)
                  SkeuoCard(
                    padding: const EdgeInsets.all(22),
                    borderRadius: 18,
                    child: Center(
                      child: Text(
                        "No threads in this category yet. Tap Ask to start one!",
                        textAlign: TextAlign.center,
                        style: GoogleFonts.josefinSans(
                          fontSize: 13.5,
                          color: kTextSecondary,
                        ),
                      ),
                    ),
                  )
                else
                  ...posts.map((post) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: SkeuoCard(
                        padding: const EdgeInsets.all(16),
                        borderRadius: 18,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => _ForumThreadPage(postId: post.id),
                            ),
                          );
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  radius: 15,
                                  backgroundColor: kSmartPrimarySoft,
                                  child: Text(
                                    post.authorName.isNotEmpty
                                        ? post.authorName[0].toUpperCase()
                                        : 'F',
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: kPrimary,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 9),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        post.authorName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.josefinSans(
                                          fontSize: 13.5,
                                          fontWeight: FontWeight.w600,
                                          color: kTextPrimary,
                                        ),
                                      ),
                                      Text(
                                        "${S.data(post.authorLocation)} • ${_timeAgo(post.createdAt)}",
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.josefinSans(
                                          fontSize: 11,
                                          color: kTextSecondary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: kSmartPrimarySoft,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: Text(
                                    post.category,
                                    style: GoogleFonts.josefinSans(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: kPrimary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 11),
                            Text(
                              post.title,
                              style: GoogleFonts.josefinSans(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: kTextPrimary,
                                height: 1.25,
                              ),
                            ),
                            const SizedBox(height: 5),
                            Text(
                              post.body,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.josefinSans(
                                fontSize: 13,
                                color: kTextSecondary,
                                height: 1.35,
                              ),
                            ),
                            if (post.imageUrl.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              _CommunityChatPageState._buildForumImage(context, post.imageUrl, height: 145),
                            ],
                            const SizedBox(height: 12),
                            Row(
                              children: [
                                Icon(
                                  Icons.chat_bubble_outline_rounded,
                                  size: 15,
                                  color: kPrimary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  "${post.replyCount} ${post.replyCount == 1 ? 'reply' : 'replies'}",
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: kPrimary,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  "Open Thread",
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                    color: kTextSecondary,
                                  ),
                                ),
                                const SizedBox(width: 3),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 16,
                                  color: kTextSecondary,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ForumThreadPage extends StatefulWidget {
  final String postId;
  const _ForumThreadPage({required this.postId});

  @override
  State<_ForumThreadPage> createState() => _ForumThreadPageState();
}

class _ForumThreadPageState extends State<_ForumThreadPage> {
  final AppState _state = AppState.instance;
  final TextEditingController _replyCtrl = TextEditingController();
  String _replyImageUrl = '';

  @override
  void initState() {
    super.initState();
    _state.addListener(_onStateChanged);
    _state.loadPostReplies(widget.postId);
  }

  @override
  void dispose() {
    _state.removeListener(_onStateChanged);
    _replyCtrl.dispose();
    super.dispose();
  }

  void _onStateChanged() {
    if (mounted) setState(() {});
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final post = _state.forumPosts.cast<ForumPost?>().firstWhere(
          (p) => p?.id == widget.postId,
          orElse: () => null,
        );

    if (post == null) {
      return Scaffold(
        backgroundColor: kBackground,
        appBar: AppBar(backgroundColor: kSmartSurface),
        body: Center(child: Text(S.pick("Thread not found", "चर्चा सापडली नाही"))),
      );
    }

    return Scaffold(
      backgroundColor: kBackground,
      appBar: AppBar(
        backgroundColor: kSmartSurface,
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
          S.pick("Thread", "चर्चा"),
          style: GoogleFonts.josefinSans(
            fontSize: 18,
            fontWeight: FontWeight.w600,
            color: kTextPrimary,
          ),
        ),
        centerTitle: true,
        shape: Border(
          bottom: BorderSide(color: kSmartBorderSubtle, width: 0.8),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
              children: [
                // Original Post
                SkeuoCard(
                  padding: const EdgeInsets.all(16),
                  borderRadius: 18,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: kSmartPrimarySoft,
                            child: Text(
                              post.authorName.isNotEmpty
                                  ? post.authorName[0].toUpperCase()
                                  : 'F',
                              style: GoogleFonts.josefinSans(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: kPrimary,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  post.authorName,
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w600,
                                    color: kTextPrimary,
                                  ),
                                ),
                                Text(
                                  "${post.authorLocation} • ${_timeAgo(post.createdAt)}",
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 11.5,
                                    color: kTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                            decoration: BoxDecoration(
                              color: kSmartPrimarySoft,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Text(
                              post.category,
                              style: GoogleFonts.josefinSans(
                                fontSize: 10.5,
                                fontWeight: FontWeight.w600,
                                color: kPrimary,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Text(
                        post.title,
                        style: GoogleFonts.josefinSans(
                          fontSize: 16.5,
                          fontWeight: FontWeight.w600,
                          color: kTextPrimary,
                          height: 1.25,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        post.body,
                        style: GoogleFonts.josefinSans(
                          fontSize: 13.5,
                          color: kTextSecondary,
                          height: 1.4,
                        ),
                      ),
                      if (post.imageUrl.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        _CommunityChatPageState._buildForumImage(context, post.imageUrl, height: 180),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  "${S.pick('Replies', 'उत्तरे')} (${post.replies.length})",
                  style: GoogleFonts.josefinSans(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: kTextSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                if (post.replies.isEmpty)
                  SkeuoCard(
                    padding: const EdgeInsets.all(16),
                    borderRadius: 16,
                    isSunken: true,
                    child: Text(
                      "No replies yet. Share your advice below to start helping!",
                      style: GoogleFonts.josefinSans(
                        fontSize: 13,
                        color: kTextSecondary,
                      ),
                    ),
                  )
                else
                  ...post.replies.map((rep) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: SkeuoCard(
                        padding: const EdgeInsets.all(14),
                        borderRadius: 16,
                        isSunken: true,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(
                                          text: rep.authorName,
                                          style: GoogleFonts.josefinSans(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: kTextPrimary,
                                          ),
                                        ),
                                        if (rep.authorLocation.isNotEmpty)
                                          TextSpan(
                                            text: " • ${rep.authorLocation}",
                                            style: GoogleFonts.josefinSans(
                                              fontSize: 11,
                                              color: kTextSecondary,
                                            ),
                                          ),
                                      ],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _timeAgo(rep.createdAt),
                                  style: GoogleFonts.josefinSans(
                                    fontSize: 11,
                                    color: kTextSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 6),
                            if (rep.body.isNotEmpty)
                              Text(
                                rep.body,
                                style: GoogleFonts.josefinSans(
                                  fontSize: 13.5,
                                  color: kTextPrimary,
                                  height: 1.35,
                                ),
                              ),
                            if (rep.imageUrl.isNotEmpty) ...[
                              if (rep.body.isNotEmpty) const SizedBox(height: 8),
                              _CommunityChatPageState._buildForumImage(context, rep.imageUrl, height: 150),
                            ],
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
          ),

          // Reply Composer
          Container(
            padding: EdgeInsets.only(
              left: 14,
              right: 14,
              top: 10,
              bottom: MediaQuery.of(context).padding.bottom + 10,
            ),
            decoration: BoxDecoration(
              color: kSmartSurface,
              border: Border(
                top: BorderSide(color: kSmartBorderSubtle, width: 0.8),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_replyImageUrl.isNotEmpty) ...[
                  Stack(
                    children: [
                      _CommunityChatPageState._buildForumImage(context, _replyImageUrl, height: 90),
                      Positioned(
                        top: 6,
                        right: 6,
                        child: GestureDetector(
                          onTap: () {
                            AppHaptics.tap();
                            setState(() => _replyImageUrl = '');
                          },
                          child: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.6),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close_rounded, size: 14, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],
                Row(
                  children: [
                    IconButton(
                      onPressed: () async {
                        AppHaptics.tap();
                        final img = await _CommunityChatPageState._pickForumImage(ImageSource.gallery);
                        if (img != null && mounted) {
                          AppHaptics.select();
                          setState(() => _replyImageUrl = img);
                        }
                      },
                      icon: Icon(Icons.add_photo_alternate_outlined, color: kPrimary),
                      tooltip: "Attach image",
                    ),
                    Expanded(
                      child: TextField(
                        controller: _replyCtrl,
                        style: GoogleFonts.josefinSans(color: kTextPrimary, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: S.pick("Reply to this thread...", "या चर्चेला उत्तर द्या..."),
                          hintStyle: GoogleFonts.josefinSans(color: kTextHint, fontSize: 13),
                          filled: true,
                          fillColor: kSmartSurface2,
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: kSmartBorderSubtle),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: kSmartBorderSubtle),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: () async {
                        if (_state.isGuest && !_state.hasSupabaseSession) {
                          showDialog<void>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: kSmartSurface,
                              title: Text(
                                "Sign In Required",
                                style: GoogleFonts.josefinSans(
                                  fontWeight: FontWeight.w600,
                                  color: kTextPrimary,
                                ),
                              ),
                              content: Text(
                                "Please sign in with your AnvX email account to reply to threads.",
                                style: GoogleFonts.josefinSans(
                                  fontSize: 13.5,
                                  color: kTextSecondary,
                                ),
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(ctx),
                                  child: Text(S.pick("Cancel", "रद्द करा"), style: GoogleFonts.josefinSans(color: kTextSecondary)),
                                ),
                                ElevatedButton(
                                  onPressed: () {
                                    Navigator.pop(ctx);
                                    Navigator.pushAndRemoveUntil(
                                      context,
                                      MaterialPageRoute(builder: (_) => const LoginPage()),
                                      (_) => false,
                                    );
                                  },
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: kSmartPrimary,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: Text(S.pick("Sign In", "साइन इन"), style: GoogleFonts.josefinSans()),
                                ),
                              ],
                            ),
                          );
                          return;
                        }
                        final txt = _replyCtrl.text.trim();
                        final img = _replyImageUrl;
                        if (txt.isEmpty && img.isEmpty) {
                          AppHaptics.vibrate();
                          return;
                        }
                        AppHaptics.heavy();
                        _replyCtrl.clear();
                        setState(() => _replyImageUrl = '');
                        await _state.replyToForumPost(
                          postId: widget.postId,
                          body: txt,
                          imageUrl: img,
                        );
                      },
                  style: IconButton.styleFrom(
                    backgroundColor: kSmartPrimary,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.send_rounded, size: 19),
                ),
              ],
            ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
