import 'dart:convert';
import 'package:anvx/services/supabase_service.dart';
import 'package:anvx/tools/app_secrets.dart';
import 'package:anvx/tools/colorTheme.dart';
import 'package:app_links/app_links.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class OrchardLocation {
  final String name;
  final double lat;
  final double lon;
  final String apmc;

  const OrchardLocation({
    required this.name,
    required this.lat,
    required this.lon,
    required this.apmc,
  });
}

class WeatherSnapshot {
  final double tempC;
  final double apparentTempC;
  final int humidity;
  final double windKmh;
  final double precipitationMm;
  final int rainChance;
  final String condition;
  final DateTime updatedAt;
  final bool isLive;

  const WeatherSnapshot({
    required this.tempC,
    this.apparentTempC = 29.0,
    required this.humidity,
    required this.windKmh,
    this.precipitationMm = 0.0,
    required this.rainChance,
    required this.condition,
    required this.updatedAt,
    required this.isLive,
  });

  Map<String, dynamic> toJson() => {
        'tempC': tempC,
        'apparentTempC': apparentTempC,
        'humidity': humidity,
        'windKmh': windKmh,
        'precipitationMm': precipitationMm,
        'rainChance': rainChance,
        'condition': condition,
        'updatedAt': updatedAt.toIso8601String(),
        'isLive': isLive,
      };

  factory WeatherSnapshot.fromJson(Map<String, dynamic> json) {
    final t = (json['tempC'] as num?)?.toDouble() ?? 29.0;
    return WeatherSnapshot(
      tempC: t,
      apparentTempC: (json['apparentTempC'] as num?)?.toDouble() ?? t,
      humidity: (json['humidity'] as num?)?.toInt() ?? 45,
      windKmh: (json['windKmh'] as num?)?.toDouble() ?? 12.0,
      precipitationMm: (json['precipitationMm'] as num?)?.toDouble() ?? 0.0,
      rainChance: (json['rainChance'] as num?)?.toInt() ?? 5,
      condition: json['condition'] as String? ?? 'Clear Sky',
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
          DateTime.now(),
      isLive: json['isLive'] as bool? ?? false,
    );
  }
}

class ScanRecord {
  final String id;
  final String title;
  final String severity;
  final double confidence;
  final bool isHealthy;
  final String source;
  final DateTime scannedAt;

  const ScanRecord({
    required this.id,
    required this.title,
    required this.severity,
    required this.confidence,
    required this.isHealthy,
    required this.source,
    required this.scannedAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'severity': severity,
        'confidence': confidence,
        'isHealthy': isHealthy,
        'source': source,
        'scannedAt': scannedAt.toIso8601String(),
      };

  factory ScanRecord.fromJson(Map<String, dynamic> json) {
    return ScanRecord(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Healthy Fruit',
      severity: json['severity'] as String? ?? 'Optimal Health',
      confidence: (json['confidence'] as num?)?.toDouble() ?? 95.0,
      isHealthy: json['isHealthy'] as bool? ?? true,
      source: json['source'] as String? ?? 'Sample',
      scannedAt: DateTime.tryParse(json['scannedAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class MandiPriceRecord {
  final String commodity;
  final String variety;
  final String market;
  final String district;
  final String state;
  final double minPricePerQtl;
  final double maxPricePerQtl;
  final double modalPricePerQtl;
  final String arrivalDate;
  final bool isLive;

  const MandiPriceRecord({
    required this.commodity,
    required this.variety,
    required this.market,
    required this.district,
    required this.state,
    required this.minPricePerQtl,
    required this.maxPricePerQtl,
    required this.modalPricePerQtl,
    required this.arrivalDate,
    required this.isLive,
  });

  int get modalPerKg => (modalPricePerQtl / 100).round();
  int get minPerKg => (minPricePerQtl / 100).round();
  int get maxPerKg => (maxPricePerQtl / 100).round();

  Map<String, dynamic> toJson() => {
        'commodity': commodity,
        'variety': variety,
        'market': market,
        'district': district,
        'state': state,
        'minPricePerQtl': minPricePerQtl,
        'maxPricePerQtl': maxPricePerQtl,
        'modalPricePerQtl': modalPricePerQtl,
        'arrivalDate': arrivalDate,
        'isLive': isLive,
      };

  factory MandiPriceRecord.fromJson(Map<String, dynamic> json) {
    return MandiPriceRecord(
      commodity: json['commodity'] as String? ?? 'Pomegranate',
      variety: json['variety'] as String? ?? 'FAQ',
      market: json['market'] as String? ?? 'APMC',
      district: json['district'] as String? ?? '',
      state: json['state'] as String? ?? '',
      minPricePerQtl: (json['minPricePerQtl'] as num?)?.toDouble() ?? 0,
      maxPricePerQtl: (json['maxPricePerQtl'] as num?)?.toDouble() ?? 0,
      modalPricePerQtl: (json['modalPricePerQtl'] as num?)?.toDouble() ?? 0,
      arrivalDate: json['arrivalDate'] as String? ?? '',
      isLive: json['isLive'] as bool? ?? false,
    );
  }
}

enum YieldExpenseType { expense, harvest }

class YieldExpenseEntry {
  final String id;
  final YieldExpenseType type;
  final String title;
  final String category;
  final double amountInr;
  final double quantityKg;
  final String sector;
  final String paymentMode;
  final String partyName;
  final String note;
  final DateTime date;

  const YieldExpenseEntry({
    required this.id,
    required this.type,
    required this.title,
    required this.category,
    required this.amountInr,
    this.quantityKg = 0.0,
    this.sector = 'Full Orchard',
    this.paymentMode = 'Cash',
    this.partyName = '',
    this.note = '',
    required this.date,
  });

  bool get isExpense => type == YieldExpenseType.expense;
  bool get isYield => type == YieldExpenseType.harvest;
  double get ratePerKg => quantityKg > 0 ? amountInr / quantityKg : 0.0;

  Map<String, dynamic> toSupabaseJson(String userId) => {
        'id': id,
        'user_id': userId,
        'type': type.name,
        'title': title,
        'category': category,
        'amount_inr': amountInr,
        'quantity_kg': quantityKg,
        'sector': sector,
        'party_name': partyName,
        'note': note,
        'logged_at': date.toUtc().toIso8601String(),
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      };

  factory YieldExpenseEntry.fromSupabaseJson(Map<String, dynamic> json) {
    final typeName = (json['type'] ?? 'expense').toString();
    return YieldExpenseEntry(
      id: (json['id'] ?? '').toString(),
      type: (typeName == 'yield' || typeName == 'harvest')
          ? YieldExpenseType.harvest
          : YieldExpenseType.expense,
      title: (json['title'] ?? '').toString(),
      category: (json['category'] ?? 'Other').toString(),
      amountInr: (json['amount_inr'] as num?)?.toDouble() ?? 0.0,
      quantityKg: (json['quantity_kg'] as num?)?.toDouble() ?? 0.0,
      sector: (json['sector'] ?? 'Full Orchard').toString(),
      partyName: (json['party_name'] ?? '').toString(),
      note: (json['note'] ?? '').toString(),
      date: DateTime.tryParse((json['logged_at'] ?? '').toString())?.toLocal() ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'type': type.name,
        'title': title,
        'category': category,
        'amountInr': amountInr,
        'quantityKg': quantityKg,
        'sector': sector,
        'paymentMode': paymentMode,
        'partyName': partyName,
        'note': note,
        'date': date.toIso8601String(),
      };

  factory YieldExpenseEntry.fromJson(Map<String, dynamic> json) {
    final typeName = json['type'] as String? ?? 'expense';
    return YieldExpenseEntry(
      id: json['id'] as String? ?? '',
      type: (typeName == 'yield' || typeName == 'harvest')
          ? YieldExpenseType.harvest
          : YieldExpenseType.expense,
      title: json['title'] as String? ?? '',
      category: json['category'] as String? ?? 'Other',
      amountInr: (json['amountInr'] as num?)?.toDouble() ?? 0.0,
      quantityKg: (json['quantityKg'] as num?)?.toDouble() ?? 0.0,
      sector: json['sector'] as String? ?? 'Full Orchard',
      paymentMode: json['paymentMode'] as String? ?? 'Cash',
      partyName: json['partyName'] as String? ?? '',
      note: json['note'] as String? ?? '',
      date: DateTime.tryParse(json['date'] as String? ?? '') ?? DateTime.now(),
    );
  }
}

class OrchardNote {
  final String id;
  final String text;
  final String category;
  final bool isPinned;
  final DateTime createdAt;

  const OrchardNote({
    required this.id,
    required this.text,
    this.category = 'General',
    required this.isPinned,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'category': category,
        'isPinned': isPinned,
        'createdAt': createdAt.toIso8601String(),
      };

  factory OrchardNote.fromJson(Map<String, dynamic> json) {
    return OrchardNote(
      id: json['id'] as String? ?? '',
      text: json['text'] as String? ?? '',
      category: json['category'] as String? ?? 'General',
      isPinned: json['isPinned'] as bool? ?? false,
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }
}

class AppState extends ChangeNotifier {
  AppState._();
  static final AppState instance = AppState._();

  static const List<OrchardLocation> locations = [
    OrchardLocation(name: 'Chimbhale', lat: 18.6153, lon: 74.6990, apmc: 'Shrigonda APMC'),
    OrchardLocation(name: 'Belwandi', lat: 18.6610, lon: 74.6220, apmc: 'Shrigonda APMC'),
    OrchardLocation(name: 'Shrigonda', lat: 18.6153, lon: 74.6990, apmc: 'Shrigonda APMC'),
    OrchardLocation(name: 'Ahilyanagar', lat: 19.0948, lon: 74.7480, apmc: 'Ahilyanagar APMC'),
    OrchardLocation(name: 'Baramati', lat: 18.1510, lon: 74.5770, apmc: 'Baramati APMC'),
    OrchardLocation(name: 'Pune', lat: 18.5204, lon: 73.8567, apmc: 'Gultekdi APMC'),
    OrchardLocation(name: 'Solapur', lat: 17.6599, lon: 75.9064, apmc: 'Solapur APMC'),
    OrchardLocation(name: 'Nashik', lat: 19.9975, lon: 73.7898, apmc: 'Lasalgaon APMC'),
    OrchardLocation(name: 'Ahmedabad', lat: 23.0225, lon: 72.5714, apmc: 'Ahmedabad APMC'),
  ];

  static String get _defaultMandiApiKey => AppSecrets.mandiApiKey;

  static const List<String> _nearbyMandiNames = [
    'shrigonda',
    'belwandi',
    'hangewadi',
    'daund',
    'baramati',
    'ahmednagar',
    'ahilyanagar',
    'pune',
    'solapur',
    'rahata',
    'rahuri',
    'parner',
  ];

  static const List<String> weekDays = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];

  bool _initialized = false;
  SharedPreferences? _prefs;

  // Auth State
  bool _isAuthenticated = false;
  bool _isGuest = false;
  String _userEmail = '';
  String _avatarUrl = '';
  String _supabaseUserId = '';

  // Profile & Settings
  String _farmerName = 'Onkar';
  String _orchardName = 'Green Valley Orchards';
  String _locationName = 'Detecting...';
  double _locationLat = 18.6153;
  double _locationLon = 74.6990;
  bool _locationDetecting = false;
  bool _autoDetectLocation = true;
  bool _autoRefreshMandi = true;
  bool _showSoilSensorsOnFarm = true;
  double _acreage = 4.8;
  String _cropVariety = 'Bhagwa Pomegranate';
  String _irrigationType = 'Drip';
  String _soilType = 'Black Cotton';
  bool _hasCompletedOnboarding = false;
  bool _isMarathi = false;
  bool _isDarkMode = false;
  String _colorThemeId = 'sage_mist';
  bool _alertsEnabled = true;
  bool _useFahrenheit = false;
  bool _useHectares = false;
  bool _showQuintalPrice = false;
  String _reminderTime = '07:30 AM';
  int _rainThreshold = 60;
  bool _sectorAActive = true;
  bool _sectorBActive = false;

  // Home Dashboard Card Visibility Toggles
  bool _showWeatherOnHome = true;
  bool _showNotesOnHome = true;
  bool _showScanOnHome = true;
  bool _showOverviewOnHome = true;
  bool _showDripOnHome = false;
  bool _showScheduleOnHome = true;
  bool _showMarketOnHome = true;

  // Weather
  WeatherSnapshot _weather = WeatherSnapshot(
    tempC: 31.2,
    humidity: 44,
    windKmh: 13.0,
    rainChance: 5,
    condition: 'Clear & Sunny',
    updatedAt: DateTime.now(),
    isLive: false,
  );
  bool _weatherLoading = false;
  String? _weatherError;

  // Schedule
  Map<String, List<Map<String, dynamic>>> _schedules = {};

  // Scan History
  List<ScanRecord> _scanHistory = [];

  // Government Mandi API (data.gov.in with provided API key + agmarknet.gov.in directory)
  String _mandiApiKey = _defaultMandiApiKey;
  String _mandiStateFilter = 'Maharashtra';
  String _mandiDistrictFilter = '';
  String _mandiMarketFilter = '';
  String _mandiVarietyFilter = '';
  String _mandiDateFilter = '';
  String _mandiLastUpdated = '';
  bool _mandiLoading = false;
  String? _mandiError;
  int _agmarknetMarketCount = 0;
  List<Map<String, dynamic>> _agStates = [];
  List<Map<String, dynamic>> _agDistricts = [];
  List<Map<String, dynamic>> _agMarkets = [];
  List<Map<String, dynamic>> _agCommodities = [];
  List<Map<String, dynamic>> _agVarieties = [];
  List<MandiPriceRecord> _mandiPrices = [];

  // Orchard Important Notes
  List<OrchardNote> _notes = [];

  // Yield & Expense Logs
  List<YieldExpenseEntry> _yieldExpenseLogs = [];

  // Orchard Plots / Sectors
  List<String> _orchards = ['Full Orchard', 'Sector A', 'Sector B', 'Nursery Plot'];

  // Supabase Community Forum & User Sync
  final SupabaseService _supabase = SupabaseService();
  List<ForumPost> _forumPosts = [];
  bool _forumLoading = false;
  String? _forumError;

  // Getters
  bool get isAuthenticated => _isAuthenticated;
  bool get isGuest => _isGuest;
  bool get hasSupabaseSession => _supabase.hasSession && _supabaseUserId.isNotEmpty;
  Uri get googleOAuthUri => _supabase.googleOAuthAuthorizeUri();
  String get userEmail => _userEmail;
  String get avatarUrl => _avatarUrl;
  String get farmerName => _farmerName;
  String get orchardName => _orchardName;
  String get locationName => _locationName;
  double get locationLat => _locationLat;
  double get locationLon => _locationLon;
  bool get locationDetecting => _locationDetecting;
  bool get autoDetectLocation => _autoDetectLocation;
  bool get autoRefreshMandi => _autoRefreshMandi;
  bool get showSoilSensorsOnFarm => _showSoilSensorsOnFarm;
  double get acreage => _acreage;
  String get cropVariety => _cropVariety;
  String get irrigationType => _irrigationType;
  String get soilType => _soilType;
  bool get hasCompletedOnboarding => _hasCompletedOnboarding;
  String get primaryCropKeyword {
    final lower = _cropVariety.toLowerCase();
    for (final k in const ['Pomegranate', 'Onion', 'Tomato', 'Grapes', 'Banana', 'Cotton', 'Soybean']) {
      if (lower.contains(k.toLowerCase())) return k;
    }
    return _cropVariety.trim().isNotEmpty ? _cropVariety.trim() : 'Pomegranate';
  }
  bool get isMarathi => _isMarathi;
  bool get isDarkMode => _isDarkMode;
  String get colorThemeId => _colorThemeId;
  bool get alertsEnabled => _alertsEnabled;
  bool get useFahrenheit => _useFahrenheit;
  bool get useHectares => _useHectares;
  bool get showQuintalPrice => _showQuintalPrice;
  String get reminderTime => _reminderTime;
  int get rainThreshold => _rainThreshold;
  bool get sectorAActive => _sectorAActive;
  bool get sectorBActive => _sectorBActive;
  bool get showWeatherOnHome => _showWeatherOnHome;
  bool get showNotesOnHome => _showNotesOnHome;
  bool get showScanOnHome => _showScanOnHome;
  bool get showOverviewOnHome => _showOverviewOnHome;
  bool get showDripOnHome => _showDripOnHome;
  bool get showScheduleOnHome => _showScheduleOnHome;
  bool get showMarketOnHome => _showMarketOnHome;
  WeatherSnapshot get weather => _weather;
  bool get weatherLoading => _weatherLoading;
  String? get weatherError => _weatherError;
  Map<String, List<Map<String, dynamic>>> get schedules => _schedules;
  List<ScanRecord> get scanHistory => List.unmodifiable(_scanHistory);
  String get mandiApiKey => _mandiApiKey;
  String get mandiStateFilter => _mandiStateFilter;
  String get mandiDistrictFilter => _mandiDistrictFilter;
  String get mandiMarketFilter => _mandiMarketFilter;
  String get mandiVarietyFilter => _mandiVarietyFilter;
  String get mandiDateFilter => _mandiDateFilter;
  String get mandiLastUpdated => _mandiLastUpdated;
  bool get mandiLoading => _mandiLoading;
  String? get mandiError => _mandiError;
  int get agmarknetMarketCount => _agmarknetMarketCount;
  List<Map<String, dynamic>> get agStates => _agStates;
  List<Map<String, dynamic>> get agDistricts => _agDistricts;
  List<Map<String, dynamic>> get agMarkets => _agMarkets;
  List<Map<String, dynamic>> get agCommodities => _agCommodities;
  List<Map<String, dynamic>> get agVarieties => _agVarieties;
  List<MandiPriceRecord> get mandiPrices => List.unmodifiable(_mandiPrices);
  bool get supabaseConfigured => _supabase.isConfigured;
  String get supabaseUrl => _supabase.url;
  String get supabaseAnonKey => _supabase.anonKey;
  List<ForumPost> get forumPosts => List.unmodifiable(_forumPosts);
  bool get forumLoading => _forumLoading;
  String? get forumError => _forumError;
  List<OrchardNote> get notes {
    final sorted = List<OrchardNote>.from(_notes);
    sorted.sort((a, b) {
      if (a.isPinned != b.isPinned) return a.isPinned ? -1 : 1;
      return b.createdAt.compareTo(a.createdAt);
    });
    return List.unmodifiable(sorted);
  }

  List<YieldExpenseEntry> get yieldExpenseLogs {
    final sorted = List<YieldExpenseEntry>.from(_yieldExpenseLogs);
    sorted.sort((a, b) => b.date.compareTo(a.date));
    return List.unmodifiable(sorted);
  }

  List<String> get orchards => List.unmodifiable(_orchards);

  double get totalYieldKg => _yieldExpenseLogs
      .where((e) => e.isYield)
      .fold(0.0, (sum, e) => sum + e.quantityKg);

  double get totalExpensesInr => _yieldExpenseLogs
      .where((e) => e.isExpense)
      .fold(0.0, (sum, e) => sum + e.amountInr);

  double get totalRevenueInr => _yieldExpenseLogs
      .where((e) => e.isYield)
      .fold(0.0, (sum, e) => sum + e.amountInr);

  double get netYieldProfitInr => totalRevenueInr - totalExpensesInr;

  double get costPerKgInr =>
      totalYieldKg > 0 ? totalExpensesInr / totalYieldKg : 0.0;

  OrchardLocation get currentLocation {
    final preset = locations.where((l) => l.name == _locationName);
    if (preset.isNotEmpty) return preset.first;
    return OrchardLocation(
      name: _locationName,
      lat: _locationLat,
      lon: _locationLon,
      apmc: '$_locationName APMC',
    );
  }

  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  String get todayDayKey => dateKey(DateTime.now());

  List<Map<String, dynamic>> tasksForDate(DateTime date) {
    return _schedules[dateKey(date)] ?? [];
  }

  List<Map<String, dynamic>> get todayTasks {
    return _schedules[todayDayKey] ?? [];
  }

  String formatTemp(double tempC) {
    if (_useFahrenheit) {
      final f = (tempC * 9 / 5) + 32;
      return '${f.round()}°F';
    }
    return '${tempC.round()}°C';
  }

  String formatArea(double acres) {
    if (_useHectares) {
      return '${(acres * 0.404686).toStringAsFixed(1)} Ha';
    }
    return '${acres.toStringAsFixed(1)} Acres';
  }

  String formatRate(int pricePerKg) {
    if (_showQuintalPrice) {
      return '₹${pricePerKg * 100}/Qtl';
    }
    return '₹$pricePerKg/kg';
  }

  Future<void> init({String? initialFarmerName}) async {
    if (_initialized) return;
    _initialized = true;
    try {
      _prefs = await SharedPreferences.getInstance();
      _isAuthenticated = _prefs?.getBool('isAuthenticated') ?? false;
      _isGuest = _prefs?.getBool('isGuest') ?? false;
      _userEmail = _prefs?.getString('userEmail') ?? '';
      _avatarUrl = _prefs?.getString('avatarUrl') ?? '';
      _farmerName = _prefs?.getString('farmerName') ?? initialFarmerName ?? 'Onkar';
      _orchardName = _prefs?.getString('orchardName') ?? 'Green Valley Orchards';
      _locationName = _prefs?.getString('locationName') ?? 'Detecting...';
      _locationLat = _prefs?.getDouble('locationLat') ?? 18.6153;
      _locationLon = _prefs?.getDouble('locationLon') ?? 74.6990;
      _autoDetectLocation = _prefs?.getBool('autoDetectLocation') ?? true;
      _autoRefreshMandi = _prefs?.getBool('autoRefreshMandi') ?? true;
      _showSoilSensorsOnFarm = _prefs?.getBool('showSoilSensorsOnFarm') ?? true;
      _acreage = _prefs?.getDouble('acreage') ?? 4.8;
      _cropVariety = _prefs?.getString('cropVariety') ?? 'Bhagwa Pomegranate';
      _irrigationType = _prefs?.getString('irrigationType') ?? 'Drip';
      _soilType = _prefs?.getString('soilType') ?? 'Black Cotton';
      _hasCompletedOnboarding = _prefs?.getBool('hasCompletedOnboarding') ?? false;
      _isMarathi = _prefs?.getBool('isMarathi') ?? false;
      _isDarkMode = _prefs?.getBool('isDarkMode') ?? false;
      isDarkTheme = _isDarkMode;
      _colorThemeId = _prefs?.getString('colorThemeId') ?? 'sage_mist';
      activeThemeId = _colorThemeId;
      _alertsEnabled = _prefs?.getBool('alertsEnabled') ?? true;
      _useFahrenheit = _prefs?.getBool('useFahrenheit') ?? false;
      _useHectares = _prefs?.getBool('useHectares') ?? false;
      _showQuintalPrice = _prefs?.getBool('showQuintalPrice') ?? false;
      _reminderTime = _prefs?.getString('reminderTime') ?? '07:30 AM';
      _rainThreshold = _prefs?.getInt('rainThreshold') ?? 60;
      _sectorAActive = _prefs?.getBool('sectorAActive') ?? true;
      _sectorBActive = _prefs?.getBool('sectorBActive') ?? false;
      _showWeatherOnHome = _prefs?.getBool('showWeatherOnHome') ?? true;
      _showNotesOnHome = _prefs?.getBool('showNotesOnHome') ?? true;
      _showScanOnHome = _prefs?.getBool('showScanOnHome') ?? true;
      _showOverviewOnHome = _prefs?.getBool('showOverviewOnHome') ?? true;
      _showDripOnHome = _prefs?.getBool('showDripOnHome') ?? false;
      _showScheduleOnHome = _prefs?.getBool('showScheduleOnHome') ?? true;
      _showMarketOnHome = _prefs?.getBool('showMarketOnHome') ?? true;

      final weatherJson = _prefs?.getString('weatherCache');
      if (weatherJson != null) {
        _weather = WeatherSnapshot.fromJson(
          jsonDecode(weatherJson) as Map<String, dynamic>,
        );
      }

      final schedJson = _prefs?.getString('schedules');
      if (schedJson != null) {
        final decoded = jsonDecode(schedJson) as Map<String, dynamic>;
        _schedules = decoded.map(
          (k, v) => MapEntry(
            k,
            (v as List<dynamic>)
                .map((e) => Map<String, dynamic>.from(e as Map))
                .toList(),
          ),
        );
      }

      final historyJson = _prefs?.getString('scanHistory');
      if (historyJson != null) {
        final decoded = jsonDecode(historyJson) as List<dynamic>;
        _scanHistory = decoded
            .map((e) => ScanRecord.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }

      _mandiApiKey = _defaultMandiApiKey;
      _mandiStateFilter = _prefs?.getString('mandiStateFilter') ?? 'Maharashtra';
      _mandiDistrictFilter = _prefs?.getString('mandiDistrictFilter') ?? '';
      _mandiMarketFilter = _prefs?.getString('mandiMarketFilter') ?? '';
      _mandiVarietyFilter = _prefs?.getString('mandiVarietyFilter') ?? '';
      _mandiDateFilter = _prefs?.getString('mandiDateFilter') ?? '';
      _mandiLastUpdated = _prefs?.getString('mandiLastUpdated') ?? '';
      final agCache = _prefs?.getString('agmarknetFiltersCache');
      if (agCache != null) {
        _parseAgmarknetFilters(jsonDecode(agCache) as Map<String, dynamic>);
      }
      final mandiJson = _prefs?.getString('mandiCache');
      if (mandiJson != null) {
        final decoded = jsonDecode(mandiJson) as List<dynamic>;
        if (decoded.isNotEmpty) {
          _mandiPrices = decoded
              .map((e) => MandiPriceRecord.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        }
      }

      final notesJson = _prefs?.getString('orchardNotes');
      if (notesJson != null) {
        final decoded = jsonDecode(notesJson) as List<dynamic>;
        _notes = decoded
            .map((e) => OrchardNote.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }

      final yieldLogsJson = _prefs?.getString('yieldExpenseLogs');
      if (yieldLogsJson != null) {
        final decoded = jsonDecode(yieldLogsJson) as List<dynamic>;
        _yieldExpenseLogs = decoded
            .map((e) => YieldExpenseEntry.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList();
      }

      final savedOrchards = _prefs?.getStringList('orchardsList');
      if (savedOrchards != null && savedOrchards.isNotEmpty) {
        _orchards = savedOrchards;
      }

      final sbUrl = _prefs?.getString('supabaseUrl') ?? '';
      final sbKey = _prefs?.getString('supabaseAnonKey') ?? '';
      if (sbUrl.isNotEmpty && sbKey.isNotEmpty) {
        _supabase.url = sbUrl;
        _supabase.anonKey = sbKey;
      }
      _supabaseUserId = _prefs?.getString('supabaseUserId') ?? '';
      _supabase.accessToken = _prefs?.getString('supabaseAccessToken') ?? '';
      final savedRefresh = _prefs?.getString('supabaseRefreshToken') ?? '';
      if (savedRefresh.isNotEmpty) {
        try {
          final refreshed = await _supabase.refreshSession(savedRefresh);
          if (refreshed.accessToken.isNotEmpty) {
            _supabase.accessToken = refreshed.accessToken;
            _supabaseUserId = refreshed.userId;
            await _prefs?.setString('supabaseAccessToken', refreshed.accessToken);
            await _prefs?.setString('supabaseRefreshToken', refreshed.refreshToken);
            await _prefs?.setString('supabaseUserId', refreshed.userId);
          }
        } catch (_) {}
      }

      final forumJson = _prefs?.getString('forumPostsCache');
      if (forumJson != null) {
        final decoded = jsonDecode(forumJson) as List<dynamic>;
        if (decoded.isNotEmpty) {
          _forumPosts = decoded
              .map((e) => ForumPost.fromJson(Map<String, dynamic>.from(e as Map)))
              .toList();
        }
      }
      notifyListeners();
    } catch (_) {
      // Ignore storage errors in restricted environments/tests
    }
    _initDeepLinks();
    _refreshGoogleAvatarIfNeeded();
    if (_autoDetectLocation) {
      detectCurrentLocation();
    } else {
      fetchLiveWeather();
      fetchLiveMandiPrices();
    }
  }

  Future<void> refreshAll() async {
    if (_autoDetectLocation) {
      await detectCurrentLocation();
    } else {
      await Future.wait([
        fetchLiveWeather(),
        fetchLiveMandiPrices(),
      ]);
    }
    await Future.wait([
      fetchForumPosts(),
      fetchSupabaseUserData(),
    ]);
  }

  Future<void> detectCurrentLocation() async {
    if (_locationDetecting) return;
    _locationDetecting = true;
    notifyListeners();

    double? lat;
    double? lon;
    String? detectedCity;
    String? detectedDistrict;
    String? detectedState;

    try {
      // 1. Try device GPS via Geolocator
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (serviceEnabled) {
        var permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }
        if (permission == LocationPermission.always ||
            permission == LocationPermission.whileInUse) {
          try {
            final pos = await Geolocator.getCurrentPosition(
              locationSettings: const LocationSettings(
                accuracy: LocationAccuracy.high,
                timeLimit: Duration(seconds: 10),
              ),
            );
            lat = pos.latitude;
            lon = pos.longitude;
          } catch (_) {
            final last = await Geolocator.getLastKnownPosition();
            if (last != null) {
              lat = last.latitude;
              lon = last.longitude;
            }
          }
        }
      }
    } catch (_) {
      // Fallback to IP geolocation below
    }

    if (lat != null && lon != null) {
      try {
        final revUri = Uri.parse(
          'https://nominatim.openstreetmap.org/reverse'
          '?lat=$lat&lon=$lon&format=jsonv2&accept-language=en',
        );
        final resp = await http
            .get(revUri, headers: const {'User-Agent': 'AnvX-App/1.0'})
            .timeout(const Duration(seconds: 6));
        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body) as Map<String, dynamic>;
          final addr = data['address'] as Map<String, dynamic>? ?? {};
          detectedCity = (addr['village'] ??
                  addr['hamlet'] ??
                  addr['suburb'] ??
                  addr['town'] ??
                  addr['city'] ??
                  addr['municipality'] ??
                  addr['county'])
              ?.toString();
          detectedDistrict = (addr['state_district'] ?? addr['county'])
              ?.toString()
              .replaceAll(' District', '')
              .trim();
          detectedState = addr['state']?.toString();
        }
      } catch (_) {}
    } else {
      // 2. IP-based geolocation fallback (works on desktop/emulator/when GPS off)
      try {
        final ipUri = Uri.parse('https://ipwho.is/');
        final resp = await http.get(ipUri).timeout(const Duration(seconds: 6));
        if (resp.statusCode == 200) {
          final data = jsonDecode(resp.body) as Map<String, dynamic>;
          if (data['success'] == true) {
            lat = (data['latitude'] as num?)?.toDouble();
            lon = (data['longitude'] as num?)?.toDouble();
            detectedCity = data['city']?.toString();
            detectedState = data['region']?.toString();
          }
        }
      } catch (_) {}
    }

    if (lat != null && lon != null) {
      _locationLat = lat;
      _locationLon = lon;
      await _prefs?.setDouble('locationLat', _locationLat);
      await _prefs?.setDouble('locationLon', _locationLon);
    }
    if (detectedCity != null && detectedCity.trim().isNotEmpty) {
      _locationName = detectedCity.trim();
      await _prefs?.setString('locationName', _locationName);
    } else if (_locationName == 'Detecting...') {
      _locationName = 'Local Area';
    }
    if (detectedState != null && detectedState.trim().isNotEmpty) {
      _mandiStateFilter = detectedState.trim();
      await _prefs?.setString('mandiStateFilter', _mandiStateFilter);
    }
    if (detectedDistrict != null && detectedDistrict.trim().isNotEmpty) {
      _mandiDistrictFilter = detectedDistrict.trim();
      await _prefs?.setString('mandiDistrictFilter', _mandiDistrictFilter);
    }

    _locationDetecting = false;
    notifyListeners();

    await Future.wait([
      fetchLiveWeather(),
      fetchLiveMandiPrices(),
    ]);
  }

  Future<void>? _googleSignInInitFuture;

  Future<void> _refreshGoogleAvatarIfNeeded() async {
    if (!_isAuthenticated || _isGuest || _avatarUrl.isNotEmpty) return;
    try {
      _googleSignInInitFuture ??= GoogleSignIn.instance.initialize(
        serverClientId: _supabase.googleWebClientId.trim().isNotEmpty
            ? _supabase.googleWebClientId.trim()
            : null,
      );
      await _googleSignInInitFuture;
      final account = await GoogleSignIn.instance.attemptLightweightAuthentication();
      if (account != null) {
        final photo = (account.photoUrl ?? '').trim();
        if (photo.isNotEmpty) {
          _avatarUrl = photo;
          await _prefs?.setString('avatarUrl', _avatarUrl);
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  Future<void> completeOnboarding({
    required String orchardName,
    required double acreage,
    required String primaryCrop,
    required String irrigationType,
    required String soilType,
  }) async {
    _orchardName = orchardName;
    _acreage = acreage;
    _cropVariety = primaryCrop;
    _irrigationType = irrigationType;
    _soilType = soilType;
    _hasCompletedOnboarding = true;
    await _prefs?.setString('orchardName', _orchardName);
    await _prefs?.setDouble('acreage', _acreage);
    await _prefs?.setString('cropVariety', _cropVariety);
    await _prefs?.setString('irrigationType', _irrigationType);
    await _prefs?.setString('soilType', _soilType);
    await _prefs?.setBool('hasCompletedOnboarding', true);
    notifyListeners();
    await syncProfileToSupabase();
    await fetchLiveMandiPrices(commodityFilter: primaryCropKeyword);
  }

  Future<void> signInWithDirectGoogle() async {
    _googleSignInInitFuture ??= GoogleSignIn.instance.initialize(
      serverClientId: _supabase.googleWebClientId.trim().isNotEmpty
          ? _supabase.googleWebClientId.trim()
          : null,
    );
    await _googleSignInInitFuture;

    final account = await GoogleSignIn.instance.authenticate();

    _isAuthenticated = true;
    _isGuest = false;
    _userEmail = account.email;
    _avatarUrl = (account.photoUrl ?? '').trim();
    if ((account.displayName ?? '').trim().isNotEmpty) {
      _farmerName = account.displayName!.trim();
      await _prefs?.setString('farmerName', _farmerName);
    }
    await _prefs?.setBool('isAuthenticated', true);
    await _prefs?.setBool('isGuest', false);
    await _prefs?.setString('userEmail', _userEmail);
    await _prefs?.setString('avatarUrl', _avatarUrl);

    final idToken = account.authentication.idToken;
    if (idToken != null && idToken.isNotEmpty) {
      final session = await _supabase.signInWithGoogleIdToken(idToken);
      _supabase.accessToken = session.accessToken;
      _supabaseUserId = session.userId;
      await _prefs?.setString('supabaseUserId', _supabaseUserId);
      await _prefs?.setString('supabaseAccessToken', session.accessToken);
      if (session.refreshToken.isNotEmpty) {
        await _prefs?.setString('supabaseRefreshToken', session.refreshToken);
      }
      notifyListeners();
      await syncProfileToSupabase();
      await Future.wait([
        fetchForumPosts(),
        fetchSupabaseUserData(),
      ]);
      return;
    }
    notifyListeners();
  }

  Future<void> signInWithGoogle({required String name, required String email}) async {
    _isAuthenticated = true;
    _isGuest = false;
    _userEmail = email.trim();
    if (name.trim().isNotEmpty) {
      _farmerName = name.trim();
      await _prefs?.setString('farmerName', _farmerName);
    }
    await _prefs?.setBool('isAuthenticated', true);
    await _prefs?.setBool('isGuest', false);
    await _prefs?.setString('userEmail', _userEmail);
    notifyListeners();
  }

  Future<void> signInAsGuest() async {
    _isAuthenticated = true;
    _isGuest = true;
    _userEmail = '';
    await _prefs?.setBool('isAuthenticated', true);
    await _prefs?.setBool('isGuest', true);
    await _prefs?.setString('userEmail', '');
    notifyListeners();
  }

  void _initDeepLinks() {
    try {
      final appLinks = AppLinks();
      appLinks.getInitialLink().then((uri) {
        if (uri != null) completeSupabaseOAuthCallback(uri);
      }).catchError((_) {});
      appLinks.uriLinkStream.listen((uri) {
        completeSupabaseOAuthCallback(uri);
      }, onError: (_) {});
    } catch (_) {}
  }

  Future<bool> completeSupabaseOAuthCallback(Uri uri) async {
    if (uri.scheme != 'anvx' || uri.host != 'login-callback') return false;
    final fragParams = uri.fragment.isNotEmpty ? Uri.splitQueryString(uri.fragment) : <String, String>{};
    final accessToken = fragParams['access_token'] ?? uri.queryParameters['access_token'] ?? '';
    final refreshToken = fragParams['refresh_token'] ?? uri.queryParameters['refresh_token'] ?? '';
    if (accessToken.isEmpty) return false;

    try {
      final session = await _supabase.fetchUserFromAccessToken(
        accessToken,
        refreshToken: refreshToken,
      );
      _supabase.accessToken = session.accessToken;
      _supabaseUserId = session.userId;
      _isAuthenticated = true;
      _isGuest = false;
      _userEmail = session.email;
      if (session.farmerName.isNotEmpty) {
        _farmerName = session.farmerName;
        await _prefs?.setString('farmerName', _farmerName);
      }
      await _prefs?.setBool('isAuthenticated', true);
      await _prefs?.setBool('isGuest', false);
      await _prefs?.setString('userEmail', _userEmail);
      await _prefs?.setString('supabaseUserId', _supabaseUserId);
      await _prefs?.setString('supabaseAccessToken', session.accessToken);
      notifyListeners();
      await syncProfileToSupabase();
      await Future.wait([
        fetchForumPosts(),
        fetchSupabaseUserData(),
      ]);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> signInWithSupabase({
    required String email,
    required String password,
  }) async {
    final session = await _supabase.signInWithEmail(email: email, password: password);
    _supabase.accessToken = session.accessToken;
    _supabaseUserId = session.userId;
    _isAuthenticated = true;
    _isGuest = false;
    _userEmail = session.email;
    if (session.farmerName.isNotEmpty) {
      _farmerName = session.farmerName;
      await _prefs?.setString('farmerName', _farmerName);
    }
    await _prefs?.setBool('isAuthenticated', true);
    await _prefs?.setBool('isGuest', false);
    await _prefs?.setString('userEmail', _userEmail);
    await _prefs?.setString('supabaseUserId', _supabaseUserId);
    await _prefs?.setString('supabaseAccessToken', session.accessToken);
    if (session.refreshToken.isNotEmpty) {
      await _prefs?.setString('supabaseRefreshToken', session.refreshToken);
    }
    notifyListeners();
    await syncProfileToSupabase();
    await Future.wait([
      fetchForumPosts(),
      fetchSupabaseUserData(),
    ]);
  }

  Future<bool> signUpWithSupabase({
    required String email,
    required String password,
    required String farmerName,
  }) async {
    final session = await _supabase.signUpWithEmail(
      email: email,
      password: password,
      farmerName: farmerName,
    );
    _isGuest = false;
    _userEmail = session.email;
    if (farmerName.trim().isNotEmpty) {
      _farmerName = farmerName.trim();
      await _prefs?.setString('farmerName', _farmerName);
    }
    if (session.accessToken.isNotEmpty) {
      _supabase.accessToken = session.accessToken;
      _supabaseUserId = session.userId;
      _isAuthenticated = true;
      await _prefs?.setBool('isAuthenticated', true);
      await _prefs?.setBool('isGuest', false);
      await _prefs?.setString('userEmail', _userEmail);
      await _prefs?.setString('supabaseUserId', _supabaseUserId);
      await _prefs?.setString('supabaseAccessToken', session.accessToken);
      notifyListeners();
      await syncProfileToSupabase();
      return true; // Signed in immediately
    }
    notifyListeners();
    return false; // Email confirmation required
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn.instance.signOut();
    } catch (_) {}
    await _supabase.signOut();
    _supabase.accessToken = '';
    _supabaseUserId = '';
    _isAuthenticated = false;
    _isGuest = false;
    _userEmail = '';
    _avatarUrl = '';
    await _prefs?.setBool('isAuthenticated', false);
    await _prefs?.setBool('isGuest', false);
    await _prefs?.setString('userEmail', '');
    await _prefs?.remove('avatarUrl');
    await _prefs?.remove('supabaseUserId');
    await _prefs?.remove('supabaseAccessToken');
    await _prefs?.remove('supabaseRefreshToken');
    notifyListeners();
  }

  Future<List<OrchardLocation>> searchRegions(String query) async {
    final q = query.trim();
    if (q.length < 2) return [];
    try {
      final uri = Uri.https('geocoding-api.open-meteo.com', '/v1/search', {
        'name': q,
        'count': '8',
        'language': 'en',
        'format': 'json',
      });
      final resp = await http.get(uri).timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final data = jsonDecode(resp.body) as Map<String, dynamic>;
        final results = data['results'] as List<dynamic>? ?? [];
        return results.map((raw) {
          final r = Map<String, dynamic>.from(raw as Map);
          final name = (r['name'] ?? q).toString();
          final admin2 = (r['admin2'] ?? '').toString();
          final admin1 = (r['admin1'] ?? '').toString();
          final sub = [admin2, admin1].where((s) => s.isNotEmpty).join(', ');
          return OrchardLocation(
            name: name,
            lat: (r['latitude'] as num).toDouble(),
            lon: (r['longitude'] as num).toDouble(),
            apmc: sub.isNotEmpty ? sub : '$name APMC',
          );
        }).toList();
      }
    } catch (_) {}
    return [];
  }

  Future<void> fetchLiveWeather() async {
    if (_weatherLoading) return;
    _weatherLoading = true;
    _weatherError = null;
    notifyListeners();

    try {
      final loc = currentLocation;
      final uri = Uri.parse(
        'https://api.open-meteo.com/v1/forecast'
        '?latitude=${loc.lat}&longitude=${loc.lon}'
        '&current=temperature_2m,relative_humidity_2m,apparent_temperature,precipitation,weather_code,wind_speed_10m'
        '&hourly=precipitation_probability'
        '&forecast_days=1&timezone=auto',
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 8));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final current = data['current'] as Map<String, dynamic>?;
        final hourly = data['hourly'] as Map<String, dynamic>?;
        if (current != null) {
          final temp = (current['temperature_2m'] as num?)?.toDouble() ?? _weather.tempC;
          final apparent = (current['apparent_temperature'] as num?)?.toDouble() ?? temp;
          final hum = (current['relative_humidity_2m'] as num?)?.toInt() ?? _weather.humidity;
          final precip = (current['precipitation'] as num?)?.toDouble() ?? 0.0;
          final wind = (current['wind_speed_10m'] as num?)?.toDouble() ?? _weather.windKmh;
          final code = (current['weather_code'] as num?)?.toInt() ?? 0;

          int rainProb = _weather.rainChance;
          final probs = hourly?['precipitation_probability'] as List<dynamic>?;
          if (probs != null && probs.isNotEmpty) {
            final hourIdx = DateTime.now().hour.clamp(0, probs.length - 1);
            rainProb = (probs[hourIdx] as num?)?.toInt() ?? rainProb;
          }

          _weather = WeatherSnapshot(
            tempC: temp,
            apparentTempC: apparent,
            humidity: hum,
            windKmh: wind,
            precipitationMm: precip,
            rainChance: rainProb,
            condition: _describeWmoCode(code),
            updatedAt: DateTime.now(),
            isLive: true,
          );
          await _prefs?.setString('weatherCache', jsonEncode(_weather.toJson()));
        }
      } else {
        _weatherError = 'Weather server returned ${response.statusCode}';
      }
    } catch (_) {
      _weatherError = 'Offline • Showing last cached reading';
    } finally {
      _weatherLoading = false;
      notifyListeners();
    }
  }

  String _describeWmoCode(int code) {
    if (code == 0) return 'Clear & Sunny';
    if (code <= 3) return 'Partly Cloudy';
    if (code <= 48) return 'Misty / Foggy';
    if (code <= 67) return 'Light Rain';
    if (code <= 77) return 'Cool Showers';
    if (code <= 82) return 'Rain Showers';
    return 'Thunderstorm';
  }

  Future<void> updateProfile({
    String? farmerName,
    String? orchardName,
    String? locationName,
    double? lat,
    double? lon,
    double? acreage,
    String? cropVariety,
  }) async {
    bool locationChanged = false;
    if (farmerName != null && farmerName.trim().isNotEmpty) {
      _farmerName = farmerName.trim();
      await _prefs?.setString('farmerName', _farmerName);
    }
    if (orchardName != null && orchardName.trim().isNotEmpty) {
      _orchardName = orchardName.trim();
      await _prefs?.setString('orchardName', _orchardName);
    }
    if (locationName != null && locationName.trim().isNotEmpty) {
      if (locationName != _locationName || lat != null || lon != null) {
        _locationName = locationName.trim();
        await _prefs?.setString('locationName', _locationName);
        if (lat != null && lon != null) {
          _locationLat = lat;
          _locationLon = lon;
          await _prefs?.setDouble('locationLat', _locationLat);
          await _prefs?.setDouble('locationLon', _locationLon);
        }
        locationChanged = true;
      }
    }
    if (acreage != null && acreage > 0) {
      _acreage = acreage;
      await _prefs?.setDouble('acreage', _acreage);
    }
    if (cropVariety != null && cropVariety.trim().isNotEmpty) {
      _cropVariety = cropVariety.trim();
      await _prefs?.setString('cropVariety', _cropVariety);
    }
    notifyListeners();
    if (locationChanged) {
      await fetchLiveWeather();
    }
  }

  Future<void> toggleLanguage() async {
    _isMarathi = !_isMarathi;
    await _prefs?.setBool('isMarathi', _isMarathi);
    notifyListeners();
  }

  Future<void> toggleAlerts(bool value) async {
    _alertsEnabled = value;
    await _prefs?.setBool('alertsEnabled', _alertsEnabled);
    notifyListeners();
  }

  Future<void> toggleTemperatureUnit(bool useF) async {
    _useFahrenheit = useF;
    await _prefs?.setBool('useFahrenheit', _useFahrenheit);
    notifyListeners();
  }

  Future<void> toggleAreaUnit(bool useHa) async {
    _useHectares = useHa;
    await _prefs?.setBool('useHectares', _useHectares);
    notifyListeners();
  }

  Future<void> togglePriceUnit(bool showQtl) async {
    _showQuintalPrice = showQtl;
    await _prefs?.setBool('showQuintalPrice', _showQuintalPrice);
    notifyListeners();
  }

  Future<void> setReminderTime(String time) async {
    _reminderTime = time;
    await _prefs?.setString('reminderTime', _reminderTime);
    notifyListeners();
  }

  Future<void> setRainThreshold(int percent) async {
    _rainThreshold = percent.clamp(20, 95);
    await _prefs?.setInt('rainThreshold', _rainThreshold);
    notifyListeners();
  }

  String buildSummaryReport() {
    final pending = todayTasks.where((t) => t['done'] != true).length;
    return 'AnvX Orchard Summary\n'
        'Farmer: $_farmerName ($_orchardName)\n'
        'Location: $_locationName • ${formatArea(_acreage)} • $_cropVariety\n'
        'Weather: ${formatTemp(_weather.tempC)}, ${_weather.condition}, '
        'Humidity ${_weather.humidity}%, Rain ${_weather.rainChance}%\n'
        'Today Tasks: $pending pending / ${todayTasks.length} total\n'
        'Saved Diagnoses: ${_scanHistory.length}';
  }

  Future<void> toggleSectorA() async {
    _sectorAActive = !_sectorAActive;
    await _prefs?.setBool('sectorAActive', _sectorAActive);
    notifyListeners();
  }

  Future<void> toggleSectorB() async {
    _sectorBActive = !_sectorBActive;
    await _prefs?.setBool('sectorBActive', _sectorBActive);
    notifyListeners();
  }

  Future<void> setHomeCardVisibility(String key, bool value) async {
    switch (key) {
      case 'weather':
        _showWeatherOnHome = value;
        await _prefs?.setBool('showWeatherOnHome', value);
        break;
      case 'notes':
        _showNotesOnHome = value;
        await _prefs?.setBool('showNotesOnHome', value);
        break;
      case 'scan':
        _showScanOnHome = value;
        await _prefs?.setBool('showScanOnHome', value);
        break;
      case 'overview':
        _showOverviewOnHome = value;
        await _prefs?.setBool('showOverviewOnHome', value);
        break;
      case 'drip':
        _showDripOnHome = value;
        await _prefs?.setBool('showDripOnHome', value);
        break;
      case 'schedule':
        _showScheduleOnHome = value;
        await _prefs?.setBool('showScheduleOnHome', value);
        break;
      case 'market':
        _showMarketOnHome = value;
        await _prefs?.setBool('showMarketOnHome', value);
        break;
      case 'auto_location':
        _autoDetectLocation = value;
        await _prefs?.setBool('autoDetectLocation', value);
        break;
      case 'auto_mandi':
        _autoRefreshMandi = value;
        await _prefs?.setBool('autoRefreshMandi', value);
        break;
      case 'soil_sensors':
        _showSoilSensorsOnFarm = value;
        await _prefs?.setBool('showSoilSensorsOnFarm', value);
        break;
    }
    notifyListeners();
  }

  Future<void> toggleDarkMode(bool value) async {
    _isDarkMode = value;
    isDarkTheme = value;
    await _prefs?.setBool('isDarkMode', value);
    notifyListeners();
  }

  Future<void> setColorTheme(String themeId) async {
    if (_colorThemeId == themeId) return;
    _colorThemeId = themeId;
    activeThemeId = themeId;
    await _prefs?.setString('colorThemeId', themeId);
    notifyListeners();
  }

  Future<void> toggleTask(String dayKey, int index) async {
    final list = _schedules[dayKey];
    if (list == null || index < 0 || index >= list.length) return;
    list[index]['done'] = !(list[index]['done'] as bool? ?? false);
    await _saveSchedules();
    notifyListeners();
  }

  Future<void> addTask(String dayKey, String title, String time, String desc) async {
    _schedules.putIfAbsent(dayKey, () => []);
    _schedules[dayKey]!.add({
      'time': time.trim().isEmpty ? '08:00 AM' : time.trim(),
      'title': title.trim(),
      'desc': desc.trim().isEmpty ? 'Orchard task' : desc.trim(),
      'done': false,
    });
    await _saveSchedules();
    notifyListeners();
  }

  Future<void> deleteTask(String dayKey, int index) async {
    final list = _schedules[dayKey];
    if (list == null || index < 0 || index >= list.length) return;
    list.removeAt(index);
    await _saveSchedules();
    notifyListeners();
  }

  Future<void> _saveSchedules() async {
    await _prefs?.setString('schedules', jsonEncode(_schedules));
  }

  Future<void> addScanRecord(ScanRecord record) async {
    _scanHistory.insert(0, record);
    if (_scanHistory.length > 20) {
      _scanHistory = _scanHistory.sublist(0, 20);
    }
    await _prefs?.setString(
      'scanHistory',
      jsonEncode(_scanHistory.map((e) => e.toJson()).toList()),
    );
    notifyListeners();
  }

  Future<void> clearScanHistory() async {
    _scanHistory.clear();
    await _prefs?.remove('scanHistory');
    notifyListeners();
  }

  Future<void> setMandiConfig({
    String? apiKey,
    String? stateFilter,
    String? districtFilter,
    String? marketFilter,
    String? varietyFilter,
    String? dateFilter,
  }) async {
    if (apiKey != null) {
      _mandiApiKey = apiKey.trim();
      await _prefs?.setString('mandiApiKey', _mandiApiKey);
    }
    if (stateFilter != null) {
      _mandiStateFilter = stateFilter;
      await _prefs?.setString('mandiStateFilter', _mandiStateFilter);
    }
    if (districtFilter != null) {
      _mandiDistrictFilter = districtFilter.trim();
      await _prefs?.setString('mandiDistrictFilter', _mandiDistrictFilter);
    }
    if (marketFilter != null) {
      _mandiMarketFilter = marketFilter.trim();
      await _prefs?.setString('mandiMarketFilter', _mandiMarketFilter);
    }
    if (varietyFilter != null) {
      _mandiVarietyFilter = varietyFilter.trim();
      await _prefs?.setString('mandiVarietyFilter', _mandiVarietyFilter);
    }
    if (dateFilter != null) {
      _mandiDateFilter = dateFilter.trim();
      await _prefs?.setString('mandiDateFilter', _mandiDateFilter);
    }
    notifyListeners();
    if (_mandiApiKey.isNotEmpty) {
      await fetchLiveMandiPrices();
    }
  }

  Future<void> fetchLiveMandiPrices({String? commodityFilter}) async {
    if (_mandiLoading) return;
    _mandiLoading = true;
    _mandiError = null;
    notifyListeners();

    try {
      // 1. Keyless public Agmarknet 2.0 directory sync (https://agmarknet.gov.in/)
      final agUri = Uri.parse('https://api.agmarknet.gov.in/v1/daily-price-arrival/filters');
      final agResp = await http.get(
        agUri,
        headers: const {
          'Origin': 'https://agmarknet.gov.in',
          'Referer': 'https://agmarknet.gov.in/',
          'User-Agent': 'Mozilla/5.0',
        },
      ).timeout(const Duration(seconds: 8));

      if (agResp.statusCode == 200) {
        final agData = jsonDecode(agResp.body) as Map<String, dynamic>;
        final dataObj = agData['data'] as Map<String, dynamic>?;
        if (dataObj != null) {
          _parseAgmarknetFilters(dataObj);
          await _prefs?.setString('agmarknetFiltersCache', jsonEncode(dataObj));
        }
      }

      // 2. If user also configured a data.gov.in key, fetch live daily modal/min/max prices
      if (_mandiApiKey.isEmpty) {
        _mandiError = _agmarknetMarketCount > 0
            ? 'Connected to agmarknet.gov.in ($_agmarknetMarketCount APMCs). Price report requires CAPTCHA or optional data.gov.in key.'
            : 'Showing cached APMC rates';
        return;
      }

      final queryParams = <String, String>{
        'api-key': _mandiApiKey,
        'format': 'json',
        'limit': '50',
      };
      if (_mandiStateFilter.isNotEmpty && _mandiStateFilter != 'All') {
        queryParams['filters[state]'] = _mandiStateFilter;
      }
      if (_mandiDistrictFilter.isNotEmpty) {
        queryParams['filters[district]'] = _mandiDistrictFilter;
      }
      if (_mandiMarketFilter.isNotEmpty) {
        queryParams['filters[market]'] = _mandiMarketFilter;
      }
      if (_mandiVarietyFilter.isNotEmpty) {
        queryParams['filters[variety]'] = _mandiVarietyFilter;
      }
      if (_mandiDateFilter.isNotEmpty) {
        queryParams['filters[arrival_date]'] = _mandiDateFilter;
      }
      if (commodityFilter != null && commodityFilter.isNotEmpty && commodityFilter != 'All') {
        queryParams['filters[commodity]'] = commodityFilter;
      }

      final uri = Uri.https(
        'api.data.gov.in',
        '/resource/9ef84268-d588-465a-a308-a864a43d0070',
        queryParams,
      );
      final response = await http.get(uri).timeout(const Duration(seconds: 15));
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body) as Map<String, dynamic>;
        final records = data['records'] as List<dynamic>? ?? [];
        if (records.isEmpty) {
          _mandiError = 'No Agmarknet records found for this region/crop filter';
        } else {
          final parsed = records.map((raw) {
            final r = Map<String, dynamic>.from(raw as Map);
            return MandiPriceRecord(
              commodity: (r['commodity'] ?? 'Crop').toString(),
              variety: (r['variety'] ?? 'FAQ').toString(),
              market: (r['market'] ?? 'APMC').toString(),
              district: (r['district'] ?? '').toString(),
              state: (r['state'] ?? '').toString(),
              minPricePerQtl: double.tryParse((r['min_price'] ?? '0').toString()) ?? 0,
              maxPricePerQtl: double.tryParse((r['max_price'] ?? '0').toString()) ?? 0,
              modalPricePerQtl: double.tryParse((r['modal_price'] ?? '0').toString()) ?? 0,
              arrivalDate: (r['arrival_date'] ?? 'Today').toString(),
              isLive: true,
            );
          }).toList();

          // Prioritize primary crop first, then nearer mandis
          final prefCrop = primaryCropKeyword.toLowerCase();
          parsed.sort((a, b) {
            final aPref = a.commodity.toLowerCase().contains(prefCrop) ? 0 : 1;
            final bPref = b.commodity.toLowerCase().contains(prefCrop) ? 0 : 1;
            if (aPref != bPref) return aPref.compareTo(bPref);
            final aNear = _nearbyMandiScore(a);
            final bNear = _nearbyMandiScore(b);
            return aNear.compareTo(bNear);
          });

          _mandiPrices = parsed;
          final now = DateTime.now();
          _mandiLastUpdated =
              '${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year}';
          await _prefs?.setString('mandiLastUpdated', _mandiLastUpdated);
          await _prefs?.setString(
            'mandiCache',
            jsonEncode(_mandiPrices.map((e) => e.toJson()).toList()),
          );
        }
      } else {
        _mandiError = 'Agmarknet API returned ${response.statusCode} • Showing cached rates';
      }
    } catch (_) {
      _mandiError = 'Network error • Showing cached mandi rates';
    } finally {
      _mandiLoading = false;
      notifyListeners();
    }
  }

  void _parseAgmarknetFilters(Map<String, dynamic> dataObj) {
    List<Map<String, dynamic>> asList(String key) =>
        (dataObj[key] as List<dynamic>? ?? const [])
            .map((e) => Map<String, dynamic>.from(e as Map))
            .toList();

    _agStates = asList('state_data');
    _agDistricts = asList('district_data');
    _agMarkets = asList('market_data');
    _agCommodities = asList('cmdt_data');
    _agVarieties = asList('variety_data');
    _agmarknetMarketCount = _agMarkets.length;
  }

  Future<void> ensureAgmarknetFiltersLoaded() async {
    if (_agStates.isNotEmpty) return;
    try {
      final agUri = Uri.parse('https://api.agmarknet.gov.in/v1/daily-price-arrival/filters');
      final agResp = await http.get(
        agUri,
        headers: const {
          'Origin': 'https://agmarknet.gov.in',
          'Referer': 'https://agmarknet.gov.in/',
          'User-Agent': 'Mozilla/5.0',
        },
      ).timeout(const Duration(seconds: 10));
      if (agResp.statusCode == 200) {
        final agData = jsonDecode(agResp.body) as Map<String, dynamic>;
        final dataObj = agData['data'] as Map<String, dynamic>?;
        if (dataObj != null) {
          _parseAgmarknetFilters(dataObj);
          await _prefs?.setString('agmarknetFiltersCache', jsonEncode(dataObj));
          notifyListeners();
        }
      }
    } catch (_) {}
  }

  int _nearbyMandiScore(MandiPriceRecord rec) {
    final text = '${rec.market} ${rec.district}'.toLowerCase();
    for (int i = 0; i < _nearbyMandiNames.length; i++) {
      if (text.contains(_nearbyMandiNames[i])) return i;
    }
    return 999;
  }

  Future<void> addNote(String text, {bool isPinned = false, String category = 'General'}) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    _notes.insert(
      0,
      OrchardNote(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        text: clean,
        category: category,
        isPinned: isPinned,
        createdAt: DateTime.now(),
      ),
    );
    await _saveNotes();
    notifyListeners();
  }

  Future<void> updateNote(String id, String text, {bool? isPinned, String? category}) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    final old = _notes[idx];
    _notes[idx] = OrchardNote(
      id: old.id,
      text: text.trim().isEmpty ? old.text : text.trim(),
      category: category ?? old.category,
      isPinned: isPinned ?? old.isPinned,
      createdAt: old.createdAt,
    );
    await _saveNotes();
    notifyListeners();
  }

  Future<void> toggleNotePin(String id) async {
    final idx = _notes.indexWhere((n) => n.id == id);
    if (idx == -1) return;
    final old = _notes[idx];
    _notes[idx] = OrchardNote(
      id: old.id,
      text: old.text,
      category: old.category,
      isPinned: !old.isPinned,
      createdAt: old.createdAt,
    );
    await _saveNotes();
    notifyListeners();
  }

  Future<void> deleteNote(String id) async {
    _notes.removeWhere((n) => n.id == id);
    await _saveNotes();
    notifyListeners();
  }

  Future<void> _saveNotes() async {
    await _prefs?.setString(
      'orchardNotes',
      jsonEncode(_notes.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> addYieldExpenseEntry({
    required YieldExpenseType type,
    required String title,
    required String category,
    required double amountInr,
    double quantityKg = 0.0,
    String sector = 'Full Orchard',
    String paymentMode = 'Cash',
    String partyName = '',
    String note = '',
    DateTime? date,
  }) async {
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;
      final entry = YieldExpenseEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        type: type,
        title: cleanTitle,
        category: category,
        amountInr: amountInr,
        quantityKg: quantityKg,
        sector: sector,
        paymentMode: paymentMode,
        partyName: partyName.trim(),
        note: note.trim(),
        date: date ?? DateTime.now(),
      );
      _yieldExpenseLogs.insert(0, entry);
      await _saveYieldExpenseLogs();
      notifyListeners();
      if (hasSupabaseSession) {
        try {
          await _supabase.upsertYieldExpenseLog(entry.toSupabaseJson(_supabaseUserId));
        } catch (_) {}
      }
  }

  Future<void> updateYieldExpenseEntry({
    required String id,
    required YieldExpenseType type,
    required String title,
    required String category,
    required double amountInr,
    double quantityKg = 0.0,
    String sector = 'Full Orchard',
    String paymentMode = 'Cash',
    String partyName = '',
    String note = '',
    required DateTime date,
  }) async {
    final idx = _yieldExpenseLogs.indexWhere((e) => e.id == id);
    if (idx == -1) return;
    final cleanTitle = title.trim();
    if (cleanTitle.isEmpty) return;
    final updated = YieldExpenseEntry(
      id: id,
      type: type,
      title: cleanTitle,
      category: category,
      amountInr: amountInr,
      quantityKg: quantityKg,
      sector: sector,
      paymentMode: paymentMode,
      partyName: partyName.trim(),
      note: note.trim(),
      date: date,
    );
    _yieldExpenseLogs[idx] = updated;
    await _saveYieldExpenseLogs();
    notifyListeners();
    if (hasSupabaseSession) {
      try {
        await _supabase.upsertYieldExpenseLog(updated.toSupabaseJson(_supabaseUserId));
      } catch (_) {}
    }
  }

  Future<void> deleteYieldExpenseEntry(String id) async {
    _yieldExpenseLogs.removeWhere((e) => e.id == id);
    await _saveYieldExpenseLogs();
    notifyListeners();
    if (hasSupabaseSession) {
      try {
        await _supabase.deleteYieldExpenseLog(id);
      } catch (_) {}
    }
  }

  Future<void> addOrchard(String name) async {
    final clean = name.trim();
    if (clean.isEmpty || _orchards.contains(clean)) return;
    _orchards.add(clean);
    await _prefs?.setStringList('orchardsList', _orchards);
    notifyListeners();
    await syncProfileToSupabase();
  }

  Future<void> renameOrchard(int index, String newName) async {
    final clean = newName.trim();
    if (clean.isEmpty || index < 0 || index >= _orchards.length) return;
    _orchards[index] = clean;
    await _prefs?.setStringList('orchardsList', _orchards);
    notifyListeners();
    await syncProfileToSupabase();
  }

  Future<void> removeOrchard(int index) async {
    if (index < 0 || index >= _orchards.length || _orchards.length <= 1) return;
    _orchards.removeAt(index);
    await _prefs?.setStringList('orchardsList', _orchards);
    notifyListeners();
    await syncProfileToSupabase();
  }

  Future<void> _saveYieldExpenseLogs() async {
    await _prefs?.setString(
      'yieldExpenseLogs',
      jsonEncode(_yieldExpenseLogs.map((e) => e.toJson()).toList()),
    );
  }

  Future<void> resetDemoData() async {
    _schedules = {};
    _scanHistory.clear();
    _notes.clear();
    _yieldExpenseLogs.clear();
    await _saveSchedules();
    await _saveNotes();
    await _saveYieldExpenseLogs();
    await _prefs?.remove('scanHistory');
    notifyListeners();
  }

  Future<void> configureSupabase(String url, String anonKey) async {
    _supabase.url = url.trim();
    _supabase.anonKey = anonKey.trim();
    await _prefs?.setString('supabaseUrl', _supabase.url);
    await _prefs?.setString('supabaseAnonKey', _supabase.anonKey);
    notifyListeners();
    if (_supabase.isConfigured) {
      await syncProfileToSupabase();
      await fetchForumPosts();
    }
  }

  String get _profileId {
    if (_userEmail.trim().isNotEmpty) return _userEmail.trim().toLowerCase();
    return 'farmer_${_farmerName.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_')}';
  }

  Future<void> syncProfileToSupabase() async {
    if (!_supabase.isConfigured || !_supabase.hasSession) return;
    try {
      await _supabase.upsertProfile(
        id: _profileId,
        userId: _supabaseUserId,
        farmerName: _farmerName,
        orchardName: _orchardName,
        locationName: _locationName,
        cropVariety: _cropVariety,
        acreage: _acreage,
        email: _userEmail,
        soilType: _soilType,
        orchards: _orchards,
      );
    } catch (_) {}
  }

  Future<void> fetchSupabaseUserData() async {
    if (!_supabase.isConfigured || !hasSupabaseSession) return;
    try {
      final profile = await _supabase.fetchProfile(_profileId);
      if (profile != null) {
        _farmerName = (profile['farmer_name'] as String?) ?? _farmerName;
        _orchardName = (profile['orchard_name'] as String?) ?? _orchardName;
        _locationName = (profile['location_name'] as String?) ?? _locationName;
        _cropVariety = (profile['crop_variety'] as String?) ?? _cropVariety;
        _acreage = (profile['acreage'] as num?)?.toDouble() ?? _acreage;
        _soilType = (profile['soil_type'] as String?) ?? _soilType;
        final rawOrchards = profile['orchards'] as List<dynamic>?;
        if (rawOrchards != null && rawOrchards.isNotEmpty) {
          _orchards = rawOrchards.map((e) => e.toString()).toList();
          await _prefs?.setStringList('orchardsList', _orchards);
        }
        await _prefs?.setString('farmerName', _farmerName);
        await _prefs?.setString('orchardName', _orchardName);
        await _prefs?.setString('locationName', _locationName);
        await _prefs?.setString('cropVariety', _cropVariety);
        await _prefs?.setDouble('acreage', _acreage);
        await _prefs?.setString('soilType', _soilType);
      }
      final remoteLogs = await _supabase.fetchYieldExpenseLogs(_supabaseUserId);
      if (remoteLogs.isNotEmpty) {
        _yieldExpenseLogs = remoteLogs
            .map((e) => YieldExpenseEntry.fromSupabaseJson(e))
            .toList();
        await _saveYieldExpenseLogs();
      }
      notifyListeners();
    } catch (_) {}
  }

  Future<void> fetchForumPosts() async {
    _forumLoading = true;
    _forumError = null;
    notifyListeners();
    try {
      if (_supabase.isConfigured) {
        final remote = await _supabase.fetchPosts();
        if (remote.isNotEmpty) {
          final existingById = {for (final p in _forumPosts) p.id: p};
          _forumPosts = remote
              .map((p) => p.copyWith(replies: existingById[p.id]?.replies ?? const []))
              .toList();
          await _saveForumPosts();
        }
      }
    } catch (e) {
      _forumError = 'Using local cache';
    } finally {
      _forumLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPostReplies(String postId) async {
    if (!_supabase.isConfigured) return;
    try {
      final replies = await _supabase.fetchReplies(postId);
      final idx = _forumPosts.indexWhere((p) => p.id == postId);
      if (idx != -1) {
        _forumPosts[idx] = _forumPosts[idx].copyWith(
          replies: replies,
          replyCount: replies.length,
        );
        await _saveForumPosts();
        notifyListeners();
      }
    } catch (_) {}
  }

  Future<void> createForumPost({
    required String category,
    required String title,
    required String body,
    String imageUrl = '',
  }) async {
    final cleanTitle = title.trim();
    final cleanBody = body.trim();
    if (cleanTitle.isEmpty || (cleanBody.isEmpty && imageUrl.isEmpty)) return;

    final post = ForumPost(
      id: 'post_${DateTime.now().millisecondsSinceEpoch}',
      authorName: _farmerName,
      authorLocation: '$_locationName • ${_cropVariety.split(' ').first}',
      category: category,
      title: cleanTitle,
      body: cleanBody,
      imageUrl: imageUrl,
      replyCount: 0,
      createdAt: DateTime.now(),
      replies: const [],
    );
    _forumPosts.insert(0, post);
    await _saveForumPosts();
    notifyListeners();

    if (_supabase.isConfigured && _supabase.hasSession) {
      try {
        await _supabase.createPost(post, userId: _supabaseUserId);
      } catch (_) {
        _forumError = 'Saved locally; Supabase sync pending';
        notifyListeners();
      }
    }
  }

  Future<void> replyToForumPost({
    required String postId,
    required String body,
    String imageUrl = '',
  }) async {
    final cleanBody = body.trim();
    if (cleanBody.isEmpty && imageUrl.isEmpty) return;
    final idx = _forumPosts.indexWhere((p) => p.id == postId);
    if (idx == -1) return;

    final reply = ForumReply(
      id: 'rep_${DateTime.now().millisecondsSinceEpoch}',
      postId: postId,
      authorName: _farmerName,
      authorLocation: _locationName,
      body: cleanBody,
      imageUrl: imageUrl,
      createdAt: DateTime.now(),
    );
    final updatedReplies = [..._forumPosts[idx].replies, reply];
    _forumPosts[idx] = _forumPosts[idx].copyWith(
      replies: updatedReplies,
      replyCount: updatedReplies.length,
    );
    await _saveForumPosts();
    notifyListeners();

    if (_supabase.isConfigured && _supabase.hasSession) {
      try {
        await _supabase.createReply(reply, updatedReplies.length, userId: _supabaseUserId);
      } catch (_) {
        _forumError = 'Reply saved locally; Supabase sync pending';
        notifyListeners();
      }
    }
  }

  Future<void> _saveForumPosts() async {
    await _prefs?.setString(
      'forumPostsCache',
      jsonEncode(_forumPosts.map((e) => e.toJson()).toList()),
    );
  }
}
