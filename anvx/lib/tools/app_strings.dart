import 'package:anvx/services/app_state.dart';

/// Centralized English <-> Marathi string lookup for AnvX.
class S {
  S._();

  static bool get mr => AppState.instance.isMarathi;

  static String t(String key) {
    final pair = _strings[key];
    if (pair == null) return key;
    return mr ? pair.$2 : pair.$1;
  }

  static String pick(String en, String mrText) => mr ? mrText : en;

  static String data(String raw) {
    if (!mr) return raw;
    final clean = raw.trim();
    if (clean.isEmpty) return raw;
    if (_dataMap.containsKey(clean)) return _dataMap[clean]!;
    var out = clean;
    _dataMap.forEach((en, mrVal) {
      if (out.contains(en)) {
        out = out.replaceAll(en, mrVal);
      }
    });
    // If ASCII letters remain (e.g. custom location/variety/market), transliterate to Devanagari
    if (RegExp(r'[A-Za-z]').hasMatch(out)) {
      out = out.split(' ').map((w) {
        if (_dataMap.containsKey(w)) return _dataMap[w]!;
        if (RegExp(r'^[A-Za-z]+$').hasMatch(w)) return _toDevanagari(w);
        return w;
      }).join(' ');
    }
    return out;
  }

  static String name(String raw) {
    if (!mr) return raw;
    final clean = raw.trim();
    if (clean.isEmpty) return raw;
    if (_dataMap.containsKey(clean)) return _dataMap[clean]!;
    return clean.split(RegExp(r'\s+')).map((w) {
      if (_dataMap.containsKey(w)) return _dataMap[w]!;
      return RegExp(r'[A-Za-z]').hasMatch(w) ? _toDevanagari(w) : w;
    }).join(' ');
  }

  static String _toDevanagari(String word) {
    final lower = word.toLowerCase();
    if (lower.isEmpty) return word;
    const vowels = {
      'aa': 'आ', 'ai': 'ऐ', 'au': 'औ', 'ee': 'ई', 'oo': 'ऊ',
      'a': 'अ', 'e': 'ए', 'i': 'इ', 'o': 'ओ', 'u': 'उ',
    };
    const matras = {
      'aa': 'ा', 'ai': 'ै', 'au': 'ौ', 'ee': 'ी', 'oo': 'ू',
      'a': '', 'e': 'े', 'i': 'ि', 'o': 'ो', 'u': 'ु',
    };
    const cons = {
      'ksh': 'क्ष', 'dny': 'ज्ञ', 'shr': 'श्र',
      'kh': 'ख', 'gh': 'घ', 'ch': 'च', 'jh': 'झ',
      'th': 'थ', 'dh': 'ध', 'ph': 'फ', 'bh': 'भ', 'sh': 'श',
      'k': 'क', 'g': 'ग', 'c': 'क', 'j': 'ज', 't': 'त',
      'd': 'द', 'n': 'न', 'p': 'प', 'f': 'फ', 'b': 'ब',
      'm': 'म', 'y': 'य', 'r': 'र', 'l': 'ल', 'v': 'व',
      'w': 'व', 's': 'स', 'h': 'ह', 'z': 'झ', 'q': 'क', 'x': 'क्स',
    };
    final sb = StringBuffer();
    int idx = 0;
    bool prevCons = false;
    while (idx < lower.length) {
      String? matchedV;
      for (final k in const ['aa', 'ai', 'au', 'ee', 'oo', 'a', 'e', 'i', 'o', 'u']) {
        if (lower.startsWith(k, idx)) {
          matchedV = k;
          break;
        }
      }
      if (matchedV != null) {
        if (prevCons) {
          sb.write(matras[matchedV]);
        } else {
          sb.write(vowels[matchedV]);
        }
        idx += matchedV.length;
        prevCons = false;
        continue;
      }
      String? matchedC;
      for (final k in cons.keys) {
        if (lower.startsWith(k, idx)) {
          matchedC = k;
          break;
        }
      }
      if (matchedC != null) {
        if (prevCons) sb.write('्');
        sb.write(cons[matchedC]);
        idx += matchedC.length;
        prevCons = true;
        continue;
      }
      sb.write(word[idx]);
      idx++;
      prevCons = false;
    }
    return sb.toString();
  }

  static String scan(String raw) {
    if (!mr) return raw;
    final clean = raw.trim();
    if (_scanMap.containsKey(clean)) return _scanMap[clean]!;
    return data(clean);
  }

  static const Map<String, String> _scanMap = {
    'Healthy Fruit': 'निरोगी फळ',
    'Healthy Fruit (Grade A)': 'निरोगी फळ (ग्रेड A)',
    'Optimal Health': 'उत्तम आरोग्य',
    'None': 'काहीही नाही',
    '100% Potential': '१००% उत्पादन क्षमता',
    '0 Days': '० दिवस',
    'Uniform crimson-red rind, firm skin, absence of micro-lesions, no fruit borer punctures or cercospora pinholes.':
        'एकसमान गडद लाल साल, घट्ट फळ, कोणतेही डाग नाहीत, फळ पोखरणाऱ्या अळीचे किंवा ठिपक्यांचे छिद्र नाही.',
    'Maintain balanced drip irrigation (45L/tree/day). Routine preventive spray with Seaweed Extract (2 ml/L) + Chelated Calcium.':
        'संतुलित पाणी व्यवस्थापन ठेवा (४५ लि./झाड/दिवस). प्रतिबंधात्मक म्हणून सीव्हीड अर्क (२ मिली/लि.) + चिलेटेड कॅल्शियमची फवारणी करा.',
    'Trichoderma viride soil drenching once a month for root vigor.':
        'मुळांच्या मजबुतीसाठी महिन्यातून एकदा ट्रायकोडर्मा व्हिरीडीची आळवणी करा.',
    'Bacterial Blight': 'तेल्या रोग (जिवाणू करपा)',
    'Bacterial Blight (Telya)': 'तेल्या रोग (जिवाणू करपा)',
    'Critical • High Contagion': 'गंभीर • झपाट्याने पसरणारा',
    'Severe (Wind/Rain)': 'तीव्र (वारा/पाऊस)',
    '-35% Market Value': '-३५% बाजारभाव घट',
    '15 Days': '१५ दिवस',
    'Dark oily water-soaked triangular lesions radiating across the fruit calyx, deep rind splitting with bacterial ooze exudate.':
        'फळाच्या सालीवर गडद तेलकट पाणचट त्रिकोणी डाग, खोल तडे आणि त्यातून चिकट स्राव येणे.',
    'Spray Streptocycline (0.5 g/L) + Copper Oxychloride 50 WP (2.5 g/L). Prune and incinerate infected fruit immediately.':
        'स्ट्रेप्टोसायक्लिन (०.५ ग्रॅम/लि.) + कॉपर ऑक्सिक्लोराईड ५० WP (२.५ ग्रॅम/लि.) ची फवारणी करा. बाधित फळे त्वरित काढून नष्ट करा.',
    'Bacticide bio-formulation + 1% Bordeaux mixture post-pruning.':
        'छाटणीनंतर बॅक्टिसाइड जैविक द्रावण + १% बोर्डो मिश्रणाची फवारणी करा.',
    'Anthracnose': 'अँथ्रॅकनोज (फळ सड)',
    'Anthracnose Fungal Spot': 'अँथ्रॅकनोज बुरशीजन्य डाग',
    'Moderate • Action Needed': 'मध्यम • उपाययोजना आवश्यक',
    'Moderate (Humid)': 'मध्यम (दमट हवामान)',
    '-15% Cosmetic Loss': '-१५% प्रतवारी नुकसान',
    '10 Days': '१० दिवस',
    'Circular sunken brownish-black spots that coalesce into depressed lesions with pinkish spore masses under humid conditions.':
        'गोलाकार खोलगट तपकिरी-काळे डाग जे दमट हवामानात एकत्र येऊन गुलाबी बुरशीचे थर तयार करतात.',
    'Foliar spray with Difenoconazole 25% EC (1 ml/L) or Azoxystrobin 23% SC (1 ml/L) in early morning hours.':
        'सकाळच्या वेळी डायफेनोकोनाझोल २५% EC (१ मिली/लि.) किंवा अ‍ॅझोक्सिस्ट्रोबिन २३% SC (१ मिली/लि.) ची फवारणी करा.',
    'Pseudomonas fluorescens (5 ml/L) bio-fungicide weekly spray.':
        'दर आठवड्याला स्यूडोमोनास फ्लुरोसेन्स (५ मिली/लि.) जैविक बुरशीनाशकाची फवारणी करा.',
    'Fruit Borer': 'फळ पोखरणारी अळी',
    'Fruit Borer (Virachola)': 'फळ पोखरणारी अळी (सुरया फुलपाखरू)',
    'High • Larval Attack': 'जास्त • अळीचा प्रादुर्भाव',
    'Orchard-Wide': 'संपूर्ण बागेत',
    '-50% Rejection': '-५०% माल नाकारला जाणे',
    '7 Days': '७ दिवस',
    'Entry pinholes plugged with brown excreta (frass) near calyx; internal aril rot followed by secondary fungal rot.':
        'फळाच्या देठाजवळ अळीने पाडलेले छिद्र व तपकिरी विष्ठा; आतील दाणे सडून दुय्यम बुरशी लागणे.',
    'Spray Chlorantraniliprole 18.5% SC (0.3 ml/L) or Emamectin Benzoate 5% SG (0.4 g/L). Cover fruits with butter paper bags.':
        'क्लोरँट्रानिलीप्रोल १८.५% SC (०.३ मिली/लि.) किंवा इमामेक्टिन बेंझोएट ५% SG (०.४ ग्रॅम/लि.) फवारा. फळांना बटर पेपर बॅग लावा.',
    'Install 10 Pheromone Delta Traps per acre + Neem seed kernel extract (NSKE 5%).':
        'प्रती एकर १० कामगंध सापळे बसवा + ५% निंबोळी अर्काची फवारणी करा.',
    'Cercospora': 'सरकोस्पोरा (काळा ठिपका)',
    'Cercospora Black Spot': 'सरकोस्पोरा काळा ठिपका',
    'Mild • Early Stage': 'सौम्य • सुरुवातीची अवस्था',
    'Low (Airborne)': 'कमी (हवेद्वारे)',
    '-5% Cosmetic': '-५% बाह्य डाग',
    '12 Days': '१२ दिवस',
    'Minute reddish-brown spots with pale centers on the fruit rind; spots may turn necrotic during continuous cloudy spells.':
        'फळाच्या सालीवर फिकट मध्य असलेले लहान लालसर-तपकिरी ठिपके; सतत ढगाळ हवामानात डाग वाढतात.',
    'Spray Mancozeb 75% WP (2.5 g/L) or Carbendazim 50% WP (1 g/L) thoroughly wetting the fruit canopy.':
        'मॅन्कोझेब ७५% WP (२.५ ग्रॅम/लि.) किंवा कार्बेन्डाझिम ५०% WP (१ ग्रॅम/लि.) ची फवारणी संपूर्ण झाडावर करा.',
    '0.5% Bordeaux mixture spray post monsoon showers.':
        'पावसाच्या सरींनंतर ०.५% बोर्डो मिश्रणाची फवारणी करा.',
    'Alternaria': 'अल्टरनेरिया (काळी सड)',
    'Alternaria Fruit Spot': 'अल्टरनेरिया फळ डाग',
    'Moderate • Fungal Rot': 'मध्यम • बुरशीजन्य सड',
    '-20% Market Value': '-२०% बाजारभाव घट',
    'Small circular dark-brown to black spots with concentric rings on fruit rind; internal arils may turn brownish-black near calyx.':
        'फळाच्या सालीवर गोल वलयांकित गडद तपकिरी-काळे डाग; आतील दाणे देठाजवळ काळे पडणे.',
    'Spray Azoxystrobin 23% SC (1 ml/L) or Tebuconazole + Trifloxystrobin (0.6 g/L) at 10–12 day intervals.':
        '१०–१२ दिवसांच्या अंतराने अ‍ॅझोक्सिस्ट्रोबिन २३% SC (१ मिली/लि.) किंवा टेब्युकोनाझोल + ट्रायफ्लॉक्सिस्ट्रोबिन (०.६ ग्रॅम/लि.) फवारा.',
    'Bacillus subtilis bio-fungicide (5 g/L) + remove affected fallen fruits.':
        'बॅसिलस सबटिलिस (५ ग्रॅम/लि.) जैविक बुरशीनाशक फवारा आणि पडलेली बाधित फळे गोळा करून नष्ट करा.',
  };

  static const Map<String, String> _dataMap = {
    'All': 'सर्व',
    'Bhagwa Pomegranate': 'भगवा डाळिंब',
    'Pomegranate': 'डाळिंब',
    'Bhagwa': 'भगवा',
    'Onion': 'कांदा',
    'Tomato': 'टोमॅटो',
    'Grapes': 'द्राक्षे',
    'Banana': 'केळी',
    'Cotton': 'कापूस',
    'Soybean': 'सोयाबीन',
    'Orange': 'संत्रा',
    'Mango': 'आंबा',
    'Apple': 'सफरचंद',
    'Other': 'इतर',
    'Clear & Sunny': 'स्वच्छ आणि सूर्यप्रकाशित',
    'Clear Sky': 'स्वच्छ आकाश',
    'Partly Cloudy': 'अंशतः ढगाळ',
    'Misty / Foggy': 'धुकट / धुके',
    'Foggy': 'धुके',
    'Light Drizzle': 'हलका पाऊस',
    'Light Rain': 'हलका पाऊस',
    'Rainy': 'पावसाळी',
    'Rain Showers': 'पावसाच्या सरी',
    'Thunderstorm': 'वादळी पाऊस',
    'Detecting...': 'शोधत आहे...',
    'Pests & Disease': 'कीड आणि रोग',
    'Irrigation': 'सिंचन',
    'Mandi & Prices': 'बाजारभाव',
    'General': 'सामान्य',
    'Fertilizer': 'खत',
    'Spray & Pest': 'फवारणी आणि कीड',
    'Labor': 'मजुरी',
    'Pruning & Mulch': 'छाटणी आणि मल्चिंग',
    'Equipment & Fuel': 'अवजारे आणि इंधन',
    'Packaging & Transport': 'पॅकिंग आणि वाहतूक',
    'Grade A': 'ग्रेड A',
    'Grade B': 'ग्रेड B',
    'Export': 'निर्यात',
    'Local Mandi': 'स्थानिक बाजार',
    'Juice / Reject': 'ज्यूस / दुय्यम',
    'Full Orchard': 'संपूर्ण बाग',
    'Sector A': 'सेक्टर A',
    'Sector B': 'सेक्टर B',
    'Nursery Plot': 'रोपवाटिका प्लॉट',
    'GOV.IN LIVE': 'थेट शासकीय दर',
    'APMC': 'बाजार समिती',
    // Locations & Names
    'Chimbhale': 'चिंभळे',
    'Belwandi': 'बेलवंडी',
    'Shrigonda': 'श्रीगोंदा',
    'Ahilyanagar': 'अहिल्यानगर',
    'Sangamner': 'संगमनेर',
    'Baramati': 'बारामती',
    'Solapur': 'सोलापूर',
    'Pune': 'पुणे',
    'Sangola': 'सांगोला',
    'Nashik': 'नाशिक',
    'Lasalgaon': 'लासलगाव',
    'Ahmedabad': 'अहमदाबाद',
    'Mumbai': 'मुंबई',
    'Maharashtra': 'महाराष्ट्र',
    'Gujarat': 'गुजरात',
    'Karnataka': 'कर्नाटक',
    'Madhya Pradesh': 'मध्य प्रदेश',
    'Rajasthan': 'राजस्थान',
    'India': 'भारत',
    'Onkar': 'ओंकार',
    'Green Valley Orchards': 'ग्रीन व्हॅली बागा',
    'Black Cotton': 'काळी कसदार माती',
    'Drip': 'ठिबक',
  };

  static const Map<String, (String, String)> _strings = {
    // Navigation & Rootpage
    'nav_home': ('Home', 'मुख्यपृष्ठ'),
    'nav_market': ('Market', 'बाजार'),
    'nav_scan': ('Scan', 'स्कॅन'),
    'nav_community': ('Community', 'समुदाय'),
    'nav_expenses': ('Expenses', 'खर्च'),
    'ask': ('Ask', 'विचारा'),
    'add_log': ('Add Log', 'नोंद जोडा'),
    'explore': ('Explore', 'पहा'),
    'app_tagline': (
      'Orchard Intelligence & Agronomy Suite',
      'बाग बुद्धिमत्ता आणि कृषी संच',
    ),

    // Home
    'hello': ('Hello', 'नमस्कार'),
    'weather': ('WEATHER', 'हवामान'),
    'syncing': ('SYNCING', 'सिंक होत आहे'),
    'live_caps': ('LIVE', 'थेट'),
    'cached_caps': ('CACHED', 'साठवलेले'),
    'live_weather': ('Live Weather', 'थेट हवामान'),
    'cached': ('Cached', 'साठवलेले'),
    'live': ('Live', 'थेट'),
    'humidity': ('Humidity', 'आर्द्रता'),
    'wind': ('Wind', 'वारा'),
    'rain_chance': ('Rain Chance', 'पावसाची शक्यता'),
    'feels': ('Feels', 'जाणवते'),
    'important_notes': ('Important Notes', 'महत्त्वाच्या नोंदी'),
    'view_all': ('View All', 'सर्व पहा'),
    'add': ('Add', 'जोडा'),
    'no_notes_home': (
      'No notes yet. Tap + Add to save important orchard reminders.',
      'अजून नोंदी नाहीत. महत्त्वाची आठवण जतन करण्यासाठी + जोडा दाबा.',
    ),
    'scan_pomegranate': ('Scan Pomegranate', 'डाळिंब स्कॅन करा'),
    'scan_subtitle': ('AI Disease & Quality Check', 'AI रोग आणि गुणवत्ता तपासणी'),
    'start_scan': ('Start Scan', 'स्कॅन सुरू करा'),
    'mandi_rate': ('Mandi Rate', 'बाजारभाव'),
    'tap_for_rates': ('Tap for rates', 'भावासाठी टॅप करा'),
    'schedule': ('Schedule', 'वेळापत्रक'),
    'left': ('left', 'बाकी'),
    'tasks_today': ('tasks today', 'आजची कामे'),
    'yield_expense_logs': ('Yield & Expense Logs', 'उत्पन्न आणि खर्च नोंदी'),
    'kg_yield': ('kg yield', 'किलो उत्पन्न'),
    'spent': ('spent', 'खर्च'),
    'net': ('Net', 'निव्वळ'),
    'todays_tasks': ("Today's Tasks", 'आजची कामे'),
    'no_tasks_today': (
      'No tasks scheduled for today.',
      'आजसाठी कोणतेही काम नियोजित नाही.',
    ),
    'market_rates': ('Market Rates', 'बाजारभाव'),
    'no_mandi_yet': (
      'Pull down to fetch live Agmarknet rates.',
      'थेट बाजारभाव मिळवण्यासाठी खाली ओढा.',
    ),

    // Yield & Expenses
    'net_orchard_return': ('Net Orchard Return', 'निव्वळ बाग नफा'),
    'total_yield': ('Total Yield', 'एकूण उत्पन्न'),
    'revenue': ('Revenue', 'उत्पन्न'),
    'expenses': ('Expenses', 'खर्च'),
    'yield_harvest': ('Yield Harvest', 'पीक काढणी'),
    'expense': ('Expense', 'खर्च'),
    'all': ('All', 'सर्व'),
    'yield': ('Yield', 'उत्पन्न'),
    'no_yield_yet': ('No yield yet', 'अजून उत्पन्न नाही'),
    'no_logs_yet': ('No logs in this view yet', 'अजून कोणतीही नोंद नाही'),
    'add_expense_yield': ('Add Expense / Yield', 'खर्च / उत्पन्न जोडा'),
    'edit': ('Edit', 'संपादित करा'),
    'delete': ('Delete', 'हटवा'),
    'new_log': ('New Yield / Expense Log', 'नवीन उत्पन्न / खर्च नोंद'),
    'edit_log': ('Edit Yield / Expense Log', 'नोंद संपादित करा'),
    'category': ('Category', 'प्रकार'),
    'orchard_plot': ('Orchard / Plot', 'बाग / प्लॉट'),
    'save_log': ('Save Log', 'नोंद जतन करा'),
    'update_log': ('Update Log', 'नोंद अद्ययावत करा'),
    'notes_optional': ('Notes (optional)', 'टीप (ऐच्छिक)'),

    // Settings
    'settings': ('Settings', 'सेटिंग्ज'),
    'preferences_display': ('Preferences & Display', 'प्राधान्ये आणि प्रदर्शन'),
    'app_language': ('App Language', 'अ‍ॅप भाषा'),
    'switch_lang_sub': (
      'Switch between English and Marathi',
      'इंग्रजी आणि मराठीमध्ये बदला',
    ),
    'dark_theme': ('Dark Theme', 'डार्क थीम'),
    'color_theme': ('Color Theme', 'रंग थीम'),
    'use_fahrenheit': ('Use Fahrenheit (°F)', 'फॅरेनहाइट (°F) वापरा'),
    'area_hectares': ('Area in Hectares', 'हेक्टरमध्ये क्षेत्रफळ'),
    'mandi_quintal': ('Mandi Rate per Quintal', 'क्विंटलप्रमाणे बाजारभाव'),
    'orchard_home': ('Orchard & Home', 'बाग आणि मुख्यपृष्ठ'),
    'manage_orchards': ('Manage Orchards & Plots', 'बागा आणि प्लॉट्स व्यवस्थापित करा'),
    'auto_gps': ('Auto-Detect GPS Location', 'GPS स्थान आपोआप शोधा'),
    'show_sensors': ('Show Climate Sensors on Farm', 'शेतावर हवामान सेन्सर दाखवा'),
    'manage_notes': ('Manage Orchard Notes', 'बागेच्या नोंदी व्यवस्थापित करा'),
    'alerts_spray': ('Alerts & Spray Schedule', 'सूचना आणि फवारणी वेळापत्रक'),
    'orchard_alerts': ('Orchard Alerts', 'बाग सूचना'),
    'daily_reminder': ('Daily Spray Reminder', 'दररोजची फवारणी आठवण'),
    'data_support': ('Data & Support', 'डेटा आणि मदत'),
    'sync_weather': ('Sync Live Weather', 'थेट हवामान अद्ययावत करा'),
    'export_summary': ('Export Orchard Summary', 'बागेचा सारांश कॉपी करा'),
    'about_dev': ('About Developer', 'विकसकाबद्दल'),
    'clear_scans': ('Clear Scan History', 'स्कॅन इतिहास पुसा'),
    'clear_local': ('Clear Local Orchard Data', 'स्थानिक बाग डेटा पुसा'),
    'helpline': ('Agronomist Helpline', 'कृषी तज्ज्ञ हेल्पलाइन'),
    'sign_out': ('Sign Out / Switch Account', 'साइन आउट / खाते बदला'),

    // Farm Profile
    'my_farm_sensors': ('My Farm & Sensors', 'माझी बाग आणि हवामान'),
    'verified': ('Verified', 'प्रमाणित'),
    'live_telemetry': ('Live Climate & Orchard Telemetry', 'थेट हवामान आणि बाग माहिती'),
    'air_humidity': ('Air Humidity', 'हवेतील आर्द्रता'),
    'wind_speed': ('Wind Speed', 'वाऱ्याचा वेग'),
    'air_temp': ('Air Temp', 'हवेचे तापमान'),
    'precipitation': ('Precipitation', 'पर्जन्यमान'),
    'app_settings': ('App Settings', 'अ‍ॅप सेटिंग्ज'),
    'language': ('Language', 'भाषा'),
    'alerts': ('Alerts', 'सूचना'),

    // Market, Scan, Schedule, Community, Notes, AI
    'market_title': ('Mandi Prices', 'बाजारभाव'),
    'crop_diagnosis': ('Crop Diagnosis', 'पीक रोग निदान'),
    'camera_scan': ('Camera Scan', 'कॅमेरा स्कॅन'),
    'farm_schedule': ('Farm Schedule', 'शेत वेळापत्रक'),
    'community_forum': ('Community Forum', 'शेतकरी समुदाय'),
    'community_sub': (
      'Grower Discussions & Support Threads',
      'शेतकरी चर्चा आणि मदत मंच',
    ),
    'orchard_notes': ('Orchard Notes', 'बागेच्या नोंदी'),
    'ai_title': ('AnvX AI', 'AnvX AI'),
    'ai_sub': ('Orchard Assistant', 'बाग सहाय्यक'),
    'ask_anything': (
      'Ask or command AnvX AI...',
      'AnvX AI ला विचारा किंवा आज्ञा द्या...',
    ),
  };
}
