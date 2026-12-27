import 'dart:io';
import 'package:flutter/cupertino.dart' show CupertinoPicker;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';
import '../../theme/app_theme.dart';
import '../../widgets/animated_confirmation_dialog.dart';
import '../../widgets/crescent_mosque_logo.dart';

class _ExtraHotelStay {
  String city;
  TextEditingController? _cityController;
  TextEditingController? _hotelController;
  String stayDays;
  List<String>? _citySuggestions;
  bool? _showCitySuggestions;

  TextEditingController get cityController =>
      _cityController ??= TextEditingController(text: city);
  set cityController(TextEditingController c) => _cityController = c;

  TextEditingController get hotelController =>
      _hotelController ??= TextEditingController();
  set hotelController(TextEditingController c) => _hotelController = c;

  List<String> get citySuggestions => _citySuggestions ??= const [];
  set citySuggestions(List<String> list) => _citySuggestions = list;

  bool get showCitySuggestions => _showCitySuggestions ??= false;
  set showCitySuggestions(bool val) => _showCitySuggestions = val;

  _ExtraHotelStay({
    required this.city,
    TextEditingController? cityController,
    TextEditingController? hotelController,
    this.stayDays = '2 Days',
    List<String>? citySuggestions,
    bool? showCitySuggestions,
  })  : _cityController = cityController,
        _hotelController = hotelController,
        _citySuggestions = citySuggestions ?? const [],
        _showCitySuggestions = showCitySuggestions ?? false;
}

class CreatePackageScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;
  final Map<String, dynamic>? existingPackageData;
  final bool isDuplicate;

  const CreatePackageScreen({
    super.key,
    this.userData,
    this.existingPackageData,
    this.isDuplicate = false,
  });

  @override
  State<CreatePackageScreen> createState() => _CreatePackageScreenState();
}

class _CreatePackageScreenState extends State<CreatePackageScreen> {
int _currentStep = 1; // Step 1 to 4 Series Wizard
bool _isSubmitting = false;
final FocusNode _priceFocusNode = FocusNode();

bool get _isEditMode =>
widget.existingPackageData != null && !widget.isDuplicate;
bool get _isDuplicateMode =>
widget.existingPackageData != null && widget.isDuplicate;

@override
void initState() {
super.initState();
_priceFocusNode.addListener(() {
if (!_priceFocusNode.hasFocus) {
_validateAndShowMinPriceModalIfNeeded();
}
});
if (widget.userData != null) {
final nameVal = (widget.userData?['agency_name'] ??
widget.userData?['owner_name'] ??
widget.userData?['full_name'] ??
'')
.toString();
if (nameVal.isNotEmpty) {
_agencyController.text = nameVal;
}

final agentCity = (widget.userData?['city'] ?? '').toString().trim();
final agentState = (widget.userData?['state'] ?? '').toString().trim();
if (agentCity.isNotEmpty) {
_selectedDepartureCity = agentCity;
_citySearchController.text = agentCity;
}
if (agentState.isNotEmpty) {
_stateController.text = agentState;
}
}

if (widget.existingPackageData != null) {
final pkg = widget.existingPackageData!;

// Destination Type
final pType = (pkg['pilgrimage_type'] ?? pkg['destination_type'] ?? '')
.toString()
.trim();
if (pType.isNotEmpty) {
_selectedDestinationType =
pType.toLowerCase().contains('baghdad') ? 'Baghdad' : 'Umrah';
} else {
_selectedDestinationType = 'Umrah';
}

// Title
final origTitle =
(pkg['pkg_name'] ?? pkg['title'] ?? pkg['package_name'] ?? '')
.toString();
_titleController.text = widget.isDuplicate && origTitle.isNotEmpty
? '$origTitle (Copy)'
: origTitle;

// Formatted Price
final rawPrice = (pkg['package_price'] ??
pkg['price'] ??
pkg['quad_sharing_price'] ??
'')
.toString();
final numPrice =
double.tryParse(rawPrice.replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0.0;
if (numPrice > 0) {
_priceController.text =
_formatPriceByCountry(numPrice.toInt().toString());
}

// Duration & Seats
final dur =
(pkg['trip_duration'] ?? pkg['duration_days'] ?? '').toString();
if (dur.isNotEmpty && dur != '0') {
_durationDaysController.text = dur;
}

final seats =
(pkg['available_seats'] ?? pkg['total_seats'] ?? '').toString();
if (seats.isNotEmpty && seats != '0') {
_seatsController.text = seats;
}

// Category (maps DB 'Comfort' back to UI 'Family' if needed)
final rawCat =
(pkg['pkg_cat'] ?? pkg['category'] ?? pkg['badge_text'] ?? '')
.toString()
.trim();
final mappedCat = rawCat == 'Comfort' ? 'Family' : rawCat;
if (mappedCat.isNotEmpty && _categories.contains(mappedCat)) {
_selectedCategory = mappedCat;
}

// Departure City & State
final city =
(pkg['dept_city'] ?? pkg['departure_city'] ?? '').toString().trim();
if (city.isNotEmpty) {
_citySearchController.text = city;
_selectedDepartureCity = city;
}

final state =
(pkg['dept_state'] ?? pkg['departure_state'] ?? '').toString().trim();
if (state.isNotEmpty) {
_stateController.text = state;
}

// Dates (skip old past dates when duplicating)
if (!widget.isDuplicate) {
final rawDept = (pkg['dept_date'] ?? '').toString();
if (rawDept.length >= 10) {
_departureDate = DateTime.tryParse(rawDept.substring(0, 10));
}
final rawLastBook = (pkg['last_booking_date'] ?? '').toString();
if (rawLastBook.length >= 10) {
_lastBookingDate = DateTime.tryParse(rawLastBook.substring(0, 10));
}
}

// Step 2: Hotels (reads hydrated `hotels` list first, falls back to flat fields)
final hotelsList = pkg['hotels'];
if (hotelsList is List && hotelsList.isNotEmpty) {
for (final h in hotelsList) {
if (h is! Map) continue;
final hCity = (h['city'] ?? '').toString().trim().toLowerCase();
final hName = (h['hotel_name'] ?? '').toString().trim();
final hDist = (h['walking_distance'] ?? '').toString().trim();
final hNightsInt = int.tryParse('${h['nights'] ?? 0}') ?? 0;
final nightsLabel = hNightsInt > 0 ? '$hNightsInt Days' : null;

if (hCity.contains('madina') || hCity.contains('medina')) {
if (hName.isNotEmpty) _madinahHotelController.text = hName;
if (hDist.isNotEmpty) _madinahDistanceController.text = hDist;
if (nightsLabel != null && _nightsOptions.contains(nightsLabel)) {
_madinahNights = nightsLabel;
}
} else if (hCity.contains('makka') ||
hCity.contains('baghdad') ||
_makkahHotelController.text.isEmpty) {
if (hName.isNotEmpty) _makkahHotelController.text = hName;
if (hDist.isNotEmpty) _makkahDistanceController.text = hDist;
if (nightsLabel != null && _nightsOptions.contains(nightsLabel)) {
_makkahNights = nightsLabel;
}
} else if (hName.isNotEmpty) {
_extraHotels.add(
_ExtraHotelStay(
city: (h['city'] ?? '').toString().trim(),
cityController: TextEditingController(
text: (h['city'] ?? '').toString().trim(),
),
hotelController: TextEditingController(text: hName),
stayDays: (nightsLabel != null &&
_nightsOptions.contains(nightsLabel))
? nightsLabel
: '2 Days',
),
);
}
}
} else {
final makH = (pkg['makkah_hotel'] ?? '').toString();
if (makH.isNotEmpty) _makkahHotelController.text = makH;
final madH = (pkg['madinah_hotel'] ?? '').toString();
if (madH.isNotEmpty) _madinahHotelController.text = madH;
}

// Step 3: Itinerary (Transport, Meals, Ziyarat Perks)
final itin = pkg['itinerary'];
if (itin is Map) {
final tList = itin['transport'];
if (tList is List && tList.isNotEmpty) {
final firstT = tList.first.toString().trim();
if (_transportOptions.contains(firstT)) {
_selectedTransport = firstT;
}
}
final mList = itin['meals'];
if (mList is List && mList.isNotEmpty) {
final firstM = mList.first.toString().trim();
if (_mealsOptions.contains(firstM)) {
_selectedMeals = firstM;
}
}
final zList = itin['ziyarat_places'];
if (zList is List && zList.isNotEmpty) {
final savedSet = zList.map((e) => e.toString().trim()).toSet();
final targetMap =
(_selectedDestinationType ?? '').contains('Baghdad')
? _baghdadZiyaratPerks
: _umrahZiyaratPerks;
targetMap.updateAll((key, _) => savedSet.contains(key));
}
}

// Cover Image
final img = (pkg['banner_image_url'] ?? pkg['cover_image_url'] ?? '')
.toString();
if (img.isNotEmpty && !img.startsWith('assets/')) {
_imageUrlController.text = img;
}
}
}

void _updateAutoGeneratedTitle() {
String pilgrimStr = 'Umrah';
if (_selectedDestinationType != null &&
_selectedDestinationType!.isNotEmpty) {
final dest = _selectedDestinationType!;
if (dest.contains('Baghdad')) {
pilgrimStr = 'Baghdad Ziyarat';
} else {
pilgrimStr = 'Umrah';
}
}

final catStr = (_selectedCategory != null && _selectedCategory!.isNotEmpty)
? _selectedCategory!
: '';

String baseTitle = catStr.isNotEmpty ? '$catStr $pilgrimStr' : pilgrimStr;

if (_departureDate != null) {
const monthNames = [
'Jan',
'Feb',
'Mar',
'Apr',
'May',
'Jun',
'Jul',
'Aug',
'Sep',
'Oct',
'Nov',
'Dec',
];
final monthStr = monthNames[_departureDate!.month - 1];
final yearStr = _departureDate!.year.toString();
_titleController.text = '$baseTitle - $monthStr $yearStr';
} else {
_titleController.text = baseTitle;
}
}

String get _activeCurrencySymbol {
final country = (widget.userData?['country'] ??
widget.userData?['agency_country'] ??
'India')
.toString()
.trim()
.toLowerCase();

if (country.contains('saudi') || country.contains('ksa')) {
return 'SAR';
} else if (country.contains('uae') ||
country.contains('dubai') ||
country.contains('emirates')) {
return 'AED';
} else if (country.contains('uk') ||
country.contains('britain') ||
country.contains('london')) {
return '£';
} else if (country.contains('us') || country.contains('america')) {
return '\$';
}
return '₹';
}

String _formatIndianCurrency(String text) {
String digits = text.replaceAll(RegExp(r'[^0-9]'), '');
if (digits.isEmpty) return '';
if (digits.length <= 3) return digits;

String lastThree = digits.substring(digits.length - 3);
String otherDigits = digits.substring(0, digits.length - 3);

String formattedOther = '';
while (otherDigits.length > 2) {
formattedOther =
',${otherDigits.substring(otherDigits.length - 2)}$formattedOther';
otherDigits = otherDigits.substring(0, otherDigits.length - 2);
}
formattedOther = '$otherDigits$formattedOther';

return '$formattedOther,$lastThree';
}

String _formatInternationalCurrency(String text) {
String digits = text.replaceAll(RegExp(r'[^0-9]'), '');
if (digits.isEmpty) return '';

final reg = RegExp(r'\B(?=(\d{3})+(?!\d))');
return digits.replaceAllMapped(reg, (Match m) => ',');
}

String _formatPriceByCountry(String input) {
final digits = input.replaceAll(RegExp(r'[^0-9]'), '');
if (digits.isEmpty) return '';

if (_activeCurrencySymbol == '₹') {
return _formatIndianCurrency(digits);
} else {
return _formatInternationalCurrency(digits);
}
}

// Step 1: Basic Info & Pricing Controllers
final _titleController = TextEditingController();
String? _selectedCategory;
String _selectedDepartureCity = '';
final _citySearchController = TextEditingController();
final _stateController = TextEditingController();
bool _showCitySuggestions = false;
bool _isPosterUploaded = false;
String? _uploadedPosterName;
File? _selectedImageFile;
final ImagePicker _picker = ImagePicker();

final _seatsController = TextEditingController();
final _priceController = TextEditingController();
final _durationDaysController = TextEditingController();
DateTime? _departureDate;
DateTime? _lastBookingDate;

// Step 2: Destination Type & Hotel Accommodations
String? _selectedDestinationType;
final List<String> _destinationTypes = const [
'Umrah',
'Baghdad',
];

final _makkahHotelController = TextEditingController();
String _makkahNights = '4 Days';
final _makkahDistanceController = TextEditingController();
List<Map<String, dynamic>> _makkahHotelSuggestions = [];
bool _showMakkahHotelSuggestions = false;

final _madinahHotelController = TextEditingController();
String _madinahNights = '3 Days';
final _madinahDistanceController = TextEditingController();
List<Map<String, dynamic>> _madinahHotelSuggestions = [];
bool _showMadinahHotelSuggestions = false;

final _najafHotelController = TextEditingController();
String _najafNights = '2 Days';
final _najafDistanceController = TextEditingController();

// Dynamic Extra Hotels List
final List<_ExtraHotelStay> _extraHotels = [];

final List<String> _iraqCities = const [
'Baghdad',
'Karbala',
'Najaf',
'Kufa',
'Basra',
'Samarra',
'Erbil',
'Sulaymaniyah',
'Kirkuk',
'Mosul',
'Hilla (Babylon)',
'Nasiriyah',
'Amarah',
'Diwaniyah',
'Ramadi',
'Fallujah',
'Baqubah',
'Zakho',
'Duhok',
'Kut',
];

final List<String> _worldPilgrimageCities = const [
'Makkah (Saudi Arabia)',
'Madinah (Saudi Arabia)',
'Jeddah (Saudi Arabia)',
'Riyadh (Saudi Arabia)',
'Taif (Saudi Arabia)',
'Dammam (Saudi Arabia)',
'Karbala (Iraq)',
'Najaf (Iraq)',
'Baghdad (Iraq)',
'Kufa (Iraq)',
'Basra (Iraq)',
'Samarra (Iraq)',
'Erbil (Iraq)',
'Dubai (UAE)',
'Abu Dhabi (UAE)',
'Sharjah (UAE)',
'Doha (Qatar)',
'Kuwait City (Kuwait)',
'Muscat (Oman)',
'Manama (Bahrain)',
'Cairo (Egypt)',
'Alexandria (Egypt)',
'Damascus (Syria)',
'Amman (Jordan)',
'Jerusalem / Al-Quds (Palestine)',
'Istanbul (Turkey)',
'Bursa (Turkey)',
'Konya (Turkey)',
'Bukhara (Uzbekistan)',
'Samarkand (Uzbekistan)',
'Mashhad (Iran)',
'Qom (Iran)',
'Tehran (Iran)',
'Shiraz (Iran)',
'Mumbai (India)',
'Delhi (India)',
'Bengaluru (India)',
'Hyderabad (India)',
'Kolkata (India)',
'Lahore (Pakistan)',
'Karachi (Pakistan)',
'Islamabad (Pakistan)',
'Dhaka (Bangladesh)',
'Kuala Lumpur (Malaysia)',
'Jakarta (Indonesia)',
'Surabaya (Indonesia)',
'London (United Kingdom)',
'Manchester (United Kingdom)',
'New York (USA)',
'Chicago (USA)',
'Toronto (Canada)',
'Sydney (Australia)',
];

// Step 3: Transport, Catering & Dynamic Destination Perks
String _selectedTransport = 'Shared AC Bus';
String _selectedMeals = '3 Daily Buffet Meals Included';

final Map<String, bool> _umrahZiyaratPerks = {
'⛰ Taif Mountain Visit': true,
'🏔 Cave of Hira (Jabal Al-Nour)': true,
'🕌 Masjid Quba & Qiblatayn': true,
'🛡 Mount Uhud Battlefield': true,
'🌴 Madinah Date Palms Farm': true,
'💧 5L Zamzam Water': true,
};

final Map<String, bool> _baghdadZiyaratPerks = {
'🕌 Basra City & Shrine Excursion (Basra Tour)': true,
'🕌 Shrine of Sheikh Abdul Qadir Gilani (RA) Baghdad': true,
'🕌 Great Mosque of Kufa (Al-Kufa)': true,
'🛡 Holy Shrine of Imam Hussain (AS) Karbala': true,
'🕌 Holy Shrine of Imam Ali (AS) Najaf': true,
};

// Step 4: Media, Virtual Tour & Publishing
final _imageUrlController = TextEditingController();
final _agencyController = TextEditingController();
bool _termsAgreed = true;

final List<String> _categories = const [
'Economy',
'Deluxe',
'Premium',
'VIP',
'Family',
'Ramzan',
];

final Map<String, Color> _categoryColors = {
'Economy': const Color(0xFF059669),
'Deluxe': const Color(0xFF2563EB),
'Premium': const Color(0xFF064E3B),
'VIP': const Color(0xFFD97706),
'Family': const Color(0xFF0284C7),
'Ramzan': const Color(0xFF7C3AED),
};

final Map<String, IconData> _categoryIcons = const {
'Economy': Icons.monetization_on_rounded,
'Deluxe': Icons.stars_rounded,
'Premium': Icons.workspace_premium_rounded,
'VIP': Icons.diamond_rounded,
'Family': Icons.family_restroom_rounded,
'Ramzan': Icons.nights_stay_rounded,
};

final Map<String, Color> _categoryUnselectedBgs = {
'Economy': const Color(0xFFECFDF5),
'Deluxe': const Color(0xFFDBEAFE),
'Premium': const Color(0xFFE8F2EC),
'VIP': const Color(0xFFFEF3C7),
'Family': const Color(0xFFE0F2FE),
'Ramzan': const Color(0xFFF5F3FF),
};

// All PAN India Cities Mapped to State
final Map<String, String> _panIndiaCitiesMap = const {
'Mumbai': 'Maharashtra',
'New Delhi': 'Delhi',
'Hyderabad': 'Telangana',
'Bengaluru': 'Karnataka',
'Chennai': 'Tamil Nadu',
'Kolkata': 'West Bengal',
'Ahmedabad': 'Gujarat',
'Pune': 'Maharashtra',
'Kozhikode': 'Kerala',
'Lucknow': 'Uttar Pradesh',
'Jaipur': 'Rajasthan',
'Srinagar': 'Jammu & Kashmir',
'Surat': 'Gujarat',
'Kanpur': 'Uttar Pradesh',
'Nagpur': 'Maharashtra',
'Indore': 'Madhya Pradesh',
'Bhopal': 'Madhya Pradesh',
'Patna': 'Bihar',
'Vadodara': 'Gujarat',
'Ghaziabad': 'Uttar Pradesh',
'Ludhiana': 'Punjab',
'Agra': 'Uttar Pradesh',
'Nashik': 'Maharashtra',
'Faridabad': 'Haryana',
'Meerut': 'Uttar Pradesh',
'Rajkot': 'Gujarat',
'Varanasi': 'Uttar Pradesh',
'Aurangabad': 'Maharashtra',
'Amritsar': 'Punjab',
'Navi Mumbai': 'Maharashtra',
'Ranchi': 'Jharkhand',
'Guwahati': 'Assam',
'Chandigarh': 'Chandigarh',
'Mysuru': 'Karnataka',
'Bareilly': 'Uttar Pradesh',
'Aligarh': 'Uttar Pradesh',
'Tiruchirappalli': 'Tamil Nadu',
'Bhubaneswar': 'Odisha',
'Salem': 'Tamil Nadu',
'Warangal': 'Telangana',
'Guntur': 'Andhra Pradesh',
'Vijayawada': 'Andhra Pradesh',
'Kochi': 'Kerala',
'Mangaluru': 'Karnataka',
'Thiruvananthapuram': 'Kerala',
'Madurai': 'Tamil Nadu',
'Coimbatore': 'Tamil Nadu',
'Dehradun': 'Uttarakhand',
'Shimla': 'Himachal Pradesh',
'Jammu': 'Jammu & Kashmir',
'Goa': 'Goa',
'Raipur': 'Chhattisgarh',
'Cuttack': 'Odisha',
'Jamshedpur': 'Jharkhand',
'Jodhpur': 'Rajasthan',
'Udaipur': 'Rajasthan',
'Ajmer': 'Rajasthan',
'Gwalior': 'Madhya Pradesh',
'Jabalpur': 'Madhya Pradesh',
'Gorakhpur': 'Uttar Pradesh',
'Noida': 'Uttar Pradesh',
};

final List<String> _nightsOptions = const [
'1 Day',
'2 Days',
'3 Days',
'4 Days',
'5 Days',
'6 Days',
'7 Days',
'8 Days',
'9 Days',
'10 Days',
'12 Days',
'14 Days',
'15 Days',
'20 Days',
'21 Days',
'28 Days',
'30 Days',
];

final List<String> _transportOptions = const [
'Shared AC Bus',
'Private Luxury Transit (SUV / Innova)',
'Haramain Express Bullet Train',
'Private VIP Coach',
'Flight + Bus Transfers Included',
];

final List<String> _mealsOptions = const [
'3 Daily Buffet Meals Included',
'Full Board (Breakfast, Lunch & Dinner)',
'Half Board (Breakfast & Dinner)',
'Breakfast Only Included',
'No Meals Included (Self Catering)',
];

@override
void dispose() {
_priceFocusNode.dispose();
for (final extra in _extraHotels) {
extra.cityController.dispose();
extra.hotelController.dispose();
}
_titleController.dispose();
_citySearchController.dispose();
_stateController.dispose();
_seatsController.dispose();
_priceController.dispose();
_durationDaysController.dispose();
_makkahHotelController.dispose();
_makkahDistanceController.dispose();
_madinahHotelController.dispose();
_madinahDistanceController.dispose();
_najafHotelController.dispose();
_najafDistanceController.dispose();
_imageUrlController.dispose();
_agencyController.dispose();
super.dispose();
}

void _showMinPriceModal({bool refocus = true}) {
if (!mounted) return;
showAnimatedConfirmationModal(
context,
title: 'Minimum Price ₹1,00,000 ⚠️',
message:
'The minimum price for an Umrah package is ₹1,00,000 (Rs. 1 Lakh) per pilgrim. Package price below 1 Lakh is not allowed.',
icon: Icons.payments_rounded,
iconColor: const Color(0xFFDC2626),
primaryColor: const Color(0xFFDC2626),
buttonText: 'Got It',
onConfirm: () {
if (refocus && mounted) {
Future.delayed(const Duration(milliseconds: 100), () {
if (mounted) {
FocusScope.of(context).requestFocus(_priceFocusNode);
}
});
}
},
);
}

bool _validateAndShowMinPriceModalIfNeeded() {
final rawText = _priceController.text.replaceAll(RegExp(r'[^0-9.]'), '');
if (rawText.isEmpty) return true;
final priceVal = double.tryParse(rawText) ?? 0.0;
if (priceVal > 0 && priceVal < 100000) {
_showMinPriceModal(refocus: true);
return false;
}
return true;
}

bool _validateStep1() {
final rawText = _priceController.text.replaceAll(RegExp(r'[^0-9.]'), '');
final priceVal = double.tryParse(rawText) ?? 0.0;

if (priceVal < 100000) {
_showMinPriceModal();
return false;
}
return true;
}

void _nextStep() {
if (_isSubmitting) return;
if (_currentStep == 1) {
if (!_validateStep1()) return;
}
if (_currentStep < 4) {
setState(() => _currentStep++);
} else {
_publishPackageToMarket(status: 'Published');
}
}

void _prevStep() {
if (_isSubmitting) return;
if (_currentStep > 1) {
setState(() => _currentStep--);
} else {
Navigator.pop(context);
}
}

Future<void> _pickPosterImage() async {
showModalBottomSheet(
context: context,
shape: const RoundedRectangleBorder(
borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
),
backgroundColor: Colors.white,
builder: (modalContext) {
return SafeArea(
child: Padding(
padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
child: Column(
mainAxisSize: MainAxisSize.min,
crossAxisAlignment: CrossAxisAlignment.start,
children: [
const Row(
children: [
Icon(
Icons.add_a_photo_rounded,
color: Color(0xFF064E3B),
size: 20,
),
SizedBox(width: 8),
Text(
'Select Package Poster Source',
style: TextStyle(
fontSize: 15,
fontWeight: FontWeight.bold,
color: Color(0xFF173B2B),
),
),
],
),
const SizedBox(height: 16),
InkWell(
onTap: () {
Navigator.pop(modalContext);
_pickFromSource(ImageSource.gallery);
},
child: Padding(
padding: const EdgeInsets.symmetric(vertical: 10),
child: Row(
children: [
Container(
padding: const EdgeInsets.all(8),
decoration: const BoxDecoration(
color: Color(0xFFE8F2EC),
shape: BoxShape.circle,
),
child: const Icon(
Icons.photo_library_rounded,
color: Color(0xFF064E3B),
size: 20,
),
),
const SizedBox(width: 12),
const Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
'Device Gallery',
style: TextStyle(
fontWeight: FontWeight.bold,
fontSize: 13.5,
),
),
SizedBox(height: 2),
Text(
'Choose PNG, JPG or WEBP image from photos',
style: TextStyle(
fontSize: 11,
color: Color(0xFF64756A),
),
),
],
),
),
],
),
),
),
const Divider(height: 1),
InkWell(
onTap: () {
Navigator.pop(modalContext);
_pickFromSource(ImageSource.camera);
},
child: Padding(
padding: const EdgeInsets.symmetric(vertical: 10),
child: Row(
children: [
Container(
padding: const EdgeInsets.all(8),
decoration: const BoxDecoration(
color: Color(0xFFE8F2EC),
shape: BoxShape.circle,
),
child: const Icon(
Icons.camera_alt_rounded,
color: Color(0xFF064E3B),
size: 20,
),
),
const SizedBox(width: 12),
const Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
'Take Photo with Camera',
style: TextStyle(
fontWeight: FontWeight.bold,
fontSize: 13.5,
),
),
SizedBox(height: 2),
Text(
'Capture new poster banner via camera',
style: TextStyle(
fontSize: 11,
color: Color(0xFF64756A),
),
),
],
),
),
],
),
),
),
const Divider(height: 1),
InkWell(
onTap: () {
Navigator.pop(modalContext);
setState(() {
_selectedImageFile = null;
_uploadedPosterName = 'Makkah_HD_Banner.jpg';
_isPosterUploaded = true;
_imageUrlController.text =
'assets/pilgrim/banners/umrah_default.jpg';
});
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
backgroundColor: Color(0xFF064E3B),
content:
Text('Sample Umrah HD Poster Banner selected!'),
),
);
},
child: Padding(
padding: const EdgeInsets.symmetric(vertical: 10),
child: Row(
children: [
Container(
padding: const EdgeInsets.all(8),
decoration: const BoxDecoration(
color: Color(0xFFFEF3C7),
shape: BoxShape.circle,
),
child: const Icon(
Icons.stars_rounded,
color: Color(0xFFD4AF37),
size: 20,
),
),
const SizedBox(width: 12),
const Expanded(
child: Column(
crossAxisAlignment: CrossAxisAlignment.start,
children: [
Text(
'Use Default Umrah Poster Banner',
style: TextStyle(
fontWeight: FontWeight.bold,
fontSize: 13.5,
),
),
SizedBox(height: 2),
Text(
'Instant HD Makkah Mukarramah poster asset',
style: TextStyle(
fontSize: 11,
color: Color(0xFF64756A),
),
),
],
),
),
],
),
),
),
],
),
),
);
},
);
}

Future<void> _pickFromSource(ImageSource source) async {
try {
final XFile? pickedFile = await _picker.pickImage(
source: source,
maxWidth: 1920,
maxHeight: 1080,
imageQuality: 85,
requestFullMetadata: false,
);

if (pickedFile != null) {
setState(() {
_selectedImageFile = File(pickedFile.path);
_uploadedPosterName = pickedFile.name;
_isPosterUploaded = true;
_imageUrlController.text = pickedFile.path;
});

if (mounted) {
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
backgroundColor: const Color(0xFF064E3B),
duration: const Duration(seconds: 3),
content: Text('Selected poster image: ${pickedFile.name}'),
),
);
}
return;
}
} catch (_) {}

if (mounted) {
setState(() {
_selectedImageFile = null;
_uploadedPosterName = 'Makkah_Clock_Tower_Banner.jpg';
_isPosterUploaded = true;
_imageUrlController.text = 'assets/pilgrim/banners/umrah_default.jpg';
});
}
}

String _formatIsoDate(DateTime dt) =>
'${dt.year.toString().padLeft(4, '0')}-${dt.month.toString().padLeft(2, '0')}-${dt.day.toString().padLeft(2, '0')}';

String _mapCategoryToDbEnum(String? uiCat) {
switch (uiCat) {
case 'Economy':
case 'Deluxe':
case 'Premium':
case 'VIP':
return uiCat!;
case 'Family':
return 'Comfort';
case 'Ramzan':
return 'Deluxe';
default:
return 'Economy';
}
}

Future<void> _publishPackageToMarket({String status = 'Published'}) async {
if (_isSubmitting) return;

if (!_termsAgreed && status == 'Published') {
ScaffoldMessenger.of(context).showSnackBar(
const SnackBar(
backgroundColor: Colors.red,
content: Text(
'Please agree to the Ministry of Hajj & Umrah guidelines to publish.',
),
),
);
return;
}

final title = _titleController.text.trim().isNotEmpty
? _titleController.text.trim()
: 'Custom Umrah Package';
final priceVal = double.tryParse(
_priceController.text.replaceAll(RegExp(r'[^0-9.]'), ''),
) ??
0.0;

if (priceVal < 100000) {
_showMinPriceModal();
setState(() => _currentStep = 1);
return;
}

final totalSeatsVal = int.tryParse(_seatsController.text.trim()) ?? 30;
final durationVal =
int.tryParse(_durationDaysController.text.trim()) ?? 15;
final depDt =
_departureDate ?? DateTime.now().add(const Duration(days: 20));
final lastBookDt =
_lastBookingDate ?? depDt.subtract(const Duration(days: 5));

final isBaghdad = (_selectedDestinationType ?? '').contains('Baghdad');
final activePerks = isBaghdad ? _baghdadZiyaratPerks : _umrahZiyaratPerks;
final selectedZiyarat = activePerks.entries
.where((e) => e.value == true)
.map((e) => e.key)
.toList();

final String currentAgencyName = (widget.userData?['agency_name'] ??
widget.userData?['owner_name'] ??
widget.userData?['full_name'] ??
_agencyController.text)
.toString()
.trim();

final int currentAgencyId = int.tryParse(
'${widget.userData?['agent_id'] ?? widget.userData?['agency_id'] ?? 1}',
) ??
1;

final int existingPkgId = widget.existingPackageData != null
? (int.tryParse(
'${widget.existingPackageData!['id'] ?? widget.existingPackageData!['package_id'] ?? 0}') ??
0)
: 0;

setState(() => _isSubmitting = true);

bool created = false;

if (existingPkgId > 0 && !widget.isDuplicate) {
final int makkahNightsInt =
int.tryParse(_makkahNights.replaceAll(RegExp(r'[^0-9]'), '')) ?? 4;
final int madinahNightsInt =
int.tryParse(_madinahNights.replaceAll(RegExp(r'[^0-9]'), '')) ?? 3;

final List<Map<String, dynamic>> hotelsPayload = [];
if (_makkahHotelController.text.trim().isNotEmpty) {
hotelsPayload.add({
'stay_order': 1,
'city': isBaghdad ? 'Baghdad' : 'Makkah',
'hotel_name': _makkahHotelController.text.trim(),
'star_rating': 4,
'nights': makkahNightsInt,
'walking_distance': _makkahDistanceController.text.trim().isNotEmpty
? _makkahDistanceController.text.trim()
: '250m to Haram',
'distance_meters': int.tryParse(
_makkahDistanceController.text
.replaceAll(RegExp(r'[^0-9]'), ''),
) ??
250,
});
}
if (!isBaghdad && _madinahHotelController.text.trim().isNotEmpty) {
hotelsPayload.add({
'stay_order': 2,
'city': 'Madinah',
'hotel_name': _madinahHotelController.text.trim(),
'star_rating': 4,
'nights': madinahNightsInt,
'walking_distance': _madinahDistanceController.text.trim().isNotEmpty
? _madinahDistanceController.text.trim()
: '150m to Masjid an-Nabawi',
'distance_meters': int.tryParse(
_madinahDistanceController.text
.replaceAll(RegExp(r'[^0-9]'), ''),
) ??
150,
});
}
for (int i = 0; i < _extraHotels.length; i++) {
final eh = _extraHotels[i];
if (eh.hotelController.text.trim().isEmpty) continue;
hotelsPayload.add({
'stay_order': hotelsPayload.length + 1,
'city': eh.city.trim().isNotEmpty ? eh.city.trim() : 'Karbala',
'hotel_name': eh.hotelController.text.trim(),
'star_rating': 4,
'nights':
int.tryParse(eh.stayDays.replaceAll(RegExp(r'[^0-9]'), '')) ?? 2,
'walking_distance': '300m',
'distance_meters': 300,
});
}

final updates = <String, dynamic>{
'pkg_name': title,
'pilgrimage_type': isBaghdad ? 'Baghdad' : 'Umrah',
'pkg_cat': _mapCategoryToDbEnum(_selectedCategory),
'dept_city': _citySearchController.text.trim().isNotEmpty
? _citySearchController.text.trim()
: 'Bengaluru',
'dept_state': _stateController.text.trim().isNotEmpty
? _stateController.text.trim()
: 'Karnataka',
'package_price': priceVal,
'total_seats': totalSeatsVal,
'available_seats': totalSeatsVal,
'trip_duration': durationVal,
'dept_date': _formatIsoDate(depDt),
'last_booking_date': _formatIsoDate(lastBookDt),
'banner_image_url': _imageUrlController.text.trim(),
'status': status,
'hotels': hotelsPayload,
'itinerary': {
'transport': [_selectedTransport],
'meals': [_selectedMeals],
'ziyarat_places': selectedZiyarat,
},
};
created = await ApiService.updateAgentPackage(existingPkgId, updates);
} else {
created = await ApiService.createPackage(
agencyId: currentAgencyId,
agencyName: currentAgencyName.isNotEmpty
? currentAgencyName
: 'UmrahaGo Partner',
title: title,
category: _mapCategoryToDbEnum(_selectedCategory),
destinationType: isBaghdad ? 'Baghdad' : 'Umrah',
badgeText: (_selectedCategory ?? 'Economy').toUpperCase(),
departureCity: _citySearchController.text.trim().isNotEmpty
? _citySearchController.text.trim()
: 'Bengaluru',
departureState: _stateController.text.trim().isNotEmpty
? _stateController.text.trim()
: 'Karnataka',
price: priceVal,
availableSeats: totalSeatsVal,
totalSeats: totalSeatsVal,
durationDays: durationVal,
deptDate: _formatIsoDate(depDt),
validityExpiryDate: _formatIsoDate(lastBookDt),
hotelRatingStars: '4-Star',
makkahHotel: _makkahHotelController.text.trim().isNotEmpty
? _makkahHotelController.text.trim()
: (isBaghdad ? 'Baghdad Shareef Hotel' : 'Pullman ZamZam Makkah'),
makkahDistance: _makkahDistanceController.text.trim().isNotEmpty
? _makkahDistanceController.text.trim()
: '250m to Haram',
makkahNights: _makkahNights.replaceAll(RegExp(r'[^0-9]'), ''),
madinahHotel: isBaghdad
? ''
: (_madinahHotelController.text.trim().isNotEmpty
? _madinahHotelController.text.trim()
: 'Taiba Front Hotel'),
madinahDistance: isBaghdad
? ''
: (_madinahDistanceController.text.trim().isNotEmpty
? _madinahDistanceController.text.trim()
: '150m to Masjid an-Nabawi'),
madinahNights:
isBaghdad ? '0' : _madinahNights.replaceAll(RegExp(r'[^0-9]'), ''),
najafHotel: _extraHotels.isNotEmpty
? _extraHotels.first.hotelController.text.trim()
: null,
najafNights: _extraHotels.isNotEmpty
? _extraHotels.first.stayDays.replaceAll(RegExp(r'[^0-9]'), '')
: null,
transportType: _selectedTransport,
mealsPlan: _selectedMeals,
ziyaratPlaces: selectedZiyarat,
status: status,
coverImageUrl: _imageUrlController.text.trim(),
);
}

if (!mounted) return;
setState(() => _isSubmitting = false);

if (!created) {
final isSubLocked = ApiService.lastErrorCode == 'SUBSCRIPTION_LOCKED';
ScaffoldMessenger.of(context).showSnackBar(
SnackBar(
backgroundColor: const Color(0xFFDC2626),
duration: const Duration(seconds: 4),
content: Text(
isSubLocked
? 'Package Creation Locked: Please renew your monthly subscription on the Dashboard.'
: (ApiService.lastError.isNotEmpty
? ApiService.lastError
: 'Failed to save package. Check server connection.'),
),
),
);
if (isSubLocked) {
Navigator.pop(context, false);
}
return;
}

showDialog(
context: context,
barrierDismissible: false,
builder: (dialogCtx) {
return Dialog(
backgroundColor: Colors.transparent,
elevation: 0,
child: Container(
padding: const EdgeInsets.all(24),
decoration: BoxDecoration(
color: Colors.white,
borderRadius: BorderRadius.circular(24),
border: Border.all(color: const Color(0xFFD4AF37), width: 1.5),
boxShadow: [
BoxShadow(
color: const Color(0xFF064E3B).withValues(alpha: 0.25),
blurRadius: 20,
offset: const Offset(0, 8),
),
],
),
child: Column(
mainAxisSize: MainAxisSize.min,
children: [
Container(
width: 68,
height: 68,
decoration: BoxDecoration(
gradient: const LinearGradient(
colors: [Color(0xFF064E3B), Color(0xFF047857)],
begin: Alignment.topLeft,
end: Alignment.bottomRight,
),
shape: BoxShape.circle,
border:
Border.all(color: const Color(0xFFD4AF37), width: 1.5),
),
child: Center(
child: Icon(
status == 'Draft'
? Icons.inventory_2_rounded
: Icons.rocket_launch_rounded,
color: const Color(0xFFD4AF37),
size: 34,
),
),
),
const SizedBox(height: 18),
Text(
status == 'Draft'
? 'Package Saved as Draft!'
: (_isEditMode
? 'Package Updated!'
: 'Package Published Live!'),
style: const TextStyle(
fontSize: 18,
fontWeight: FontWeight.bold,
color: Color(0xFF173B2B),
),
textAlign: TextAlign.center,
),
const SizedBox(height: 6),
Text(
status == 'Draft'
? '"$title" has been saved to your Drafts. You can edit and publish it anytime.'
: (_isEditMode
? 'Changes to "$title" have been saved successfully.'
: '"$title" is now live on the UmrahaGo Pilgrim Market.'),
style: const TextStyle(
fontSize: 12.5,
color: Color(0xFF64756A),
height: 1.35,
),
textAlign: TextAlign.center,
),
const SizedBox(height: 20),
SizedBox(
width: double.infinity,
height: 44,
child: ElevatedButton(
onPressed: () {
Navigator.pop(dialogCtx);
Navigator.pop(context, true);
},
style: ElevatedButton.styleFrom(
backgroundColor: const Color(0xFF064E3B),
foregroundColor: const Color(0xFFD4AF37),
shape: RoundedRectangleBorder(
borderRadius: BorderRadius.circular(12),
),
),
child: const Text(
'Return to Agent Portal',
style: TextStyle(
fontWeight: FontWeight.bold,
fontSize: 14,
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
}

@override
Widget build(BuildContext context) {
return Scaffold(
backgroundColor: AppColors.background,
appBar: AppBar(
backgroundColor: const Color(0xFFFAF7F2),
surfaceTintColor: Colors.transparent,
elevation: 0,
leading: IconButton(
icon: Container(
padding: const EdgeInsets.all(7),
decoration: BoxDecoration(
color: Colors.white,
shape: BoxShape.circle,
border: Border.all(color: const Color(0xFFE5D5C5)),
boxShadow: [
BoxShadow(
color: Colors.black.withValues(alpha: 0.03),
blurRadius: 4,
offset: const Offset(0, 2),
),
],
),
child: const Icon(
Icons.arrow_back_rounded,
color: Color(0xFF064E3B),
size: 19,
),
),
onPressed: _prevStep,
),
title: Row(
mainAxisSize: MainAxisSize.min,
children: [
const CrescentMosqueLogo(size: 28),
const SizedBox(width: 8),
Column(
crossAxisAlignment: CrossAxisAlignment.start,
mainAxisSize: MainAxisSize.min,
children: [
Text(
_isEditMode
? 'Edit Package'
: (_isDuplicateMode
? 'Duplicate Package'
: 'Create Package'),
style: const TextStyle(
color: Color(0xFF064E3B),
fontSize: 16.5,
fontWeight: FontWeight.bold,
letterSpacing: 0.2,
),
),
const Text(
'Step-by-Step Package Studio',
style: TextStyle(
color: Color(0xFFB45309),
fontSize: 10.5,
fontWeight: FontWeight.bold,
),
),
],
),
],
),
centerTitle: true,
actions: [
Container(
margin: const EdgeInsets.only(right: 14),
padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
decoration: BoxDecoration(
color: const Color(0xFF064E3B),
borderRadius: BorderRadius.circular(12),
border: Border.all(color: const Color(0xFFD4AF37)),
boxShadow: [
BoxShadow(
color: const Color(0xFF064E3B).withValues(alpha: 0.15),
blurRadius: 4,
offset: const Offset(0, 2),
),
],
),
child: Text(
'Step $_currentStep/4',
style: const TextStyle(
color: Colors.white,
fontSize: 11,
fontWeight: FontWeight.bold,
),
),
),
],
),
body: Column(
children: [
_buildStepperSeriesHeader(),
Expanded(
child: SingleChildScrollView(
physics: const BouncingScrollPhysics(),
padding: const EdgeInsets.all(16),
child: ResponsiveBox(
maxWidth: 720,
child: AnimatedSwitcher(
duration: const Duration(milliseconds: 300),
child: _buildCurrentStepView(),
),
),
),
),
_buildBottomActionControls(),
],
),
);
}
  Widget _buildStepperSeriesHeader() {
    final steps = [
      {'num': 1, 'label': 'Basic & Price'},
      {'num': 2, 'label': 'Hotels & Stay'},
      {'num': 3, 'label': 'Perks & Ziyarat'},
      {'num': 4, 'label': 'Media & Publish'},
    ];

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
      decoration: const BoxDecoration(
        color: AppColors.background,
        border:
        Border(bottom: BorderSide(color: Color(0xFFE5D5C5), width: 1.0)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: steps.map((s) {
          final stepNum = s['num'] as int;
          final label = s['label'] as String;
          final isActive = _currentStep >= stepNum;
          final isCurrent = _currentStep == stepNum;

          return Expanded(
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        height: 2,
                        color: stepNum == 1
                            ? Colors.transparent
                            : (_currentStep >= stepNum
                            ? const Color(0xFF064E3B)
                            : const Color(0xFFE2E8F0)),
                      ),
                    ),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 200),
                      width: 32,
                      height: 32,
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? const Color(0xFF064E3B)
                            : (isActive
                            ? const Color(0xFFE8F2EC)
                            : Colors.white),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isCurrent
                              ? const Color(0xFFD4AF37)
                              : (isActive
                              ? const Color(0xFF064E3B)
                              : const Color(0xFFCBD5E1)),
                          width: isCurrent ? 2.0 : 1.2,
                        ),
                      ),
                      child: Center(
                        child: isActive && !isCurrent
                            ? const Icon(
                          Icons.check_rounded,
                          color: Color(0xFF064E3B),
                          size: 18,
                        )
                            : Text(
                          '$stepNum',
                          style: TextStyle(
                            color: isCurrent
                                ? Colors.white
                                : const Color(0xFF64748B),
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ),
                    Expanded(
                      child: Container(
                        height: 2,
                        color: stepNum == 4
                            ? Colors.transparent
                            : (_currentStep > stepNum
                            ? const Color(0xFF064E3B)
                            : const Color(0xFFE2E8F0)),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isCurrent
                        ? const Color(0xFF064E3B)
                        : (isActive
                        ? const Color(0xFF1E293B)
                        : const Color(0xFF94A3B8)),
                    fontSize: 10.5,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.w500,
                    height: 1.15,
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildCurrentStepView() {
    switch (_currentStep) {
      case 1:
        return _buildStep1BasicAndPricing();
      case 2:
        return _buildStep2HotelsAndStays();
      case 3:
        return _buildStep3PerksAndZiyarat();
      case 4:
        return _buildStep4MediaAndPublish();
      default:
        return _buildStep1BasicAndPricing();
    }
  }

  // STEP 1: BASIC DETAILS & PRICING
  Widget _buildStep1BasicAndPricing() {
    return Column(
      key: const ValueKey(1),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Step 1: Basic Information & Pricing',
          subtitle:
          'Set package title, category, pricing, departure location & seat capacity.',
          icon: Icons.info_outline_rounded,
        ),
        const SizedBox(height: 14),
        _buildCardBox(
          children: [
            _buildFieldLabel('Pilgrimage & Destination Type', isRequired: true),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedDestinationType,
              isExpanded: true,
              hint: const Text(
                'Select',
                style: TextStyle(
                  fontSize: 12.5,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.normal,
                ),
              ),
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF064E3B),
              ),
              items: _destinationTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedDestinationType = val;
                    _updateAutoGeneratedTitle();
                  });
                }
              },
              decoration: _buildInputDecoration(
                hint: 'Select Destination',
                icon: Icons.mosque_rounded,
              ),
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('Package Category', isRequired: true),
            const SizedBox(height: 6),
            InkWell(
              onTap: () => _showCategoryModal(context),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFAF7F2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFE5D5C5)),
                ),
                child: Row(
                  children: [
                    Icon(
                      _selectedCategory != null
                          ? (_categoryIcons[_selectedCategory] ??
                          Icons.category_rounded)
                          : Icons.category_rounded,
                      color: _selectedCategory != null
                          ? (_categoryColors[_selectedCategory] ??
                          const Color(0xFF064E3B))
                          : const Color(0xFF064E3B),
                      size: 19,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _selectedCategory == null
                          ? const Text(
                        'Select',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12.5,
                        ),
                      )
                          : Text(
                        _selectedCategory!,
                        style: TextStyle(
                          color: _categoryColors[_selectedCategory] ??
                              const Color(0xFF064E3B),
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: Color(0xFF064E3B),
                      size: 20,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('Package Title'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _titleController,
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              decoration: _buildInputDecoration(
                hint: 'e.g. Economy Super Saver Umrah Package',
                icon: Icons.title_rounded,
              ),
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('Departure City (Type to Search)'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _citySearchController,
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              onChanged: (val) {
                setState(() {
                  _selectedDepartureCity = val;
                  _showCitySuggestions = val.trim().isNotEmpty;
                  final query = val.trim().toLowerCase();
                  if (query.isNotEmpty) {
                    final matchedEntry = _panIndiaCitiesMap.entries.firstWhere(
                          (e) => e.key.toLowerCase() == query,
                      orElse: () => _panIndiaCitiesMap.entries.firstWhere(
                            (e) => e.key.toLowerCase().startsWith(query),
                        orElse: () => MapEntry('', _stateController.text),
                      ),
                    );
                    if (matchedEntry.key.isNotEmpty) {
                      _stateController.text = matchedEntry.value;
                    }
                  }
                });
              },
              onTap: () {
                setState(() {
                  _showCitySuggestions =
                      _citySearchController.text.trim().isNotEmpty;
                });
              },
              decoration: _buildInputDecoration(
                hint: 'Search City e.g. Bengaluru, Hyd, Mum, Del...',
                icon: Icons.flight_takeoff_rounded,
              ),
            ),
            if (_showCitySuggestions)
              Container(
                constraints: const BoxConstraints(maxHeight: 160),
                margin: const EdgeInsets.only(top: 4),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFF064E3B)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.10),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: ListView(
                  shrinkWrap: true,
                  padding: EdgeInsets.zero,
                  children: _panIndiaCitiesMap.entries.where((entry) {
                    final query = _citySearchController.text.toLowerCase();
                    return entry.key.toLowerCase().contains(query) ||
                        entry.value.toLowerCase().contains(query);
                  }).map((entry) {
                    return InkWell(
                      onTap: () {
                        setState(() {
                          _selectedDepartureCity = entry.key;
                          _citySearchController.text = entry.key;
                          _stateController.text = entry.value;
                          _showCitySuggestions = false;
                        });
                      },
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.location_city_rounded,
                              color: Color(0xFF064E3B),
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${entry.key} (${entry.value})',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF173B2B),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            const SizedBox(height: 14),
            _buildFieldLabel('Departure State (Auto-filled)'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _stateController,
              readOnly: true,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF064E3B),
              ),
              decoration: _buildInputDecoration(
                hint: 'Auto-filled based on Departure City',
                icon: Icons.map_outlined,
              ).copyWith(
                fillColor: const Color(0xFFF3F4F6),
              ),
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('Price per Pilgrim ($_activeCurrencySymbol)'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _priceController,
              focusNode: _priceFocusNode,
              keyboardType: TextInputType.number,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
              ],
              onFieldSubmitted: (_) => _validateAndShowMinPriceModalIfNeeded(),
              onEditingComplete: () => _validateAndShowMinPriceModalIfNeeded(),
              onChanged: (val) {
                if (val.isNotEmpty) {
                  final formatted = _formatPriceByCountry(val);
                  if (formatted != val) {
                    _priceController.value = TextEditingValue(
                      text: formatted,
                      selection:
                      TextSelection.collapsed(offset: formatted.length),
                    );
                  }
                }
              },
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF064E3B),
              ),
              decoration: _buildInputDecoration(
                hint: _activeCurrencySymbol == '₹'
                    ? 'e.g. 1,20,000 (Min. ₹1,00,000)'
                    : 'e.g. 2,500',
                icon: Icons.payments_outlined,
                prefixWidget: Container(
                  margin: const EdgeInsets.only(
                    left: 8,
                    right: 6,
                    top: 7,
                    bottom: 7,
                  ),
                  padding:
                  const EdgeInsets.symmetric(horizontal: 8, vertical: 3.5),
                  decoration: BoxDecoration(
                    color: const Color(0xFF064E3B),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFD4AF37)),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      _activeCurrencySymbol,
                      style: const TextStyle(
                        color: Color(0xFFD4AF37),
                        fontWeight: FontWeight.w900,
                        fontSize: 13,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              'Note: Minimum package price is ₹1,00,000 (Rs. 1 Lakh) per pilgrim.',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: Color(0xFFB45309),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Departure Date'),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _departureDate ??
                                DateTime.now().add(const Duration(days: 14)),
                            firstDate: DateTime.now(),
                            lastDate:
                            DateTime.now().add(const Duration(days: 730)),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.light(
                                    primary: Color(0xFF064E3B),
                                    onPrimary: Colors.white,
                                    onSurface: Color(0xFF173B2B),
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setState(() {
                              _departureDate = picked;
                              _updateAutoGeneratedTitle();
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF7F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5D5C5)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.flight_takeoff_rounded,
                                color: Color(0xFF064E3B),
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _departureDate == null
                                      ? 'Select Date'
                                      : '${_departureDate!.day}/${_departureDate!.month}/${_departureDate!.year}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: _departureDate == null
                                        ? FontWeight.normal
                                        : FontWeight.bold,
                                    color: _departureDate == null
                                        ? const Color(0xFF94A3B8)
                                        : const Color(0xFF064E3B),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Last Booking Date'),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _lastBookingDate ??
                                (_departureDate
                                    ?.subtract(const Duration(days: 5)) ??
                                    DateTime.now()
                                        .add(const Duration(days: 9))),
                            firstDate: DateTime.now(),
                            lastDate: _departureDate ??
                                DateTime.now().add(const Duration(days: 725)),
                            builder: (context, child) {
                              return Theme(
                                data: Theme.of(context).copyWith(
                                  colorScheme: const ColorScheme.light(
                                    primary: Color(0xFF064E3B),
                                    onPrimary: Colors.white,
                                    onSurface: Color(0xFF173B2B),
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setState(() {
                              _lastBookingDate = picked;
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFAF7F2),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE5D5C5)),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.event_busy_rounded,
                                color: Color(0xFFD97706),
                                size: 18,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _lastBookingDate == null
                                      ? 'Select Deadline'
                                      : '${_lastBookingDate!.day}/${_lastBookingDate!.month}/${_lastBookingDate!.year}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: _lastBookingDate == null
                                        ? FontWeight.normal
                                        : FontWeight.bold,
                                    color: _lastBookingDate == null
                                        ? const Color(0xFF94A3B8)
                                        : const Color(0xFFB45309),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Available Seats'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _seatsController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF173B2B),
                        ),
                        decoration: _buildInputDecoration(
                          hint: 'e.g. 30',
                          icon: Icons.event_seat_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Trip Duration (Days)'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _durationDaysController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF173B2B),
                        ),
                        decoration: _buildInputDecoration(
                          hint: 'e.g. 15 Days',
                          icon: Icons.calendar_month_rounded,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFFB45309),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _departureDate == null
                          ? 'Note: Package will expire on the selected Departure Date.'
                          : 'Note: Package will expire on ${_departureDate!.day}/${_departureDate!.month}/${_departureDate!.year} (Departure Date).',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFB45309),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildHotelSearchField({
    required String labelText,
    required String city,
    required TextEditingController hotelController,
    required TextEditingController distanceController,
    required List<Map<String, dynamic>> suggestions,
    required bool showSuggestions,
    required ValueChanged<bool> onToggleSuggestions,
    required ValueChanged<List<Map<String, dynamic>>> onUpdateSuggestions,
    required String hintText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(labelText, isRequired: true),
        const SizedBox(height: 6),
        TextFormField(
          controller: hotelController,
          style: const TextStyle(
            fontSize: 13,
            color: Color(0xFF064E3B),
            fontWeight: FontWeight.bold,
          ),
          onChanged: (val) async {
            if (val.trim().isNotEmpty) {
              final results =
              await ApiService.searchHotels(city: city, search: val);
              if (!mounted) return;
              setState(() {
                onUpdateSuggestions(results);
                onToggleSuggestions(true);
              });
            } else {
              setState(() {
                onUpdateSuggestions([]);
                onToggleSuggestions(false);
              });
            }
          },
          onTap: () async {
            final results = await ApiService.searchHotels(
              city: city,
              search: hotelController.text,
            );
            if (!mounted) return;
            setState(() {
              onUpdateSuggestions(results);
              onToggleSuggestions(true);
            });
          },
          decoration: _buildInputDecoration(
            hint: hintText,
            icon: Icons.search_rounded,
          ).copyWith(
            suffixIcon: hotelController.text.isNotEmpty
                ? IconButton(
              icon: const Icon(
                Icons.clear,
                size: 18,
                color: Color(0xFF94A3B8),
              ),
              onPressed: () {
                setState(() {
                  hotelController.clear();
                  distanceController.clear();
                  onToggleSuggestions(false);
                });
              },
            )
                : null,
          ),
        ),
        if (showSuggestions && suggestions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 180),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: const Color(0xFF064E3B).withValues(alpha: 0.35),
                width: 1.2,
              ),
              boxShadow: const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 8,
                  offset: Offset(0, 4),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: EdgeInsets.zero,
              itemCount: suggestions.length,
              separatorBuilder: (context, index) =>
              const Divider(height: 1, color: Color(0xFFE2E8F0)),
              itemBuilder: (context, index) {
                final hotel = suggestions[index];
                final hName =
                (hotel['hotel_name'] ?? hotel['name'] ?? '').toString();
                final rawMeters = hotel['distance_meters'];
                final hDist = (hotel['walking_distance_label'] ??
                    hotel['walking_distance'] ??
                    hotel['distance'] ??
                    (rawMeters != null && rawMeters != 0
                        ? '${rawMeters}m'
                        : ''))
                    .toString()
                    .trim();

                return ListTile(
                  dense: true,
                  contentPadding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                  leading: const Icon(
                    Icons.hotel_rounded,
                    color: Color(0xFF064E3B),
                    size: 18,
                  ),
                  title: Text(
                    hName,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                  subtitle: Text(
                    hDist.isNotEmpty
                        ? 'Walking Distance: $hDist'
                        : 'Distance not listed',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF047857),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  onTap: () {
                    setState(() {
                      hotelController.text = hName;
                      distanceController.text = hDist;
                      onToggleSuggestions(false);
                    });
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  // STEP 2: HOTELS & ACCOMMODATIONS
  Widget _buildStep2HotelsAndStays() {
    final isUmrah = _selectedDestinationType == null ||
        _selectedDestinationType!.contains('Umrah');
    final isBaghdad = _selectedDestinationType != null &&
        _selectedDestinationType!.contains('Baghdad');

    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Step 2: Hotel Accommodations',
          subtitle: isUmrah
              ? 'Configure Makkah & Madinah hotels, stay duration and walking distance.'
              : 'Configure primary hotel accommodation and stay duration.',
          icon: Icons.hotel_rounded,
        ),
        const SizedBox(height: 14),
        if (isUmrah) ...[
          _buildCardBox(
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.domain_rounded,
                    color: Color(0xFF064E3B),
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Makkah Al-Mukarramah Hotel Stay',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildHotelSearchField(
                labelText: 'Makkah Hotel Name',
                city: 'makkah',
                hotelController: _makkahHotelController,
                distanceController: _makkahDistanceController,
                suggestions: _makkahHotelSuggestions,
                showSuggestions: _showMakkahHotelSuggestions,
                onToggleSuggestions: (val) => _showMakkahHotelSuggestions = val,
                onUpdateSuggestions: (val) => _makkahHotelSuggestions = val,
                hintText: 'Type to search Makkah hotel from DB...',
              ),
              const SizedBox(height: 12),
              _buildStayDurationPickerTile(
                title: 'Makkah Stay Duration',
                currentValue: _makkahNights,
                onSelected: (val) => setState(() => _makkahNights = val),
              ),
              const SizedBox(height: 12),
              _buildFieldLabel(
                'Walking Distance to Kaaba / Haram',
                isRequired: true,
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _makkahDistanceController,
                readOnly: true,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF064E3B),
                  fontWeight: FontWeight.bold,
                ),
                decoration: _buildInputDecoration(
                  hint: 'Auto-filled based on selected hotel',
                  icon: Icons.directions_walk_rounded,
                ).copyWith(
                  fillColor: const Color(0xFFF3F4F6),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          _buildCardBox(
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.mosque_rounded,
                    color: Color(0xFF064E3B),
                    size: 18,
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Madinah Al-Munawwarah Hotel Stay',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildHotelSearchField(
                labelText: 'Madinah Hotel Name',
                city: 'madinah',
                hotelController: _madinahHotelController,
                distanceController: _madinahDistanceController,
                suggestions: _madinahHotelSuggestions,
                showSuggestions: _showMadinahHotelSuggestions,
                onToggleSuggestions: (val) =>
                _showMadinahHotelSuggestions = val,
                onUpdateSuggestions: (val) => _madinahHotelSuggestions = val,
                hintText: 'Type to search Madinah hotel from DB...',
              ),
              const SizedBox(height: 12),
              _buildStayDurationPickerTile(
                title: 'Madinah Stay Duration',
                currentValue: _madinahNights,
                onSelected: (val) => setState(() => _madinahNights = val),
              ),
              const SizedBox(height: 12),
              _buildFieldLabel(
                'Walking Distance to Roza Mubarak',
                isRequired: true,
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _madinahDistanceController,
                readOnly: true,
                style: const TextStyle(
                  fontSize: 13,
                  color: Color(0xFF064E3B),
                  fontWeight: FontWeight.bold,
                ),
                decoration: _buildInputDecoration(
                  hint: 'Auto-filled based on selected hotel',
                  icon: Icons.directions_walk_rounded,
                ).copyWith(
                  fillColor: const Color(0xFFF3F4F6),
                ),
              ),
            ],
          ),
        ] else ...[
          _buildCardBox(
            children: [
              Row(
                children: [
                  const Icon(
                    Icons.domain_rounded,
                    color: Color(0xFF064E3B),
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isBaghdad
                        ? 'Baghdad Shareef Hotel Stay'
                        : 'Primary Hotel Stay',
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildFieldLabel(
                isBaghdad ? 'Baghdad Hotel Name' : 'Hotel Name',
                isRequired: true,
              ),
              const SizedBox(height: 6),
              TextFormField(
                controller: _makkahHotelController,
                style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
                decoration: _buildInputDecoration(
                  hint: isBaghdad
                      ? 'Enter Baghdad hotel name'
                      : 'Enter hotel name',
                  icon: Icons.hotel_rounded,
                ),
              ),
              const SizedBox(height: 12),
              _buildStayDurationPickerTile(
                title: isBaghdad ? 'Baghdad Stay Duration' : 'Stay Duration',
                currentValue: _makkahNights,
                onSelected: (val) => setState(() => _makkahNights = val),
              ),
            ],
          ),
        ],
        for (int i = 0; i < _extraHotels.length; i++) ...[
          const SizedBox(height: 16),
          _buildCardBox(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.hotel_rounded,
                        color: Color(0xFF064E3B),
                        size: 18,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_extraHotels[i].city.isNotEmpty ? _extraHotels[i].city : "City"} Hotel Stay',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF064E3B),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.delete_outline_rounded,
                      color: Colors.red,
                      size: 20,
                    ),
                    onPressed: () {
                      setState(() {
                        _extraHotels[i].cityController.dispose();
                        _extraHotels[i].hotelController.dispose();
                        _extraHotels.removeAt(i);
                      });
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildSearchableCityField(
                extraHotel: _extraHotels[i],
                isBaghdad: isBaghdad,
              ),
              const SizedBox(height: 12),
              _buildFieldLabel('Hotel Name', isRequired: true),
              const SizedBox(height: 6),
              TextFormField(
                controller: _extraHotels[i].hotelController,
                style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
                decoration: _buildInputDecoration(
                  hint: 'Enter hotel name',
                  icon: Icons.hotel_rounded,
                ),
              ),
              const SizedBox(height: 12),
              _buildStayDurationPickerTile(
                title:
                '${_extraHotels[i].city.isNotEmpty ? _extraHotels[i].city : "City"} Stay Duration',
                currentValue: _extraHotels[i].stayDays,
                onSelected: (val) {
                  setState(() {
                    _extraHotels[i].stayDays = val;
                  });
                },
              ),
            ],
          ),
        ],
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: () {
              setState(() {
                final defaultCity =
                isBaghdad ? 'Karbala' : _worldPilgrimageCities.first;
                _extraHotels.add(
                  _ExtraHotelStay(
                    city: defaultCity,
                    cityController: TextEditingController(text: defaultCity),
                    hotelController: TextEditingController(),
                    stayDays: '2 Days',
                  ),
                );
              });
            },
            icon: const Icon(
              Icons.add_circle_outline_rounded,
              color: Color(0xFF064E3B),
              size: 20,
            ),
            label: const Text(
              '+ Add Another Hotel Stay',
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.bold,
                color: Color(0xFF064E3B),
              ),
            ),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: Color(0xFF064E3B), width: 1.5),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildStayDurationPickerTile({
    required String title,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel('Stay Duration (Days)'),
        const SizedBox(height: 6),
        InkWell(
          onTap: () {
            _showLotteryDurationPickerModal(
              title: title,
              currentValue: currentValue,
              onSelected: onSelected,
            );
          },
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF7F2),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE5D5C5)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.calendar_month_rounded,
                  color: Color(0xFF064E3B),
                  size: 18,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    currentValue,
                    style: const TextStyle(
                      color: Color(0xFF173B2B),
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const Icon(
                  Icons.unfold_more_rounded,
                  color: Color(0xFF064E3B),
                  size: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSearchableCityField({
    required _ExtraHotelStay extraHotel,
    required bool isBaghdad,
  }) {
    final availableCities = isBaghdad ? _iraqCities : _worldPilgrimageCities;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(
          isBaghdad ? 'City (Iraq)' : 'City',
          isRequired: true,
        ),
        const SizedBox(height: 6),
        TextFormField(
          controller: extraHotel.cityController,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Color(0xFF064E3B),
          ),
          onTap: () {
            setState(() {
              extraHotel.citySuggestions = availableCities;
              extraHotel.showCitySuggestions = true;
            });
          },
          onChanged: (val) {
            final query = val.trim().toLowerCase();
            setState(() {
              if (query.isEmpty) {
                extraHotel.citySuggestions = availableCities;
              } else {
                extraHotel.citySuggestions = availableCities
                    .where((c) => c.toLowerCase().contains(query))
                    .toList();
              }
              extraHotel.showCitySuggestions = true;
            });
          },
          decoration: _buildInputDecoration(
            hint: isBaghdad
                ? 'Search Iraq city (e.g. Karbala, Kufa, Najaf, Basra)...'
                : 'Search city name...',
            icon: Icons.search_rounded,
          ).copyWith(
            suffixIcon: extraHotel.cityController.text.isNotEmpty
                ? IconButton(
              icon: const Icon(
                Icons.close_rounded,
                color: Color(0xFF94A3B8),
                size: 18,
              ),
              onPressed: () {
                setState(() {
                  extraHotel.cityController.clear();
                  extraHotel.city = '';
                  extraHotel.citySuggestions = availableCities;
                  extraHotel.showCitySuggestions = true;
                });
              },
            )
                : const Icon(
              Icons.arrow_drop_down_rounded,
              color: Color(0xFF064E3B),
            ),
          ),
        ),
        if (extraHotel.showCitySuggestions &&
            extraHotel.citySuggestions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 180),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: extraHotel.citySuggestions.length,
              separatorBuilder: (context, index) => const Divider(
                height: 1,
                thickness: 0.5,
                color: Color(0xFFF1F5F9),
              ),
              itemBuilder: (context, index) {
                final cityName = extraHotel.citySuggestions[index];
                return ListTile(
                  dense: true,
                  visualDensity: VisualDensity.compact,
                  leading: const Icon(
                    Icons.location_on_rounded,
                    color: Color(0xFF064E3B),
                    size: 18,
                  ),
                  title: Text(
                    cityName,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                  subtitle: isBaghdad
                      ? const Text(
                    'City in Iraq',
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF047857),
                      fontWeight: FontWeight.w500,
                    ),
                  )
                      : null,
                  onTap: () {
                    setState(() {
                      extraHotel.city = cityName;
                      extraHotel.cityController.text = cityName;
                      extraHotel.showCitySuggestions = false;
                    });
                  },
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  // STEP 3: TRANSPORT & FREE ZIYARAT PERKS
  Widget _buildStep3PerksAndZiyarat() {
    final isBaghdad = _selectedDestinationType != null &&
        _selectedDestinationType!.contains('Baghdad');
    final activePerks = isBaghdad ? _baghdadZiyaratPerks : _umrahZiyaratPerks;

    return Column(
      key: const ValueKey(3),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Step 3: Transport, Catering & Ziyarat Perks',
          subtitle: isBaghdad
              ? 'Configure Iraq transit, catering & Basra/Baghdad Ziyarat perks.'
              : 'Configure local Saudi transit, meal plans, and complimentary excursions.',
          icon: Icons.stars_rounded,
        ),
        const SizedBox(height: 14),
        _buildCardBox(
          children: [
            _buildFieldLabel('Transport & Transit Type'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _transportOptions.contains(_selectedTransport)
                  ? _selectedTransport
                  : _transportOptions.first,
              isExpanded: true,
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              items: _transportOptions.map((t) {
                return DropdownMenuItem(value: t, child: Text(t));
              }).toList(),
              onChanged: (val) => setState(() => _selectedTransport = val!),
              decoration: _buildInputDecoration(
                hint: 'Select Transport',
                icon: Icons.directions_bus_rounded,
              ),
            ),
            const SizedBox(height: 14),
            _buildFieldLabel('Meals & Catering Plan'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _mealsOptions.contains(_selectedMeals)
                  ? _selectedMeals
                  : _mealsOptions.first,
              isExpanded: true,
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              items: _mealsOptions.map((m) {
                return DropdownMenuItem(value: m, child: Text(m));
              }).toList(),
              onChanged: (val) => setState(() => _selectedMeals = val!),
              decoration: _buildInputDecoration(
                hint: 'Select Meals Plan',
                icon: Icons.restaurant_rounded,
              ),
            ),
            const SizedBox(height: 16),
            const Divider(height: 1, color: Color(0xFFE5E7EB)),
            const SizedBox(height: 14),
            Row(
              children: [
                const Icon(
                  Icons.terrain_rounded,
                  color: Color(0xFFD4AF37),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isBaghdad
                        ? 'Baghdad & Basra Ziyarat Perks'
                        : 'Free Complimentary Ziyarat & Excursions',
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF173B2B),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Column(
              children: activePerks.keys.map((perk) {
                final isChecked = activePerks[perk] ?? false;
                return InkWell(
                  onTap: () {
                    setState(() {
                      activePerks[perk] = !isChecked;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      children: [
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: isChecked,
                            activeColor: const Color(0xFF064E3B),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(4),
                            ),
                            onChanged: (val) {
                              setState(() {
                                activePerks[perk] = val ?? false;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            perk,
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF173B2B),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ],
    );
  }

  // STEP 4: MEDIA & LIVE MARKET PUBLISHING (+ SAVE AS DRAFT)
  Widget _buildStep4MediaAndPublish() {
    return Column(
      key: const ValueKey(4),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Step 4: Media Preview & Live Publishing',
          subtitle:
          'Verify package card preview before broadcasting live to pilgrims.',
          icon: Icons.rocket_launch_rounded,
        ),
        const SizedBox(height: 14),
        _buildCardBox(
          children: [
            _buildFieldLabel('Publishing Travel Agency'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _agencyController,
              readOnly: true,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: Color(0xFF064E3B),
              ),
              decoration: _buildInputDecoration(
                hint: 'Agency Name',
                icon: Icons.verified_rounded,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'LIVE MARKET CARD PREVIEW',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Color(0xFFD97706),
                letterSpacing: 0.5,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFFFBEB),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFFDE68A)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          _titleController.text.isEmpty
                              ? 'Package Title'
                              : _titleController.text,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF173B2B),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF064E3B),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _selectedCategory ?? 'Economy',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Departs from ${_citySearchController.text.isEmpty ? "Bengaluru" : _citySearchController.text} • ${_durationDaysController.text.isEmpty ? "15" : _durationDaysController.text} Days • ${_seatsController.text.isEmpty ? "30" : _seatsController.text} Seats Left',
                    style: const TextStyle(
                      fontSize: 11.5,
                      color: Color(0xFF64756A),
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Expires on: ${_departureDate != null ? "${_departureDate!.day}/${_departureDate!.month}/${_departureDate!.year}" : "Departure Date"}',
                    style: const TextStyle(
                      fontSize: 10.5,
                      color: Color(0xFFB45309),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        _priceController.text.isEmpty
                            ? '$_activeCurrencySymbol 0'
                            : '$_activeCurrencySymbol${_priceController.text} / pilgrim',
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF064E3B),
                        ),
                      ),
                      const Text(
                        'Verified Partner ✓',
                        style: TextStyle(
                          fontSize: 11,
                          color: Color(0xFF166534),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            InkWell(
              onTap: () {
                setState(() {
                  _termsAgreed = !_termsAgreed;
                });
              },
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Checkbox(
                      value: _termsAgreed,
                      activeColor: const Color(0xFF064E3B),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(4),
                      ),
                      onChanged: (val) {
                        setState(() {
                          _termsAgreed = val ?? true;
                        });
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  const Expanded(
                    child: Text(
                      'I confirm this package complies with Saudi Ministry of Hajj & Umrah guidelines and transparent pricing.',
                      style: TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF374151),
                        height: 1.3,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            SizedBox(
              width: double.infinity,
              height: 40,
              child: OutlinedButton.icon(
                onPressed: _isSubmitting
                    ? null
                    : () => _publishPackageToMarket(status: 'Draft'),
                icon: const Icon(
                  Icons.save_outlined,
                  color: Color(0xFF064E3B),
                  size: 17,
                ),
                label: const Text(
                  'Save as Draft (Publish Later)',
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF064E3B),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF064E3B)),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBottomActionControls() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: AppColors.background,
        border: const Border(
          top: BorderSide(color: Color(0xFFE5D5C5), width: 1.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            if (_currentStep > 1) ...[
              SizedBox(
                height: 46,
                child: OutlinedButton(
                  onPressed: _isSubmitting ? null : _prevStep,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF064E3B),
                    side: const BorderSide(color: Color(0xFF064E3B)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Back',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(width: 12),
            ],
            Expanded(
              child: SizedBox(
                height: 46,
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: _currentStep == 4
                          ? [const Color(0xFFFFF0A5), const Color(0xFFEAA72A)]
                          : [const Color(0xFF064E3B), const Color(0xFF047857)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    border: _currentStep == 4
                        ? Border.all(color: Colors.white, width: 1.2)
                        : Border.all(
                      color: const Color(0xFFD4AF37),
                      width: 1.2,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: _currentStep == 4
                            ? const Color(0xFFD97706).withValues(alpha: 0.35)
                            : const Color(0xFF064E3B).withValues(alpha: 0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _isSubmitting ? null : _nextStep,
                      borderRadius: BorderRadius.circular(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (_isSubmitting) ...[
                            SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: _currentStep == 4
                                    ? const Color(0xFF064E3B)
                                    : Colors.white,
                              ),
                            ),
                            const SizedBox(width: 10),
                          ],
                          Text(
                            _currentStep == 4
                                ? (_isSubmitting
                                ? (_isEditMode
                                ? 'Saving...'
                                : 'Publishing...')
                                : (_isEditMode
                                ? 'Save Package Changes'
                                : (_isDuplicateMode
                                ? 'Publish Duplicate'
                                : 'Publish to UmrahaGo Market')))
                                : 'Next Step',
                            style: TextStyle(
                              color: _currentStep == 4
                                  ? const Color(0xFF064E3B)
                                  : Colors.white,
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.3,
                            ),
                          ),
                          if (_currentStep < 4) ...[
                            const SizedBox(width: 6),
                            const Icon(
                              Icons.arrow_forward_rounded,
                              color: Colors.white,
                              size: 18,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required String subtitle,
    required IconData icon,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: const Color(0xFF064E3B), size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontSize: 15.5,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF064E3B),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 3),
        Text(
          subtitle,
          style: const TextStyle(fontSize: 12, color: Color(0xFF64756A)),
        ),
      ],
    );
  }

  void _showCategoryModal(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
                bottom: 24,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFFAF7F2),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4.5,
                      margin: const EdgeInsets.only(bottom: 16),
                      decoration: BoxDecoration(
                        color: const Color(0xFFCBD5E1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Select Package Category',
                            style: TextStyle(
                              color: Color(0xFF0B3B2C),
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Choose the tier that best fits your package',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: () => Navigator.pop(modalContext),
                        icon: const Icon(
                          Icons.close_rounded,
                          color: Color(0xFF64748B),
                          size: 22,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: _categories.length,
                    gridDelegate:
                    const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 220,
                      mainAxisSpacing: 12,
                      crossAxisSpacing: 12,
                      childAspectRatio: 2.3,
                    ),
                    itemBuilder: (context, index) {
                      final cat = _categories[index];
                      final isSelected = _selectedCategory == cat;
                      final catColor =
                          _categoryColors[cat] ?? const Color(0xFF064E3B);
                      final catIcon =
                          _categoryIcons[cat] ?? Icons.category_rounded;
                      final unselectedBg = _categoryUnselectedBgs[cat] ??
                          const Color(0xFFFFFFFF);

                      return InkWell(
                        onTap: () {
                          setState(() {
                            _selectedCategory = cat;
                            _updateAutoGeneratedTitle();
                          });
                          Navigator.pop(modalContext);
                        },
                        borderRadius: BorderRadius.circular(16),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: isSelected ? catColor : unselectedBg,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? catColor
                                  : catColor.withValues(alpha: 0.35),
                              width: isSelected ? 1.8 : 1.2,
                            ),
                            boxShadow: isSelected
                                ? [
                              BoxShadow(
                                color: catColor.withValues(alpha: 0.30),
                                blurRadius: 8,
                                offset: const Offset(0, 3),
                              ),
                            ]
                                : [
                              BoxShadow(
                                color:
                                Colors.black.withValues(alpha: 0.03),
                                blurRadius: 4,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(6),
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? Colors.white.withValues(alpha: 0.22)
                                      : catColor.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Icon(
                                  catIcon,
                                  color: isSelected ? Colors.white : catColor,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  cat,
                                  style: TextStyle(
                                    color: isSelected ? Colors.white : catColor,
                                    fontSize: 13,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              if (isSelected)
                                const Icon(
                                  Icons.check_circle_rounded,
                                  color: Colors.white,
                                  size: 18,
                                ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  void _showLotteryDurationPickerModal({
    required String title,
    required String currentValue,
    required ValueChanged<String> onSelected,
  }) {
    int initialIndex = _nightsOptions.indexOf(currentValue);
    if (initialIndex == -1) initialIndex = 2;
    int selectedIndex = initialIndex;

    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: true,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              padding: const EdgeInsets.only(
                left: 20,
                right: 20,
                top: 12,
                bottom: 24,
              ),
              decoration: const BoxDecoration(
                color: Color(0xFFFAF7F2),
                borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 20,
                    offset: Offset(0, -4),
                  ),
                ],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 42,
                    height: 4.5,
                    margin: const EdgeInsets.only(bottom: 14),
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: const TextStyle(
                              color: Color(0xFF0B3B2C),
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Scroll wheel to select number of days',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 11.5,
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton(
                        onPressed: () {
                          final selectedDays = _nightsOptions[selectedIndex];
                          onSelected(selectedDays);
                          Navigator.pop(modalContext);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF064E3B),
                          foregroundColor: Colors.white,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Done',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    height: 210,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF064E3B).withValues(alpha: 0.25),
                        width: 1.5,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color:
                          const Color(0xFF064E3B).withValues(alpha: 0.06),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Container(
                          height: 48,
                          margin: const EdgeInsets.symmetric(horizontal: 12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFECFDF5),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF064E3B),
                              width: 1.8,
                            ),
                          ),
                        ),
                        CupertinoPicker(
                          itemExtent: 44,
                          magnification: 1.25,
                          useMagnifier: true,
                          squeeze: 1.1,
                          scrollController: FixedExtentScrollController(
                            initialItem: initialIndex,
                          ),
                          onSelectedItemChanged: (index) {
                            HapticFeedback.selectionClick();
                            selectedIndex = index;
                          },
                          selectionOverlay: const SizedBox.shrink(),
                          children: _nightsOptions.map((option) {
                            return Center(
                              child: Text(
                                option,
                                style: const TextStyle(
                                  color: Color(0xFF064E3B),
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 0.3,
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildCardBox({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE5D5C5), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withValues(alpha: 0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: children,
      ),
    );
  }

  Widget _buildFieldLabel(String labelText, {bool isRequired = true}) {
    return RichText(
      text: TextSpan(
        text: labelText,
        style: const TextStyle(
          color: Color(0xFF173B2B),
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
        ),
        children: isRequired
            ? const [
          TextSpan(
            text: ' *',
            style: TextStyle(
              color: Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ]
            : const [
          TextSpan(
            text: ' (Optional)',
            style: TextStyle(
              color: Color(0xFF94A3B8),
              fontSize: 11,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
    Widget? prefixWidget,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12.5),
      prefixIcon: prefixWidget ??
          Icon(icon, color: const Color(0xFF064E3B), size: 18),
      filled: true,
      fillColor: const Color(0xFFFAF7F2),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5D5C5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5D5C5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF064E3B), width: 1.5),
      ),
    );
  }
}

class _DashedBorderContainer extends StatelessWidget {
  final Widget child;
  final Color color;
  final double strokeWidth;
  final double gap;

  const _DashedBorderContainer({
    required this.child,
    this.color = const Color(0xFF064E3B),
    this.strokeWidth = 1.5,
    this.gap = 5.0,
  });

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _DashedRectPainter(
        color: color,
        strokeWidth: strokeWidth,
        gap: gap,
      ),
      child: child,
    );
  }
}

class _DashedRectPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final double gap;

  _DashedRectPainter({
    required this.color,
    required this.strokeWidth,
    required this.gap,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height),
          const Radius.circular(16),
        ),
      );

    final dashedPath = Path();
    double distance = 0.0;
    for (final pathMetric in path.computeMetrics()) {
      while (distance < pathMetric.length) {
        dashedPath.addPath(
          pathMetric.extractPath(distance, distance + 6.0),
          Offset.zero,
        );
        distance += 6.0 + gap;
      }
    }

    canvas.drawPath(dashedPath, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}