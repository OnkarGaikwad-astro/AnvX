import 'dart:convert';
import 'package:anvx/tools/app_secrets.dart';
import 'package:http/http.dart' as http;

class ForumReply {
  final String id;
  final String postId;
  final String authorName;
  final String authorLocation;
  final String body;
  final String imageUrl;
  final DateTime createdAt;

  const ForumReply({
    required this.id,
    required this.postId,
    required this.authorName,
    required this.authorLocation,
    required this.body,
    this.imageUrl = '',
    required this.createdAt,
  });

  factory ForumReply.fromJson(Map<String, dynamic> json) {
    return ForumReply(
      id: (json['id'] ?? '').toString(),
      postId: (json['post_id'] ?? '').toString(),
      authorName: (json['author_name'] ?? 'Farmer').toString(),
      authorLocation: (json['author_location'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'post_id': postId,
        'author_name': authorName,
        'author_location': authorLocation,
        'body': body,
        if (imageUrl.isNotEmpty) 'image_url': imageUrl,
        'created_at': createdAt.toIso8601String(),
      };
}

class ForumPost {
  final String id;
  final String authorName;
  final String authorLocation;
  final String category;
  final String title;
  final String body;
  final String imageUrl;
  final int replyCount;
  final DateTime createdAt;
  final List<ForumReply> replies;

  const ForumPost({
    required this.id,
    required this.authorName,
    required this.authorLocation,
    required this.category,
    required this.title,
    required this.body,
    this.imageUrl = '',
    required this.replyCount,
    required this.createdAt,
    this.replies = const [],
  });

  ForumPost copyWith({
    int? replyCount,
    List<ForumReply>? replies,
  }) {
    return ForumPost(
      id: id,
      authorName: authorName,
      authorLocation: authorLocation,
      category: category,
      title: title,
      body: body,
      imageUrl: imageUrl,
      replyCount: replyCount ?? this.replyCount,
      createdAt: createdAt,
      replies: replies ?? this.replies,
    );
  }

  factory ForumPost.fromJson(Map<String, dynamic> json) {
    final rawReplies = json['replies'] as List<dynamic>? ?? const [];
    final parsedReplies = rawReplies
        .map((e) => ForumReply.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList();
    return ForumPost(
      id: (json['id'] ?? '').toString(),
      authorName: (json['author_name'] ?? 'Farmer').toString(),
      authorLocation: (json['author_location'] ?? '').toString(),
      category: (json['category'] ?? 'General').toString(),
      title: (json['title'] ?? '').toString(),
      body: (json['body'] ?? '').toString(),
      imageUrl: (json['image_url'] ?? '').toString(),
      replyCount: (json['reply_count'] as num?)?.toInt() ?? parsedReplies.length,
      createdAt: DateTime.tryParse((json['created_at'] ?? '').toString()) ?? DateTime.now(),
      replies: parsedReplies,
    );
  }

  Map<String, dynamic> toJson({bool includeReplies = true}) {
    final map = <String, dynamic>{
      'id': id,
      'author_name': authorName,
      'author_location': authorLocation,
      'category': category,
      'title': title,
      'body': body,
      if (imageUrl.isNotEmpty) 'image_url': imageUrl,
      'reply_count': replyCount,
      'created_at': createdAt.toIso8601String(),
    };
    if (includeReplies) {
      map['replies'] = replies.map((r) => r.toJson()).toList();
    }
    return map;
  }
}

class SupabaseAuthSession {
  final String userId;
  final String email;
  final String accessToken;
  final String refreshToken;
  final String farmerName;

  const SupabaseAuthSession({
    required this.userId,
    required this.email,
    required this.accessToken,
    required this.refreshToken,
    this.farmerName = '',
  });
}

/// Lightweight Supabase Auth & PostgREST client for AnvX user profiles and community forum threads.
class SupabaseService {
  static String get defaultUrl => AppSecrets.supabaseUrl;
  static String get defaultAnonKey => AppSecrets.supabaseAnonKey;
  static String get defaultGoogleWebClientId => AppSecrets.googleWebClientId;

  String url;
  String anonKey;
  String accessToken;
  String googleWebClientId;

  SupabaseService({
    String? url,
    String? anonKey,
    this.accessToken = '',
    String? googleWebClientId,
  })  : url = url ?? defaultUrl,
        anonKey = anonKey ?? defaultAnonKey,
        googleWebClientId = googleWebClientId ?? defaultGoogleWebClientId;

  bool get isConfigured =>
      url.trim().isNotEmpty &&
      anonKey.trim().isNotEmpty &&
      url.trim().startsWith('http');

  bool get hasSession => accessToken.trim().isNotEmpty;

  String get _base => url.trim().replaceAll(RegExp(r'/+$'), '');
  String get _restBase => '$_base/rest/v1';
  String get _authBase => '$_base/auth/v1';

  Map<String, String> _headers({bool useUserToken = true}) {
    final bearer = (useUserToken && hasSession) ? accessToken.trim() : anonKey.trim();
    return {
      'apikey': anonKey.trim(),
      'Authorization': 'Bearer $bearer',
      'Content-Type': 'application/json',
      'Prefer': 'return=representation',
    };
  }

  Future<SupabaseAuthSession> signUpWithEmail({
    required String email,
    required String password,
    required String farmerName,
  }) async {
    final uri = Uri.parse('$_authBase/signup');
    final resp = await http
        .post(
          uri,
          headers: _headers(useUserToken: false),
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
            'data': {'farmer_name': farmerName.trim()},
          }),
        )
        .timeout(const Duration(seconds: 12));
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode >= 400) {
      throw Exception(body['msg'] ?? body['error_description'] ?? 'Sign up failed (${resp.statusCode})');
    }
    final user = body['user'] as Map<String, dynamic>? ?? {};
    final session = body['session'] as Map<String, dynamic>? ?? body;
    return SupabaseAuthSession(
      userId: (user['id'] ?? '').toString(),
      email: (user['email'] ?? email.trim()).toString(),
      accessToken: (session['access_token'] ?? '').toString(),
      refreshToken: (session['refresh_token'] ?? '').toString(),
      farmerName: farmerName.trim(),
    );
  }

  Future<SupabaseAuthSession> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final uri = Uri.parse('$_authBase/token?grant_type=password');
    final resp = await http
        .post(
          uri,
          headers: _headers(useUserToken: false),
          body: jsonEncode({
            'email': email.trim(),
            'password': password,
          }),
        )
        .timeout(const Duration(seconds: 12));
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode >= 400) {
      throw Exception(body['error_description'] ?? body['msg'] ?? 'Invalid email or password');
    }
    final user = body['user'] as Map<String, dynamic>? ?? {};
    final meta = user['user_metadata'] as Map<String, dynamic>? ?? {};
    return SupabaseAuthSession(
      userId: (user['id'] ?? '').toString(),
      email: (user['email'] ?? email.trim()).toString(),
      accessToken: (body['access_token'] ?? '').toString(),
      refreshToken: (body['refresh_token'] ?? '').toString(),
      farmerName: (meta['farmer_name'] ?? '').toString(),
    );
  }

  Uri googleOAuthAuthorizeUri({String redirectTo = 'anvx://login-callback'}) {
    return Uri.parse(
      '$_authBase/authorize?provider=google&redirect_to=${Uri.encodeComponent(redirectTo)}',
    );
  }

  Future<SupabaseAuthSession> fetchUserFromAccessToken(
    String accessToken, {
    String refreshToken = '',
  }) async {
    final uri = Uri.parse('$_authBase/user');
    final resp = await http
        .get(
          uri,
          headers: {
            'apikey': anonKey.trim(),
            'Authorization': 'Bearer ${accessToken.trim()}',
          },
        )
        .timeout(const Duration(seconds: 10));
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode >= 400) {
      throw Exception(body['msg'] ?? 'Failed to fetch Google user (${resp.statusCode})');
    }
    final meta = body['user_metadata'] as Map<String, dynamic>? ?? {};
    final fullName = (meta['full_name'] ?? meta['name'] ?? meta['farmer_name'] ?? '').toString();
    return SupabaseAuthSession(
      userId: (body['id'] ?? '').toString(),
      email: (body['email'] ?? '').toString(),
      accessToken: accessToken.trim(),
      refreshToken: refreshToken.trim(),
      farmerName: fullName,
    );
  }

  Future<SupabaseAuthSession> signInWithGoogleIdToken(String idToken) async {
    final uri = Uri.parse('$_authBase/token?grant_type=id_token');
    final resp = await http
        .post(
          uri,
          headers: _headers(useUserToken: false),
          body: jsonEncode({
            'provider': 'google',
            'id_token': idToken,
          }),
        )
        .timeout(const Duration(seconds: 12));
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode >= 400) {
      throw Exception(body['error_description'] ?? body['msg'] ?? 'Google ID token sign-in failed');
    }
    final user = body['user'] as Map<String, dynamic>? ?? {};
    final meta = user['user_metadata'] as Map<String, dynamic>? ?? {};
    final fullName = (meta['full_name'] ?? meta['name'] ?? meta['farmer_name'] ?? '').toString();
    return SupabaseAuthSession(
      userId: (user['id'] ?? '').toString(),
      email: (user['email'] ?? '').toString(),
      accessToken: (body['access_token'] ?? '').toString(),
      refreshToken: (body['refresh_token'] ?? '').toString(),
      farmerName: fullName,
    );
  }

  Future<SupabaseAuthSession> refreshSession(String refreshToken) async {
    final uri = Uri.parse('$_authBase/token?grant_type=refresh_token');
    final resp = await http
        .post(
          uri,
          headers: _headers(useUserToken: false),
          body: jsonEncode({'refresh_token': refreshToken.trim()}),
        )
        .timeout(const Duration(seconds: 10));
    final body = jsonDecode(resp.body) as Map<String, dynamic>;
    if (resp.statusCode >= 400) {
      throw Exception(body['error_description'] ?? body['msg'] ?? 'Session refresh failed');
    }
    final user = body['user'] as Map<String, dynamic>? ?? {};
    final meta = user['user_metadata'] as Map<String, dynamic>? ?? {};
    final fullName = (meta['full_name'] ?? meta['name'] ?? meta['farmer_name'] ?? '').toString();
    return SupabaseAuthSession(
      userId: (user['id'] ?? '').toString(),
      email: (user['email'] ?? '').toString(),
      accessToken: (body['access_token'] ?? '').toString(),
      refreshToken: (body['refresh_token'] ?? refreshToken).toString(),
      farmerName: fullName,
    );
  }

  Future<void> signOut() async {
    if (!hasSession) return;
    try {
      final uri = Uri.parse('$_authBase/logout');
      await http.post(uri, headers: _headers()).timeout(const Duration(seconds: 6));
    } catch (_) {}
  }

  Future<void> upsertProfile({
    required String id,
    String? userId,
    required String farmerName,
    required String orchardName,
    required String locationName,
    required String cropVariety,
    required double acreage,
    required String email,
    String? soilType,
    List<String>? orchards,
  }) async {
    if (!isConfigured || !hasSession) return;
    final uri = Uri.parse('$_restBase/profiles');
    final payload = <String, dynamic>{
      'id': id,
      if (userId != null && userId.isNotEmpty) 'user_id': userId,
      'farmer_name': farmerName,
      'orchard_name': orchardName,
      'location_name': locationName,
      'crop_variety': cropVariety,
      'acreage': acreage,
      'email': email,
      'soil_type': ?soilType,
      'orchards': ?orchards,
      'updated_at': DateTime.now().toUtc().toIso8601String(),
    };
    final resp = await http
        .post(
          uri,
          headers: {
            ..._headers(),
            'Prefer': 'resolution=merge-duplicates,return=minimal',
          },
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 10));
    if (resp.statusCode >= 400) {
      throw Exception('Supabase profile sync failed (${resp.statusCode})');
    }
  }

  Future<Map<String, dynamic>?> fetchProfile(String userId) async {
    if (!isConfigured || !hasSession || userId.isEmpty) return null;
    final uri = Uri.parse(
      '$_restBase/profiles?id=eq.${Uri.encodeComponent(userId)}&select=*&limit=1',
    );
    final resp = await http.get(uri, headers: _headers()).timeout(const Duration(seconds: 10));
    if (resp.statusCode >= 400) return null;
    final list = jsonDecode(resp.body) as List<dynamic>;
    if (list.isEmpty) return null;
    return Map<String, dynamic>.from(list.first as Map);
  }

  Future<List<Map<String, dynamic>>> fetchYieldExpenseLogs(String userId) async {
    if (!isConfigured || !hasSession || userId.isEmpty) return [];
    final uri = Uri.parse(
      '$_restBase/yield_expense_logs?user_id=eq.${Uri.encodeComponent(userId)}&select=*&order=logged_at.desc',
    );
    final resp = await http.get(uri, headers: _headers()).timeout(const Duration(seconds: 10));
    if (resp.statusCode >= 400) {
      throw Exception('Supabase fetchYieldExpenseLogs failed (${resp.statusCode})');
    }
    final list = jsonDecode(resp.body) as List<dynamic>;
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<void> upsertYieldExpenseLog(Map<String, dynamic> payload) async {
    if (!isConfigured || !hasSession) return;
    final uri = Uri.parse('$_restBase/yield_expense_logs');
    final resp = await http
        .post(
          uri,
          headers: {
            ..._headers(),
            'Prefer': 'resolution=merge-duplicates,return=minimal',
          },
          body: jsonEncode(payload),
        )
        .timeout(const Duration(seconds: 10));
    if (resp.statusCode >= 400) {
      throw Exception('Supabase upsertYieldExpenseLog failed (${resp.statusCode})');
    }
  }

  Future<void> deleteYieldExpenseLog(String id) async {
    if (!isConfigured || !hasSession) return;
    final uri = Uri.parse(
      '$_restBase/yield_expense_logs?id=eq.${Uri.encodeComponent(id)}',
    );
    final resp = await http.delete(uri, headers: _headers()).timeout(const Duration(seconds: 10));
    if (resp.statusCode >= 400) {
      throw Exception('Supabase deleteYieldExpenseLog failed (${resp.statusCode})');
    }
  }

  Future<List<ForumPost>> fetchPosts() async {
    if (!isConfigured) return [];
    final uri = Uri.parse('$_restBase/forum_posts?select=*&order=created_at.desc&limit=50');
    final resp = await http.get(uri, headers: _headers(useUserToken: false)).timeout(const Duration(seconds: 10));
    if (resp.statusCode >= 400) {
      throw Exception('Supabase fetchPosts failed (${resp.statusCode})');
    }
    final list = jsonDecode(resp.body) as List<dynamic>;
    return list.map((e) => ForumPost.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<List<ForumReply>> fetchReplies(String postId) async {
    if (!isConfigured) return [];
    final uri = Uri.parse(
      '$_restBase/forum_replies?post_id=eq.${Uri.encodeComponent(postId)}&select=*&order=created_at.asc',
    );
    final resp = await http.get(uri, headers: _headers(useUserToken: false)).timeout(const Duration(seconds: 10));
    if (resp.statusCode >= 400) {
      throw Exception('Supabase fetchReplies failed (${resp.statusCode})');
    }
    final list = jsonDecode(resp.body) as List<dynamic>;
    return list.map((e) => ForumReply.fromJson(Map<String, dynamic>.from(e as Map))).toList();
  }

  Future<void> createPost(ForumPost post, {String? userId}) async {
    if (!isConfigured || !hasSession) return;
    final uri = Uri.parse('$_restBase/forum_posts');
    final payload = post.toJson(includeReplies: false);
    if (userId != null && userId.isNotEmpty) payload['user_id'] = userId;
    final resp = await http
        .post(uri, headers: _headers(), body: jsonEncode(payload))
        .timeout(const Duration(seconds: 10));
    if (resp.statusCode >= 400) {
      throw Exception('Supabase createPost failed (${resp.statusCode})');
    }
  }

  Future<void> createReply(ForumReply reply, int newReplyCount, {String? userId}) async {
    if (!isConfigured || !hasSession) return;
    final replyUri = Uri.parse('$_restBase/forum_replies');
    final payload = reply.toJson();
    if (userId != null && userId.isNotEmpty) payload['user_id'] = userId;
    final resp = await http
        .post(replyUri, headers: _headers(), body: jsonEncode(payload))
        .timeout(const Duration(seconds: 10));
    if (resp.statusCode >= 400) {
      throw Exception('Supabase createReply failed (${resp.statusCode})');
    }
    final postUri = Uri.parse(
      '$_restBase/forum_posts?id=eq.${Uri.encodeComponent(reply.postId)}',
    );
    await http
        .patch(postUri, headers: _headers(), body: jsonEncode({'reply_count': newReplyCount}))
        .timeout(const Duration(seconds: 10));
  }
}
