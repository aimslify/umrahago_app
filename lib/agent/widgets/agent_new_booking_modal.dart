import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Helper function to show the Agent New Referral Booking Modal Bottom Sheet
void showAgentNewBookingModal(BuildContext context) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (modalContext) => const AgentNewBookingModalContent(),
  );
}

class AgentNewBookingModalContent extends StatefulWidget {
  const AgentNewBookingModalContent({super.key});

  @override
  State<AgentNewBookingModalContent> createState() =>
      _AgentNewBookingModalContentState();
}

class _AgentNewBookingModalContentState
    extends State<AgentNewBookingModalContent> {
  final _formKey = GlobalKey<FormState>();
  final pilgrimNameController = TextEditingController();
  final mobileController = TextEditingController();
  final stateController = TextEditingController(text: 'Select City first');

  String selectedCity = 'Select City';
  String selectedPackage = 'Economy Super Saver (₹44,999)';

  final packagesList = const [
    'Economy Super Saver (₹44,999)',
    'Standard Umrah Package (₹54,500)',
    'Deluxe Umrah Package (₹1,59,999)',
    'Baghdad Ziyarat Package (₹64,999)',
    'Ramadan Special Package (₹89,999)',
  ];

  // Exhaustive Pan India Location Map (Cities, Districts, Taluks & Towns across all 28 States & 8 Union Territories)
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

    // Karnataka (All Districts, Taluks & Major Towns)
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
    'New Delhi': 'Delhi NCR',
    'Central Delhi': 'Delhi NCR',
    'North Delhi': 'Delhi NCR',
    'South Delhi': 'Delhi NCR',
    'East Delhi': 'Delhi NCR',
    'West Delhi': 'Delhi NCR',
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

  @override
  void initState() {
    super.initState();
    // Default to Select City
    _updateStateFromCity(selectedCity);
  }

  void _updateStateFromCity(String city) {
    if (city == 'Select City' || city.isEmpty) {
      setState(() {
        selectedCity = 'Select City';
        stateController.text = 'Select City first';
      });
      return;
    }
    final state = _panIndiaCityStateMap[city] ?? 'India';
    setState(() {
      selectedCity = city;
      stateController.text = state;
    });
  }

  void _showCitySearchModal() {
    final searchController = TextEditingController();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (modalContext) {
        return StatefulBuilder(
          builder: (modalContext, setModalState) {
            final query = searchController.text.trim().toLowerCase();
            final filteredCities = _panIndiaCityStateMap.keys.where((city) {
              final state = _panIndiaCityStateMap[city]!.toLowerCase();
              return city.toLowerCase().contains(query) ||
                  state.contains(query);
            }).toList();

            return Container(
              height: MediaQuery.of(context).size.height * 0.75,
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              ),
              child: Column(
                children: [
                  // Top bar
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 18, vertical: 14),
                    decoration: const BoxDecoration(
                      color: Color(0xFF064E3B),
                      borderRadius:
                          BorderRadius.vertical(top: Radius.circular(24)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Select Pilgrim City / Town',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded,
                              color: Colors.white, size: 20),
                          onPressed: () => Navigator.pop(modalContext),
                        ),
                      ],
                    ),
                  ),

                  // Search Field
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: TextField(
                      controller: searchController,
                      onChanged: (_) => setModalState(() {}),
                      decoration: InputDecoration(
                        hintText:
                            'Search city, town or state (e.g. Mumbai, Karnataka)',
                        prefixIcon: const Icon(Icons.search_rounded,
                            color: Color(0xFF064E3B)),
                        filled: true,
                        fillColor: const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14, vertical: 10),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide:
                              const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                      ),
                    ),
                  ),

                  // City List
                  Expanded(
                    child: ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      itemCount: filteredCities.length,
                      separatorBuilder: (_, __) =>
                          const Divider(height: 1, color: Color(0xFFF1F5F9)),
                      itemBuilder: (ctx, index) {
                        final city = filteredCities[index];
                        final state = _panIndiaCityStateMap[city]!;
                        final isSelected = city == selectedCity;

                        return ListTile(
                          title: Text(
                            city,
                            style: TextStyle(
                              fontWeight: isSelected
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                              color: isSelected
                                  ? const Color(0xFF064E3B)
                                  : const Color(0xFF1E293B),
                            ),
                          ),
                          subtitle: Text(
                            state,
                            style: const TextStyle(
                                fontSize: 11, color: Color(0xFF64756A)),
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle_rounded,
                                  color: Color(0xFF064E3B))
                              : null,
                          onTap: () {
                            _updateStateFromCity(city);
                            Navigator.pop(modalContext);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    pilgrimNameController.dispose();
    mobileController.dispose();
    stateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isCityUnselected = selectedCity == 'Select City' || selectedCity.isEmpty;

    return Container(
      height: MediaQuery.of(context).size.height * 0.82,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Modal Top Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF064E3B), Color(0xFF047857)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: const [
                    Icon(Icons.confirmation_number_rounded,
                        color: Color(0xFFD4AF37), size: 22),
                    SizedBox(width: 10),
                    Text(
                      'New Referral Booking',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: Colors.white, size: 20),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Form Fields Body
          Expanded(
            child: Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Subtitle Note
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFECFDF5),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFA7F3D0)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.info_outline_rounded,
                              color: Color(0xFF064E3B), size: 18),
                          SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              'Submit pilgrim details to create a referral booking.',
                              style: TextStyle(
                                color: Color(0xFF064E3B),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // 1. Pilgrim Full Name
                    _buildModalFieldLabel('1. Pilgrim Full Name *'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: pilgrimNameController,
                      textCapitalization: TextCapitalization.words,
                      style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF173B2B)),
                      decoration: _buildModalInputDecoration(
                        hint: 'Enter pilgrim full name (e.g. Mohammed Farooq)',
                        icon: Icons.person_rounded,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter pilgrim full name';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // 2. Mobile Number
                    _buildModalFieldLabel('2. Mobile Number *'),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: mobileController,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF173B2B)),
                      decoration: _buildModalInputDecoration(
                        hint: 'Enter 10-digit mobile number (e.g. 9876543210)',
                        icon: Icons.phone_android_rounded,
                      ),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Please enter mobile number';
                        }
                        if (val.trim().length < 10) {
                          return 'Enter valid 10-digit mobile';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 16),

                    // 3 & 4. City (Search Bar) & State (Read Only)
                    Row(
                      children: [
                        // City Search Selector
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildModalFieldLabel('3. City (Search Bar) *'),
                              const SizedBox(height: 6),
                              InkWell(
                                onTap: _showCitySearchModal,
                                borderRadius: BorderRadius.circular(12),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 12, vertical: 12),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF9FAFB),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isCityUnselected
                                          ? const Color(0xFFCBD5E1)
                                          : const Color(0xFF064E3B),
                                      width: isCityUnselected ? 1.0 : 1.4,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.search_rounded,
                                        color: isCityUnselected
                                            ? const Color(0xFF94A3B8)
                                            : const Color(0xFF064E3B),
                                        size: 18,
                                      ),
                                      const SizedBox(width: 8),
                                      Expanded(
                                        child: Text(
                                          selectedCity,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: isCityUnselected
                                                ? FontWeight.normal
                                                : FontWeight.bold,
                                            color: isCityUnselected
                                                ? const Color(0xFF94A3B8)
                                                : const Color(0xFF173B2B),
                                          ),
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      const Icon(Icons.arrow_drop_down_rounded,
                                          color: Color(0xFF064E3B), size: 22),
                                    ],
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 12),

                        // State (Read Only)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildModalFieldLabel('4. State (Read Only)'),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: stateController,
                                enabled: false,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                  color: isCityUnselected
                                      ? const Color(0xFF94A3B8)
                                      : const Color(0xFF064E3B),
                                ),
                                decoration: InputDecoration(
                                  filled: true,
                                  fillColor: isCityUnselected
                                      ? const Color(0xFFF8FAFC)
                                      : const Color(0xFFECFDF5),
                                  prefixIcon: Icon(
                                    Icons.lock_rounded,
                                    color: isCityUnselected
                                        ? const Color(0xFF94A3B8)
                                        : const Color(0xFF059669),
                                    size: 16,
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                      horizontal: 10, vertical: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: const BorderSide(
                                        color: Color(0xFFE2E8F0)),
                                  ),
                                  disabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                      color: isCityUnselected
                                          ? const Color(0xFFE2E8F0)
                                          : const Color(0xFFA7F3D0),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    // 5. Package Drop Down
                    _buildModalFieldLabel('5. Package Dropdown *'),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      initialValue: selectedPackage,
                      isExpanded: true,
                      style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF064E3B)),
                      items: packagesList.map((p) {
                        return DropdownMenuItem(value: p, child: Text(p));
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => selectedPackage = val);
                        }
                      },
                      decoration: _buildModalInputDecoration(
                        hint: 'Select Package',
                        icon: Icons.card_travel_rounded,
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Submit Referral Booking Button
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            if (isCityUnselected) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  backgroundColor: Color(0xFFDC2626),
                                  content: Text(
                                    'Please select a city from the list',
                                    style:
                                        TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                ),
                              );
                              return;
                            }
                            final name = pilgrimNameController.text.trim();
                            final state = stateController.text.trim();

                            Navigator.pop(context);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                backgroundColor: const Color(0xFF064E3B),
                                duration: const Duration(seconds: 4),
                                content: Text(
                                  '🎉 New Referral Booking Created for $name ($selectedCity, $state)!',
                                  style: const TextStyle(
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            );
                          }
                        },
                        icon: const Icon(Icons.check_circle_rounded,
                            color: Color(0xFFD4AF37), size: 20),
                        label: const Text(
                          'Submit Referral Booking',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF064E3B),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          elevation: 2,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModalFieldLabel(String label) {
    return Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.bold,
        color: Color(0xFF173B2B),
      ),
    );
  }

  InputDecoration _buildModalInputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 12),
      prefixIcon: Icon(icon, color: const Color(0xFF064E3B), size: 18),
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
        borderSide: const BorderSide(color: Color(0xFF064E3B)),
      ),
    );
  }
}
