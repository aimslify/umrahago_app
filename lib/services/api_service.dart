import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'location_utils.dart';

typedef JsonMap = Map<String, dynamic>;
typedef StringMap = Map<String, String>;
typedef IntNotifier = ValueNotifier<int>;
typedef ByteChunk = List<int>;

enum AppEnvironment {
  localFlask,
  localXampp,
  production,
}

class _HttpAttempt {
  final http.Response? response;
  final bool isNetworkError;
  _HttpAttempt({this.response, this.isNetworkError = false});
}

/// Backpressure-safe MultipartRequest that streams upload progress without
/// overflowing memory or causing Broken Pipe socket races on 100+ MB videos.
class _ProgressMultipartRequest extends http.MultipartRequest {
  final void Function(int sentBytes, int totalBytes)? onProgress;

  _ProgressMultipartRequest(
      super.method,
      super.url, {
        this.onProgress,
      });

  @override
  http.ByteStream finalize() {
    final byteStream = super.finalize();
    if (onProgress == null) return byteStream;

    final total = contentLength;
    int sent = 0;

    final transformer = StreamTransformer<ByteChunk, ByteChunk>.fromHandlers(
      handleData: (data, sink) {
        sent += data.length;
        sink.add(data);
        if (total > 0) {
          onProgress!(sent, total);
        }
      },
    );
    return http.ByteStream(byteStream.transform(transformer));
  }
}

class ApiService {
  // MODE 1: LOCAL FLASK PYTHON API (Port 5000 - UmrahaGo V2 Backend)
  // static AppEnvironment _activeEnv = AppEnvironment.localFlask;
  // static bool useProductionMode = false;
  // static String activeBaseUrl = 'http://10.0.2.2:5000';

  // MODE 2: PRODUCTION VPS MODE (Uncomment below for Live Prod)
  static AppEnvironment _activeEnv = AppEnvironment.production;
  static bool useProductionMode = true;
  static String activeBaseUrl = 'https://api.umrahago.com';

  static String localXamppUrl = 'http://localhost:8080/umrahago_api';
  static String localFlaskUrl = 'http://10.0.2.2:5000';
  static String localWifiFlaskUrl = 'http://192.168.1.5:5000';
  static String productionUrl = 'https://api.umrahago.com';

  static const FlutterSecureStorage _secureStorage = FlutterSecureStorage();
  static const String _localWishlistKey = 'guest_wishlist_pkg_ids';

  static AppEnvironment get currentEnvironment =>
      useProductionMode ? AppEnvironment.production : _activeEnv;

  static String get flaskBaseUrl => activeBaseUrl;
  static String get baseUrl => activeBaseUrl;

  static String getImageUrl(
      String? path, {
        String fallback =
        'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
      }) {
    if (path == null || path.trim().isEmpty) return fallback;
    final cleanPath = path.trim();

    if (cleanPath.startsWith('VERIFIED_PURGED')) {
      return fallback;
    }
    if (cleanPath.startsWith('http://') || cleanPath.startsWith('https://')) {
      return cleanPath;
    }
    if (cleanPath.startsWith('assets/')) {
      return '$activeBaseUrl/$cleanPath';
    }
    if (cleanPath.startsWith('/assets/')) {
      return '$activeBaseUrl$cleanPath';
    }
    if (cleanPath.startsWith('/')) {
      return '$activeBaseUrl/assets$cleanPath';
    }
    return '$activeBaseUrl/assets/$cleanPath';
  }

  // Reactive cross-tab broadcast notifiers
  static final IntNotifier authStateVersion = IntNotifier(0);
  static final IntNotifier wishlistVersion = IntNotifier(0);
  static final IntNotifier pilgrimJourneysVersion = IntNotifier(0);
  static final IntNotifier agentCrmVersion = IntNotifier(0);
  static final IntNotifier agencyLogoVersion = IntNotifier(0);

  static String storedJwtToken = '';
  static final StringMap _roleTokensCache = {};
  static String activeRole = 'pilgrim';
  static String lastError = '';
  static String lastErrorCode = '';
  static bool isSubscriptionLocked = false;

  static List<String> get candidateFlaskHosts => useProductionMode
      ? [
    'https://api.umrahago.com',
    'http://10.0.2.2:5000',
    'http://localhost:5000',
  ]
      : [
    'http://10.0.2.2:5000',
    'http://127.0.0.1:5000',
    'http://localhost:5000',
    'http://192.168.1.5:5000',
    'https://api.umrahago.com',
  ];

  static Future<void> switchEnvironment(AppEnvironment env) async {
    _activeEnv = env;
    if (env == AppEnvironment.production) {
      useProductionMode = true;
      activeBaseUrl = productionUrl;
    } else if (env == AppEnvironment.localFlask) {
      useProductionMode = false;
      activeBaseUrl = localFlaskUrl;
    } else {
      useProductionMode = false;
      activeBaseUrl = localXamppUrl;
    }

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('app_environment', env.name);
    } catch (_) {}
  }

  // --------------------------------------------------------------------------
  // 2. ENCRYPTED JWT TOKEN & ROLE PERSISTENCE
  // --------------------------------------------------------------------------

  static Future<void> saveToken(String token, {String? role}) async {
    final targetRole =
    (role != null && role.trim().isNotEmpty) ? role.trim() : activeRole;
    activeRole = targetRole;
    storedJwtToken = token;
    _roleTokensCache[targetRole] = token;

    try {
      await _secureStorage.write(key: 'jwt_token', value: token);
      await _secureStorage.write(key: 'jwt_token_$targetRole', value: token);
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token);
      await prefs.setString('jwt_token_$targetRole', token);
      await prefs.setString('active_role', activeRole);
    } catch (_) {}

    authStateVersion.value++;
  }

  static Future<String?> getToken({String? forRole}) async {
    try {
      if (forRole != null && forRole.trim().isNotEmpty) {
        final targetRole = forRole.trim();

        final cached = _roleTokensCache[targetRole];
        if (cached != null && cached.isNotEmpty) {
          return cached;
        }

        final roleTok = await _secureStorage.read(key: 'jwt_token_$targetRole');
        if (roleTok != null && roleTok.isNotEmpty) {
          _roleTokensCache[targetRole] = roleTok;
          return roleTok;
        }

        final prefs = await SharedPreferences.getInstance();
        final prefTok = prefs.getString('jwt_token_$targetRole');
        if (prefTok != null && prefTok.isNotEmpty) {
          _roleTokensCache[targetRole] = prefTok;
          return prefTok;
        }
        return null;
      }

      if (storedJwtToken.isNotEmpty) return storedJwtToken;

      final prefs = await SharedPreferences.getInstance();
      activeRole = prefs.getString('active_role') ?? activeRole;

      final activeRoleSec =
      await _secureStorage.read(key: 'jwt_token_$activeRole');
      if (activeRoleSec != null && activeRoleSec.isNotEmpty) {
        storedJwtToken = activeRoleSec;
        _roleTokensCache[activeRole] = activeRoleSec;
        return storedJwtToken;
      }

      final secTok = await _secureStorage.read(key: 'jwt_token');
      if (secTok != null && secTok.isNotEmpty) {
        storedJwtToken = secTok;
        return storedJwtToken;
      }

      storedJwtToken = prefs.getString('jwt_token_$activeRole') ??
          prefs.getString('jwt_token') ??
          '';
      return storedJwtToken.isNotEmpty ? storedJwtToken : null;
    } catch (_) {
      if (forRole != null && forRole.trim().isNotEmpty) {
        final cached = _roleTokensCache[forRole.trim()];
        return (cached != null && cached.isNotEmpty) ? cached : null;
      }
      return storedJwtToken.isNotEmpty ? storedJwtToken : null;
    }
  }

  static Future<bool> isLoggedIn({String? role}) async {
    final tok = await getToken(forRole: role);
    return tok != null && tok.isNotEmpty;
  }

  static Future<void> clearToken({String? role}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      if (role != null && role.trim().isNotEmpty) {
        final targetRole = role.trim();
        _roleTokensCache.remove(targetRole);
        await _secureStorage.delete(key: 'jwt_token_$targetRole');
        await prefs.remove('jwt_token_$targetRole');

        if (activeRole == targetRole) {
          storedJwtToken = '';
          await _secureStorage.delete(key: 'jwt_token');
          await prefs.remove('jwt_token');
        }
      } else {
        storedJwtToken = '';
        _roleTokensCache.clear();
        await _secureStorage.deleteAll();
        await prefs.remove('jwt_token');
        await prefs.remove('jwt_token_pilgrim');
        await prefs.remove('jwt_token_agent');
        await prefs.remove('active_role');
      }
    } catch (_) {}

    authStateVersion.value++;
  }

  static Future<StringMap> _buildHeaders({
    bool auth = false,
    String? roleOverride,
  }) async {
    final StringMap headers = {
      'Content-Type': 'application/json',
      'X-Client-Platform': 'app',
    };

    final String? token = (roleOverride != null && roleOverride.isNotEmpty)
        ? await getToken(forRole: roleOverride)
        : await getToken(forRole: activeRole);

    if ((auth || token != null) && token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  // --------------------------------------------------------------------------
  // 3. INTERNAL FAST HTTP HELPERS
  // --------------------------------------------------------------------------

  static void _logLocalWarning(String hostUrl, Object error) {
    debugPrint(
      'LOCAL V2 BACKEND UNREACHABLE ($hostUrl): $error — Ensure Flask (port 5000) & MySQL are running.',
    );
  }

  static Future<_HttpAttempt> _sendSingleRequest({
    required String method,
    required String hostUrl,
    required String endpoint,
    StringMap? headers,
    JsonMap? payload,
    Duration timeout = const Duration(milliseconds: 3500),
  }) async {
    final uri = Uri.parse('$hostUrl$endpoint');
    try {
      late http.Response res;
      switch (method) {
        case 'POST':
          res = await http
              .post(uri, headers: headers, body: json.encode(payload ?? {}))
              .timeout(timeout);
          break;
        case 'PUT':
          res = await http
              .put(uri, headers: headers, body: json.encode(payload ?? {}))
              .timeout(timeout);
          break;
        case 'DELETE':
          res = await http.delete(uri, headers: headers).timeout(timeout);
          break;
        default:
          res = await http.get(uri, headers: headers).timeout(timeout);
      }
      return _HttpAttempt(response: res, isNetworkError: false);
    } catch (e) {
      if (hostUrl.contains('localhost') ||
          hostUrl.contains('127.0.0.1') ||
          hostUrl.contains('10.0.2.2') ||
          hostUrl.contains('192.168.')) {
        _logLocalWarning(hostUrl, e);
      }
      return _HttpAttempt(response: null, isNetworkError: true);
    }
  }

  static Future<JsonMap?> _requestFlask(
      String method,
      String endpoint, {
        JsonMap? payload,
        bool requiresAuth = false,
        String? roleOverride,
      }) async {
    lastError = '';
    lastErrorCode = '';
    final headers = await _buildHeaders(
      auth: requiresAuth,
      roleOverride: roleOverride,
    );

    final List<String> orderedHosts = [
      if (!activeBaseUrl.contains('umrahago_api')) activeBaseUrl,
      ...candidateFlaskHosts.where((h) => h != activeBaseUrl),
    ];

    for (final host in orderedHosts) {
      final attempt = await _sendSingleRequest(
        method: method,
        hostUrl: host,
        endpoint: endpoint,
        headers: headers,
        payload: payload,
      );

      if (attempt.isNetworkError || attempt.response == null) {
        continue;
      }

      final res = attempt.response!;
      activeBaseUrl = host;

      if (res.statusCode == 200 || res.statusCode == 201) {
        try {
          return json.decode(res.body) as JsonMap;
        } catch (_) {
          lastError = 'Invalid JSON response from $endpoint';
          return null;
        }
      }

      if (res.statusCode == 401 && requiresAuth) {
        await clearToken(role: roleOverride ?? activeRole);
      }

      try {
        final errBody = json.decode(res.body) as JsonMap;
        lastErrorCode = (errBody['code'] ?? errBody['error'] ?? '').toString();
        if (lastErrorCode == 'SUBSCRIPTION_LOCKED') {
          isSubscriptionLocked = true;
        }
        lastError = (errBody['message'] ??
            errBody['error'] ??
            'HTTP ${res.statusCode}: Request failed')
            .toString();

        if (errBody.containsKey('is_new_user') ||
            errBody.containsKey('cooldown_seconds') ||
            lastErrorCode == 'SUBSCRIPTION_LOCKED' ||
            lastErrorCode == 'DUPLICATE_ACTIVE_ENQUIRY' ||
            lastErrorCode == 'ACTIVE_PIPELINE_EXISTS') {
          return {'success': false, ...errBody};
        }
      } catch (_) {
        lastError = 'HTTP ${res.statusCode}: ${res.reasonPhrase}';
      }

      if (res.statusCode >= 400 &&
          res.statusCode < 500 &&
          res.statusCode != 404) {
        return null;
      }
    }

    if (lastError.isEmpty) {
      lastError =
      'Cannot reach UmrahaGo V2 server. Ensure Flask (port 5000) & XAMPP MySQL are running.';
    }
    return null;
  }

  // --------------------------------------------------------------------------
  // 4. V1 <-> V2 PACKAGE JSON NORMALIZER
  // --------------------------------------------------------------------------

  static JsonMap _normalizePackageForUi(JsonMap raw) {
    final pkg = JsonMap.from(raw);
    final JsonMap agency =
    (pkg['agency'] is Map) ? JsonMap.from(pkg['agency'] as Map) : {};
    final List<JsonMap> hotels = [];
    if (pkg['hotels'] is List) {
      for (final h in (pkg['hotels'] as List)) {
        if (h is Map) hotels.add(JsonMap.from(h));
      }
    }
    final JsonMap itinerary =
    (pkg['itinerary'] is Map) ? JsonMap.from(pkg['itinerary'] as Map) : {};

    JsonMap? findCityHotel(String target) {
      for (final h in hotels) {
        if ((h['city'] ?? '').toString().toLowerCase().contains(target)) {
          return h;
        }
      }
      return null;
    }

    final makkah = findCityHotel('makkah');
    final madinah = findCityHotel('madina');
    final najaf = findCityHotel('najaf') ?? findCityHotel('baghdad');

    final bannerRel =
    (pkg['banner_image_url'] ?? pkg['cover_image_url'] ?? '').toString();
    final fullBannerUrl = getImageUrl(bannerRel);

    pkg['id'] = pkg['package_id'] ?? pkg['id'];
    pkg['title'] = pkg['pkg_name'] ?? pkg['title'] ?? 'Umrah Package';
    pkg['category'] = pkg['pkg_cat'] ?? pkg['category'] ?? 'Economy';
    pkg['destination_type'] =
        pkg['pilgrimage_type'] ?? pkg['destination_type'] ?? 'Umrah';
    pkg['departure_city'] = pkg['dept_city'] ?? pkg['departure_city'] ?? '';
    pkg['departure_state'] = pkg['dept_state'] ?? pkg['departure_state'] ?? '';
    pkg['price'] = pkg['package_price'] ?? pkg['price'] ?? 0.0;
    pkg['duration_days'] = pkg['trip_duration'] ?? pkg['duration_days'] ?? 15;
    pkg['validity_expiry_date'] =
        pkg['last_booking_date'] ?? pkg['dept_date'] ?? '';
    pkg['cover_image_url'] = fullBannerUrl;
    pkg['banner_full_url'] = fullBannerUrl;

    final resolvedAgentId =
        int.tryParse('${agency['agent_id'] ?? pkg['agent_id'] ?? 1}') ?? 1;
    pkg['agency_id'] = resolvedAgentId;
    pkg['agent_id'] = resolvedAgentId;
    pkg['agency_code'] =
        agency['agency_code'] ?? 'UGA${1000 + resolvedAgentId}';
    pkg['agency_name'] =
        agency['agency_name'] ?? pkg['agency_name'] ?? 'Verified Partner';
    pkg['agency_city'] = agency['city'] ?? pkg['agency_city'] ?? '';

    final rawLogo = agency['agency_logo_url'] ??
        agency['logo_url'] ??
        agency['agency_logo'] ??
        pkg['agency_logo_url'] ??
        pkg['logo_url'] ??
        pkg['agency_logo'];
    final cleanLogo = (rawLogo ?? '').toString().trim();
    pkg['agency_logo_url'] =
    (cleanLogo.isNotEmpty && !cleanLogo.startsWith('VERIFIED_PURGED'))
        ? cleanLogo
        : '';

    pkg['trust_rating'] = agency['trust_rating'] ?? pkg['trust_rating'] ?? 4.5;

    pkg['makkah_hotel'] = makkah?['hotel_name'] ?? pkg['makkah_hotel'] ?? '';
    pkg['makkah_distance'] =
        makkah?['walking_distance'] ?? pkg['makkah_distance'] ?? '';
    pkg['makkah_nights'] =
        (makkah?['nights'] ?? pkg['makkah_nights'] ?? '').toString();
    pkg['hotel_rating_stars'] = '${makkah?['star_rating'] ?? 3}-Star';

    pkg['madinah_hotel'] = madinah?['hotel_name'] ?? pkg['madinah_hotel'] ?? '';
    pkg['madinah_distance'] =
        madinah?['walking_distance'] ?? pkg['madinah_distance'] ?? '';
    pkg['madinah_nights'] =
        (madinah?['nights'] ?? pkg['madinah_nights'] ?? '').toString();

    pkg['najaf_hotel'] = najaf?['hotel_name'] ?? pkg['najaf_hotel'] ?? '';
    pkg['najaf_distance'] =
        najaf?['walking_distance'] ?? pkg['najaf_distance'] ?? '';
    pkg['najaf_nights'] =
        (najaf?['nights'] ?? pkg['najaf_nights'] ?? '').toString();

    final transportList = (itinerary['transport'] is List)
        ? (itinerary['transport'] as List).join(', ')
        : '';
    final mealsList = (itinerary['meals'] is List)
        ? (itinerary['meals'] as List).join(', ')
        : '';
    pkg['transport_type'] = transportList.isNotEmpty
        ? transportList
        : (pkg['transport_type'] ?? 'AC Luxury Bus');
    pkg['meals_plan'] = mealsList.isNotEmpty
        ? mealsList
        : (pkg['meals_plan'] ?? 'Indian Buffet Meals');

    return pkg;
  }

  static String computeSmartInitials(String? fullName) {
    final parts = (fullName ?? '')
        .trim()
        .split(RegExp(r'\s+'))
        .where((p) => p.isNotEmpty)
        .toList();
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }

  // --------------------------------------------------------------------------
  // 5. V2 PASSWORDLESS OTP AUTH
  // --------------------------------------------------------------------------

  static Future<bool> checkHealth() async {
    final data = await _requestFlask('GET', '/api/health');
    return data != null && data['success'] == true;
  }

  static Future<bool> checkDbConnection() => checkHealth();

  static Future<JsonMap?> sendPilgrimOtp({
    required String mobile,
    String? fullName,
    String? city,
    String? state,
    double? latitude,
    double? longitude,
  }) async {
    return _requestFlask(
      'POST',
      '/api/auth/pilgrim/send-otp',
      payload: {
        'mobile': mobile.trim(),
        if (fullName != null && fullName.trim().isNotEmpty)
          'full_name': fullName.trim(),
        if (city != null && city.trim().isNotEmpty)
          'city': LocationUtils.normalizeCityName(city.trim()),
        if (state != null && state.trim().isNotEmpty) 'state': state.trim(),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      },
    );
  }

  static Future<JsonMap?> verifyPilgrimOtp({
    required String mobile,
    required String otp,
    String? city,
    String? state,
    double? latitude,
    double? longitude,
  }) async {
    final data = await _requestFlask(
      'POST',
      '/api/auth/pilgrim/verify-otp',
      payload: {
        'mobile': mobile.trim(),
        'otp': otp.trim(),
        if (city != null && city.trim().isNotEmpty)
          'city': LocationUtils.normalizeCityName(city.trim()),
        if (state != null && state.trim().isNotEmpty) 'state': state.trim(),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      },
    );
    if (data != null && data['success'] == true) {
      final token = (data['token'] ?? '').toString();
      if (token.isNotEmpty) {
        await saveToken(token, role: 'pilgrim');
        await syncGuestWishlistToCloud();
      }
    }
    return data;
  }

  static Future<JsonMap?> sendAgentOtp({
    required String mobile,
    String? city,
    String? state,
    double? latitude,
    double? longitude,
  }) async {
    return _requestFlask(
      'POST',
      '/api/auth/agent/send-otp',
      payload: {
        'mobile': mobile.trim(),
        if (city != null && city.trim().isNotEmpty)
          'city': LocationUtils.normalizeCityName(city.trim()),
        if (state != null && state.trim().isNotEmpty) 'state': state.trim(),
        if (latitude != null) 'latitude': latitude,
        if (longitude != null) 'longitude': longitude,
      },
    );
  }

  static Future<JsonMap?> verifyAgentOtp({
    required String mobile,
    required String otp,
  }) async {
    final data = await _requestFlask(
      'POST',
      '/api/auth/agent/verify-otp',
      payload: {'mobile': mobile.trim(), 'otp': otp.trim()},
    );
    if (data != null && data['success'] == true) {
      final token = (data['token'] ?? '').toString();
      if (token.isNotEmpty) {
        await saveToken(token, role: 'agent');
      }
      final agency = data['agency'] as JsonMap?;
      final subStatus = (agency?['subscription_status'] ?? '').toString();
      final canCreate = agency?['can_create_or_edit_packages'];
      if (canCreate is bool) {
        isSubscriptionLocked = !canCreate;
      } else {
        isSubscriptionLocked =
        !(subStatus == 'Active' || subStatus == 'Trial');
      }
    }
    return data;
  }

  static Future<JsonMap?> registerUser({
    String? firstName,
    String? lastName,
    String? fullName,
    String? mobile,
    String? email,
    String? mobileOrEmail,
    String? city,
    String? state,
    required String password,
    String? userRole,
    String? agencyName,
    int? agencyId,
  }) async {
    final isAgent = (userRole ?? '').toLowerCase().contains('agent');
    final cleanMobile = (mobile ?? mobileOrEmail ?? '').trim();
    final combinedName = (fullName != null && fullName.trim().isNotEmpty)
        ? fullName.trim()
        : '${firstName ?? ''} ${lastName ?? ''}'.trim();

    if (isAgent) {
      final otpSend = await sendAgentOtp(mobile: cleanMobile);
      if (otpSend == null || otpSend['success'] != true) return otpSend;
      final otpCode = RegExp(r'^\d{4,6}$').hasMatch(password.trim())
          ? password.trim()
          : '1234';
      final verified = await verifyAgentOtp(mobile: cleanMobile, otp: otpCode);
      if (verified != null &&
          verified['success'] == true &&
          agencyName != null) {
        await saveAgentKycStep1(
          agencyName: agencyName,
          ownerName: combinedName.isNotEmpty ? combinedName : 'Agency Owner',
          whatsappNumber: cleanMobile,
          email: email,
        );
      }
      return verified;
    } else {
      return sendPilgrimOtp(
        mobile: cleanMobile,
        fullName: combinedName.isNotEmpty ? combinedName : 'Pilgrim',
        city: city,
        state: state,
      );
    }
  }

  static Future<JsonMap?> loginFlaskUser({
    required String mobile,
    required String password,
    String userRole = 'pilgrimUser',
  }) async {
    final isAgent = userRole.toLowerCase().contains('agent');
    final otpCode = password.trim();
    if (isAgent) {
      return verifyAgentOtp(mobile: mobile, otp: otpCode);
    }
    return verifyPilgrimOtp(mobile: mobile, otp: otpCode);
  }

  static Future<JsonMap?> loginUser({
    required String mobileOrEmail,
    required String password,
    required String userRole,
  }) =>
      loginFlaskUser(
        mobile: mobileOrEmail,
        password: password,
        userRole: userRole,
      );

  // --------------------------------------------------------------------------
  // 6. PROFILE & SMART INITIALS AVATAR
  // --------------------------------------------------------------------------

  static Future<JsonMap?> fetchPilgrimProfileOnly() async {
    if (!(await isLoggedIn(role: 'pilgrim'))) return null;
    final data = await _requestFlask(
      'GET',
      '/api/auth/pilgrim/me',
      requiresAuth: true,
      roleOverride: 'pilgrim',
    );
    if (data != null && data['success'] == true && data['user'] is Map) {
      final user = JsonMap.from(data['user'] as Map);
      user['initials'] ??= computeSmartInitials(user['full_name']?.toString());
      return user;
    }
    return null;
  }

  static Future<JsonMap?> fetchUserProfile() async {
    if (activeRole == 'agent') {
      return fetchAgentProfile();
    }
    return fetchPilgrimProfileOnly();
  }

  static Future<bool> updateUserProfile(JsonMap updates) async {
    final data = await _requestFlask(
      'PUT',
      '/api/users/me',
      payload: updates,
      requiresAuth: true,
      roleOverride: 'pilgrim',
    );
    return data != null && data['success'] == true;
  }

  static Future<String?> uploadProfileAvatar(File imageFile) async {
    try {
      final token = await getToken(forRole: activeRole);
      final isAgent = (activeRole == 'agent');
      final endpoint =
      isAgent ? '/api/agent/kyc/upload-media' : '/api/users/me/avatar';
      final fieldName = isAgent ? 'agency_logo' : 'avatar';

      final request = http.MultipartRequest(
        'POST',
        Uri.parse('$activeBaseUrl$endpoint'),
      );
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }
      request.files.add(
        await http.MultipartFile.fromPath(fieldName, imageFile.path),
      );

      final streamed =
      await request.send().timeout(const Duration(seconds: 25));
      final response = await http.Response.fromStream(streamed);
      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body) as JsonMap;
        if (data['success'] == true) {
          if (isAgent) {
            final uploaded = data['uploaded'] as JsonMap?;
            final logoUrl = uploaded?['agency_logo_url']?.toString();
            if (logoUrl != null && logoUrl.isNotEmpty) {
              agencyLogoVersion.value++;
            }
            return logoUrl;
          }
          return data['profile_pic_url']?.toString();
        }
      }
    } catch (e) {
      lastError = 'Avatar upload failed: $e';
    }
    return null;
  }

  static Future<bool> removeProfileAvatar() async {
    final data = await _requestFlask(
      'DELETE',
      '/api/users/me/avatar',
      requiresAuth: true,
      roleOverride: 'pilgrim',
    );
    return data != null && data['success'] == true;
  }

  // --------------------------------------------------------------------------
  // 7. HOME CAROUSEL BANNERS, PACKAGES & STRICT AGENT ISOLATION
  // --------------------------------------------------------------------------

  static Future<List<dynamic>> fetchHomeBanners() async {
    final data = await _requestFlask('GET', '/api/banners');
    if (data != null && data['success'] == true && data['banners'] is List) {
      final rawList = data['banners'] as List<dynamic>;
      return rawList.map((b) {
        if (b is! Map) return b;
        final item = JsonMap.from(b);
        item['full_image_url'] = getImageUrl(item['image_url']?.toString());
        return item;
      }).toList();
    }
    return [];
  }

  static Future<List<JsonMap>> fetchActiveCities() async {
    final data = await _requestFlask('GET', '/api/packages/cities');
    final List<JsonMap> out = [];
    if (data != null && data['success'] == true && data['cities'] is List) {
      for (final c in (data['cities'] as List)) {
        if (c is Map) out.add(JsonMap.from(c));
      }
    }
    return out;
  }

  static Future<List<dynamic>> fetchPackages({
    String? category,
    String? destinationType,
    String? departureCity,
    int? agencyId,
    String? search,
    double? lat,
    double? lng,
    double? radiusKm,
    bool forcePublicMarketplace = false,
  }) async {
    // STRICT AGENT ISOLATION: In Agent Mode, only return packages created by the logged-in agent.
    if (!forcePublicMarketplace && activeRole == 'agent') {
      return await fetchAgentOwnPackages();
    }

    final StringMap queryParams = {
      if (category != null && category.isNotEmpty && category != 'All')
        'pkg_cat': category,
      if (destinationType != null &&
          destinationType.isNotEmpty &&
          destinationType != 'All')
        'pilgrimage_type': destinationType,
      if (departureCity != null &&
          departureCity.isNotEmpty &&
          departureCity != 'All Cities')
        'city': LocationUtils.normalizeCityName(departureCity),
      if (search != null && search.isNotEmpty) 'search': search,
      if (lat != null) 'lat': lat.toString(),
      if (lng != null) 'lng': lng.toString(),
    };

    final qs = queryParams.isNotEmpty
        ? '?${Uri(queryParameters: queryParams).query}'
        : '';

    final flaskData = await _requestFlask(
      'GET',
      '/api/packages$qs',
      roleOverride: 'pilgrim',
    );
    if (flaskData != null && flaskData['success'] == true) {
      final list = (flaskData['packages'] as List<dynamic>?) ?? [];
      final normalized = list
          .whereType()
          .map((item) => _normalizePackageForUi(JsonMap.from(item)))
          .toList();

      if (agencyId != null && agencyId > 0) {
        return normalized
            .where((p) =>
        (int.tryParse('${p['agent_id'] ?? p['agency_id'] ?? 0}') ??
            0) ==
            agencyId)
            .toList();
      }
      return normalized;
    }
    return [];
  }

  static Future<JsonMap?> fetchPackageDetail(int packageId) async {
    final data = await _requestFlask(
      'GET',
      '/api/packages/$packageId',
      roleOverride: 'pilgrim',
    );
    if (data != null && data['success'] == true && data['package'] is Map) {
      return _normalizePackageForUi(JsonMap.from(data['package'] as Map));
    }
    return null;
  }

  // --------------------------------------------------------------------------
  // 8. HYBRID WISHLIST (Reactive Across All IndexedStack Tabs)
  // --------------------------------------------------------------------------

  static Future<List<int>> getLocalWishlistIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_localWishlistKey) ?? [];
    return raw.map((e) => int.tryParse(e) ?? 0).where((id) => id > 0).toList();
  }

  static Future<void> _saveLocalWishlistIds(List<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _localWishlistKey,
      ids.toSet().where((id) => id > 0).map((e) => e.toString()).toList(),
    );
  }

  static Future<List<int>> syncGuestWishlistToCloud() async {
    final localIds = await getLocalWishlistIds();
    final data = await _requestFlask(
      'POST',
      '/api/wishlist/sync',
      payload: {'package_ids': localIds},
      requiresAuth: true,
      roleOverride: 'pilgrim',
    );
    if (data != null && data['success'] == true) {
      final List<int> merged = [];
      for (final e in (data['package_ids'] as List? ?? [])) {
        final pid = int.tryParse('$e') ?? 0;
        if (pid > 0) merged.add(pid);
      }
      await _saveLocalWishlistIds(merged);
      wishlistVersion.value++;
      return merged;
    }
    return localIds;
  }

  static Future<bool> toggleWishlist(int packageId) async {
    if (packageId <= 0) return false;
    final localIds = await getLocalWishlistIds();
    final currentlySaved = localIds.contains(packageId);

    if (await isLoggedIn(role: 'pilgrim')) {
      final data = await _requestFlask(
        'POST',
        '/api/wishlist/toggle',
        payload: {'package_id': packageId},
        requiresAuth: true,
        roleOverride: 'pilgrim',
      );
      if (data != null && data['success'] == true) {
        final nowWishlisted = data['is_wishlisted'] == true;
        if (nowWishlisted) {
          if (!localIds.contains(packageId)) localIds.add(packageId);
        } else {
          localIds.remove(packageId);
        }
        await _saveLocalWishlistIds(localIds);
        wishlistVersion.value++;
        return nowWishlisted;
      }
    }

    if (currentlySaved) {
      localIds.remove(packageId);
    } else {
      localIds.add(packageId);
    }
    await _saveLocalWishlistIds(localIds);
    wishlistVersion.value++;
    return !currentlySaved;
  }

  static Future<List<JsonMap>> fetchWishlistPackages() async {
    if (await isLoggedIn(role: 'pilgrim')) {
      final data = await _requestFlask(
        'GET',
        '/api/wishlist',
        requiresAuth: true,
        roleOverride: 'pilgrim',
      );
      if (data != null && data['success'] == true && data['wishlist'] is List) {
        final List<JsonMap> out = [];
        final List<int> syncedIds = [];
        for (final item in (data['wishlist'] as List)) {
          if (item is Map) {
            final norm = _normalizePackageForUi(JsonMap.from(item));
            final pid =
                int.tryParse('${norm['package_id'] ?? norm['id'] ?? 0}') ?? 0;
            if (pid > 0) syncedIds.add(pid);
            out.add(norm);
          }
        }
        await _saveLocalWishlistIds(syncedIds);
        return out;
      }
    }

    final localIds = await getLocalWishlistIds();
    if (localIds.isEmpty) return [];
    final all = await fetchPackages(forcePublicMarketplace: true);
    return all
        .whereType()
        .map((e) => JsonMap.from(e))
        .where((pkg) {
      final pid =
          int.tryParse('${pkg['package_id'] ?? pkg['id'] ?? 0}') ?? 0;
      return pid > 0 && localIds.contains(pid);
    })
        .toList();
  }

  // --------------------------------------------------------------------------
  // 9. PILGRIM ENQUIRIES & BOOKINGS LIFECYCLE
  // --------------------------------------------------------------------------

  static Future<bool> createEnquiry({
    required int packageId,
    int agencyId = 1,
    required String pilgrimName,
    required String mobile,
    String? email,
    String? city,
    String? travelMonth,
    int pilgrimsCount = 2,
    String? message,
  }) async {
    final digitsOnly = mobile.replaceAll(RegExp(r'[^0-9]'), '');
    final mobile10 = digitsOnly.length >= 10
        ? digitsOnly.substring(digitsOnly.length - 10)
        : digitsOnly;

    final List<String> notesParts = [
      if (travelMonth != null && travelMonth.trim().isNotEmpty)
        'Travel: ${travelMonth.trim()}',
      if (message != null && message.trim().isNotEmpty) message.trim(),
    ];
    final combinedNotes = notesParts.join(' • ');

    final data = await _requestFlask(
      'POST',
      '/api/enquiries',
      payload: {
        'package_id': packageId,
        'agent_id': agencyId,
        'user_name': pilgrimName.trim(),
        'pilgrim_name': pilgrimName.trim(),
        'mobile': mobile10,
        if (email != null && email.trim().isNotEmpty) 'email': email.trim(),
        if (city != null && city.trim().isNotEmpty)
          'city': LocationUtils.normalizeCityName(city.trim()),
        'seats_interested': pilgrimsCount,
        if (combinedNotes.isNotEmpty) 'message': combinedNotes,
        if (combinedNotes.isNotEmpty) 'agent_notes': combinedNotes,
      },
      requiresAuth: true,
      roleOverride: 'pilgrim',
    );
    final ok = data != null && data['success'] == true;
    if (ok) {
      pilgrimJourneysVersion.value++;
      agentCrmVersion.value++;
    }
    return ok;
  }

  static Future<JsonMap> fetchPilgrimJourneys() async {
    final data = await _requestFlask(
      'GET',
      '/api/pilgrim/my-journeys',
      requiresAuth: true,
      roleOverride: 'pilgrim',
    );
    if (data != null && data['success'] == true) {
      return data;
    }
    return {
      'success': false,
      'counters': {
        'total': 0,
        'in_progress': 0,
        'completed': 0,
        'cancelled': 0,
      },
      'journeys': [],
    };
  }

  // --------------------------------------------------------------------------
  // 10. AGENT 3-STEP KYC, PROFILE UPDATE REQUEST & HOTEL AUTOCOMPLETE
  // --------------------------------------------------------------------------

  static Future<JsonMap?> fetchAgentProfile() async {
    final data = await _requestFlask(
      'GET',
      '/api/agent/me',
      requiresAuth: true,
      roleOverride: 'agent',
    );
    if (data != null && data['success'] == true) {
      final agency = JsonMap.from(data['agency'] as Map);
      isSubscriptionLocked = !(agency['can_create_or_edit_packages'] == true);
      return agency;
    }
    return null;
  }

  static Future<JsonMap?> requestAgentProfileUpdate(String note) async {
    return _requestFlask(
      'POST',
      '/api/agent/request-profile-update',
      payload: {
        'note': note.trim().isNotEmpty
            ? note.trim()
            : 'Agency requested KYC / business profile update.',
      },
      requiresAuth: true,
      roleOverride: 'agent',
    );
  }

  static Future<bool> saveAgentKycStep1({
    required String agencyName,
    required String ownerName,
    String? whatsappNumber,
    String? email,
  }) async {
    final res = await _requestFlask(
      'POST',
      '/api/agent/kyc/save-step',
      payload: {
        'step': 1,
        'agency_name': agencyName.trim(),
        'owner_name': ownerName.trim(),
        'whatsapp_number': whatsappNumber?.trim(),
        'email': email?.trim(),
      },
      requiresAuth: true,
      roleOverride: 'agent',
    );
    return res != null && res['success'] == true;
  }

  static Future<bool> saveAgentKycStep2({
    required String officeAddress,
    required String city,
    String? district,
    required String state,
    String? pincode,
    double? latitude,
    double? longitude,
    String? gstinNumber,
  }) async {
    final res = await _requestFlask(
      'POST',
      '/api/agent/kyc/save-step',
      payload: {
        'step': 2,
        'office_address': officeAddress.trim(),
        'city': LocationUtils.normalizeCityName(city.trim()),
        'district': (district ?? city).trim(),
        'state': state.trim(),
        'pincode': pincode?.trim(),
        'latitude': latitude,
        'longitude': longitude,
        'gstin_number': gstinNumber?.trim(),
      },
      requiresAuth: true,
      roleOverride: 'agent',
    );
    return res != null && res['success'] == true;
  }

  static Future<JsonMap?> uploadAgentKycMedia({
    File? ownerPhoto,
    File? agencyLogo,
    File? gstCert,
    File? legalDoc,
    File? officeVideo,
    bool submitForReview = false,
    void Function(int sentBytes, int totalBytes)? onUploadProgress,
  }) async {
    final client = http.Client();
    try {
      lastError = '';
      final token = await getToken(forRole: 'agent');
      if (token == null || token.isEmpty) {
        lastError = 'Agent session missing. Please log in again.';
        return null;
      }

      int docsBytes = 0;
      for (final f in [ownerPhoto, agencyLogo, gstCert, legalDoc]) {
        if (f != null && await f.exists()) {
          docsBytes += await f.length();
        }
      }
      final bool hasVideo = officeVideo != null && await officeVideo.exists();
      final int videoBytes = hasVideo ? await officeVideo.length() : 0;
      final int grandTotalBytes = docsBytes + videoBytes;

      final bool hasAnyDoc = ownerPhoto != null ||
          agencyLogo != null ||
          gstCert != null ||
          legalDoc != null;

      JsonMap? latestResponse;

      if (hasAnyDoc || !hasVideo) {
        final docUri = Uri.parse('$activeBaseUrl/api/agent/kyc/upload-media');
        final docReq = _ProgressMultipartRequest(
          'POST',
          docUri,
          onProgress: (sent, _) {
            if (onUploadProgress != null && grandTotalBytes > 0) {
              onUploadProgress(
                sent.clamp(0, docsBytes > 0 ? docsBytes : sent),
                grandTotalBytes > 0 ? grandTotalBytes : sent,
              );
            }
          },
        );

        docReq.headers['Authorization'] = 'Bearer $token';
        docReq.headers['X-Client-Platform'] = 'app';
        docReq.fields['submit_for_review'] =
        (submitForReview && !hasVideo) ? '1' : '0';

        Future<void> attachDoc(String key, File? f) async {
          if (f != null && await f.exists()) {
            docReq.files.add(await http.MultipartFile.fromPath(key, f.path));
          }
        }

        await attachDoc('owner_photo', ownerPhoto);
        await attachDoc('agency_logo', agencyLogo);
        await attachDoc('gst_cert', gstCert);
        await attachDoc('legal_doc', legalDoc);

        final streamedDocRes =
        await client.send(docReq).timeout(const Duration(minutes: 2));
        final docRes = await http.Response.fromStream(streamedDocRes);

        if (docRes.statusCode == 401) {
          await clearToken(role: 'agent');
          lastError = 'Agent session expired. Please verify OTP again.';
          return null;
        }

        final docDecoded = json.decode(docRes.body) as JsonMap;
        if (docRes.statusCode != 200 && docRes.statusCode != 201) {
          lastError = (docDecoded['message'] ??
              'Document upload failed (HTTP ${docRes.statusCode})')
              .toString();
          return docDecoded;
        }
        if (agencyLogo != null) {
          agencyLogoVersion.value++;
        }
        latestResponse = docDecoded;
      }

      if (!hasVideo) {
        return latestResponse;
      }

      const int chunkSize = 4 * 1024 * 1024;
      final int totalChunks =
      videoBytes == 0 ? 1 : ((videoBytes + chunkSize - 1) ~/ chunkSize);
      final String uploadId =
          '${DateTime.now().millisecondsSinceEpoch}_${videoBytes % 99991}';
      final String fileName =
      officeVideo.path.split(RegExp(r'[/\\]')).last.trim();
      final Uri chunkUri =
      Uri.parse('$activeBaseUrl/api/agent/kyc/upload-video-chunk');

      final RandomAccessFile raf = await officeVideo.open(mode: FileMode.read);
      try {
        int offset = 0;
        for (int idx = 0; idx < totalChunks; idx++) {
          final int remaining = videoBytes - offset;
          final int toRead = remaining > chunkSize ? chunkSize : remaining;
          await raf.setPosition(offset);
          final Uint8List chunkData = await raf.read(toRead);

          http.Response? chunkRes;
          Object? lastChunkErr;

          for (int attempt = 0; attempt < 3; attempt++) {
            try {
              chunkRes = await client
                  .post(
                chunkUri,
                headers: {
                  'Authorization': 'Bearer $token',
                  'Content-Type': 'application/octet-stream',
                  'X-Client-Platform': 'app',
                  'X-Upload-Id': uploadId,
                  'X-File-Name': fileName.isNotEmpty ? fileName : 'video.mp4',
                  'X-Chunk-Index': '$idx',
                  'X-Total-Chunks': '$totalChunks',
                  'X-Submit-For-Review': submitForReview ? '1' : '0',
                },
                body: chunkData,
              )
                  .timeout(const Duration(seconds: 60));
              break;
            } catch (err) {
              lastChunkErr = err;
              await Future<void>.delayed(const Duration(milliseconds: 600));
            }
          }

          if (chunkRes == null) {
            lastError =
            'Network interrupted on video chunk ${idx + 1}/$totalChunks: $lastChunkErr';
            return null;
          }

          if (chunkRes.statusCode == 401) {
            await clearToken(role: 'agent');
            lastError = 'Agent session expired. Please verify OTP again.';
            return null;
          }

          final chunkDecoded = json.decode(chunkRes.body) as JsonMap;
          if (chunkRes.statusCode != 200 && chunkRes.statusCode != 201) {
            lastError = (chunkDecoded['message'] ??
                'Video upload failed at chunk ${idx + 1}/$totalChunks (HTTP ${chunkRes.statusCode})')
                .toString();
            return chunkDecoded;
          }

          offset += toRead;
          if (onUploadProgress != null && grandTotalBytes > 0) {
            onUploadProgress(docsBytes + offset, grandTotalBytes);
          }

          latestResponse = chunkDecoded;
        }
      } finally {
        await raf.close();
      }

      return latestResponse;
    } catch (e) {
      lastError = 'KYC media upload error: $e';
      return null;
    } finally {
      client.close();
    }
  }

  static Future<List<JsonMap>> searchHotels({
    required String city,
    String search = '',
  }) async {
    final cityParam = city.toLowerCase().trim();
    final qParam = Uri.encodeComponent(search.trim());
    final flaskData = await _requestFlask(
      'GET',
      '/api/agent/hotels/autocomplete?city=$cityParam&q=$qParam',
      roleOverride: 'agent',
    );

    final List<JsonMap> out = [];
    if (flaskData != null && flaskData['success'] == true) {
      final list = flaskData['hotels'] as List<dynamic>? ?? [];
      for (final e in list) {
        if (e is! Map) continue;
        final m = JsonMap.from(e);
        final meters = int.tryParse('${m['distance_meters'] ?? 0}') ?? 0;
        final label = (m['walking_distance_label'] ??
            m['walking_distance'] ??
            m['distance'] ??
            (meters > 0 ? '${meters}m' : ''))
            .toString()
            .trim();
        out.add({
          'id': m['id'],
          'hotel_name': m['hotel_name'],
          'name': m['hotel_name'],
          'distance_meters': meters,
          'walking_distance': label,
          'walking_distance_label': label,
          'distance': label,
        });
      }
    }
    return out;
  }

  // --------------------------------------------------------------------------
  // 11. AGENT PACKAGE CRUD & 3-STAGE CRM (Reactive via agentCrmVersion)
  // --------------------------------------------------------------------------

  static Future<List<JsonMap>> fetchAgentOwnPackages() async {
    final data = await _requestFlask(
      'GET',
      '/api/agent/packages',
      requiresAuth: true,
      roleOverride: 'agent',
    );
    final List<JsonMap> out = [];
    if (data != null && data['success'] == true && data['packages'] is List) {
      for (final p in (data['packages'] as List)) {
        if (p is Map) out.add(_normalizePackageForUi(JsonMap.from(p)));
      }
    }
    return out;
  }

  static Future<bool> createPackage({
    int agencyId = 1,
    String? agencyName,
    required String title,
    required String category,
    required String destinationType,
    required String badgeText,
    required String departureCity,
    required String departureState,
    required double price,
    required int availableSeats,
    required int totalSeats,
    required int durationDays,
    required String validityExpiryDate,
    required String hotelRatingStars,
    required String makkahHotel,
    required String makkahDistance,
    required String makkahNights,
    required String madinahHotel,
    required String madinahDistance,
    required String madinahNights,
    String? najafHotel,
    String? najafDistance,
    String? najafNights,
    required String transportType,
    required String mealsPlan,
    required String coverImageUrl,
    String? promoVideoUrl,
    String? deptDate,
    List<String>? ziyaratPlaces,
    String status = 'Published',
  }) async {
    int extractMeters(String raw) {
      final match = RegExp(r'(\d+)').firstMatch(raw);
      return match != null ? (int.tryParse(match.group(1)!) ?? 0) : 0;
    }

    final starInt = int.tryParse(
        RegExp(r'(\d+)').firstMatch(hotelRatingStars)?.group(1) ?? '3') ??
        3;

    final List<JsonMap> hotelsPayload = [
      if (makkahHotel.trim().isNotEmpty)
        {
          'city': 'Makkah',
          'hotel_name': makkahHotel.trim(),
          'star_rating': starInt,
          'nights': int.tryParse(makkahNights) ?? 7,
          'walking_distance': makkahDistance,
          'distance_meters': extractMeters(makkahDistance),
        },
      if (madinahHotel.trim().isNotEmpty)
        {
          'city': 'Madinah',
          'hotel_name': madinahHotel.trim(),
          'star_rating': starInt,
          'nights': int.tryParse(madinahNights) ?? 7,
          'walking_distance': madinahDistance,
          'distance_meters': extractMeters(madinahDistance),
        },
      if (najafHotel != null && najafHotel.trim().isNotEmpty)
        {
          'city': 'Najaf',
          'hotel_name': najafHotel.trim(),
          'star_rating': starInt,
          'nights': int.tryParse(najafNights ?? '3') ?? 3,
          'walking_distance': najafDistance ?? '200m to Shrine',
          'distance_meters': extractMeters(najafDistance ?? '200'),
        },
    ];

    final JsonMap payload = {
      'pkg_name': title.trim(),
      'pilgrimage_type':
      destinationType.trim().isEmpty ? 'Umrah' : destinationType.trim(),
      'pkg_cat': category.trim().isEmpty ? 'Economy' : category.trim(),
      'dept_city': LocationUtils.normalizeCityName(departureCity),
      'dept_state': departureState,
      'dept_date': deptDate ?? validityExpiryDate,
      'last_booking_date': validityExpiryDate,
      'trip_duration': durationDays,
      'package_price': price,
      'total_seats': totalSeats,
      'available_seats': availableSeats,
      'banner_image_url': coverImageUrl,
      'status': status,
      'hotels': hotelsPayload,
      'itinerary': {
        'transport': transportType
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        'meals': mealsPlan
            .split(',')
            .map((s) => s.trim())
            .where((s) => s.isNotEmpty)
            .toList(),
        'ziyarat_places':
        ziyaratPlaces ?? ['Jabal al-Nour', 'Masjid Quba', 'Mount Uhud'],
      },
    };

    final res = await _requestFlask(
      'POST',
      '/api/agent/packages',
      payload: payload,
      requiresAuth: true,
      roleOverride: 'agent',
    );
    final ok = res != null && res['success'] == true;
    if (ok) agentCrmVersion.value++;
    return ok;
  }

  static Future<bool> updateAgentPackage(
      int packageId,
      JsonMap updates,
      ) async {
    final res = await _requestFlask(
      'PUT',
      '/api/agent/packages/$packageId',
      payload: updates,
      requiresAuth: true,
      roleOverride: 'agent',
    );
    final ok = res != null && res['success'] == true;
    if (ok) agentCrmVersion.value++;
    return ok;
  }

  static Future<bool> deletePackage(int packageId) =>
      updateAgentPackage(packageId, {'status': 'Unpublished'});

  static Future<List<dynamic>> fetchEnquiries({
    int? agencyId,
    String? status,
  }) async {
    final qs = (status != null && status.isNotEmpty) ? '?status=$status' : '';
    final data = await _requestFlask(
      'GET',
      '/api/agent/enquiries$qs',
      requiresAuth: true,
      roleOverride: 'agent',
    );
    if (data != null && data['success'] == true) {
      return (data['enquiries'] as List<dynamic>?) ?? [];
    }
    return [];
  }

  static Future<bool> updateEnquiryStatus(
      int enquiryId,
      String substateOrStatus, {
        String? callScheduledOn,
        String? agentNotes,
      }) async {
    final isTopStatus =
        substateOrStatus == 'Active' || substateOrStatus == 'Closed';
    final isNotInterested =
        substateOrStatus.toLowerCase() == 'not_interested';

    final res = await _requestFlask(
      'PUT',
      '/api/agent/enquiries/$enquiryId',
      payload: {
        if (isTopStatus)
          'status': substateOrStatus
        else ...{
          'substate': substateOrStatus,
          if (isNotInterested) 'status': 'Closed',
        },
        if (callScheduledOn != null) 'call_scheduled_on': callScheduledOn,
        if (agentNotes != null) 'agent_notes': agentNotes,
      },
      requiresAuth: true,
      roleOverride: 'agent',
    );
    final ok = res != null && res['success'] == true;
    if (ok) {
      agentCrmVersion.value++;
      pilgrimJourneysVersion.value++;
    }
    return ok;
  }

  static Future<bool> reopenEnquiry(int enquiryId) async {
    final res = await _requestFlask(
      'POST',
      '/api/agent/enquiries/$enquiryId/reopen',
      requiresAuth: true,
      roleOverride: 'agent',
    );
    final ok = res != null && res['success'] == true;
    if (ok) {
      agentCrmVersion.value++;
      pilgrimJourneysVersion.value++;
    }
    return ok;
  }

  static Future<bool> deleteEnquiry(int enquiryId) =>
      updateEnquiryStatus(enquiryId, 'Not_Interested');

  static Future<JsonMap?> convertEnquiryToLead(
      int enquiryId, {
        int? seatsCount,
        String roomSharing = 'Quad Sharing',
        String? remarks,
      }) async {
    final res = await _requestFlask(
      'POST',
      '/api/agent/enquiries/$enquiryId/convert-to-lead',
      payload: {
        if (seatsCount != null) 'seats_count': seatsCount,
        'room_sharing': roomSharing,
        if (remarks != null) 'remarks': remarks,
      },
      requiresAuth: true,
      roleOverride: 'agent',
    );
    if (res != null && res['success'] == true) {
      agentCrmVersion.value++;
      pilgrimJourneysVersion.value++;
    }
    return res;
  }

  static Future<List<JsonMap>> fetchAgentLeads() async {
    final data = await _requestFlask(
      'GET',
      '/api/agent/leads',
      requiresAuth: true,
      roleOverride: 'agent',
    );
    final List<JsonMap> out = [];
    if (data != null && data['success'] == true && data['leads'] is List) {
      for (final l in (data['leads'] as List)) {
        if (l is Map) out.add(JsonMap.from(l));
      }
    }
    return out;
  }

  static Future<bool> updateLeadBadges({
    required int leadId,
    String? documentStatus,
    String? paymentStatus,
    String? leadStatus,
    int? seatsCount,
    String? roomSharing,
    String? remarks,
  }) async {
    final res = await _requestFlask(
      'PUT',
      '/api/agent/leads/$leadId',
      payload: {
        if (documentStatus != null) 'document_status': documentStatus,
        if (paymentStatus != null) 'payment_status': paymentStatus,
        if (leadStatus != null) 'lead_status': leadStatus,
        if (seatsCount != null) 'seats_count': seatsCount,
        if (roomSharing != null) 'room_sharing': roomSharing,
        if (remarks != null) 'remarks': remarks,
      },
      requiresAuth: true,
      roleOverride: 'agent',
    );
    final ok = res != null && res['success'] == true;
    if (ok) {
      agentCrmVersion.value++;
      pilgrimJourneysVersion.value++;
    }
    return ok;
  }

  static Future<JsonMap?> confirmLeadToBooking(
      int leadId, {
        int? seatsBooked,
      }) async {
    final res = await _requestFlask(
      'POST',
      '/api/agent/leads/$leadId/confirm-booking',
      payload: {
        if (seatsBooked != null) 'seats_booked': seatsBooked,
      },
      requiresAuth: true,
      roleOverride: 'agent',
    );
    if (res != null && res['success'] == true) {
      agentCrmVersion.value++;
      pilgrimJourneysVersion.value++;
    }
    return res;
  }

  static Future<List<dynamic>> fetchBookings({
    int? agencyId,
    int? packageId,
    String? mobile,
    String? bookingStatus,
  }) async {
    final pkgParam =
    (packageId != null && packageId > 0) ? '?package_id=$packageId' : '';
    final data = await _requestFlask(
      'GET',
      '/api/agent/bookings$pkgParam',
      requiresAuth: true,
      roleOverride: 'agent',
    );
    if (data != null && data['success'] == true) {
      final rawList = (data['bookings'] as List<dynamic>?) ?? [];
      var list = rawList.whereType().map((e) {
        final item = JsonMap.from(e);
        final rawSrc =
        (item['source_label'] ?? item['booking_source'] ?? 'App')
            .toString()
            .trim()
            .toLowerCase();
        final isReferral = rawSrc.contains('referral') ||
            rawSrc.contains('offline') ||
            rawSrc.contains('walk');
        item['booking_source'] = isReferral ? 'Referral' : 'App';
        item['source_label'] = isReferral ? 'Referral' : 'App';
        return item;
      }).toList();

      if (bookingStatus != null && bookingStatus.isNotEmpty) {
        list = list
            .where((b) => (b['booking_status'] ?? '') == bookingStatus)
            .toList();
      }
      return list;
    }
    return [];
  }

  static Future<JsonMap?> createReferralBooking({
    required int packageId,
    required String pilgrimName,
    required String mobile,
    int seatsBooked = 1,
  }) async {
    final res = await _requestFlask(
      'POST',
      '/api/agent/bookings/referral',
      payload: {
        'package_id': packageId,
        'pilgrim_name': pilgrimName.trim(),
        'mobile': mobile.trim(),
        'seats_booked': seatsBooked,
      },
      requiresAuth: true,
      roleOverride: 'agent',
    );
    if (res != null && res['success'] == true) {
      agentCrmVersion.value++;
      pilgrimJourneysVersion.value++;
      return res;
    }
    return null;
  }

  static Future<bool> createBooking({
    required int packageId,
    required String pilgrimName,
    required String mobile,
    String? email,
    String? city,
    String? travelDate,
    String? roomSharing,
    int adultsCount = 1,
    int childrenCount = 0,
  }) async {
    if (activeRole == 'agent') {
      final res = await createReferralBooking(
        packageId: packageId,
        pilgrimName: pilgrimName,
        mobile: mobile,
        seatsBooked: adultsCount,
      );
      return res != null;
    }

    return createEnquiry(
      packageId: packageId,
      pilgrimName: pilgrimName,
      mobile: mobile,
      city: city,
      pilgrimsCount: adultsCount,
    );
  }

  static Future<bool> updateBookingStatus(int bookingId, String status) async {
    final res = await _requestFlask(
      'PUT',
      '/api/agent/bookings/$bookingId/status',
      payload: {'booking_status': status},
      requiresAuth: true,
      roleOverride: 'agent',
    );
    final ok = res != null && res['success'] == true;
    if (ok) {
      agentCrmVersion.value++;
      pilgrimJourneysVersion.value++;
    }
    return ok;
  }

  static Future<bool> deleteBooking(int bookingId) =>
      updateBookingStatus(bookingId, 'Cancelled');

  // --------------------------------------------------------------------------
  // 12. AGENT DASHBOARD (STRICT OWN PACKAGES + TODAY'S CALL-BACK TASKS)
  // --------------------------------------------------------------------------

  static Future<List<JsonMap>> fetchTodaysCallbacks() async {
    final dash = await fetchAgentDashboardData();
    final List<JsonMap> out = [];
    if (dash != null && dash['todays_callbacks'] is List) {
      for (final item in (dash['todays_callbacks'] as List)) {
        if (item is Map) out.add(JsonMap.from(item));
      }
    }
    return out;
  }

  static Future<JsonMap?> fetchAgentAnalytics({
    int days = 30,
    int? packageId,
  }) async {
    final pkgParam = packageId != null ? '&package_id=$packageId' : '';
    return _requestFlask(
      'GET',
      '/api/agent/analytics?days=$days$pkgParam',
      requiresAuth: true,
      roleOverride: 'agent',
    );
  }

  static Future<JsonMap?> fetchAgentDashboardData({
    int agencyId = 1,
  }) async {
    final results = await Future.wait([
      _requestFlask(
        'GET',
        '/api/agent/dashboard',
        requiresAuth: true,
        roleOverride: 'agent',
      ),
      fetchAgentOwnPackages(),
    ]);

    final fastDash = results[0] as JsonMap?;
    final ownPackages = results[1] as List<JsonMap>;

    if (fastDash != null && fastDash['success'] == true) {
      final agency = fastDash['agency'] as JsonMap?;
      if (agency != null) {
        isSubscriptionLocked = !(agency['can_create_or_edit_packages'] == true);
      }

      final List<JsonMap> callbacks = [];
      if (fastDash['todays_callbacks'] is List) {
        for (final c in (fastDash['todays_callbacks'] as List)) {
          if (c is Map) {
            final item = JsonMap.from(c);
            final eid =
                int.tryParse('${item['enquiry_id'] ?? item['id'] ?? 0}') ?? 0;
            item['enquiry_code'] ??= eid > 0 ? 'ENQ${10000 + eid}' : 'ENQ';
            item['pilgrim_name'] =
                (item['pilgrim_name'] ?? item['user_name'] ?? 'Pilgrim')
                    .toString()
                    .trim();
            callbacks.add(item);
          }
        }
      }

      fastDash['todays_callbacks'] = callbacks;
      fastDash['packages'] = ownPackages;
      return fastDash;
    }

    return null;
  }

  static Future<List<dynamic>> fetchAgencies() async => [];

  static Future<void> trackStatePackageView({
    required int agencyId,
    required String stateName,
  }) async {}

  static Future<List<JsonMap>> fetchSubscriptionPlans() async {
    final res = await _requestFlask('GET', '/api/subscriptions/plans');
    final List<JsonMap> out = [];
    if (res != null && res['success'] == true && res['plans'] is List) {
      for (final p in (res['plans'] as List)) {
        if (p is Map) out.add(JsonMap.from(p));
      }
    }
    return out;
  }

  static Future<JsonMap?> createSubscriptionOrder(int planId) async {
    return _requestFlask(
      'POST',
      '/api/subscriptions/create-order',
      payload: {'plan_id': planId},
      requiresAuth: true,
      roleOverride: 'agent',
    );
  }

  static Future<JsonMap?> verifySubscriptionPayment({
    required String razorpayOrderId,
    String razorpayPaymentId = '',
    String razorpaySignature = '',
  }) async {
    final res = await _requestFlask(
      'POST',
      '/api/subscriptions/verify-payment',
      payload: {
        'razorpay_order_id': razorpayOrderId,
        'razorpay_payment_id': razorpayPaymentId,
        'razorpay_signature': razorpaySignature,
      },
      requiresAuth: true,
      roleOverride: 'agent',
    );
    if (res != null && res['success'] == true) {
      isSubscriptionLocked = false;
    }
    return res;
  }

  static Future<bool> submitOfflineSubscriptionUtr({
    required int planId,
    required String transactionRef,
  }) async {
    final res = await _requestFlask(
      'POST',
      '/api/subscriptions/offline-request',
      payload: {
        'plan_id': planId,
        'transaction_ref': transactionRef.trim(),
      },
      requiresAuth: true,
      roleOverride: 'agent',
    );
    return res != null && res['success'] == true;
  }
}