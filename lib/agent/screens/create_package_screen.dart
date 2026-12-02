import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../../services/api_service.dart';

class CreatePackageScreen extends StatefulWidget {
  final Map<String, dynamic>? userData;

  const CreatePackageScreen({super.key, this.userData});

  @override
  State<CreatePackageScreen> createState() => _CreatePackageScreenState();
}

class _CreatePackageScreenState extends State<CreatePackageScreen> {
  int _currentStep = 1; // Step 1 to 4 Series Wizard

  @override
  void initState() {
    super.initState();
    if (widget.userData != null) {
      final nameVal = (widget.userData?['agency_name'] ??
              widget.userData?['full_name'] ??
              '')
          .toString();
      if (nameVal.isNotEmpty) {
        _agencyController.text = nameVal;
      }
    }
  }

  // Step 1: Basic Info & Pricing Controllers
  final _titleController =
      TextEditingController(text: 'Economy Super Saver Umrah Package');
  String _selectedCategory = 'Economy'; // Economy, Standard, Deluxe, Premium
  String _selectedDepartureCity = 'Mumbai';
  final _citySearchController = TextEditingController(text: 'Mumbai');
  final _stateController = TextEditingController(text: 'Maharashtra');
  bool _showCitySuggestions = false;
  bool _showStateSuggestions = false;
  bool _isPosterUploaded = false;
  String? _uploadedPosterName;
  File? _selectedImageFile;
  final ImagePicker _picker = ImagePicker();

  final _seatsController = TextEditingController(text: '12');
  final _priceController = TextEditingController(text: '₹44,999');
  final _durationDaysController = TextEditingController(text: '7');
  DateTime? _validityDate = DateTime.now().add(const Duration(days: 30));

  // Step 2: Destination Type & Hotel Accommodations
  String _selectedDestinationType = 'Umrah (Makkah & Madinah)';
  final List<String> _destinationTypes = const [
    'Umrah (Makkah & Madinah)',
    'Baghdad (Ziyarat - Iraq)',
  ];

  final _makkahHotelController =
      TextEditingController(text: 'Pullman Zamzam Makkah (5-Star)');
  String _makkahNights = '4 Nights';
  final _makkahDistanceController =
      TextEditingController(text: '100 meters (Direct Clock Tower Access)');
  bool _makkahHotelPosterUploaded = false;
  String? _makkahHotelPosterName;
  File? _makkahHotelImageFile;

  final _madinahHotelController =
      TextEditingController(text: 'Anwar Al Madinah Mövenpick (5-Star)');
  String _madinahNights = '3 Nights';
  final _madinahDistanceController =
      TextEditingController(text: '150 meters (2-min walk to Gates)');
  bool _madinahHotelPosterUploaded = false;
  String? _madinahHotelPosterName;
  File? _madinahHotelImageFile;

  // Hotel 3 (Najaf) State Variables
  final _najafHotelController =
      TextEditingController(text: 'Dar Al-Kafil Najaf Hotel (5-Star)');
  String _najafNights = '2 Nights';
  final _najafDistanceController = TextEditingController(
      text: '📍 100m to Holy Shrine of Imam Ali (AS)');
  bool _najafHotelPosterUploaded = false;
  String? _najafHotelPosterName;
  File? _najafHotelImageFile;

  // Step 3: Transport, Catering & Dynamic Destination Perks
  String _selectedTransport = 'Shared AC Bus';
  String _selectedMeals = '3 Meals Daily Included';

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
  final _imageUrlController = TextEditingController(
    text:
        'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
  );
  final _agencyController =
      TextEditingController(text: 'Al-Hidayah Travels & Tours');
  bool _termsAgreed = true;

  final List<String> _categories = const [
    'Economy',
    'Standard',
    'Deluxe',
    'Premium',
  ];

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

  // Indian States & Union Territories
  final List<String> _indianStatesList = const [
    'Andhra Pradesh',
    'Arunachal Pradesh',
    'Assam',
    'Bihar',
    'Chhattisgarh',
    'Delhi',
    'Goa',
    'Gujarat',
    'Haryana',
    'Himachal Pradesh',
    'Jammu & Kashmir',
    'Jharkhand',
    'Karnataka',
    'Kerala',
    'Madhya Pradesh',
    'Maharashtra',
    'Manipur',
    'Meghalaya',
    'Mizoram',
    'Nagaland',
    'Odisha',
    'Punjab',
    'Rajasthan',
    'Sikkim',
    'Tamil Nadu',
    'Telangana',
    'Tripura',
    'Uttar Pradesh',
    'Uttarakhand',
    'West Bengal',
    'Chandigarh',
    'Ladakh',
  ];

  final List<String> _nightsOptions = const [
    '1 Night',
    '2 Nights',
    '3 Nights',
    '4 Nights',
    '5 Nights',
    '7 Nights',
    '10 Nights',
    '14 Nights',
  ];

  final List<String> _transportOptions = const [
    'Shared AC Bus',
    'Private Luxury Transit',
    'Haramain Express Bullet Train',
  ];

  final List<String> _mealsOptions = const [
    '3 Meals Daily Included',
    'Breakfast Only Included',
    'No Meals Included',
  ];

  @override
  void dispose() {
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

  void _nextStep() {
    if (_currentStep < 4) {
      setState(() => _currentStep++);
    } else {
      _publishPackageToMarket();
    }
  }

  void _prevStep() {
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
                Row(
                  children: const [
                    Icon(Icons.add_a_photo_rounded,
                        color: Color(0xFF064E3B), size: 20),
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
                          child: const Icon(Icons.photo_library_rounded,
                              color: Color(0xFF064E3B), size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Device Gallery',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5)),
                              SizedBox(height: 2),
                              Text(
                                  'Choose PNG, JPG or WEBP image from photos',
                                  style: TextStyle(
                                      fontSize: 11, color: Color(0xFF64756A))),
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
                          child: const Icon(Icons.camera_alt_rounded,
                              color: Color(0xFF064E3B), size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Take Photo with Camera',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5)),
                              SizedBox(height: 2),
                              Text('Capture new poster banner via camera',
                                  style: TextStyle(
                                      fontSize: 11, color: Color(0xFF64756A))),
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
                      _imageUrlController.text = 'assets/images/makka.jpg';
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF064E3B),
                        content:
                            Text('🕌 Sample Umrah HD Poster Banner selected!'),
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
                          child: const Icon(Icons.stars_rounded,
                              color: Color(0xFFD4AF37), size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Use Sample Umrah Poster Banner',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5)),
                              SizedBox(height: 2),
                              Text('Instant HD Makkah Mukarramah poster asset',
                                  style: TextStyle(
                                      fontSize: 11, color: Color(0xFF64756A))),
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
              content: Text('📸 Selected poster image: ${pickedFile.name}'),
            ),
          );
        }
        return;
      }
    } catch (e) {
      // Catch platform restriction or cancellation
    }

    // Default to sample HD banner if user cancels or permission restricted
    if (mounted) {
      setState(() {
        _selectedImageFile = null;
        _uploadedPosterName = 'Makkah_Clock_Tower_Banner.jpg';
        _isPosterUploaded = true;
        _imageUrlController.text = 'assets/images/makka.jpg';
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF064E3B),
          duration: Duration(seconds: 3),
          content: Text('🕌 Selected HD Umrah Poster Banner!'),
        ),
      );
    }
  }

  Future<void> _pickHotelPosterImage(int hotelIndex) async {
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
                Row(
                  children: [
                    const Icon(Icons.add_a_photo_rounded,
                        color: Color(0xFF064E3B), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      hotelIndex == 1
                          ? 'Select Primary Hotel Photo'
                          : 'Select Secondary Hotel Photo',
                      style: const TextStyle(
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
                    _pickHotelFromSource(hotelIndex, ImageSource.gallery);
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
                          child: const Icon(Icons.photo_library_rounded,
                              color: Color(0xFF064E3B), size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Device Gallery',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5)),
                              SizedBox(height: 2),
                              Text('Choose photo from device gallery',
                                  style: TextStyle(
                                      fontSize: 11, color: Color(0xFF64756A))),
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
                    _pickHotelFromSource(hotelIndex, ImageSource.camera);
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
                          child: const Icon(Icons.camera_alt_rounded,
                              color: Color(0xFF064E3B), size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Take Photo with Camera',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5)),
                              SizedBox(height: 2),
                              Text('Capture hotel room or lobby photo',
                                  style: TextStyle(
                                      fontSize: 11, color: Color(0xFF64756A))),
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
                      if (hotelIndex == 1) {
                        _makkahHotelImageFile = null;
                        _makkahHotelPosterName = 'Primary_Hotel_Banner.jpg';
                        _makkahHotelPosterUploaded = true;
                      } else {
                        _madinahHotelImageFile = null;
                        _madinahHotelPosterName = 'Secondary_Hotel_Banner.jpg';
                        _madinahHotelPosterUploaded = true;
                      }
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        backgroundColor: Color(0xFF064E3B),
                        content: Text('🏨 Sample Hotel HD Banner Selected!'),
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
                          child: const Icon(Icons.stars_rounded,
                              color: Color(0xFFD4AF37), size: 20),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Use Sample 5-Star Hotel Banner',
                                  style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13.5)),
                              SizedBox(height: 2),
                              Text('Instant HD Hotel Suite Photo',
                                  style: TextStyle(
                                      fontSize: 11, color: Color(0xFF64756A))),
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

  Future<void> _pickHotelFromSource(int hotelIndex, ImageSource source) async {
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
          if (hotelIndex == 1) {
            _makkahHotelImageFile = File(pickedFile.path);
            _makkahHotelPosterName = pickedFile.name;
            _makkahHotelPosterUploaded = true;
          } else {
            _madinahHotelImageFile = File(pickedFile.path);
            _madinahHotelPosterName = pickedFile.name;
            _madinahHotelPosterUploaded = true;
          }
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF064E3B),
              duration: const Duration(seconds: 3),
              content: Text('🏨 Selected hotel photo: ${pickedFile.name}'),
            ),
          );
        }
        return;
      }
    } catch (e) {
      // Fallback
    }

    if (mounted) {
      setState(() {
        if (hotelIndex == 1) {
          _makkahHotelImageFile = null;
          _makkahHotelPosterName = 'Primary_Hotel_Banner.jpg';
          _makkahHotelPosterUploaded = true;
        } else {
          _madinahHotelImageFile = null;
          _madinahHotelPosterName = 'Secondary_Hotel_Banner.jpg';
          _madinahHotelPosterUploaded = true;
        }
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF064E3B),
          content: Text('🏨 Applied Sample HD Hotel Banner!'),
        ),
      );
    }
  }

  void _publishPackageToMarket() async {
    if (!_termsAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text(
              'Please agree to the Ministry of Hajj & Umrah guidelines to publish.'),
        ),
      );
      return;
    }

    // Call API to insert package into MySQL database
    final title = _titleController.text.trim().isNotEmpty
        ? _titleController.text.trim()
        : 'Custom Umrah Package';
    final priceVal = double.tryParse(
            _priceController.text.replaceAll(RegExp(r'[^0-9.]'), '')) ??
        44999.0;
    final totalSeatsVal = int.tryParse(_seatsController.text) ?? 30;

    await ApiService.createPackage(
      agencyId: 1,
      title: title,
      category: _selectedCategory,
      destinationType: 'Umrah',
      badgeText: _selectedCategory.toUpperCase(),
      departureCity: _citySearchController.text.isNotEmpty
          ? _citySearchController.text
          : 'Mumbai',
      departureState: _stateController.text.isNotEmpty
          ? _stateController.text
          : 'Maharashtra',
      price: priceVal,
      availableSeats: totalSeatsVal,
      totalSeats: totalSeatsVal,
      durationDays: int.tryParse(_durationDaysController.text) ?? 7,
      validityExpiryDate: '2026-12-31',
      hotelRatingStars: '4★ Star',
      makkahHotel: _makkahHotelController.text.isNotEmpty
          ? _makkahHotelController.text
          : 'Pullman Zamzam Makkah',
      makkahDistance: _makkahDistanceController.text.isNotEmpty
          ? _makkahDistanceController.text
          : '100m Clock Tower',
      makkahNights: _makkahNights,
      madinahHotel: _madinahHotelController.text.isNotEmpty
          ? _madinahHotelController.text
          : 'Anwar Al Madinah Mövenpick',
      madinahDistance: _madinahDistanceController.text.isNotEmpty
          ? _madinahDistanceController.text
          : '150m Gates',
      madinahNights: _madinahNights,
      transportType: 'Private Luxury Transit',
      mealsPlan: '3 Meals Daily Included',
      coverImageUrl:
          'https://images.unsplash.com/photo-1591604466107-ec97de577aff?q=80&w=600',
    );

    // Show Animated Success Modal
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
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
                  color: const Color(0xFF064E3B).withOpacity(0.25),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Celebration Icon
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
                  child: const Center(
                    child: Icon(Icons.rocket_launch_rounded,
                        color: Color(0xFFD4AF37), size: 36),
                  ),
                ),

                const SizedBox(height: 18),

                const Text(
                  '🎉 Package Published Live!',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF173B2B),
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 6),

                Text(
                  '"${_titleController.text}" is now live on the UmrahaGo Pilgrim Market.',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFF64756A),
                    height: 1.35,
                  ),
                  textAlign: TextAlign.center,
                ),

                const SizedBox(height: 20),

                // Button to Return to Dashboard
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(context); // Close dialog
                      Navigator.pop(context); // Return to Dashboard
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
      backgroundColor: const Color(0xFFF9FAFB),
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF064E3B), Color(0xFF047857)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        elevation: 0,
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: Colors.black.withOpacity(0.20),
              shape: BoxShape.circle,
              border: Border.all(color: const Color(0xFFD4AF37), width: 1.0),
            ),
            child:
                const Icon(Icons.arrow_back, color: Color(0xFFD4AF37), size: 18),
          ),
          onPressed: _prevStep,
        ),
        title: Column(
          children: const [
            Text(
              'Create Umrah Package',
              style: TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            SizedBox(height: 2),
            Text(
              'Agent Series Wizard • Step-by-Step Studio',
              style: TextStyle(
                color: Color(0xFFD4AF37),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.3,
              ),
            ),
          ],
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          // Stepper Series Header
          _buildStepperSeriesHeader(),

          // Step Content
          Expanded(
            child: SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              padding: const EdgeInsets.all(16),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: _buildCurrentStepView(),
              ),
            ),
          ),

          // Bottom Navigation Controls
          _buildBottomActionControls(),
        ],
      ),
    );
  }

  // Enhanced Vibrant Royal Gold & Emerald 3D Stepper Series Header
  Widget _buildStepperSeriesHeader() {
    final steps = [
      {'num': 1, 'label': 'Basic & Price'},
      {'num': 2, 'label': 'Hotels & Stay'},
      {'num': 3, 'label': 'Perks & Ziyarat'},
      {'num': 4, 'label': 'Media & Publish'},
    ];

    const goldGradient = LinearGradient(
      colors: [Color(0xFFFFF0A5), Color(0xFFEAA72A)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    const activeEmeraldGradient = LinearGradient(
      colors: [Color(0xFF064E3B), Color(0xFF047857)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    );

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFD4AF37).withOpacity(0.12),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
        border: const Border(bottom: BorderSide(color: Color(0xFFFDE68A))),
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
                    // Left Line Filler (for steps > 1)
                    Expanded(
                      child: Container(
                        height: 3,
                        color: stepNum == 1
                            ? Colors.transparent
                            : (_currentStep >= stepNum
                                ? const Color(0xFFD4AF37)
                                : const Color(0xFFE5E7EB)),
                      ),
                    ),

                    // Vibrant Golden 3D Step Circle
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        gradient: isCurrent
                            ? goldGradient
                            : (isActive ? activeEmeraldGradient : null),
                        color: isActive ? null : Colors.white,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: isActive
                              ? const Color(0xFFD4AF37)
                              : const Color(0xFFD1D5DB),
                          width: isCurrent ? 2.0 : 1.2,
                        ),
                        boxShadow: isCurrent
                            ? [
                                BoxShadow(
                                  color:
                                      const Color(0xFFD97706).withOpacity(0.45),
                                  blurRadius: 10,
                                  spreadRadius: 1,
                                  offset: const Offset(0, 3),
                                )
                              ]
                            : null,
                      ),
                      child: Center(
                        child: isActive && !isCurrent
                            ? const Icon(Icons.check_rounded,
                                color: Color(0xFFD4AF37), size: 20)
                            : Text(
                                '$stepNum',
                                style: TextStyle(
                                  color: isCurrent
                                      ? const Color(0xFF064E3B)
                                      : (isActive
                                          ? Colors.white
                                          : const Color(0xFF6B7280)),
                                  fontSize: 13.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),

                    // Right Line Filler (for steps < 4)
                    Expanded(
                      child: Container(
                        height: 3,
                        color: stepNum == 4
                            ? Colors.transparent
                            : (_currentStep > stepNum
                                ? const Color(0xFFD4AF37)
                                : const Color(0xFFE5E7EB)),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 6),

                // Perfectly Centered Label directly beneath circle
                Text(
                  label,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: isCurrent
                        ? const Color(0xFFB45309)
                        : (isActive
                            ? const Color(0xFF064E3B)
                            : const Color(0xFF6B7280)),
                    fontSize: 10.5,
                    fontWeight: isCurrent ? FontWeight.bold : FontWeight.w600,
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

  // Current Step Router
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
            // Package Title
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

            // Dotted Upload Package Poster / Banner Card
            _buildFieldLabel('Upload Package Poster / Banner'),
            const SizedBox(height: 6),
            InkWell(
              onTap: _pickPosterImage,
              borderRadius: BorderRadius.circular(16),
              child: _DashedBorderContainer(
                color: _isPosterUploaded
                    ? const Color(0xFF166534)
                    : const Color(0xFF064E3B).withOpacity(0.50),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: _isPosterUploaded
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: _isPosterUploaded
                      ? Row(
                          children: [
                            if (_selectedImageFile != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.file(
                                  _selectedImageFile!,
                                  width: 52,
                                  height: 52,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      Container(
                                    width: 52,
                                    height: 52,
                                    color: const Color(0xFFDCFCE7),
                                    child: const Icon(
                                      Icons.image_rounded,
                                      color: Color(0xFF166534),
                                    ),
                                  ),
                                ),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: const BoxDecoration(
                                  color: Color(0xFFDCFCE7),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.check_circle_rounded,
                                  color: Color(0xFF166534),
                                  size: 24,
                                ),
                              ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _uploadedPosterName ??
                                        'umrah_package_banner.jpg',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF166534),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 2),
                                  const Text(
                                    'Gallery Poster Active',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: Color(0xFF15803D),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            TextButton(
                              onPressed: _pickPosterImage,
                              child: const Text(
                                'Change',
                                style: TextStyle(
                                  color: Color(0xFF064E3B),
                                  fontWeight: FontWeight.bold,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            const Icon(
                              Icons.add_photo_alternate_rounded,
                              color: Color(0xFF064E3B),
                              size: 32,
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'Tap to Select Image from Gallery or Choose Preset',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF173B2B),
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Supports PNG, JPG or WEBP (Recommended: 1200 x 600 px)',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFF64756A),
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 10),

                            // Quick 1-Tap Preset Poster Chips
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedImageFile = null;
                                      _uploadedPosterName =
                                          'Makkah_Clock_Tower_Banner.jpg';
                                      _isPosterUploaded = true;
                                      _imageUrlController.text =
                                          'assets/images/makka.jpg';
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        backgroundColor: Color(0xFF064E3B),
                                        content: Text(
                                            '🕌 Selected Makkah Clock Tower HD Banner!'),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE8F2EC),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          color: const Color(0xFF86EFAC)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(Icons.stars_rounded,
                                            color: Color(0xFF064E3B),
                                            size: 14),
                                        SizedBox(width: 4),
                                        Text('Makkah Banner',
                                            style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF064E3B))),
                                      ],
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                InkWell(
                                  onTap: () {
                                    setState(() {
                                      _selectedImageFile = null;
                                      _uploadedPosterName =
                                          'Madinah_Green_Dome_Banner.jpg';
                                      _isPosterUploaded = true;
                                      _imageUrlController.text =
                                          'assets/images/madina.jpg';
                                    });
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        backgroundColor: Color(0xFF064E3B),
                                        content: Text(
                                            '🕌 Selected Madinah Green Dome HD Banner!'),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(20),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 10, vertical: 5),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFEF3C7),
                                      borderRadius: BorderRadius.circular(20),
                                      border: Border.all(
                                          color: const Color(0xFFFDE68A)),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: const [
                                        Icon(Icons.mosque_rounded,
                                            color: Color(0xFFD97706),
                                            size: 14),
                                        SizedBox(width: 4),
                                        Text('Madinah Banner',
                                            style: TextStyle(
                                                fontSize: 10.5,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFFB45309))),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // Category Selection
            _buildFieldLabel('Package Category'),
            const SizedBox(height: 6),
            Row(
              children: _categories.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Expanded(
                  child: InkWell(
                    onTap: () => setState(() => _selectedCategory = cat),
                    borderRadius: BorderRadius.circular(10),
                    child: Container(
                      margin: const EdgeInsets.symmetric(horizontal: 2),
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      decoration: BoxDecoration(
                        color: isSelected
                            ? const Color(0xFF064E3B)
                            : const Color(0xFFF9FAFB),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: isSelected
                              ? const Color(0xFF064E3B)
                              : const Color(0xFFE5E7EB),
                        ),
                      ),
                      child: Center(
                        child: Text(
                          cat,
                          style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.bold,
                            color: isSelected
                                ? Colors.white
                                : const Color(0xFF4B5563),
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 14),

            // Departure City Search & Select Autocomplete (PAN India)
            _buildFieldLabel('Departure City (Type to Search PAN India)'),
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
                      orElse: () =>
                          _panIndiaCitiesMap.entries.firstWhere(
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
                hint: 'Search City e.g. Hyd, Mum, Koz, Del...',
                icon: Icons.flight_takeoff_rounded,
              ),
            ),

            // City Suggestion List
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
                      color: Colors.black.withOpacity(0.10),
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
                            horizontal: 12, vertical: 8),
                        child: Row(
                          children: [
                            const Icon(Icons.location_city_rounded,
                                color: Color(0xFF064E3B), size: 16),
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

            // Departure State (Auto-filled & Read-only)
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

            // Price & Seats Available Row
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Price per Pilgrim'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _priceController,
                        style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF064E3B)),
                        decoration: _buildInputDecoration(
                            hint: 'e.g. ₹44,999',
                            icon: Icons.payments_outlined),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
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
                            fontSize: 13, color: Color(0xFF173B2B)),
                        decoration: _buildInputDecoration(
                            hint: 'e.g. 12', icon: Icons.event_seat_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            // Trip Duration (No. of Days) & Package Validity Expiry Date Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Trip Duration\n(No. of Days)'),
                      const SizedBox(height: 6),
                      TextFormField(
                        controller: _durationDaysController,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF173B2B)),
                        decoration: _buildInputDecoration(
                            hint: 'e.g. 7 Days',
                            icon: Icons.calendar_month_rounded),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Package Validity\nExpiry Date'),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _validityDate ??
                                DateTime.now().add(const Duration(days: 30)),
                            firstDate: DateTime.now(),
                            lastDate: DateTime.now()
                                .add(const Duration(days: 365)),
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
                              _validityDate = picked;
                            });
                          }
                        },
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 10, vertical: 11),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF9FAFB),
                            borderRadius: BorderRadius.circular(10),
                            border:
                                Border.all(color: const Color(0xFFE5E7EB)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.event_available_rounded,
                                  color: Color(0xFF064E3B), size: 18),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  _validityDate == null
                                      ? 'Select Expiry'
                                      : '${_validityDate!.day}/${_validityDate!.month}/${_validityDate!.year}',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: _validityDate == null
                                        ? FontWeight.normal
                                        : FontWeight.bold,
                                    color: _validityDate == null
                                        ? const Color(0xFF9CA3AF)
                                        : const Color(0xFF173B2B),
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
          ],
        ),
      ],
    );
  }

  // STEP 2: HOTELS, DESTINATION TYPE & POSTER UPLOADS
  Widget _buildStep2HotelsAndStays() {
    final isBaghdad = _selectedDestinationType.contains('Baghdad');

    return Column(
      key: const ValueKey(2),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: 'Step 2: Destination & Hotel Accommodations',
          subtitle:
              'Configure pilgrimage destination type, hotel stays & hotel poster photos.',
          icon: Icons.hotel_rounded,
        ),
        const SizedBox(height: 14),

        // Destination / Pilgrimage Type Selection Box
        _buildCardBox(
          children: [
            _buildFieldLabel('Pilgrimage & Destination Type'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedDestinationType,
              isExpanded: true,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF064E3B)),
              items: _destinationTypes.map((type) {
                return DropdownMenuItem(value: type, child: Text(type));
              }).toList(),
              onChanged: (val) {
                if (val != null) {
                  setState(() {
                    _selectedDestinationType = val;
                    if (val.contains('Baghdad')) {
                      _makkahHotelController.text =
                          'Grand Millennium Baghdad Hotel (5-Star)';
                      _madinahHotelController.text =
                          'Al-Baraka Royal Karbala Hotel (5-Star)';
                      _najafHotelController.text =
                          'Dar Al-Kafil Najaf Hotel (5-Star)';
                      _makkahDistanceController.text =
                          '📍 200m to Shrine of Sheikh Abdul Qadir Gilani (RA)';
                      _madinahDistanceController.text =
                          '📍 150m to Holy Shrine of Imam Hussain (AS)';
                      _najafDistanceController.text =
                          '📍 100m to Holy Shrine of Imam Ali (AS)';
                    } else {
                      _makkahHotelController.text =
                          'Pullman Zamzam Makkah (5-Star)';
                      _madinahHotelController.text =
                          'Anwar Al Madinah Mövenpick (5-Star)';
                      _makkahDistanceController.text =
                          '100 meters (Direct Clock Tower Access)';
                      _madinahDistanceController.text =
                          '150 meters (2-min walk to Gates)';
                    }
                  });
                }
              },
              decoration: _buildInputDecoration(
                  hint: 'Select Destination', icon: Icons.map_rounded),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Primary Hotel Card (Makkah or Baghdad Shareef)
        _buildCardBox(
          children: [
            Row(
              children: [
                const Icon(Icons.domain_rounded,
                    color: Color(0xFF064E3B), size: 18),
                const SizedBox(width: 8),
                Text(
                  isBaghdad
                      ? 'Baghdad Shareef Hotel Stay'
                      : 'Makkah Al-Mukarramah Hotel Stay',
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
                isBaghdad ? 'Baghdad Hotel Name' : 'Makkah Hotel Name'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _makkahHotelController,
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              decoration: _buildInputDecoration(
                  hint: isBaghdad
                      ? 'e.g. Grand Millennium Baghdad'
                      : 'e.g. Pullman Zamzam Makkah',
                  icon: Icons.hotel_class),
            ),
            const SizedBox(height: 12),

            // Hotel 1 Poster Upload Box
            _buildFieldLabel(isBaghdad
                ? 'Upload Baghdad Hotel Poster'
                : 'Upload Makkah Hotel Poster'),
            const SizedBox(height: 6),
            InkWell(
              onTap: () => _pickHotelPosterImage(1),
              borderRadius: BorderRadius.circular(14),
              child: _DashedBorderContainer(
                color: _makkahHotelPosterUploaded
                    ? const Color(0xFF166534)
                    : const Color(0xFF064E3B).withOpacity(0.50),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _makkahHotelPosterUploaded
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _makkahHotelPosterUploaded
                      ? Row(
                          children: [
                            if (_makkahHotelImageFile != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(_makkahHotelImageFile!,
                                    width: 46, height: 46, fit: BoxFit.cover),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                    color: Color(0xFFDCFCE7),
                                    shape: BoxShape.circle),
                                child: const Icon(Icons.check_circle_rounded,
                                    color: Color(0xFF166534), size: 20),
                              ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _makkahHotelPosterName ??
                                    'Primary_Hotel_Banner.jpg',
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF166534)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton(
                              onPressed: () => _pickHotelPosterImage(1),
                              child: const Text('Change',
                                  style: TextStyle(
                                      color: Color(0xFF064E3B),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11.5)),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.add_a_photo_outlined,
                                color: Color(0xFF064E3B), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Tap to Upload Hotel Room / Lobby Photo',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF173B2B)),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Stay Duration'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _makkahNights,
                        isExpanded: true,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF173B2B)),
                        items: _nightsOptions.map((n) {
                          return DropdownMenuItem(value: n, child: Text(n));
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => _makkahNights = val!),
                        decoration: _buildInputDecoration(
                            hint: 'Select Nights',
                            icon: Icons.night_shelter_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildFieldLabel(isBaghdad
                ? 'Walking Distance to Shrine / Sanctuary'
                : 'Walking Distance to Kaaba / Haram'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _makkahDistanceController,
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              decoration: _buildInputDecoration(
                  hint: isBaghdad
                      ? 'e.g. 200m to Shrine of Sheikh Abdul Qadir Gilani (RA)'
                      : 'e.g. 100 meters (Direct Clock Tower Access)',
                  icon: Icons.directions_walk_rounded),
            ),
          ],
        ),

        const SizedBox(height: 16),

        // Secondary Hotel Card (Madinah or Karbala Shareef)
        _buildCardBox(
          children: [
            Row(
              children: [
                const Icon(Icons.mosque_rounded,
                    color: Color(0xFF064E3B), size: 18),
                const SizedBox(width: 8),
                Text(
                  isBaghdad
                      ? 'Karbala Shareef Hotel Stay'
                      : 'Madinah Al-Munawwarah Hotel Stay',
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
                isBaghdad ? 'Karbala Hotel Name' : 'Madinah Hotel Name'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _madinahHotelController,
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              decoration: _buildInputDecoration(
                  hint: isBaghdad
                      ? 'e.g. Al-Baraka Royal Karbala Hotel'
                      : 'e.g. Anwar Al Madinah Mövenpick',
                  icon: Icons.hotel_class),
            ),
            const SizedBox(height: 12),

            // Hotel 2 Poster Upload Box
            _buildFieldLabel(isBaghdad
                ? 'Upload Karbala Hotel Poster'
                : 'Upload Madinah Hotel Poster'),
            const SizedBox(height: 6),
            InkWell(
              onTap: () => _pickHotelPosterImage(2),
              borderRadius: BorderRadius.circular(14),
              child: _DashedBorderContainer(
                color: _madinahHotelPosterUploaded
                    ? const Color(0xFF166534)
                    : const Color(0xFF064E3B).withOpacity(0.50),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _madinahHotelPosterUploaded
                        ? const Color(0xFFF0FDF4)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: _madinahHotelPosterUploaded
                      ? Row(
                          children: [
                            if (_madinahHotelImageFile != null)
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.file(_madinahHotelImageFile!,
                                    width: 46, height: 46, fit: BoxFit.cover),
                              )
                            else
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                    color: Color(0xFFDCFCE7),
                                    shape: BoxShape.circle),
                                child: const Icon(Icons.check_circle_rounded,
                                    color: Color(0xFF166534), size: 20),
                              ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                _madinahHotelPosterName ??
                                    'Secondary_Hotel_Banner.jpg',
                                style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF166534)),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton(
                              onPressed: () => _pickHotelPosterImage(2),
                              child: const Text('Change',
                                  style: TextStyle(
                                      color: Color(0xFF064E3B),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 11.5)),
                            ),
                          ],
                        )
                      : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: const [
                            Icon(Icons.add_a_photo_outlined,
                                color: Color(0xFF064E3B), size: 20),
                            SizedBox(width: 8),
                            Text(
                              'Tap to Upload Hotel Room / Lobby Photo',
                              style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF173B2B)),
                            ),
                          ],
                        ),
                ),
              ),
            ),

            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildFieldLabel('Stay Duration'),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: _madinahNights,
                        isExpanded: true,
                        style: const TextStyle(
                            fontSize: 13, color: Color(0xFF173B2B)),
                        items: _nightsOptions.map((n) {
                          return DropdownMenuItem(value: n, child: Text(n));
                        }).toList(),
                        onChanged: (val) =>
                            setState(() => _madinahNights = val!),
                        decoration: _buildInputDecoration(
                            hint: 'Select Nights',
                            icon: Icons.night_shelter_rounded),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            _buildFieldLabel(isBaghdad
                ? 'Walking Distance to Shrine'
                : 'Walking Distance to Roza Mubarak'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _madinahDistanceController,
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              decoration: _buildInputDecoration(
                  hint: isBaghdad
                      ? 'e.g. 150m to Holy Shrine of Imam Hussain (AS)'
                      : 'e.g. 150 meters (2-min walk to Gates)',
                  icon: Icons.directions_walk_rounded),
            ),
          ],
        ),

        // Tertiary Hotel Card for Baghdad Option (Najaf Shareef)
        if (isBaghdad) ...[
          const SizedBox(height: 16),
          _buildCardBox(
            children: [
              Row(
                children: const [
                  Icon(Icons.mosque_rounded,
                      color: Color(0xFF064E3B), size: 18),
                  SizedBox(width: 8),
                  Text(
                    'Najaf Shareef Hotel Stay',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF064E3B),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildFieldLabel('Najaf Hotel Name'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _najafHotelController,
                style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
                decoration: _buildInputDecoration(
                    hint: 'e.g. Dar Al-Kafil Najaf Hotel',
                    icon: Icons.hotel_class),
              ),
              const SizedBox(height: 12),

              // Hotel 3 Poster Upload Box
              _buildFieldLabel('Upload Najaf Hotel Poster'),
              const SizedBox(height: 6),
              InkWell(
                onTap: () => _pickHotelPosterImage(3),
                borderRadius: BorderRadius.circular(14),
                child: _DashedBorderContainer(
                  color: _najafHotelPosterUploaded
                      ? const Color(0xFF166534)
                      : const Color(0xFF064E3B).withOpacity(0.50),
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: _najafHotelPosterUploaded
                          ? const Color(0xFFF0FDF4)
                          : const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: _najafHotelPosterUploaded
                        ? Row(
                            children: [
                              if (_najafHotelImageFile != null)
                                ClipRRect(
                                  borderRadius: BorderRadius.circular(8),
                                  child: Image.file(_najafHotelImageFile!,
                                      width: 46, height: 46, fit: BoxFit.cover),
                                )
                              else
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: const BoxDecoration(
                                      color: Color(0xFFDCFCE7),
                                      shape: BoxShape.circle),
                                  child: const Icon(Icons.check_circle_rounded,
                                      color: Color(0xFF166534), size: 20),
                                ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _najafHotelPosterName ??
                                      'Najaf_Hotel_Banner.jpg',
                                  style: const TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF166534)),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              TextButton(
                                onPressed: () => _pickHotelPosterImage(3),
                                child: const Text('Change',
                                    style: TextStyle(
                                        color: Color(0xFF064E3B),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 11.5)),
                              ),
                            ],
                          )
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(Icons.add_a_photo_outlined,
                                  color: Color(0xFF064E3B), size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Tap to Upload Hotel Room / Lobby Photo',
                                style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF173B2B)),
                              ),
                            ],
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel('Stay Duration'),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: _najafNights,
                          isExpanded: true,
                          style: const TextStyle(
                              fontSize: 13, color: Color(0xFF173B2B)),
                          items: _nightsOptions.map((n) {
                            return DropdownMenuItem(value: n, child: Text(n));
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => _najafNights = val!),
                          decoration: _buildInputDecoration(
                              hint: 'Select Nights',
                              icon: Icons.night_shelter_rounded),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _buildFieldLabel('Walking Distance to Shrine'),
              const SizedBox(height: 6),
              TextFormField(
                controller: _najafDistanceController,
                style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
                decoration: _buildInputDecoration(
                    hint: 'e.g. 100m to Holy Shrine of Imam Ali (AS)',
                    icon: Icons.directions_walk_rounded),
              ),
            ],
          ),
        ],
      ],
    );
  }

  // STEP 3: TRANSPORT & FREE ZIYARAT PERKS
  Widget _buildStep3PerksAndZiyarat() {
    final isBaghdad = _selectedDestinationType.contains('Baghdad');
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
            // Transport Selection
            _buildFieldLabel('Transport & Transit Type'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedTransport,
              isExpanded: true,
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              items: _transportOptions.map((t) {
                return DropdownMenuItem(value: t, child: Text(t));
              }).toList(),
              onChanged: (val) => setState(() => _selectedTransport = val!),
              decoration: _buildInputDecoration(
                  hint: 'Select Transport',
                  icon: Icons.directions_bus_rounded),
            ),

            const SizedBox(height: 14),

            // Catering & Meals Selection
            _buildFieldLabel('Meals & Catering Plan'),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(
              value: _selectedMeals,
              isExpanded: true,
              style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
              items: _mealsOptions.map((m) {
                return DropdownMenuItem(value: m, child: Text(m));
              }).toList(),
              onChanged: (val) => setState(() => _selectedMeals = val!),
              decoration: _buildInputDecoration(
                  hint: 'Select Meals Plan', icon: Icons.restaurant_rounded),
            ),

            const SizedBox(height: 16),

            const Divider(height: 1, color: Color(0xFFE5E7EB)),

            const SizedBox(height: 14),

            // Free Ziyarat Excursions Checkboxes
            Row(
              children: [
                const Icon(Icons.terrain_rounded,
                    color: Color(0xFFD4AF37), size: 18),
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

  // STEP 4: MEDIA & LIVE MARKET PUBLISHING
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
            // Agency Name (Prefilled)
            _buildFieldLabel('Publishing Travel Agency'),
            const SizedBox(height: 6),
            TextFormField(
              controller: _agencyController,
              readOnly: true,
              style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF064E3B)),
              decoration: _buildInputDecoration(
                  hint: 'Agency Name', icon: Icons.verified_rounded),
            ),

            const SizedBox(height: 16),

            // Live Card Preview Header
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

            // Live Miniature Preview Card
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
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: const Color(0xFF064E3B),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          _selectedCategory,
                          style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Departs from ${_selectedDepartureCity} • ${_durationDaysController.text} Days • ${_seatsController.text} Seats Left',
                    style: const TextStyle(
                        fontSize: 11.5, color: Color(0xFF64756A)),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    'Valid till: ${_validityDate != null ? "${_validityDate!.day}/${_validityDate!.month}/${_validityDate!.year}" : "30 Days"}',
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
                            ? '₹0'
                            : '${_priceController.text} / pilgrim',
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
                            fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            // Ministry Compliance Checkbox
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
          ],
        ),
      ],
    );
  }

  // Bottom Action Navigation Bar
  Widget _buildBottomActionControls() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        border: const Border(top: BorderSide(color: Color(0xFFE5E7EB))),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            // Back Button (If Step > 1)
            if (_currentStep > 1) ...[
              SizedBox(
                height: 46,
                child: OutlinedButton(
                  onPressed: _prevStep,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF064E3B),
                    side: const BorderSide(color: Color(0xFF064E3B)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text('Back',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
              const SizedBox(width: 12),
            ],

            // Next / Publish Button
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
                            color: const Color(0xFFD4AF37), width: 1.2),
                    boxShadow: [
                      BoxShadow(
                        color: _currentStep == 4
                            ? const Color(0xFFD97706).withOpacity(0.35)
                            : const Color(0xFF064E3B).withOpacity(0.35),
                        blurRadius: 8,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Material(
                    color: Colors.transparent,
                    child: InkWell(
                      onTap: _nextStep,
                      borderRadius: BorderRadius.circular(12),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            _currentStep == 4
                                ? '🚀 Publish to UmrahaGo Market'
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
                            const Icon(Icons.arrow_forward_rounded,
                                color: Colors.white, size: 18),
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

  // Section Header Helper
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

  // Form Container Box Helper
  Widget _buildCardBox({required List<Widget> children}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE5E7EB)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF064E3B).withOpacity(0.04),
            blurRadius: 10,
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

  // Field Label Helper
  Widget _buildFieldLabel(String labelText) {
    return RichText(
      text: TextSpan(
        text: labelText,
        style: const TextStyle(
          color: Color(0xFF173B2B),
          fontSize: 12.5,
          fontWeight: FontWeight.bold,
        ),
        children: const [
          TextSpan(
            text: ' *',
            style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  // Input Decoration Helper
  InputDecoration _buildInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12.5),
      prefixIcon: Icon(icon, color: const Color(0xFF064E3B), size: 18),
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF064E3B)),
      ),
    );
  }
}

// Dashed Border Container Helper Widget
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
      ..addRRect(RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, size.width, size.height),
        const Radius.circular(16),
      ));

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
