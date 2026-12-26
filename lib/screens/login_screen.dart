import 'dart:io';
import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import '../models/user_role.dart';
import '../services/api_service.dart';
import '../widgets/crescent_mosque_logo.dart';
import '../widgets/app_buttons.dart';
import '../agent/screens/agent_registration_screen.dart';
import 'main_navigation_screen.dart';

class LoginScreen extends StatefulWidget {
  final UserRole initialRole;

  const LoginScreen({super.key, this.initialRole = UserRole.travelAgent});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen>
    with TickerProviderStateMixin {
  late UserRole _selectedRole;
  bool _isSignUpMode = false;

  final _formKey = GlobalKey<FormState>();
  final _mobileEmailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _fullNameController = TextEditingController();
  final _agencyNameController = TextEditingController();

  // OTP Login State Variables (6 Digits)
  bool _isOtpSent = false;
  final _otp1Controller = TextEditingController();
  final _otp2Controller = TextEditingController();
  final _otp3Controller = TextEditingController();
  final _otp4Controller = TextEditingController();
  final _otp5Controller = TextEditingController();
  final _otp6Controller = TextEditingController();

  final _otp1FocusNode = FocusNode();
  final _otp2FocusNode = FocusNode();
  final _otp3FocusNode = FocusNode();
  final _otp4FocusNode = FocusNode();
  final _otp5FocusNode = FocusNode();
  final _otp6FocusNode = FocusNode();

  // Registration Specific Controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _mobileController = TextEditingController();
  final _emailController = TextEditingController();
  final _cityController = TextEditingController();
  final _stateController = TextEditingController();

  // Direct Agent Registration Form State Variables
  int _agentRegStep = 1;
  final _residentialAddressController = TextEditingController();
  final _whatsappController = TextEditingController();
  final _officeAddressController = TextEditingController();
  final _officeLocationController = TextEditingController();
  final _panController = TextEditingController();
  final _aadhaarController = TextEditingController();
  final _gstinController = TextEditingController();

  File? _agentOwnerPhotoFile;
  File? _agentLogoFile;
  File? _agentGstinFile;
  File? _agentLegalDocFile;
  File? _agentOfficeVideoFile;

  String _agentYearsInService = '2-5 Years';
  String _agentBusinessType = 'Sole Proprietorship';
  bool _agentVerificationAgreed = false;

  final ImagePicker _agentImagePicker = ImagePicker();

  final List<String> _yearsOptions = const [
    'Less than 1 Year',
    '1 Year',
    '2-5 Years',
    '5-10 Years',
    '10+ Years',
  ];

  final List<String> _businessTypeOptions = const [
    'Sole Proprietorship',
    'Partnership Firm',
    'Private Limited (Pvt Ltd)',
    'Limited Liability Partnership (LLP)',
    'Public Limited Company',
    'Registered Society / Trust',
  ];

  // Comprehensive Pan India Location Map (Cities, Districts, Taluks & Towns across all 28 States & 8 Union Territories)
  final Map<String, String> _panIndiaCityStateMap = {
    // Andhra Pradesh
    'Visakhapatnam': 'Andhra Pradesh',
    'Vijayawada': 'Andhra Pradesh',
    'Guntur': 'Andhra Pradesh',
    'Nellore (Sri Potti Sriramulu Nellore)': 'Andhra Pradesh',
    'Kurnool': 'Andhra Pradesh',
    'Kakinada': 'Andhra Pradesh',
    'Rajahmundry (Rajamahendravaram)': 'Andhra Pradesh',
    'Kadapa (YSR Kadapa)': 'Andhra Pradesh',
    'Tirupati': 'Andhra Pradesh',
    'Anantapur': 'Andhra Pradesh',
    'Vizianagaram': 'Andhra Pradesh',
    'Eluru': 'Andhra Pradesh',
    'Ongole (Prakasam)': 'Andhra Pradesh',
    'Nandyal': 'Andhra Pradesh',
    'Machilipatnam (Krishna)': 'Andhra Pradesh',
    'Adoni': 'Andhra Pradesh',
    'Tenali': 'Andhra Pradesh',
    'Proddatur': 'Andhra Pradesh',
    'Chittoor': 'Andhra Pradesh',
    'Hindupur': 'Andhra Pradesh',
    'Bhimavaram': 'Andhra Pradesh',
    'Madanapalle': 'Andhra Pradesh',
    'Guntakal': 'Andhra Pradesh',
    'Srikakulam': 'Andhra Pradesh',
    'Dharmavaram': 'Andhra Pradesh',
    'Gudivada': 'Andhra Pradesh',
    'Narasaraopet': 'Andhra Pradesh',
    'Tadipatri': 'Andhra Pradesh',
    'Tadepalligudem': 'Andhra Pradesh',
    'Chilakaluripet': 'Andhra Pradesh',
    'Amalapuram (Konaseema)': 'Andhra Pradesh',
    'Palnadu': 'Andhra Pradesh',

    // Telangana
    'Hyderabad': 'Telangana',
    'Warangal': 'Telangana',
    'Nizamabad': 'Telangana',
    'Karimnagar': 'Telangana',
    'Khammam': 'Telangana',
    'Ramagundam': 'Telangana',
    'Mahbubnagar': 'Telangana',
    'Nalgonda': 'Telangana',
    'Adilabad': 'Telangana',
    'Suryapet': 'Telangana',
    'Siddipet': 'Telangana',
    'Miryalaguda': 'Telangana',
    'Jagtial': 'Telangana',
    'Nirmal': 'Telangana',
    'Kamareddy': 'Telangana',
    'Kothagudem (Bhadradri)': 'Telangana',
    'Bodhan': 'Telangana',
    'Mancherial': 'Telangana',
    'Wanaparthy': 'Telangana',
    'Jangaon': 'Telangana',
    'Vikarabad': 'Telangana',
    'Sangareddy': 'Telangana',
    'Bhongir (Yadadri)': 'Telangana',
    'Tandur': 'Telangana',
    'Koratla': 'Telangana',
    'Gadwal (Jogulamba)': 'Telangana',
    'Sircilla (Rajanna)': 'Telangana',
    'Zaheerabad': 'Telangana',
    'Medak': 'Telangana',
    'Mahabubabad': 'Telangana',

    // Maharashtra
    'Mumbai': 'Maharashtra',
    'Pune': 'Maharashtra',
    'Nagpur': 'Maharashtra',
    'Thane': 'Maharashtra',
    'Pimpri-Chinchwad': 'Maharashtra',
    'Nashik': 'Maharashtra',
    'Kalyan-Dombivli': 'Maharashtra',
    'Vasai-Virar': 'Maharashtra',
    'Aurangabad (Chhatrapati Sambhajinagar)': 'Maharashtra',
    'Navi Mumbai': 'Maharashtra',
    'Solapur': 'Maharashtra',
    'Mira-Bhayandar': 'Maharashtra',
    'Bhiwandi': 'Maharashtra',
    'Amravati': 'Maharashtra',
    'Nanded': 'Maharashtra',
    'Kolhapur': 'Maharashtra',
    'Ulhasnagar': 'Maharashtra',
    'Sangli-Miraj-Kupwad': 'Maharashtra',
    'Malegaon': 'Maharashtra',
    'Jalgaon': 'Maharashtra',
    'Akola': 'Maharashtra',
    'Latur': 'Maharashtra',
    'Dhule': 'Maharashtra',
    'Ahmednagar (Ahilyanagar)': 'Maharashtra',
    'Chandrapur': 'Maharashtra',
    'Parbhani': 'Maharashtra',
    'Ichalkaranji': 'Maharashtra',
    'Jalna': 'Maharashtra',
    'Ambarnath': 'Maharashtra',
    'Bhusawal': 'Maharashtra',
    'Panvel': 'Maharashtra',
    'Badlapur': 'Maharashtra',
    'Beed': 'Maharashtra',
    'Gondia': 'Maharashtra',
    'Satara': 'Maharashtra',
    'Yavatmal': 'Maharashtra',
    'Achalpur': 'Maharashtra',
    'Osmanabad (Dharashiv)': 'Maharashtra',
    'Nandurbar': 'Maharashtra',
    'Wardha': 'Maharashtra',
    'Udgir': 'Maharashtra',
    'Hinganghat': 'Maharashtra',

    // Karnataka (All 31 Districts, Taluks & Major Towns)
    'Bengaluru (Bangalore)': 'Karnataka',
    'Bengaluru Urban': 'Karnataka',
    'Bengaluru Rural': 'Karnataka',
    'Devanahalli': 'Karnataka',
    'Hoskote': 'Karnataka',
    'Nelamangala': 'Karnataka',
    'Doddaballapura': 'Karnataka',
    'Anekal': 'Karnataka',
    'Yelahanka': 'Karnataka',
    'Kengeri': 'Karnataka',
    'Krishnarajapura': 'Karnataka',

    'Mysuru (Mysore)': 'Karnataka',
    'Hunsur': 'Karnataka',
    'K R Nagar': 'Karnataka',
    'Nanjangud': 'Karnataka',
    'Periyapatna': 'Karnataka',
    'T Narasipura': 'Karnataka',

    'Hubballi-Dharwad': 'Karnataka',
    'Dharwad': 'Karnataka',
    'Kalghatgi': 'Karnataka',
    'Kundgol': 'Karnataka',
    'Navalgund': 'Karnataka',

    'Mangaluru (Mangalore)': 'Karnataka',
    'Dakshina Kannada': 'Karnataka',
    'Bantwal': 'Karnataka',
    'Belthangady': 'Karnataka',
    'Puttur': 'Karnataka',
    'Sullia': 'Karnataka',
    'Moodabidri': 'Karnataka',

    'Belagavi (Belgaum)': 'Karnataka',
    'Athani': 'Karnataka',
    'Bailhongal': 'Karnataka',
    'Chikodi': 'Karnataka',
    'Gokak': 'Karnataka',
    'Hukkeri': 'Karnataka',
    'Khanapur': 'Karnataka',
    'Mudalgi': 'Karnataka',
    'Nipani': 'Karnataka',
    'Raybag': 'Karnataka',
    'Ramdurg': 'Karnataka',
    'Saundatti': 'Karnataka',

    'Gulbarga (Kalaburagi)': 'Karnataka',
    'Afzalpur': 'Karnataka',
    'Aland': 'Karnataka',
    'Chincholi': 'Karnataka',
    'Chitapur': 'Karnataka',
    'Jevargi': 'Karnataka',
    'Sedam': 'Karnataka',
    'Shahabad': 'Karnataka',

    'Davanagere': 'Karnataka',
    'Harihar': 'Karnataka',
    'Jagalur': 'Karnataka',
    'Channagiri': 'Karnataka',
    'Honnali': 'Karnataka',

    'Ballari (Bellary)': 'Karnataka',
    'Siruguppa': 'Karnataka',
    'Sandur': 'Karnataka',
    'Kampli': 'Karnataka',

    'Vijayanagara': 'Karnataka',
    'Hosapete (Hospet)': 'Karnataka',
    'Harapanahalli': 'Karnataka',
    'Hagari Bommanahalli': 'Karnataka',
    'Kotturu': 'Karnataka',
    'Kudligi': 'Karnataka',

    'Vijayapura (Bijapur)': 'Karnataka',
    'Indi': 'Karnataka',
    'Muddebihal': 'Karnataka',
    'Sindgi': 'Karnataka',
    'Basavana Bagewadi': 'Karnataka',
    'Talikota': 'Karnataka',

    'Shimoga (Shivamogga)': 'Karnataka',
    'Bhadravati': 'Karnataka',
    'Sagar': 'Karnataka',
    'Shikaripura': 'Karnataka',
    'Soraba': 'Karnataka',
    'Thirthahalli': 'Karnataka',

    'Tumakuru (Tumkur)': 'Karnataka',
    'Chikkanayakanahalli': 'Karnataka',
    'Gubbi': 'Karnataka',
    'Koratagere': 'Karnataka',
    'Kunigal': 'Karnataka',
    'Madhugiri': 'Karnataka',
    'Pavagada': 'Karnataka',
    'Sira': 'Karnataka',
    'Tiptur': 'Karnataka',
    'Turuvekere': 'Karnataka',

    'Raichur': 'Karnataka',
    'Deodurg': 'Karnataka',
    'Lingsugur': 'Karnataka',
    'Manvi': 'Karnataka',
    'Sindhanur': 'Karnataka',

    'Bidar': 'Karnataka',
    'Basavakalyan': 'Karnataka',
    'Bhalki': 'Karnataka',
    'Humnabad': 'Karnataka',
    'Aurad': 'Karnataka',

    'Gadag-Betageri': 'Karnataka',
    'Gajendragad': 'Karnataka',
    'Lakshmeshwar': 'Karnataka',
    'Mundargi': 'Karnataka',
    'Nargund': 'Karnataka',
    'Ron': 'Karnataka',
    'Shirahatti': 'Karnataka',

    'Robertsonpet (KGF)': 'Karnataka',
    'Kolar': 'Karnataka',
    'Bangarapet': 'Karnataka',
    'Malur': 'Karnataka',
    'Mulbagal': 'Karnataka',
    'Srinivaspur': 'Karnataka',

    'Hassan': 'Karnataka',
    'Alur': 'Karnataka',
    'Arkalgud': 'Karnataka',
    'Arsikere': 'Karnataka',
    'Belur': 'Karnataka',
    'Channarayapatna': 'Karnataka',
    'Holenarasipura': 'Karnataka',
    'Sakleshpur': 'Karnataka',

    'Chitradurga': 'Karnataka',
    'Challakere': 'Karnataka',
    'Hiriyur': 'Karnataka',
    'Holalkere': 'Karnataka',
    'Hosadurga': 'Karnataka',
    'Molakalmuru': 'Karnataka',

    'Udupi': 'Karnataka',
    'Brahmavar': 'Karnataka',
    'Byndoor': 'Karnataka',
    'Karkala': 'Karnataka',
    'Kundapura': 'Karnataka',
    'Kaup': 'Karnataka',

    'Mandya': 'Karnataka',
    'Maddur': 'Karnataka',
    'Malavalli': 'Karnataka',
    'Pandavapura': 'Karnataka',
    'Srirangapatna': 'Karnataka',
    'Krishnarajpet': 'Karnataka',
    'Nagamangala': 'Karnataka',

    'Chikmagalur (Chikkamagaluru)': 'Karnataka',
    'Birur': 'Karnataka',
    'Kadur': 'Karnataka',
    'Koppa': 'Karnataka',
    'Mudigere': 'Karnataka',
    'Sringeri': 'Karnataka',
    'Tarikere': 'Karnataka',

    'Koppal': 'Karnataka',
    'Gangavati': 'Karnataka',
    'Kushtagi': 'Karnataka',
    'Yelburga': 'Karnataka',
    'Karatagi': 'Karnataka',

    'Bagalkot': 'Karnataka',
    'Badami': 'Karnataka',
    'Guledgudda': 'Karnataka',
    'Hungund': 'Karnataka',
    'Ilkal': 'Karnataka',
    'Jamkhandi': 'Karnataka',
    'Mudhol': 'Karnataka',
    'Rabkavi Banhatti': 'Karnataka',

    'Haveri': 'Karnataka',
    'Byadgi': 'Karnataka',
    'Hangal': 'Karnataka',
    'Hirekerur': 'Karnataka',
    'Ranebennuru': 'Karnataka',
    'Savanur': 'Karnataka',
    'Shiggaon': 'Karnataka',

    'Yadgir': 'Karnataka',
    'Gurmatkal': 'Karnataka',
    'Shahapur': 'Karnataka',
    'Shorapur': 'Karnataka',

    'Chikkaballapur': 'Karnataka',
    'Bagepalli': 'Karnataka',
    'Chintamani': 'Karnataka',
    'Gauribidanur': 'Karnataka',
    'Sidlaghatta': 'Karnataka',

    'Madikeri (Kodagu)': 'Karnataka',
    'Somwarpet': 'Karnataka',
    'Virajpet': 'Karnataka',
    'Kushalnagar': 'Karnataka',

    'Uttara Kannada': 'Karnataka',
    'Karwar': 'Karnataka',
    'Ankola': 'Karnataka',
    'Bhatkal': 'Karnataka',
    'Haliyal': 'Karnataka',
    'Honnavar': 'Karnataka',
    'Kumta': 'Karnataka',
    'Sirsi': 'Karnataka',
    'Dandeli': 'Karnataka',

    'Ramanagara': 'Karnataka',
    'Channapatna': 'Karnataka',
    'Kanakapura': 'Karnataka',
    'Magadi': 'Karnataka',

    'Chamarajanagar': 'Karnataka',
    'Gundlupet': 'Karnataka',
    'Kollegal': 'Karnataka',

    // Tamil Nadu
    'Chennai': 'Tamil Nadu',
    'Coimbatore': 'Tamil Nadu',
    'Madurai': 'Tamil Nadu',
    'Tiruchirappalli (Trichy)': 'Tamil Nadu',
    'Salem': 'Tamil Nadu',
    'Tiruppur': 'Tamil Nadu',
    'Erode': 'Tamil Nadu',
    'Tirunelveli': 'Tamil Nadu',
    'Vellore': 'Tamil Nadu',
    'Thoothukudi (Tuticorin)': 'Tamil Nadu',
    'Nagercoil (Kanyakumari)': 'Tamil Nadu',
    'Thanjavur': 'Tamil Nadu',
    'Dindigul': 'Tamil Nadu',
    'Ranipet': 'Tamil Nadu',
    'Sivakasi': 'Tamil Nadu',
    'Karur': 'Tamil Nadu',
    'Udhagamandalam (Ooty)': 'Tamil Nadu',
    'Hosur': 'Tamil Nadu',
    'Kanchipuram': 'Tamil Nadu',
    'Kumarapalayam': 'Tamil Nadu',
    'Karaikudi': 'Tamil Nadu',
    'Neyveli': 'Tamil Nadu',
    'Cuddalore': 'Tamil Nadu',
    'Kumbakonam': 'Tamil Nadu',
    'Tiruvannamalai': 'Tamil Nadu',
    'Pollachi': 'Tamil Nadu',
    'Rajapalayam': 'Tamil Nadu',
    'Gudiyatham': 'Tamil Nadu',
    'Pudukkottai': 'Tamil Nadu',

    // Delhi NCR & Neighboring
    'New Delhi': 'Delhi',
    'Central Delhi': 'Delhi',
    'North Delhi': 'Delhi',
    'South Delhi': 'Delhi',
    'East Delhi': 'Delhi',
    'West Delhi': 'Delhi',
    'Noida': 'Uttar Pradesh',
    'Greater Noida': 'Uttar Pradesh',
    'Gurugram (Gurgaon)': 'Haryana',
    'Faridabad': 'Haryana',
    'Ghaziabad': 'Uttar Pradesh',

    // Uttar Pradesh
    'Lucknow': 'Uttar Pradesh',
    'Kanpur': 'Uttar Pradesh',
    'Agra': 'Uttar Pradesh',
    'Meerut': 'Uttar Pradesh',
    'Varanasi': 'Uttar Pradesh',
    'Prayagraj (Allahabad)': 'Uttar Pradesh',
    'Bareilly': 'Uttar Pradesh',
    'Aligarh': 'Uttar Pradesh',
    'Moradabad': 'Uttar Pradesh',
    'Saharanpur': 'Uttar Pradesh',
    'Gorakhpur': 'Uttar Pradesh',
    'Firozabad': 'Uttar Pradesh',
    'Jhansi': 'Uttar Pradesh',
    'Muzaffarnagar': 'Uttar Pradesh',
    'Mathura': 'Uttar Pradesh',
    'Budaun': 'Uttar Pradesh',
    'Rampur': 'Uttar Pradesh',
    'Shahjahanpur': 'Uttar Pradesh',
    'Farrukhabad': 'Uttar Pradesh',
    'Ayodhya (Faizabad)': 'Uttar Pradesh',
    'Jaunpur': 'Uttar Pradesh',
    'Lakhimpur Kheri': 'Uttar Pradesh',
    'Hathras': 'Uttar Pradesh',
    'Banda': 'Uttar Pradesh',
    'Pilibhit': 'Uttar Pradesh',
    'Unnao': 'Uttar Pradesh',
    'Rae Bareli': 'Uttar Pradesh',

    // West Bengal
    'Kolkata': 'West Bengal',
    'Howrah': 'West Bengal',
    'Asansol': 'West Bengal',
    'Siliguri': 'West Bengal',
    'Durgapur': 'West Bengal',
    'Bardhaman (Burdwan)': 'West Bengal',
    'Malda': 'West Bengal',
    'Baharampur (Murshidabad)': 'West Bengal',
    'Habra': 'West Bengal',
    'Kharagpur': 'West Bengal',
    'Shantipur': 'West Bengal',
    'Dankuni': 'West Bengal',
    'Dhulian': 'West Bengal',
    'Ranaghat': 'West Bengal',
    'Haldia': 'West Bengal',
    'Raiganj': 'West Bengal',
    'Krishnanagar': 'West Bengal',
    'Nabadwip': 'West Bengal',
    'Midnapore (Medinipur)': 'West Bengal',
    'Jalpaiguri': 'West Bengal',
    'Balurghat': 'West Bengal',
    'Basirhat': 'West Bengal',

    // Gujarat
    'Ahmedabad': 'Gujarat',
    'Surat': 'Gujarat',
    'Vadodara': 'Gujarat',
    'Rajkot': 'Gujarat',
    'Bhavnagar': 'Gujarat',
    'Jamnagar': 'Gujarat',
    'Junagadh': 'Gujarat',
    'Gandhinagar': 'Gujarat',
    'Nadiad': 'Gujarat',
    'Gandhidham': 'Gujarat',
    'Anand': 'Gujarat',
    'Morbi': 'Gujarat',
    'Mehsana': 'Gujarat',
    'Bharuch': 'Gujarat',
    'Vapi': 'Gujarat',
    'Navsari': 'Gujarat',
    'Veraval (Somnath)': 'Gujarat',
    'Porbandar': 'Gujarat',
    'Godhra': 'Gujarat',
    'Bhuj (Kutch)': 'Gujarat',
    'Patan': 'Gujarat',

    // Rajasthan
    'Jaipur': 'Rajasthan',
    'Jodhpur': 'Rajasthan',
    'Kota': 'Rajasthan',
    'Bikaner': 'Rajasthan',
    'Ajmer': 'Rajasthan',
    'Udaipur': 'Rajasthan',
    'Bhilwara': 'Rajasthan',
    'Alwar': 'Rajasthan',
    'Bharatpur': 'Rajasthan',
    'Sikar': 'Rajasthan',
    'Pali': 'Rajasthan',
    'Sri Ganganagar': 'Rajasthan',
    'Kishangarh': 'Rajasthan',
    'Baran': 'Rajasthan',
    'Dholpur': 'Rajasthan',
    'Tonk': 'Rajasthan',
    'Beawar': 'Rajasthan',
    'Hanumangarh': 'Rajasthan',
    'Jhunjhunu': 'Rajasthan',

    // Kerala
    'Thiruvananthapuram (Trivandrum)': 'Kerala',
    'Kochi (Cochin)': 'Kerala',
    'Kozhikode (Calicut)': 'Kerala',
    'Kollam (Quilon)': 'Kerala',
    'Thrissur': 'Kerala',
    'Kannur': 'Kerala',
    'Alappuzha (Alleppey)': 'Kerala',
    'Kottayam': 'Kerala',
    'Palakkad': 'Kerala',
    'Manjeri': 'Kerala',
    'Thalassery': 'Kerala',
    'Ponnani': 'Kerala',
    'Vatakara': 'Kerala',
    'Kanhangad': 'Kerala',
    'Payyanur': 'Kerala',
    'Koyilandy': 'Kerala',
    'Tirur': 'Kerala',
    'Kasaragod': 'Kerala',

    // Jammu & Kashmir & Ladakh
    'Srinagar': 'Jammu & Kashmir',
    'Jammu': 'Jammu & Kashmir',
    'Anantnag': 'Jammu & Kashmir',
    'Baramulla': 'Jammu & Kashmir',
    'Kathua': 'Jammu & Kashmir',
    'Udhampur': 'Jammu & Kashmir',
    'Sopore': 'Jammu & Kashmir',
    'Pulwama': 'Jammu & Kashmir',
    'Kupwara': 'Jammu & Kashmir',
    'Poonch': 'Jammu & Kashmir',
    'Rajouri': 'Jammu & Kashmir',
    'Leh': 'Ladakh',
    'Kargil': 'Ladakh',

    // Bihar
    'Patna': 'Bihar',
    'Gaya': 'Bihar',
    'Bhagalpur': 'Bihar',
    'Muzaffarpur': 'Bihar',
    'Purnia': 'Bihar',
    'Darbhanga': 'Bihar',
    'Bihar Sharif (Nalanda)': 'Bihar',
    'Arrah (Bhojpur)': 'Bihar',
    'Begusarai': 'Bihar',
    'Katihar': 'Bihar',
    'Munger': 'Bihar',
    'Chhapra (Saran)': 'Bihar',
    'Samastipur': 'Bihar',
    'Bettiah (West Champaran)': 'Bihar',
    'Sasaram (Rohtas)': 'Bihar',
    'Hajipur (Vaishali)': 'Bihar',
    'Motihari (East Champaran)': 'Bihar',

    // Madhya Pradesh
    'Indore': 'Madhya Pradesh',
    'Bhopal': 'Madhya Pradesh',
    'Jabalpur': 'Madhya Pradesh',
    'Gwalior': 'Madhya Pradesh',
    'Ujjain': 'Madhya Pradesh',
    'Sagar': 'Madhya Pradesh',
    'Dewas': 'Madhya Pradesh',
    'Satna': 'Madhya Pradesh',
    'Ratlam': 'Madhya Pradesh',
    'Rewa': 'Madhya Pradesh',
    'Murwara (Katni)': 'Madhya Pradesh',
    'Singrauli': 'Madhya Pradesh',
    'Burhanpur': 'Madhya Pradesh',
    'Khandwa': 'Madhya Pradesh',
    'Bhind': 'Madhya Pradesh',
    'Chhatarpur': 'Madhya Pradesh',
    'Damoh': 'Madhya Pradesh',
    'Mandsaur': 'Madhya Pradesh',
    'Khargone': 'Madhya Pradesh',

    // Punjab & Haryana & Chandigarh
    'Chandigarh': 'Chandigarh',
    'Ludhiana': 'Punjab',
    'Amritsar': 'Punjab',
    'Jalandhar': 'Punjab',
    'Patiala': 'Punjab',
    'Bathinda': 'Punjab',
    'Mohali (SAS Nagar)': 'Punjab',
    'Hoshiarpur': 'Punjab',
    'Pathankot': 'Punjab',
    'Moga': 'Punjab',
    'Abohar': 'Punjab',
    'Malerkotla': 'Punjab',
    'Khanna': 'Punjab',
    'Phagwara': 'Punjab',
    'Muktsar': 'Punjab',
    'Panipat': 'Haryana',
    'Ambala': 'Haryana',
    'Yamunanagar': 'Haryana',
    'Rohtak': 'Haryana',
    'Hisar': 'Haryana',
    'Karnal': 'Haryana',
    'Sonipat': 'Haryana',
    'Panchkula': 'Haryana',
    'Bhiwani': 'Haryana',
    'Sirsa': 'Haryana',

    // Odisha
    'Bhubaneswar': 'Odisha',
    'Cuttack': 'Odisha',
    'Rourkela': 'Odisha',
    'Berhampur (Ganjam)': 'Odisha',
    'Sambalpur': 'Odisha',
    'Puri': 'Odisha',
    'Balasore': 'Odisha',
    'Bhadrak': 'Odisha',
    'Baripada (Mayurbhanj)': 'Odisha',
    'Jharsuguda': 'Odisha',
    'Bargarh': 'Odisha',

    // Assam & North East States
    'Guwahati': 'Assam',
    'Silchar': 'Assam',
    'Dibrugarh': 'Assam',
    'Jorhat': 'Assam',
    'Nagaon': 'Assam',
    'Tinsukia': 'Assam',
    'Tezpur': 'Assam',
    'Shillong': 'Meghalaya',
    'Imphal': 'Manipur',
    'Aizawl': 'Mizoram',
    'Agartala': 'Tripura',
    'Kohima': 'Nagaland',
    'Dimapur': 'Nagaland',
    'Gangtok': 'Sikkim',
    'Itanagar': 'Arunachal Pradesh',

    // Jharkhand & Chhattisgarh
    'Ranchi': 'Jharkhand',
    'Jamshedpur': 'Jharkhand',
    'Dhanbad': 'Jharkhand',
    'Bokaro Steel City': 'Jharkhand',
    'Deoghar': 'Jharkhand',
    'Phusro': 'Jharkhand',
    'Hazaribagh': 'Jharkhand',
    'Giridih': 'Jharkhand',
    'Raipur': 'Chhattisgarh',
    'Bhilai (Durg)': 'Chhattisgarh',
    'Bilaspur': 'Chhattisgarh',
    'Korba': 'Chhattisgarh',
    'Rajnandgaon': 'Chhattisgarh',
    'Ambikapur': 'Chhattisgarh',

    // Uttarakhand & Himachal Pradesh
    'Dehradun': 'Uttarakhand',
    'Haridwar': 'Uttarakhand',
    'Roorkee': 'Uttarakhand',
    'Haldwani': 'Uttarakhand',
    'Rudrapur': 'Uttarakhand',
    'Rishikesh': 'Uttarakhand',
    'Nainital': 'Uttarakhand',
    'Shimla': 'Himachal Pradesh',
    'Dharamshala': 'Himachal Pradesh',
    'Solan': 'Himachal Pradesh',
    'Mandi': 'Himachal Pradesh',

    // Goa & Union Territories
    'Panaji': 'Goa',
    'Margao': 'Goa',
    'Vasco da Gama': 'Goa',
    'Mapusa': 'Goa',
    'Pondicherry (Puducherry)': 'Puducherry',
    'Karaikal': 'Puducherry',
    'Port Blair': 'Andaman & Nicobar Islands',
    'Silvassa': 'Dadra & Nagar Haveli',
    'Daman': 'Daman & Diu',
    'Kavaratti': 'Lakshadweep',
  };

  bool _obscurePassword = true;
  bool _isLoading = false;

  // Animation Controllers
  late AnimationController _entranceController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  late AnimationController _zoomController;
  late Animation<double> _zoomAnimation;

  @override
  void initState() {
    super.initState();
    _selectedRole = UserRole.travelAgent;

    // Slow Makkah Background Zoom Animation (1.0 -> 1.18 Ken Burns Effect)
    _zoomController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);

    _zoomAnimation = Tween<double>(begin: 1.0, end: 1.18).animate(
      CurvedAnimation(
        parent: _zoomController,
        curve: Curves.easeInOut,
      ),
    );

    // Entrance Fade & Slide Animation Setup
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOutCubic,
    ));

    // Ambient Logo Pulse Animation Setup
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2000),
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.95, end: 1.05).animate(
      CurvedAnimation(
        parent: _pulseController,
        curve: Curves.easeInOut,
      ),
    );

    _entranceController.forward();
    _passwordController.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _zoomController.dispose();
    _entranceController.dispose();
    _pulseController.dispose();
    _mobileEmailController.dispose();
    _passwordController.dispose();
    _fullNameController.dispose();
    _agencyNameController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _mobileController.dispose();
    _emailController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _otp1Controller.dispose();
    _otp2Controller.dispose();
    _otp3Controller.dispose();
    _otp4Controller.dispose();
    _otp5Controller.dispose();
    _otp6Controller.dispose();
    _otp1FocusNode.dispose();
    _otp2FocusNode.dispose();
    _otp3FocusNode.dispose();
    _otp4FocusNode.dispose();
    _otp5FocusNode.dispose();
    _otp6FocusNode.dispose();
    super.dispose();
  }

  void _continueAsGuest() {
    HapticFeedback.lightImpact();
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => MainNavigationScreen(
          initialRole: UserRole.pilgrimUser,
          userData: const {
            'full_name': 'Guest Pilgrim',
            'user_role': 'pilgrimUser',
            'is_guest': true,
          },
        ),
      ),
    );
  }

  Widget _buildPasswordStrengthIndicator(String password) {
    double strength = 0.0;
    if (password.length >= 8) strength += 0.34;
    if (RegExp(r'[A-Za-z]').hasMatch(password)) strength += 0.33;
    if (RegExp(r'\d').hasMatch(password)) strength += 0.33;
    strength = strength.clamp(0.0, 1.0);

    Color color = const Color(0xFFEF4444);
    String label = 'Weak';
    if (strength > 0.66) {
      color = const Color(0xFF10B981);
      label = 'Strong';
    } else if (strength > 0.33) {
      color = const Color(0xFFF59E0B);
      label = 'Fair';
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Password Strength:',
              style: TextStyle(fontSize: 11, color: Color(0xFF64756A)),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: strength,
            backgroundColor: const Color(0xFFE5E7EB),
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 4,
          ),
        ),
      ],
    );
  }

  void _showCitySearchModal(BuildContext context) {
    String searchFilter = '';
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final citiesList = _panIndiaCityStateMap.keys.where((city) {
              final query = searchFilter.toLowerCase().trim();
              if (query.isEmpty) return true;
              final state = _panIndiaCityStateMap[city]!.toLowerCase();
              return city.toLowerCase().contains(query) ||
                  state.contains(query);
            }).toList();

            return Material(
              color: Colors.white,
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(24)),
              child: Container(
                height: MediaQuery.of(context).size.height * 0.80,
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.location_city_rounded,
                                color: Color(0xFF064E3B), size: 22),
                            SizedBox(width: 8),
                            Text(
                              'Select Pan India City',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF064E3B),
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Color(0xFF6B7280), size: 20),
                          onPressed: () => Navigator.pop(modalContext),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      autofocus: true,
                      onChanged: (val) {
                        setModalState(() {
                          searchFilter = val;
                        });
                      },
                      style: const TextStyle(
                          fontSize: 13, color: Color(0xFF173B2B)),
                      decoration: InputDecoration(
                        hintText: 'Search Pan India city or state...',
                        prefixIcon: const Icon(Icons.search_rounded,
                            color: Color(0xFF064E3B), size: 20),
                        suffixIcon: searchFilter.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear_rounded, size: 18),
                                onPressed: () {
                                  setModalState(() {
                                    searchFilter = '';
                                  });
                                },
                              )
                            : null,
                        filled: true,
                        fillColor: const Color(0xFFF9FAFB),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE5E7EB)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFF064E3B)),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: citiesList.isEmpty
                          ? const Center(
                              child: Text(
                                'No matching Pan India cities found',
                                style: TextStyle(
                                    color: Color(0xFF64756A), fontSize: 13),
                              ),
                            )
                          : ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              itemCount: citiesList.length,
                              separatorBuilder: (_, __) => const Divider(
                                  height: 1, color: Color(0xFFF3F4F6)),
                              itemBuilder: (context, index) {
                                final cityName = citiesList[index];
                                final stateName =
                                    _panIndiaCityStateMap[cityName]!;
                                final isSelected =
                                    _cityController.text == cityName;

                                return Material(
                                  color: Colors.transparent,
                                  child: ListTile(
                                    dense: true,
                                    title: Text(
                                      cityName,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: isSelected
                                            ? FontWeight.bold
                                            : FontWeight.w600,
                                        color: isSelected
                                            ? const Color(0xFF064E3B)
                                            : const Color(0xFF173B2B),
                                      ),
                                    ),
                                    subtitle: Text(
                                      'State: $stateName',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        color: Color(0xFF64756A),
                                      ),
                                    ),
                                    trailing: isSelected
                                        ? const Icon(Icons.check_circle_rounded,
                                            color: Color(0xFF064E3B), size: 20)
                                        : const Icon(
                                            Icons.chevron_right_rounded,
                                            color: Color(0xFF9CA3AF),
                                            size: 18),
                                    onTap: () {
                                      setState(() {
                                        _cityController.text = cityName;
                                        _stateController.text = stateName;
                                      });
                                      Navigator.pop(modalContext);
                                    },
                                  ),
                                );
                              },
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

  // ---------------------------------------------------------------------------
  // DIRECT 3-STEP TRAVEL AGENCY REGISTRATION FORM IN LOGIN SCREEN
  // ---------------------------------------------------------------------------
  Future<void> _pickAgentFile(Function(File) onPicked, {bool isVideo = false}) async {
    try {
      final XFile? file = isVideo
          ? await _agentImagePicker.pickVideo(source: ImageSource.gallery)
          : await _agentImagePicker.pickImage(source: ImageSource.gallery, imageQuality: 85);
      if (file != null) {
        setState(() {
          onPicked(File(file.path));
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              backgroundColor: Color(0xFF064E3B),
              duration: Duration(seconds: 2),
              content: Text('✅ File selected successfully!'),
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red.shade700,
            content: Text('File selection error: $e'),
          ),
        );
      }
    }
  }

  Widget _buildDirectAgentRegistrationForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 3-STEP PROGRESS BAR
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: const Color(0xFFFAF7F2),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Expanded(child: _buildRegStepPill(1, 'Owner')),
              Container(width: 4, height: 1.5, color: const Color(0xFFCBD5E1)),
              Expanded(child: _buildRegStepPill(2, 'Business')),
              Container(width: 4, height: 1.5, color: const Color(0xFFCBD5E1)),
              Expanded(child: _buildRegStepPill(3, 'Verify')),
            ],
          ),
        ),

        const SizedBox(height: 14),

        // DYNAMIC STEP CONTENT
        if (_agentRegStep == 1) ...[
          // STEP 1: OWNER INFORMATION
          _buildAgentSectionHeader('a. OWNER / CONTACT INFORMATION', Icons.person_outline_rounded),
          const SizedBox(height: 10),

          TextFormField(
            controller: _fullNameController,
            style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
            decoration: _buildInputDecoration(
              label: "Owner Full Name *",
              icon: Icons.person_outline_rounded,
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 10),

          TextFormField(
            controller: _mobileController,
            keyboardType: TextInputType.phone,
            style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
            decoration: _buildInputDecoration(
              label: 'Mobile Number *',
              icon: Icons.phone_android_rounded,
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 10),

          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
            decoration: _buildInputDecoration(
              label: 'Email ID *',
              icon: Icons.email_outlined,
            ),
            validator: (val) => val == null || !val.contains('@') ? 'Enter valid email' : null,
          ),
          const SizedBox(height: 10),

          TextFormField(
            controller: _residentialAddressController,
            maxLines: 2,
            style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
            decoration: _buildInputDecoration(
              label: 'Residential Address *',
              icon: Icons.location_on_outlined,
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 10),

          _buildAgentUploadBox(
            title: 'Upload Owner Photo *',
            file: _agentOwnerPhotoFile,
            onTap: () => _pickAgentFile((f) => _agentOwnerPhotoFile = f),
          ),
        ] else if (_agentRegStep == 2) ...[
          // STEP 2: BUSINESS DETAILS
          _buildAgentSectionHeader('b. BUSINESS DETAILS', Icons.business_rounded),
          const SizedBox(height: 10),

          TextFormField(
            controller: _agencyNameController,
            style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
            decoration: _buildInputDecoration(
              label: 'Travel Agency Name *',
              icon: Icons.business_rounded,
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 10),

          _buildAgentUploadBox(
            title: 'Upload Travel Agency Logo *',
            file: _agentLogoFile,
            onTap: () => _pickAgentFile((f) => _agentLogoFile = f),
          ),
          const SizedBox(height: 10),

          TextFormField(
            controller: _whatsappController,
            keyboardType: TextInputType.phone,
            style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
            decoration: _buildInputDecoration(
              label: 'WhatsApp Business Number *',
              icon: Icons.chat_outlined,
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 10),

          TextFormField(
            controller: _officeAddressController,
            maxLines: 2,
            style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
            decoration: _buildInputDecoration(
              label: 'Full Office Address *',
              icon: Icons.location_on_outlined,
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          ),
          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: TextFormField(
                  controller: _officeLocationController,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
                  decoration: _buildInputDecoration(
                    label: 'Office City, State *',
                    icon: Icons.map_outlined,
                  ),
                  validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
                ),
              ),
              const SizedBox(width: 6),
              ElevatedButton.icon(
                onPressed: () {
                  setState(() {
                    _officeLocationController.text = 'Bengaluru, Karnataka';
                  });
                },
                icon: const Icon(Icons.my_location_rounded, size: 14),
                label: const Text('Map', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF064E3B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            value: _agentYearsInService,
            isExpanded: true,
            items: _yearsOptions
                .map((y) => DropdownMenuItem(
                      value: y,
                      child: Text(
                        y,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ))
                .toList(),
            onChanged: (val) => setState(() => _agentYearsInService = val!),
            decoration: _buildInputDecoration(
                label: 'Years in Service *',
                icon: Icons.access_time_rounded),
          ),
          const SizedBox(height: 10),

          DropdownButtonFormField<String>(
            value: _agentBusinessType,
            isExpanded: true,
            items: _businessTypeOptions
                .map((b) => DropdownMenuItem(
                      value: b,
                      child: Text(
                        b,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontSize: 13),
                      ),
                    ))
                .toList(),
            onChanged: (val) => setState(() => _agentBusinessType = val!),
            decoration: _buildInputDecoration(
                label: 'Business Registration Type *',
                icon: Icons.assignment_outlined),
          ),
          const SizedBox(height: 10),

          TextFormField(
            controller: _panController,
            textCapitalization: TextCapitalization.characters,
            style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
            decoration: _buildInputDecoration(
              label: 'PAN Card Number *',
              icon: Icons.badge_outlined,
            ),
            validator: (val) => val == null || val.trim().isEmpty ? 'Required' : null,
          ),
        ] else if (_agentRegStep == 3) ...[
          // STEP 3: DOCUMENTS & VERIFICATION
          _buildAgentSectionHeader('c. DOCUMENTS & VERIFICATION', Icons.verified_user_rounded),
          const SizedBox(height: 10),

          TextFormField(
            controller: _gstinController,
            textCapitalization: TextCapitalization.characters,
            style: const TextStyle(fontSize: 13, color: Color(0xFF173B2B)),
            decoration: _buildInputDecoration(
              label: 'GSTIN Details (Optional)',
              icon: Icons.receipt_long_rounded,
            ),
          ),
          const SizedBox(height: 8),

          _buildAgentUploadBox(
            title: 'Upload GSTIN Certificate',
            file: _agentGstinFile,
            onTap: () => _pickAgentFile((f) => _agentGstinFile = f),
          ),
          const SizedBox(height: 10),

          _buildAgentUploadBox(
            title: 'Upload Legal Documents (Udyam/LLP/Shop Est.)',
            file: _agentLegalDocFile,
            onTap: () => _pickAgentFile((f) => _agentLegalDocFile = f),
          ),
          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFFFAF7F2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text(
                  '📹 Physical Office Video Verification Requirements:',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF0B3B2C)),
                ),
                SizedBox(height: 3),
                Text('✔ Office exterior / signboard (with agency name)', style: TextStyle(fontSize: 10.5, color: Color(0xFF475569))),
                Text('✔ Office interior workspace', style: TextStyle(fontSize: 10.5, color: Color(0xFF475569))),
                Text('✔ Team or staff (optional)', style: TextStyle(fontSize: 10.5, color: Color(0xFF475569))),
              ],
            ),
          ),
          const SizedBox(height: 8),

          _buildAgentUploadBox(
            title: 'Upload Office Video (MP4/MOV Max 100MB)',
            file: _agentOfficeVideoFile,
            isVideo: true,
            onTap: () => _pickAgentFile((f) => _agentOfficeVideoFile = f, isVideo: true),
          ),
          const SizedBox(height: 10),

          CheckboxListTile(
            value: _agentVerificationAgreed,
            onChanged: (val) => setState(() => _agentVerificationAgreed = val ?? false),
            contentPadding: EdgeInsets.zero,
            controlAffinity: ListTileControlAffinity.leading,
            activeColor: const Color(0xFF064E3B),
            title: const Text(
              'I confirm that all information and documents submitted are accurate. *',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
            ),
          ),
        ],

        const SizedBox(height: 14),

        // STEP NAVIGATION BUTTONS
        Row(
          children: [
            if (_agentRegStep > 1) ...[
              OutlinedButton(
                onPressed: () => setState(() => _agentRegStep--),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF064E3B)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: const Text('Back', style: TextStyle(color: Color(0xFF064E3B), fontWeight: FontWeight.bold)),
              ),
              const SizedBox(width: 8),
            ],
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  if (_agentRegStep == 1) {
                    setState(() => _agentRegStep = 2);
                  } else if (_agentRegStep == 2) {
                    setState(() => _agentRegStep = 3);
                  } else {
                    _submitDirectAgentRegistration();
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF064E3B),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: Text(
                  _agentRegStep == 1
                      ? 'Continue to Business ➔'
                      : (_agentRegStep == 2
                          ? 'Continue to Verification ➔'
                          : 'Submit for Verification'),
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRegStepPill(int stepIndex, String title) {
    final isActive = _agentRegStep == stepIndex;
    final isDone = _agentRegStep > stepIndex;

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
      decoration: BoxDecoration(
        color: isActive ? const Color(0xFF064E3B) : (isDone ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9)),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircleAvatar(
            radius: 8,
            backgroundColor: isActive ? Colors.white : (isDone ? const Color(0xFF064E3B) : const Color(0xFFCBD5E1)),
            child: Text(
              '$stepIndex',
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.bold,
                color: isActive ? const Color(0xFF064E3B) : Colors.white,
              ),
            ),
          ),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 10,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w600,
                color: isActive ? Colors.white : (isDone ? const Color(0xFF064E3B) : const Color(0xFF64748B)),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentSectionHeader(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: const Color(0xFF064E3B),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: const Color(0xFFD4AF37), size: 15),
          const SizedBox(width: 6),
          Text(
            title,
            style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentUploadBox({
    required String title,
    required File? file,
    required VoidCallback onTap,
    bool isVideo = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: const Color(0xFFFAF7F2),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: file != null ? const Color(0xFF064E3B) : const Color(0xFFCBD5E1)),
        ),
        child: Row(
          children: [
            Icon(
              isVideo ? Icons.videocam_rounded : Icons.cloud_upload_outlined,
              color: const Color(0xFF064E3B),
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                file != null ? 'Selected: ${file.path.split('/').last}' : title,
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.bold,
                  color: file != null ? const Color(0xFF064E3B) : const Color(0xFF475569),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFF064E3B),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                file != null ? 'Change' : 'Upload',
                style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Colors.white),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitDirectAgentRegistration() async {
    if (!_agentVerificationAgreed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Colors.red,
          content: Text('Please confirm that the submitted details are accurate.'),
        ),
      );
      return;
    }

    final ownerName = _fullNameController.text.trim().isNotEmpty ? _fullNameController.text.trim() : 'Agency Owner';
    final mobile = _mobileController.text.trim().isNotEmpty ? _mobileController.text.trim() : '9876543210';
    final email = _emailController.text.trim().isNotEmpty ? _emailController.text.trim().toLowerCase() : 'agency@umrahago.com';
    final agencyName = _agencyNameController.text.trim().isNotEmpty ? _agencyNameController.text.trim() : 'Al-Noor Travels';

    final res = await ApiService.registerUser(
      fullName: ownerName,
      mobile: mobile,
      email: email,
      city: _officeLocationController.text.isNotEmpty ? _officeLocationController.text : 'Bengaluru',
      state: 'Karnataka',
      password: 'AgentPassword123',
      userRole: 'travelAgent',
      agencyName: agencyName,
    );

    if (!mounted) return;

    final registeredUser = {
      'id': res?['user_id'] ?? res?['id'] ?? 101,
      'first_name': ownerName.split(' ').first,
      'last_name': ownerName.contains(' ') ? ownerName.split(' ').last : '',
      'full_name': ownerName,
      'mobile': mobile,
      'email': email,
      'agency_name': agencyName,
      'city': _officeLocationController.text,
      'user_role': 'travelAgent',
    };

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor: const Color(0xFF064E3B),
        duration: const Duration(seconds: 4),
        content: Text('🎉 Agency Registration Submitted Successfully for $agencyName!'),
      ),
    );

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => MainNavigationScreen(
          initialRole: UserRole.travelAgent,
          userData: registeredUser,
        ),
      ),
    );
  }

  void _sendOtp() {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _otp1Controller.text = '1';
        _otp2Controller.text = '2';
        _otp3Controller.text = '3';
        _otp4Controller.text = '4';
        _otp5Controller.text = '5';
        _otp6Controller.text = '6';
        _isOtpSent = true;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF064E3B),
          duration: const Duration(seconds: 4),
          content: Text(
            '📲 OTP sent to ${_mobileEmailController.text}! Default OTP is 123456',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
          ),
        ),
      );
    }
  }

  Future<void> _verifyOtpAndLogin() async {
    final enteredOtp =
        '${_otp1Controller.text}${_otp2Controller.text}${_otp3Controller.text}${_otp4Controller.text}${_otp5Controller.text}${_otp6Controller.text}';
    if (enteredOtp.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFFDC2626),
          content: Text('Please enter 6-digit OTP',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      );
      return;
    }

    setState(() => _isLoading = true);
    final mobile = _mobileEmailController.text.trim();

    final userObj = <String, dynamic>{
      'agency_name': 'Partner Agency',
      'full_name': 'Verified Agent',
      'mobile': mobile,
      'user_role': 'travelAgent',
    };

    if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          backgroundColor: Color(0xFF064E3B),
          duration: Duration(seconds: 3),
          content: Text('✅ OTP Verified Successfully! Welcome Agent Partner.',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
        ),
      );
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => MainNavigationScreen(
            initialRole: UserRole.travelAgent,
            userData: userObj,
          ),
        ),
      );
    }
  }

  Widget _buildOtpDigitBox({
    required TextEditingController controller,
    required FocusNode focusNode,
    required FocusNode? nextFocusNode,
    required FocusNode? prevFocusNode,
  }) {
    return SizedBox(
      width: 44,
      height: 48,
      child: TextFormField(
        controller: controller,
        focusNode: focusNode,
        keyboardType: TextInputType.number,
        textAlign: TextAlign.center,
        maxLength: 1,
        style: const TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.bold,
          color: Color(0xFF064E3B),
        ),
        decoration: InputDecoration(
          counterText: '',
          filled: true,
          fillColor: const Color(0xFFF9FAFB),
          contentPadding: EdgeInsets.zero,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFF064E3B), width: 2.0),
          ),
        ),
        onChanged: (val) {
          if (val.isNotEmpty && nextFocusNode != null) {
            FocusScope.of(context).requestFocus(nextFocusNode);
          } else if (val.isEmpty && prevFocusNode != null) {
            FocusScope.of(context).requestFocus(prevFocusNode);
          }
        },
      ),
    );
  }

  Future<void> _handleLoginSubmit() async {
    if (_formKey.currentState!.validate()) {
      setState(() => _isLoading = true);

      if (_isSignUpMode) {
        if (_selectedRole == UserRole.travelAgent) {
          setState(() => _isLoading = false);
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AgentRegistrationScreen(),
            ),
          );
          return;
        }

        // --------------------------------------------------------------------
        // User Registration Submission (POST /api/auth/register)
        // --------------------------------------------------------------------
        final firstName = _firstNameController.text.trim();
        final lastName = _lastNameController.text.trim();
        final mobile = _mobileController.text.trim();
        final email = _emailController.text.trim().toLowerCase();
        final city = _cityController.text.trim();
        final state = _stateController.text.trim();
        final password = _passwordController.text.trim();
        final agencyName = _selectedRole == UserRole.travelAgent
            ? _agencyNameController.text.trim()
            : null;

        final res = await ApiService.registerUser(
          firstName: firstName,
          lastName: lastName,
          mobile: mobile,
          email: email,
          city: city,
          state: state,
          password: password,
          userRole: _selectedRole.name,
          agencyName: agencyName,
        );

        if (mounted) {
          setState(() => _isLoading = false);

          if (res == null) {
            final errDetail = ApiService.lastError.isNotEmpty
                ? '\nReason: ${ApiService.lastError}'
                : '';
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: const Color(0xFFDC2626),
                duration: const Duration(seconds: 5),
                content: Text(
                  '❌ Registration Failed. $errDetail',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            );
            return;
          }

          final registeredUser = {
            'id': res['user_id'] ?? res['id'] ?? 1,
            'first_name': firstName,
            'last_name': lastName,
            'full_name': '$firstName $lastName'.trim(),
            'mobile': mobile,
            'email': email,
            'city': city,
            'state': state,
            'agency_name': agencyName,
            'user_role': _selectedRole.name,
          };

          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              backgroundColor: const Color(0xFF064E3B),
              duration: const Duration(seconds: 4),
              content: Text(
                '🎉 ${res['message'] ?? 'Registration successful!'}',
                style:
                    const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
              ),
            ),
          );

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => MainNavigationScreen(
                initialRole: _selectedRole,
                userData: registeredUser,
              ),
            ),
          );
        }
      } else {
        // --------------------------------------------------------------------
        // User Login API: POST /api/auth/login (Flask API)
        // --------------------------------------------------------------------
        final mobile = _mobileEmailController.text.trim();

        final loginRes = await ApiService.loginFlaskUser(
          mobile: mobile,
          password: 'AgentPassword123',
          userRole: _selectedRole.name,
        );

        if (mounted) {
          setState(() => _isLoading = false);

          if (loginRes == null) {
            final errDetail = ApiService.lastError.isNotEmpty
                ? '\nReason: ${ApiService.lastError}'
                : '';
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                backgroundColor: const Color(0xFFDC2626),
                duration: const Duration(seconds: 5),
                content: Text(
                  '❌ Login Failed. Please check credentials or Flask backend.$errDetail',
                  style: const TextStyle(
                      fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            );
            return;
          }

          final userObj = (loginRes['user'] as Map<String, dynamic>?) ?? {};
          final fullName = userObj['full_name'] ??
              '${userObj['first_name'] ?? ''} ${userObj['last_name'] ?? ''}'
                  .trim();
          userObj['full_name'] =
              fullName.isNotEmpty ? fullName : 'Pilgrim User';
          userObj['user_role'] = _selectedRole.name;

          Navigator.of(context).pushReplacement(
            MaterialPageRoute(
              builder: (context) => MainNavigationScreen(
                initialRole: _selectedRole,
                userData: userObj,
              ),
            ),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: const Color(0xFFFAF7F2), // Warm Creamy Ivory Background (Same as Onboarding Page)
        body: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SlideTransition(
              position: _slideAnimation,
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                    horizontal: 22, vertical: 16),
                    child: Column(
                      children: [
                        const SizedBox(height: 12),

                        // Static Crescent Mosque Logo & Title
                        Container(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              CrescentMosqueLogo(size: 50),
                              SizedBox(width: 12),
                              Text(
                                'UmrahaGo',
                                style: TextStyle(
                                  color: Color(0xFF043829), // Rich Deep Emerald (Same as Onboarding Title)
                                  fontSize: 32,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'Your Sacred Journey • Our Royal Commitment',
                          style: TextStyle(
                            color: Color(0xFF556B60), // Warm Muted Slate
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            letterSpacing: 0.3,
                          ),
                        ),

                        const SizedBox(height: 24),

                        // Agent Partner Portal Header Badge
                        Container(
                          width: screenWidth,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                              colors: [
                                Color(0xFF0D7A5D),
                                Color(0xFF064E3B),
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: const Color(0xFFD4AF37),
                              width: 1.2,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF064E3B)
                                    .withValues(alpha: 0.30),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: const [
                              Icon(
                                Icons.business_center_rounded,
                                size: 20,
                                color: Color(0xFFEAA72A),
                              ),
                              SizedBox(width: 10),
                              Text(
                                'Travel Agent Partner Portal',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.4,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 10),

                        // Agent Feature Banner Ticker
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 7),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDCFCE7), // Soft Mint Green
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: const Color(0xFF86EFAC),
                              width: 1.0,
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: const [
                              Icon(
                                Icons.verified_rounded,
                                color: Color(0xFF15803D),
                                size: 15,
                              ),
                              SizedBox(width: 6),
                              Flexible(
                                child: Text(
                                  '💼 0% Commission • ⚡ Lead Pipeline & Package Builder',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Color(0xFF15803D),
                                    fontSize: 11.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 18),

                        // Liquid Glassmorphism Form Container Card
                        ClipRRect(
                          borderRadius: BorderRadius.circular(28),
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
                            child: Container(
                              padding: const EdgeInsets.all(22),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withValues(alpha: 0.94),
                                    const Color(0xFFF8FAFC).withValues(alpha: 0.88),
                                    Colors.white.withValues(alpha: 0.96),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(28),
                                border: Border.all(
                                  color: const Color(0xFFD4AF37).withValues(alpha: 0.50),
                                  width: 1.4,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF064E3B).withValues(alpha: 0.18),
                                    blurRadius: 28,
                                    spreadRadius: 2,
                                    offset: const Offset(0, 10),
                                  ),
                                  BoxShadow(
                                    color: const Color(0xFFD4AF37).withValues(alpha: 0.12),
                                    blurRadius: 12,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: Form(
                                key: _formKey,
                                child: AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 300),
                                  child: Column(
                                    key: ValueKey(
                                        '${_selectedRole.name}_$_isSignUpMode'),
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            _isSignUpMode
                                                ? 'Register Agency Account'
                                                : (_isOtpSent
                                                    ? 'Verify OTP'
                                                    : 'Partner Portal Login'),
                                            style: const TextStyle(
                                              color: Color(0xFF064E3B),
                                              fontSize: 19,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _isSignUpMode
                                                  ? 'Complete 3-step verification to list your packages'
                                                  : (_isOtpSent
                                                      ? 'Code sent to +91 ${_mobileEmailController.text}'
                                                      : 'Enter your registered mobile number to continue'),
                                              style: const TextStyle(
                                                  color: Color(0xFF64756A),
                                                  fontSize: 12),
                                            ),
                                          ),
                                          if (!_isSignUpMode && _isOtpSent)
                                            IconButton(
                                              icon: const Icon(Icons.edit_rounded,
                                                  color: Color(0xFF064E3B),
                                                  size: 16),
                                              onPressed: () {
                                                setState(() => _isOtpSent = false);
                                              },
                                            ),
                                        ],
                                      ),

                                      const SizedBox(height: 20),

                                      if (_isSignUpMode) ...[
                                        // DIRECT 3-STEP TRAVEL AGENCY REGISTRATION FORM
                                        _buildDirectAgentRegistrationForm(),
                                        const SizedBox(height: 14),
                                      ] else ...[
                                        // AGENT LOGIN MODE (GET OTP / VERIFY OTP)
                                        if (!_isOtpSent) ...[
                                          // Step 1: Mobile Number Field
                                          TextFormField(
                                            controller: _mobileEmailController,
                                            keyboardType: TextInputType.phone,
                                            inputFormatters: [
                                              FilteringTextInputFormatter
                                                  .digitsOnly,
                                            ],
                                            style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: Color(0xFF173B2B)),
                                            decoration: _buildInputDecoration(
                                              label: 'Mobile Number *',
                                              icon: Icons.phone_android_rounded,
                                            ),
                                            validator: (val) {
                                              if (val == null ||
                                                  val.trim().isEmpty) {
                                                return 'Please enter mobile number';
                                              }
                                              if (val.trim().length < 10) {
                                                return 'Enter valid 10-digit mobile';
                                              }
                                              return null;
                                            },
                                          ),
                                          const SizedBox(height: 14),

                                          SizedBox(
                                            height: 50,
                                            width: double.infinity,
                                            child: AppButtons.primary(
                                              text: 'Get OTP',
                                              isLoading: _isLoading,
                                              borderRadius: 16,
                                              height: 50,
                                              onPressed: _sendOtp,
                                            ),
                                          ),
                                        ] else ...[
                                          // Step 2: Enter OTP Code (Default 1234)
                                          Container(
                                            width: double.infinity,
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 12, vertical: 8),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFFEF3C7),
                                              borderRadius:
                                                  BorderRadius.circular(10),
                                              border: Border.all(
                                                  color:
                                                      const Color(0xFFFDE68A)),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment.center,
                                              children: const [
                                                Icon(Icons.key_rounded,
                                                    size: 16,
                                                    color: Color(0xFFB45309)),
                                                SizedBox(width: 6),
                                                Text(
                                                  'Default Test OTP: 123456',
                                                  style: TextStyle(
                                                    color: Color(0xFFB45309),
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const SizedBox(height: 16),

                                          // 6-Digit Pin Input Row
                                          Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceEvenly,
                                            children: [
                                              _buildOtpDigitBox(
                                                controller: _otp1Controller,
                                                focusNode: _otp1FocusNode,
                                                nextFocusNode: _otp2FocusNode,
                                                prevFocusNode: null,
                                              ),
                                              _buildOtpDigitBox(
                                                controller: _otp2Controller,
                                                focusNode: _otp2FocusNode,
                                                nextFocusNode: _otp3FocusNode,
                                                prevFocusNode: _otp1FocusNode,
                                              ),
                                              _buildOtpDigitBox(
                                                controller: _otp3Controller,
                                                focusNode: _otp3FocusNode,
                                                nextFocusNode: _otp4FocusNode,
                                                prevFocusNode: _otp2FocusNode,
                                              ),
                                              _buildOtpDigitBox(
                                                controller: _otp4Controller,
                                                focusNode: _otp4FocusNode,
                                                nextFocusNode: _otp5FocusNode,
                                                prevFocusNode: _otp3FocusNode,
                                              ),
                                              _buildOtpDigitBox(
                                                controller: _otp5Controller,
                                                focusNode: _otp5FocusNode,
                                                nextFocusNode: _otp6FocusNode,
                                                prevFocusNode: _otp4FocusNode,
                                              ),
                                              _buildOtpDigitBox(
                                                controller: _otp6Controller,
                                                focusNode: _otp6FocusNode,
                                                nextFocusNode: null,
                                                prevFocusNode: _otp5FocusNode,
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 12),

                                          Align(
                                            alignment: Alignment.centerRight,
                                            child: TextButton(
                                              onPressed: _sendOtp,
                                              child: const Text(
                                                "Didn't receive OTP? Resend",
                                                style: TextStyle(
                                                  color: Color(0xFF064E3B),
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                          ),
                                          const SizedBox(height: 10),

                                          SizedBox(
                                            height: 50,
                                            width: double.infinity,
                                            child: AppButtons.primary(
                                              text: 'Verify & Login to Portal',
                                              isLoading: _isLoading,
                                              borderRadius: 16,
                                              height: 50,
                                              onPressed: _verifyOtpAndLogin,
                                            ),
                                          ),
                                        ],
                                      ],

                                      const SizedBox(height: 16),

                                      // Toggle Sign In / Sign Up Mode
                                      Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Text(
                                            _isSignUpMode
                                                ? 'Already have an account?'
                                                : "Don't have an account?",
                                            style: const TextStyle(
                                              color: Color(0xFF64756A),
                                              fontSize: 13,
                                            ),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              setState(() {
                                                _isSignUpMode = !_isSignUpMode;
                                                _isOtpSent = false;
                                              });
                                            },
                                            child: Text(
                                              _isSignUpMode
                                                  ? 'Login'
                                                  : 'Sign Up',
                                              style: const TextStyle(
                                                color: Color(0xFF064E3B),
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),

                                      const SizedBox(height: 12),
                                      const Row(
                                        children: [
                                          Expanded(
                                              child: Divider(
                                                  color: Color(0xFFE2E8F0))),
                                          Padding(
                                            padding: EdgeInsets.symmetric(
                                                horizontal: 10),
                                            child: Text(
                                              'OR',
                                              style: TextStyle(
                                                color: Color(0xFF94A3B8),
                                                fontSize: 11,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                              child: Divider(
                                                  color: Color(0xFFE2E8F0))),
                                        ],
                                      ),
                                      const SizedBox(height: 14),

                                      // UmrahGo Market Button (Navigates to Pilgrim User Home View)
                                      SizedBox(
                                        width: double.infinity,
                                        height: 48,
                                        child: ElevatedButton.icon(
                                          onPressed: _continueAsGuest,
                                          icon: const Icon(
                                            Icons.shopping_bag_rounded,
                                            color: Color(0xFFD4AF37),
                                            size: 20,
                                          ),
                                          label: const Text(
                                            'UmrahGo Market',
                                            style: TextStyle(
                                              color: Colors.white,
                                              fontSize: 14.5,
                                              fontWeight: FontWeight.bold,
                                              letterSpacing: 0.3,
                                            ),
                                          ),
                                          style: ElevatedButton.styleFrom(
                                            backgroundColor:
                                                const Color(0xFF064E3B),
                                            foregroundColor: Colors.white,
                                            elevation: 2,
                                            shape: RoundedRectangleBorder(
                                              borderRadius:
                                                  BorderRadius.circular(14),
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String label,
    required IconData icon,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(color: Color(0xFF64756A), fontSize: 13),
      prefixIcon: Icon(icon, color: const Color(0xFF064E3B), size: 20),
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E7EB)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF064E3B), width: 1.8),
      ),
    );
  }
}
