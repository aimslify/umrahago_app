import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'location_utils.dart';

/// Active API Target Environment Enum
enum AppEnvironment {
  localFlask, // Local Flask Python API (Port 5000)
  localXampp, // Local XAMPP PHP API (http://localhost:8080/umrahago_api)
  production, // Production cPanel VPS (https://api.umrahago.com)
}

/// Internal result wrapper to distinguish network errors from 4xx API rejections
class _HttpAttempt {
  final http.Response? response;
  final bool isNetworkError;
  _HttpAttempt({this.response, this.isNetworkError = false});
}

class ApiService {
  // ==========================================================================
  // ⚡ INSTANT DEV / PROD TOGGLE
  // ==========================================================================

  // 🟢 MODE 1: LOCAL FLASK PYTHON API (Port 5000 - Recommended for umrahago_backend)
  // Note: Use 'http://10.0.2.2:5000' for Android Emulator, 'http://localhost:5000' for USB (adb reverse tcp:5000 tcp:5000) or Web/iOS, or 'http://192.168.1.5:5000' for Wi-Fi physical phone.
  static AppEnvironment _activeEnv = AppEnvironment.localFlask;
  static bool useProductionMode = false;
  static String activeBaseUrl = 'http://10.0.2.2:5000';

  // 🟡 MODE 2: PRODUCTION VPS MODE (Uncomment below for Live Prod)
  // static AppEnvironment _activeEnv = AppEnvironment.production;
  // static bool useProductionMode = true;
  // static String activeBaseUrl = 'https://api.umrahago.com';

  // 📌 Helper URL Reference Constants (Used by Profile UI display)
  static String localXamppUrl = 'http://localhost:8080/umrahago_api';
  static String localFlaskUrl = 'http://10.0.2.2:5000';
  static String localWifiFlaskUrl = 'http://192.168.1.5:5000';
  static String productionUrl = 'https://api.umrahago.com';

  // ==========================================================================

  static AppEnvironment get currentEnvironment =>
      useProductionMode ? AppEnvironment.production : _activeEnv;

  static String get flaskBaseUrl => activeBaseUrl;
  static String get baseUrl => activeBaseUrl;

  /// Resolves image asset URLs uploaded to backend `assets/` directory (profiles, packages, makkah/madinah hotels)
  static String getImageUrl(String? path,
      {String fallback =
          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600'}) {
    if (path == null || path.trim().isEmpty) return fallback;
    final cleanPath = path.trim();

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

  /// In-memory cache of the authenticated user's JWT token & latest error message.
  static String storedJwtToken = '';
  static String lastError = '';

  /// Fast ordered list of fallback Flask hosts if primary target is unreachable
  static List<String> get candidateFlaskHosts => useProductionMode
      ? [
    'https://api.umrahago.com',
    'http://10.0.2.2:5000',
    'http://localhost:5000',
  ]
      : [
    'http://10.0.2.2:5000', // Android Emulator -> Windows PC localhost:5000
    'http://127.0.0.1:5000', // iOS Simulator / ADB Reverse / Desktop
    'http://localhost:5000',
    'http://192.168.1.5:5000', // Physical Device over Wi-Fi LAN
    'https://api.umrahago.com',
  ];

  /// Legacy XAMPP PHP fallback hosts
  static List<String> get candidatePhpHosts => [
    'http://localhost:8080/umrahago_api',
    'http://10.0.2.2:8080/umrahago_api',
    'http://192.168.1.5:8080/umrahago_api',
  ];

  /// Switch environment dynamically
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
  // 2. JWT TOKEN PERSISTENCE (SharedPreferences)
  // --------------------------------------------------------------------------

  static Future<void> saveToken(String token) async {
    storedJwtToken = token;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('jwt_token', token);
    } catch (_) {}
  }

  static Future<String?> getToken() async {
    if (storedJwtToken.isNotEmpty) return storedJwtToken;
    try {
      final prefs = await SharedPreferences.getInstance();
      storedJwtToken = prefs.getString('jwt_token') ?? '';
      return storedJwtToken.isNotEmpty ? storedJwtToken : null;
    } catch (_) {
      return null;
    }
  }

  static Future<void> clearToken() async {
    storedJwtToken = '';
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('jwt_token');
    } catch (_) {}
  }

  static Future<Map<String, String>> _buildHeaders({bool auth = false}) async {
    final headers = <String, String>{'Content-Type': 'application/json'};
    if (auth) {
      final token = await getToken();
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  // --------------------------------------------------------------------------
  // 3. INTERNAL FAST HTTP HELPERS (Smart Fallback Only on Network Failure)
  // --------------------------------------------------------------------------

  static void _logLocalWarning(String hostUrl, Object error) {
    print('''
================================================================================
⚠️ LOCAL BACKEND UNREACHABLE: $hostUrl
Error: $error
👉 1. Ensure XAMPP MySQL (Port 3306) is running.
👉 2. Ensure Flask server is running: python app.py (Port 5000).
👉 3. On USB device, run: adb reverse tcp:5000 tcp:5000
================================================================================
''');
  }

  static Future<_HttpAttempt> _sendSingleRequest({
    required String method,
    required String hostUrl,
    required String endpoint,
    Map<String, String>? headers,
    Map<String, dynamic>? payload,
    Duration timeout = const Duration(milliseconds: 2500),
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

  /// Unified Flask request helper supporting GET, POST, PUT, DELETE.
  /// Stops immediately if Flask responds with a valid business error (400/401/403/409)
  /// instead of wasting time trying fallback hosts and erasing the real error message.
  static Future<Map<String, dynamic>?> _requestFlask(
      String method,
      String endpoint, {
        Map<String, dynamic>? payload,
        bool requiresAuth = false,
      }) async {
    lastError = '';
    final headers = await _buildHeaders(auth: requiresAuth);

    final orderedHosts = <String>[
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

      // Network timeout/refused -> try next host
      if (attempt.isNetworkError || attempt.response == null) {
        continue;
      }

      final res = attempt.response!;

      // Remember working host for instant 0-fallback subsequent requests
      activeBaseUrl = host;

      if (res.statusCode == 200 || res.statusCode == 201) {
        try {
          return json.decode(res.body) as Map<String, dynamic>;
        } catch (_) {
          lastError = 'Invalid JSON response from $endpoint';
          return null;
        }
      }

      if (res.statusCode == 401 && requiresAuth) {
        await clearToken();
      }

      // Extract clean backend error message (e.g. "Email or mobile already registered")
      try {
        final errBody = json.decode(res.body);
        lastError = errBody['message'] ??
            errBody['error'] ??
            'HTTP ${res.statusCode}: Request failed';
      } catch (_) {
        lastError = 'HTTP ${res.statusCode}: ${res.reasonPhrase}';
      }

      // Stop fallback loop on real client/business errors (400, 401, 403, 409)
      if (res.statusCode >= 400 && res.statusCode < 500 && res.statusCode != 404) {
        return null;
      }
    }

    if (lastError.isEmpty) {
      lastError =
      'Cannot reach UmrahaGo server. Ensure Flask (port 5000) & XAMPP MySQL are running.';
    }
    return null;
  }

  // --------------------------------------------------------------------------
  // 4. AUTH & USERS CRUD (`/api/auth/...`)
  // --------------------------------------------------------------------------

  /// 1. API Health Check: `GET /api/health`
  static Future<bool> checkHealth() async {
    final data = await _requestFlask('GET', '/api/health');
    return data != null &&
        (data['success'] == true || data['status'] == 'success');
  }

  /// 2. User Registration (Guarantees all required Flask keys: first_name, last_name, mobile, email, city, state, password)
  static Future<Map<String, dynamic>?> registerUser({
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
    final nameParts = (fullName ?? '').trim().split(' ');
    final derivedFirstName = (firstName != null && firstName.trim().isNotEmpty)
        ? firstName.trim()
        : (nameParts.isNotEmpty && nameParts.first.isNotEmpty
            ? nameParts.first
            : 'Pilgrim');

    final derivedLastName = (lastName != null && lastName.trim().isNotEmpty)
        ? lastName.trim()
        : (nameParts.length > 1 ? nameParts.sublist(1).join(' ') : 'User');

    final inputContact =
        (mobileOrEmail ?? mobile ?? email ?? '9876543210').trim();
    final isEmailInput = inputContact.contains('@');

    final derivedMobile = isEmailInput
        ? '9876543210'
        : (mobile != null && mobile.trim().isNotEmpty
            ? mobile.trim()
            : (inputContact.isNotEmpty ? inputContact : '9876543210'));

    final derivedEmail = isEmailInput
        ? inputContact.toLowerCase()
        : (email != null && email.trim().isNotEmpty
            ? email.trim().toLowerCase()
            : 'pilgrim@umrahago.com');

    final derivedCity = LocationUtils.normalizeCityName(
        (city != null && city.trim().isNotEmpty) ? city.trim() : 'Bengaluru');
    final derivedState = (state != null && state.trim().isNotEmpty)
        ? state.trim()
        : 'Karnataka';

    final payload = {
      'first_name': derivedFirstName,
      'last_name': derivedLastName,
      'mobile': derivedMobile,
      'email': derivedEmail,
      'city': derivedCity,
      'state': derivedState,
      'password': password.trim().isNotEmpty ? password.trim() : 'TestPassword123',
      'full_name': (fullName ?? '$derivedFirstName $derivedLastName').trim(),
      'mobile_or_email': inputContact,
      'user_role': userRole ?? 'pilgrimUser',
      if (agencyName != null) 'agency_name': agencyName.trim(),
      if (agencyId != null) 'agency_id': agencyId,
    };

    final flaskRes = await _requestFlask(
      'POST',
      '/api/auth/register',
      payload: payload,
    );

    if (flaskRes != null && flaskRes['success'] == true) {
      final token = flaskRes['access_token'] ?? '';
      if (token.toString().isNotEmpty) {
        await saveToken(token.toString());
      }
      return flaskRes;
    }

    // Only fall back to legacy PHP if Flask was completely unreachable
    if (lastError.startsWith('Cannot reach')) {
      final phpResponse = await _postWithFallback('register.php', payload);
      if (phpResponse != null && phpResponse.statusCode == 200) {
        final data = json.decode(phpResponse.body);
        if (data['status'] == 'success' || data['success'] == true) {
          return data;
        }
        lastError = data['message'] ?? 'Registration failed';
      }
    }

    return null;
  }

  /// 3. User Login: `POST /api/auth/login`
  static Future<Map<String, dynamic>?> loginFlaskUser({
    required String mobile,
    required String password,
    String userRole = 'pilgrimUser',
  }) async {
    final payload = {
      'mobile_or_email': mobile.trim(),
      'mobile': mobile.trim(),
      'password': password,
      'user_role': userRole,
    };

    final data = await _requestFlask('POST', '/api/auth/login', payload: payload);
    if (data != null && data['success'] == true) {
      final token = data['access_token'] ?? data['token'] ?? '';
      if (token.toString().isNotEmpty) {
        await saveToken(token.toString());
      }
      return data;
    }

    if (lastError.startsWith('Cannot reach')) {
      final user = await loginUser(
        mobileOrEmail: mobile,
        password: password,
        userRole: userRole,
      );
      if (user != null) return {'success': true, 'user': user};
    }
    return null;
  }

  /// 4. Fetch Current User Profile: `GET /api/auth/profile`
  static Future<Map<String, dynamic>?> fetchUserProfile() async {
    final token = await getToken();
    if (token == null || token.isEmpty) {
      lastError = 'No authentication token found. Please log in.';
      return null;
    }

    final data = await _requestFlask(
      'GET',
      '/api/auth/profile',
      requiresAuth: true,
    );
    if (data != null && data['success'] == true) {
      return data['user'] as Map<String, dynamic>?;
    }
    return null;
  }

  /// 5. Update Current User Profile: `PUT /api/auth/profile`
  static Future<bool> updateUserProfile(Map<String, dynamic> updates) async {
    final data = await _requestFlask(
      'PUT',
      '/api/auth/profile',
      payload: updates,
      requiresAuth: true,
    );
    return data != null && data['success'] == true;
  }

  /// 6. Upload Profile Avatar / Agency Logo: `POST /api/auth/upload-avatar`
  static Future<String?> uploadProfileAvatar(File imageFile) async {
    try {
      final token = await getToken();
      final uri = Uri.parse('$activeBaseUrl/api/auth/upload-avatar');

      final request = http.MultipartRequest('POST', uri);
      if (token != null && token.isNotEmpty) {
        request.headers['Authorization'] = 'Bearer $token';
      }

      request.files.add(
        await http.MultipartFile.fromPath(
          'avatar',
          imageFile.path,
        ),
      );

      final streamedResponse =
          await request.send().timeout(const Duration(seconds: 15));
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200 || response.statusCode == 201) {
        final data = json.decode(response.body);
        if (data['success'] == true) {
          final imageUrl = (data['image_url'] ?? data['logo_url'] ?? '').toString();
          if (imageUrl.isNotEmpty) {
            await updateUserProfile({'logo_url': imageUrl});
          }
          return imageUrl;
        }
      } else {
        print('Upload Avatar HTTP Error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('Upload Avatar Error: $e');
    }
    return null;
  }

  /// Search Hotels in DB (`makkah_hotels` or `madinah_hotels` tables) via Flask `/api/hotels/<city>?search=<query>`
  static Future<List<Map<String, dynamic>>> searchHotels({
    required String city, // 'makkah', 'madinah', 'najaf'
    String search = '',
  }) async {
    final cityParam = city.toLowerCase().trim();
    final searchParam = search.trim();

    final endpoint = cityParam.isEmpty
        ? '/api/hotels?search=${Uri.encodeComponent(searchParam)}'
        : '/api/hotels/$cityParam?search=${Uri.encodeComponent(searchParam)}';

    final flaskData = await _requestFlask('GET', endpoint);

    if (flaskData != null && (flaskData['success'] == true || flaskData['status'] == 'success')) {
      final list = flaskData['hotels'] as List<dynamic>?;
      if (list != null && list.isNotEmpty) {
        return list.map((e) {
          final m = Map<String, dynamic>.from(e);
          final String hName = (m['hotel_name'] ?? m['name'] ?? '').toString();
          final dynamic dist = m['walking_distance'] ?? m['distance'];
          String distStr = '200 meters';
          if (dist != null) {
            final rawDist = dist.toString().trim();
            if (rawDist.isNotEmpty) {
              if (RegExp(r'^\d+$').hasMatch(rawDist)) {
                distStr = '$rawDist meters';
              } else {
                distStr = rawDist;
                if (!distStr.contains('m') && !distStr.contains('meter')) {
                  distStr = '$distStr meters';
                }
              }
            }
          }
          return {
            'id': m['id'],
            'hotel_name': hName,
            'name': hName,
            'walking_distance': distStr,
            'distance': distStr,
          };
        }).toList();
      }
    }

    // Default Fallback matching DB schema columns from user's phpMyAdmin table
    final defaultHotels = {
      'makkah': [
        {'hotel_name': 'Dar Al Ghufran - Al Safwah Towers Hotel', 'walking_distance': '210 meters'},
        {'hotel_name': 'Al Marwa Rayhaan by Rotana', 'walking_distance': '220 meters'},
        {'hotel_name': 'Dar Al Tawhid InterContinental', 'walking_distance': '240 meters'},
        {'hotel_name': 'Al-Maqam al-Sakani Hotel', 'walking_distance': '260 meters'},
        {'hotel_name': 'Al Massa Hotel', 'walking_distance': '270 meters'},
        {'hotel_name': 'Dar Al Eiman Royal Hotel', 'walking_distance': '270 meters'},
        {'hotel_name': 'Mira Saha Hotel', 'walking_distance': '280 meters'},
        {'hotel_name': 'Abdul Aziz Abbas Huwait Hotel 1', 'walking_distance': '310 meters'},
        {'hotel_name': 'Swissôtel Makkah', 'walking_distance': '310 meters'},
        {'hotel_name': 'Mövenpick Hotel & Residence Hajar Tower Makkah', 'walking_distance': '310 meters'},
        {'hotel_name': 'Conrad Jabal Omar Makkah', 'walking_distance': '340 meters'},
      ],
      'madinah': [
        {'hotel_name': 'Anwar Al Madinah Mövenpick (5-Star)', 'walking_distance': '150 meters'},
        {'hotel_name': 'Pullman Zamzam Madina (5-Star)', 'walking_distance': '100 meters'},
        {'hotel_name': 'Dar Al Taqwa Hotel Madinah (5-Star)', 'walking_distance': '50 meters'},
        {'hotel_name': 'Oberoi Hotel Madinah (5-Star)', 'walking_distance': '120 meters'},
        {'hotel_name': 'Crowne Plaza Madinah (5-Star)', 'walking_distance': '200 meters'},
        {'hotel_name': 'Shahd Al Madinah Hotel (5-Star)', 'walking_distance': '80 meters'},
        {'hotel_name': 'Madinah Hilton Hotel (5-Star)', 'walking_distance': '100 meters'},
        {'hotel_name': 'Saja Al Madinah Hotel (4-Star)', 'walking_distance': '400 meters'},
        {'hotel_name': 'Taiba Front Hotel Madinah (4-Star)', 'walking_distance': '250 meters'},
      ],
      'najaf': [
        {'hotel_name': 'Dar Al-Kafil Najaf Hotel (5-Star)', 'walking_distance': '100 meters'},
        {'hotel_name': 'Qasr Al-Dur Najaf Hotel (5-Star)', 'walking_distance': '150 meters'},
        {'hotel_name': 'Zamzam Najaf Hotel (4-Star)', 'walking_distance': '200 meters'},
      ],
    };

    final cityList = defaultHotels[cityParam] ?? defaultHotels['makkah']!;
    if (searchParam.isEmpty) return cityList;

    return cityList.where((h) {
      final name = h['hotel_name']!.toLowerCase();
      return name.contains(searchParam.toLowerCase());
    }).toList();
  }

  // --------------------------------------------------------------------------
  // 5. PACKAGES, ITINERARIES & PERKS CRUD (`/api/packages/...`)
  // --------------------------------------------------------------------------

  /// Fetch all packages (tries Flask `/api/packages` first, falls back to PHP)
  static Future<List<dynamic>> fetchPackages({
    String? category,
    String? destinationType,
    String? departureCity,
    int? agencyId,
    String? search,
    double? lat,
    double? lng,
    double? radiusKm,
  }) async {
    final queryParams = <String, String>{
      if (category != null && category.isNotEmpty) 'category': category,
      if (destinationType != null && destinationType.isNotEmpty)
        'destination_type': destinationType,
      if (departureCity != null && departureCity.isNotEmpty)
        'departure_city': departureCity,
      if (agencyId != null) 'agency_id': agencyId.toString(),
      if (search != null && search.isNotEmpty) 'search': search,
      if (lat != null) 'lat': lat.toString(),
      if (lng != null) 'lng': lng.toString(),
      if (radiusKm != null) 'radius_km': radiusKm.toString(),
    };

    final queryString = queryParams.isNotEmpty
        ? '?${Uri(queryParameters: queryParams).query}'
        : '';

    final flaskData = await _requestFlask('GET', '/api/packages$queryString');
    if (flaskData != null && flaskData['success'] == true) {
      return (flaskData['packages'] as List<dynamic>?) ?? [];
    }

    // Legacy PHP fallback
    final response = await _getWithFallback('get_packages.php$queryString');
    if (response != null && response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'success') return data['data'] ?? [];
    }
    return [];
  }

  /// Fetch single package with nested `itineraries` and `ziyarat_perks`
  static Future<Map<String, dynamic>?> fetchPackageDetail(int packageId) async {
    final data = await _requestFlask('GET', '/api/packages/$packageId');
    if (data != null && data['success'] == true) {
      return data['package'] as Map<String, dynamic>?;
    }
    return null;
  }

  /// Create New Package (Agent Portal: POST /api/packages or create_package.php)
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
  }) async {
    final payload = {
      'agency_id': agencyId,
      if (agencyName != null && agencyName.isNotEmpty)
        'agency_name': agencyName,
      'title': title.trim(),
      'category': category,
      'destination_type': destinationType,
      'badge_text': badgeText,
      'departure_city': departureCity,
      'departure_state': departureState,
      'price': price,
      'available_seats': availableSeats,
      'total_seats': totalSeats,
      'duration_days': durationDays,
      'validity_expiry_date': validityExpiryDate,
      'hotel_rating_stars': hotelRatingStars,
      'makkah_hotel': makkahHotel,
      'makkah_distance': makkahDistance,
      'makkah_nights': makkahNights,
      'madinah_hotel': madinahHotel,
      'madinah_distance': madinahDistance,
      'madinah_nights': madinahNights,
      'najaf_hotel': najafHotel ?? '',
      'najaf_distance': najafDistance ?? '',
      'najaf_nights': najafNights ?? '',
      'transport_type': transportType,
      'meals_plan': mealsPlan,
      'cover_image_url': coverImageUrl,
      'promo_video_url': promoVideoUrl ?? '',
      'status': 'Active',
    };

    final flaskRes = await _requestFlask('POST', '/api/packages', payload: payload, requiresAuth: true);
    if (flaskRes != null && (flaskRes['success'] == true || flaskRes['status'] == 'success')) {
      return true;
    }

    final phpRes = await _postWithFallback('create_package.php', payload);
    if (phpRes != null && phpRes.statusCode == 200) {
      try {
        final data = json.decode(phpRes.body);
        return data['status'] == 'success' || data['success'] == true;
      } catch (_) {}
    }

    return false;
  }

  /// Delete a package
  static Future<bool> deletePackage(int packageId) async {
    final data = await _requestFlask(
      'DELETE',
      '/api/packages/$packageId',
      requiresAuth: true,
    );
    return data != null && data['success'] == true;
  }

  // --------------------------------------------------------------------------
  // 6. BOOKINGS CRUD (`/api/bookings/...`)
  // --------------------------------------------------------------------------

  static Future<List<dynamic>> fetchBookings({
    int? agencyId,
    String? mobile,
    String? bookingStatus,
  }) async {
    final queryParams = <String, String>{
      if (agencyId != null) 'agency_id': agencyId.toString(),
      if (mobile != null && mobile.isNotEmpty) 'mobile': mobile,
      if (bookingStatus != null && bookingStatus.isNotEmpty)
        'booking_status': bookingStatus,
    };
    final qs = queryParams.isNotEmpty
        ? '?${Uri(queryParameters: queryParams).query}'
        : '';

    final data = await _requestFlask('GET', '/api/bookings$qs');
    if (data != null && data['success'] == true) {
      return (data['bookings'] as List<dynamic>?) ?? [];
    }
    return [];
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
    final payload = {
      'package_id': packageId,
      'pilgrim_name': pilgrimName,
      'mobile': mobile,
      'email': email,
      'departure_city': city ?? 'Mumbai',
      'travel_date': travelDate ?? '2026-10-01',
      'room_sharing': roomSharing ?? 'Quad Sharing (4 Pilgrims / Room)',
      'adults_count': adultsCount,
      'children_count': childrenCount,
    };

    final flaskData =
    await _requestFlask('POST', '/api/bookings', payload: payload);
    if (flaskData != null && flaskData['success'] == true) {
      return true;
    }

    if (lastError.startsWith('Cannot reach')) {
      final response = await _postWithFallback('create_booking.php', payload);
      if (response != null && response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'success';
      }
    }
    return false;
  }

  static Future<bool> updateBookingStatus(int bookingId, String status) async {
    final data = await _requestFlask(
      'PUT',
      '/api/bookings/$bookingId',
      payload: {'booking_status': status},
      requiresAuth: true,
    );
    return data != null && data['success'] == true;
  }

  static Future<bool> deleteBooking(int bookingId) async {
    final data = await _requestFlask(
      'DELETE',
      '/api/bookings/$bookingId',
      requiresAuth: true,
    );
    return data != null && data['success'] == true;
  }

  // --------------------------------------------------------------------------
  // 7. ENQUIRIES / LEADS CRUD (`/api/enquiries/...`)
  // --------------------------------------------------------------------------

  static Future<List<dynamic>> fetchEnquiries({
    int? agencyId,
    String? status,
  }) async {
    final queryParams = <String, String>{
      if (agencyId != null) 'agency_id': agencyId.toString(),
      if (status != null && status.isNotEmpty) 'status': status,
    };
    final qs = queryParams.isNotEmpty
        ? '?${Uri(queryParameters: queryParams).query}'
        : '';

    final data = await _requestFlask('GET', '/api/enquiries$qs');
    if (data != null && data['success'] == true) {
      return (data['enquiries'] as List<dynamic>?) ?? [];
    }
    return [];
  }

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
    final payload = {
      'package_id': packageId,
      'agency_id': agencyId,
      'pilgrim_name': pilgrimName,
      'mobile': mobile,
      'email': email,
      'departure_city': city ?? 'Mumbai',
      'travel_month': travelMonth ?? 'October 2026',
      'pilgrims_count': pilgrimsCount,
      'message': message ?? 'Request Enquiry',
    };

    final flaskData =
    await _requestFlask('POST', '/api/enquiries', payload: payload);
    if (flaskData != null && flaskData['success'] == true) {
      return true;
    }

    if (lastError.startsWith('Cannot reach')) {
      final response = await _postWithFallback('create_enquiry.php', payload);
      if (response != null && response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['status'] == 'success';
      }
    }
    return false;
  }

  static Future<bool> updateEnquiryStatus(int enquiryId, String status) async {
    final data = await _requestFlask(
      'PUT',
      '/api/enquiries/$enquiryId',
      payload: {'status': status},
      requiresAuth: true,
    );
    return data != null && data['success'] == true;
  }

  static Future<bool> deleteEnquiry(int enquiryId) async {
    final data = await _requestFlask(
      'DELETE',
      '/api/enquiries/$enquiryId',
      requiresAuth: true,
    );
    return data != null && data['success'] == true;
  }

  // --------------------------------------------------------------------------
  // 8. AGENCIES & AGENT DASHBOARD (`/api/agencies` & `/api/dashboard`)
  // --------------------------------------------------------------------------

  static Future<List<dynamic>> fetchAgencies() async {
    final data = await _requestFlask('GET', '/api/agencies');
    if (data != null && data['success'] == true) {
      return (data['agencies'] as List<dynamic>?) ?? [];
    }
    return [];
  }

  static Future<Map<String, dynamic>?> fetchAgentDashboardData({
    int agencyId = 1,
  }) async {
    final flaskData = await _requestFlask('GET', '/api/dashboard/$agencyId');
    if (flaskData != null && flaskData['success'] == true) {
      return flaskData;
    }

    // Legacy PHP fallback
    final response =
    await _getWithFallback('get_agent_dashboard.php?agency_id=$agencyId');
    if (response != null && response.statusCode == 200) {
      final data = json.decode(response.body);
      if (data['status'] == 'success') return data;
    }
    return null;
  }

  static Future<void> trackStatePackageView({
    required int agencyId,
    required String stateName,
  }) async {
    await _requestFlask(
      'POST',
      '/api/dashboard/$agencyId/track-view',
      payload: {'state_name': stateName},
    );
  }

  // --------------------------------------------------------------------------
  // 9. LEGACY PHP MYSQL FALLBACK HELPERS (Port 8080)
  // --------------------------------------------------------------------------

  static Future<http.Response?> _postWithFallback(
      String endpoint, Map<String, dynamic> body) async {
    final payload = json.encode(body);
    final headers = {'Content-Type': 'application/json'};

    for (final url in candidatePhpHosts) {
      try {
        final response = await http
            .post(Uri.parse('$url/$endpoint'), headers: headers, body: payload)
            .timeout(const Duration(seconds: 2));
        if (response.statusCode == 200) return response;
      } catch (_) {}
    }
    return null;
  }

  static Future<http.Response?> _getWithFallback(String endpoint) async {
    for (final url in candidatePhpHosts) {
      try {
        final response = await http
            .get(Uri.parse('$url/$endpoint'))
            .timeout(const Duration(seconds: 2));
        if (response.statusCode == 200) return response;
      } catch (_) {}
    }
    return null;
  }

  static Future<bool> checkDbConnection() async {
    if (await checkHealth()) return true;
    final response = await _getWithFallback('db_connect.php');
    if (response != null && response.statusCode == 200) {
      return response.body.contains('success') ||
          response.body.contains('DB connected');
    }
    return false;
  }

  static Future<Map<String, dynamic>?> loginUser({
    required String mobileOrEmail,
    required String password,
    required String userRole,
  }) async {
    try {
      final response = await _postWithFallback('login.php', {
        'mobile_or_email': mobileOrEmail,
        'password': password,
        'user_role': userRole,
      });

      if (response != null && response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data['status'] == 'success') return data['user'];
        lastError = data['message'] ?? 'Authentication failed';
      }
    } catch (e) {
      lastError = 'Login API error: $e';
    }
    return null;
  }
}