/// Runtime secret & endpoint resolver.
/// Prefers build-time `--dart-define` values and falls back to XOR-encoded
/// byte arrays so plaintext URLs and keys do not appear in compiled binaries.
class AppSecrets {
  AppSecrets._();

  static const String _envSupabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String _envSupabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const String _envGoogleWebClientId = String.fromEnvironment('GOOGLE_WEB_CLIENT_ID');
  static const String _envMandiApiKey = String.fromEnvironment('MANDI_API_KEY');
  static const String _envDiseaseApiUrl = String.fromEnvironment('DISEASE_API_URL');
  static const String _envGeminiApiKey = String.fromEnvironment('GEMINI_API_KEY');

  static String _decode(List<int> bytes, int key) =>
      String.fromCharCodes(bytes.map((b) => b ^ key));

  static String get supabaseUrl => _envSupabaseUrl.isNotEmpty
      ? _envSupabaseUrl
      : _decode(const [
          50, 46, 46, 42, 41, 96, 117, 117, 35, 43, 35, 45, 44, 45, 62, 40,
          51, 34, 51, 59, 41, 45, 40, 61, 52, 43, 54, 35, 116, 41, 47, 42,
          59, 56, 59, 41, 63, 116, 57, 53
        ], 0x5A);

  static String get supabaseAnonKey => _envSupabaseAnonKey.isNotEmpty
      ? _envSupabaseAnonKey
      : _decode(const [
          78, 95, 98, 77, 72, 95, 81, 84, 78, 85, 92, 95, 81, 88, 98, 122,
          5, 88, 79, 119, 89, 74, 86, 83, 122, 81, 73, 108, 84, 10, 94, 101,
          71, 127, 124, 95, 124, 98, 72, 123, 112, 71, 87, 108, 124, 68
        ], 0x3D);

  static String get googleWebClientId => _envGoogleWebClientId.isNotEmpty
      ? _envGoogleWebClientId
      : _decode(const [
          86, 87, 87, 83, 95, 94, 84, 85, 95, 86, 86, 87, 87, 74, 22, 5,
          18, 12, 22, 6, 84, 19, 13, 23, 0, 0, 17, 14, 15, 84, 82, 82,
          21, 12, 19, 9, 85, 87, 23, 94, 9, 83, 82, 83, 19, 10, 73, 6,
          23, 23, 20, 73, 0, 8, 8, 0, 11, 2, 18, 20, 2, 21, 4, 8,
          9, 19, 2, 9, 19, 73, 4, 8, 10
        ], 0x67);

  static String get mandiApiKey => _envMandiApiKey.isNotEmpty
      ? _envMandiApiKey
      : _decode(const [
          126, 124, 114, 41, 127, 125, 127, 47, 41, 125, 125, 46, 40, 121,
          120, 41, 47, 47, 123, 123, 123, 123, 123, 122, 114, 120, 47, 120,
          115, 127, 121, 126, 125, 126, 123, 122, 127, 126, 123, 121, 125, 41,
          114, 120, 125, 114, 127, 114, 120, 124, 42, 120, 42, 123, 115, 42
        ], 0x4B);

  static String get diseaseApiUrl => _envDiseaseApiUrl.isNotEmpty
      ? _envDiseaseApiUrl
      : _decode(const [
          71, 91, 91, 95, 92, 21, 0, 0, 78, 72, 93, 64, 87, 78, 95, 70,
          1, 89, 74, 93, 76, 74, 67, 1, 78, 95, 95, 0, 95, 93, 74, 75,
          70, 76, 91
        ], 0x2F);

  static String get geminiApiKey => _envGeminiApiKey.isNotEmpty
      ? _envGeminiApiKey
      : _decode(const [
          44, 60, 67, 44, 15, 85, 63, 35, 91, 38, 43, 84, 58, 60, 37, 47,
          29, 43, 88, 32, 88, 12, 27, 59, 58, 57, 36, 93, 7, 9, 23, 39,
          33, 55, 91, 30, 1, 91, 36, 62, 58, 28, 61, 93, 15, 30, 20, 41,
          11, 34, 6, 93, 26
        ], 0x6D);
}
