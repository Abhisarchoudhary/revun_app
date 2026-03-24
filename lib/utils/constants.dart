import 'dart:math';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart' as intl;
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_enums.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

final String googleApiKey = 'AIzaSyCHl2q8AVSHkjv9RfHbzUKxyK4UP8mAv_4';

String? token;

LoginOpeningPage loginOpeningPage = LoginOpeningPage.normal;

bool isGovernmentIdTileTapped = false;
bool isGetPreApprovedTileTapped = false;

bool isUserFaceVerified = false;

// Flag to toggle API calls during the Add Property flow
bool isApiIntegrationDone = false;

enum ApiResponseState { loading, success, error, noData }

enum PropertyScheduleStatus { pending, confirmed, cancelled, completed }

enum RoomDetailsType {
  bedroom_1,
  bedroom_2,
  bathroom_1,
  bathroom_2,
  living_room,
  kitchen,
}

String? staticPropertyID;
// extension SpacingExtension on num {
//
//   ///[SizedBox] with height set to the value
//   Widget get verticalSpace => SizedBox(height: toDouble());
//
//   ///[SizedBox] with width set to the value
//   Widget get horizontalSpace => SizedBox(width: toDouble());
// }

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) {
      return this;
    }
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }
}

final featureTypeMap = {
  // --- Grocery Stores ---
  "supermarket": "poi.business",
  "grocery_or_supermarket": "poi.business",
  "convenience_store": "poi.business",
  "store": "poi.business",

  // --- Education & Schools ---
  "school": "poi.school",
  "secondary_school": "poi.school",
  "university": "poi.university",
  "establishment": "poi.business",

  // --- Restaurant & Cafes ---
  "restaurant": "poi.restaurant",
  "cafe": "poi.cafe",
  "meal_takeaway": "poi.restaurant",
  "meal_delivery": "poi.restaurant",
  "bakery": "poi.business",

  // --- Healthcare ---
  "hospital": "poi.medical",
  "doctor": "poi.medical",
  "pharmacy": "poi.medical",
  "dentist": "poi.medical",
  "health": "poi.medical",

  // --- Fitness ---
  "gym": "poi.sports_complex",
  "spa": "poi.business",
  "stadium": "poi.sports_complex",
  "physiotherapist": "poi.medical",

  // --- Businesses ---
  "finance": "poi.business",
  "business": "poi.business",
  "insurance_agency": "poi.business",
  "accounting": "poi.business",

  // --- Shopping ---
  "shopping_mall": "poi.shopping",
  "clothing_store": "poi.shopping",
  "department_store": "poi.shopping",
  "jewelry_store": "poi.shopping",
  "shoe_store": "poi.shopping",

  // --- Travel ---
  "travel_agency": "poi.business",
  "airport": "transit.station.airport",
  "train_station": "transit.station.rail",
  "bus_station": "transit.station.bus",
  "taxi_stand": "transit.station.bus",

  // --- Services ---
  "car_repair": "poi.business",
  "laundry": "poi.business",
  "locksmith": "poi.business",
  "plumber": "poi.business",
  "electrician": "poi.business",
  "beauty_salon": "poi.business",
};

List localInfoList = [
  // {
  //   "title": "All",
  //   "image": ImagePath.allIcon,
  //   "selectedImage": ImagePath.mapAllPinImage,
  //   "searchText": "",
  //   "keyWords": "",
  //   "mapPinIcon": ImagePath.mapAllPinImage,
  // },
  //   {
  //     "title": "Bus Stops",
  //     "image": ImagePath.busStopsIcon,
  //     "selectedImage": ImagePath.selectedGroceryStoresPinImage,
  //     "searchText": "bus_station|transit_station|public_transport_stop",
  //     "keyWords": "bus stop|bus terminal|public transport|transit|bus stand|intercity bus|local bus station|subway|metro|underground|train|rapid transit|tube|railway|commuter rail",
  //     "mapPinIcon": ImagePath.mapFitnessPinImage
  //   },
  //   {
  //     "title": "Subway Stations",
  //     "image": ImagePath.busStopsIcon,
  //     "selectedImage": ImagePath.selectedGroceryStoresPinImage,
  //     "searchText": "subway_station|train_station|transit_station|metro_station",
  //     "keyWords": "subway|metro|underground|train|rapid transit|tube|railway|commuter rail",
  //     "mapPinIcon": ImagePath.mapFitnessPinImage
  //   },
  {
    "title": "Transit",
    "image": ImagePath.busStopsIcon,
    "selectedImage": ImagePath.selectedGroceryStoresPinImage,
    // "searchText": "subway_station|train_station|transit_station|metro_station|bus_station|transit_station|public_transport_stop",
    "searchText":
        "subway_station|transit_terminal|ttc|bus_stop|streetcar_stop|ttc_bus|ttc_streetcar|subway_station|go_station|up_express|train_station|bus_station|transit_station|light_rail_station|streetcar_station|commuter_rail_station|bus_stop|public_transport_stop",
    "keyWords":
        "bus stop|bus terminal|public transport|transit|bus stand|intercity bus|local bus station|subway|metro|underground|train|rapid transit|tube|railway|commuter rail|subway|metro|underground|train|rapid transit|tube|railway|commuter rail",
    "mapPinIcon": ImagePath.transitPinImage,
  },
  {
    "title": "Schools & Education",
    "image": ImagePath.educationIcon,
    "selectedImage": ImagePath.mapAllPinImage,
    "searchText": "school|secondary_school|university|library|academy",
    "keyWords":
        "primary school|elementary school|high school|college|university|campus|education|language school|driving school|training center",
    "mapPinIcon": ImagePath.mapEducationPinImage,
  },
  {
    "title": "Grocery Stores & Shopping",
    "image": ImagePath.groceryStoresIcon,
    "selectedImage": ImagePath.selectedGroceryStoresPinImage,
    "searchText":
        "supermarket|grocery_or_supermarket|convenience_store|shopping_mall|store|department_store",
    "keyWords":
        "grocery|supermarket|hypermarket|organic market|convenience store|fresh produce|local market|24/7 store|indian grocery|asian market|ethnic food store|mall|shopping center",
    "mapPinIcon": ImagePath.mapGroceryStoresPinImage,
  },
  {
    "title": "Restaurants",
    "image": ImagePath.restaurantIcon,
    "selectedImage": ImagePath.mapAllPinImage,
    "searchText": "restaurant|meal_delivery|meal_takeaway|food_court",
    "keyWords":
        "restaurant|fine dining|casual dining|vegetarian|non-veg|indian food|italian food|chinese restaurant|thai food|fast food|delivery|takeaway|grill|steakhouse|pizzeria|buffet",
    "mapPinIcon": ImagePath.mapRestaurantPinImage,
  },
  {
    "title": "Cafes",
    "image": ImagePath.cafesIcon,
    "selectedImage": ImagePath.mapAllPinImage,
    "searchText": "cafe|coffee_shop|tea_house|bakery|dessert_shop",
    "keyWords":
        "coffee|espresso bar|tea|cafe|desserts|pastry shop|donut shop|coffee roastery|breakfast|brunch|snack bar",
    "mapPinIcon": ImagePath.mapRestaurantPinImage,
  },
  {
    "title": "Bars & Lounges",
    "image": ImagePath.barsAndCafeIcon,
    "selectedImage": ImagePath.mapAllPinImage,
    "searchText": "bar|night_club|liquor_store|pub|lounge",
    "keyWords":
        "bar|cocktail lounge|night club|pub|wine bar|beer garden|sports bar|karaoke|hookah lounge|dance club",
    "mapPinIcon": ImagePath.mapRestaurantPinImage,
  },
  {
    "title": "Healthcare",
    "image": ImagePath.healthcareIcon,
    "selectedImage": ImagePath.mapAllPinImage,
    "searchText": "hospital|doctor|pharmacy|dentist|clinic|physiotherapist",
    "keyWords":
        "hospital|medical center|family physician|general practitioner|pediatrician|dental clinic|orthodontist|pharmacy|chemist|urgent care|wellness clinic|healthcare|eye hospital",
    "mapPinIcon": ImagePath.mapHealthCarePinImage,
  },
  {
    "title": "Fitness",
    "image": ImagePath.fitnessIcon,
    "selectedImage": ImagePath.mapAllPinImage,
    "searchText": "gym|fitness_center|spa|yoga_studio|stadium|physiotherapist",
    "keyWords":
        "gym|fitness club|yoga|pilates|crossfit|zumba|wellness spa|massage|relaxation|sports center|rehabilitation|personal trainer|boxing club",
    "mapPinIcon": ImagePath.mapFitnessPinImage,
  },

  // {
  //   "title": "Businesses",
  //   "image": ImagePath.businessesIcon,
  //   "selectedImage": ImagePath.mapAllPinImage,
  //   "searchText": "establishment|finance|business|insurance_agency|accounting",
  //   "keyWords":
  //       "co-working space|tech company|BPO|bank|investment firm|car insurance|life insurance|chartered accountant|tax advisor",
  //   "mapPinIcon": ImagePath.mapFitnessPinImage,
  //   // "mapPinIcon": ImagePath.mapBusinessPinImage,
  // },
  // {
  //   "title": "Shopping",
  //   "image": ImagePath.shoppingIcon,
  //   "selectedImage": ImagePath.mapAllPinImage,
  //   "searchText":
  //       "shopping_mall|clothing_store|department_store|jewelry_store|shoe_store",
  //   "keyWords":
  //       "mall|outlet mall|apparel|fashion boutique|lifestyle store|electronics|watches|gold|gems|sports shoes|formal shoes",
  //   "mapPinIcon": ImagePath.mapShoppingPinImage,
  // },
  // {
  //   "title": "Travel",
  //   "image": ImagePath.travelIcon,
  //   "selectedImage": ImagePath.mapAllPinImage,
  //   "searchText": "travel_agency|airport|train_station|bus_station|taxi_stand",
  //   "keyWords":
  //       "international airport|domestic airport|railway station|bus stop|terminal|tours|visa services|cab|ride share",
  //   // "mapPinIcon": ImagePath.mapTravelPinImage,
  //   "mapPinIcon": ImagePath.defaultMapPinImage,
  // },
  // {
  //   "title": "Services",
  //   "image": ImagePath.servicesIcon,
  //   "selectedImage": ImagePath.mapAllPinImage,
  //   "searchText":
  //       "establishment|car_repair|laundry|locksmith|plumber. electrician|beauty_salon",
  //   "keyWords":
  //       "auto mechanic|car service|dry cleaner|laundromat|key service|emergency locksmith|pipe repair|emergency plumbing|wiring|home repair|hair salon|makeup|waxing",
  //   // "mapPinIcon": ImagePath.mapServicePinImage,
  //   "mapPinIcon": ImagePath.defaultMapPinImage,
  // },
];

// Dropdown options - using existing app values (matching SourceOfIncomeType enum)
final List<String> sourceOfIncomeOptions = [
  "Employed",
  "Self Employed",
  "Government Assistance",
  "Student - No Income",
  "Student - Supported by parents or osap",
];

final List<String> creditScoreOptions = [
  "New To Canada",
  "350 - 399",
  "400 - 449",
  "450 - 499",
  "500 - 549",
  "550 - 599",
  "600 - 649",
  "650 - 699",
  "700 - 749",
  "750 - 799",
  "800+",
];

// Additional dropdown options for different source of income types
final List<String> serviceProvidedOptions = [
  "Professional services (eg., Accountant consultant, therapist)",
  "Trade & contracting (eg., electrician, painter, plumber)",
  "E-commerce (eg., shopify, amazon, drop shipping)",
  "Real estate (eg., Agent, investor property manager",
  "Marketing & media (eg., Social media manager, content creator)",
  "Health & wellness (Eg., Personal trainer, Therapist, esthetician)",
  "Transportation (eg., Uber, delivery driver, Courier)",
  "Tech & IT (eg., app developer, freelancer, IT services)",
  "creative services (eg., photographer, graphics designer, Social media)",
];
final List<String> governmentProgramsOptions = [
  "Assistive Devices Program (ADP)",
  "Canada Pension Plan",
  "Canada Child Benefit (CCB)",
  "Canada Workers Benefit (CWB)",
  "CPP Disability (CCP-D)",
  "Employment Insurance (EI)",
  "Guaranteed Income Supplement (GIS)",
  "Indigenous Services Canada Income Assistance",
  "Legal Aid Ontario Support",
  "Ontario Disability Support Program (ODSP)",
  "Old Age Security (OAS)",
  "Ontario Child Benefit (OCB)",
  "Ontario Guaranteed Annual Income System",
  "Ontario Works (OW)",
  "Parental Leave Benefit",
  "Resettlement Assistance Program (For newcomers or refugees)",
  "Social Assistance (General/Welfare)",
  "Utility Relief (LEAP Program or Ontario Energy Support Program - OESP)",
  "Non Insured Health Benefits (NHB) Program",
  "Veterans Affairs Benefits",
];

double getRandomPrice1000And2000() {
  return Random().nextInt(1001) + 1000; // 1000 to 2000 inclusive
}

int getRandomBedUpTo10() {
  return Random().nextInt(10) + 1; // 1 to 10 inclusive
}

int getRandomBedUpTo3() {
  return Random().nextInt(5); // 1 to 10 inclusive
}

bool isValidPhoneNumber(String number) {
  final digitsOnly = number.replaceAll(RegExp(r'\D'), '');

  // Basic 10-digit check
  if (!RegExp(r'^\d{10}$').hasMatch(digitsOnly)) return false;

  // Reject same repeated digits (like 0000000000, 9999999999)
  if (RegExp(r'^(\d)\1{9}$').hasMatch(digitsOnly)) return false;

  // Reject if starts with 0 or 1
  if (RegExp(r'^[01]').hasMatch(digitsOnly)) return false;

  return true;
}

bool isValidEmail(String email) {
  if (email.isEmpty) return false;

  // Basic email regex pattern
  final emailRegex = RegExp(
    r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
  );
  return emailRegex.hasMatch(email);
}

class OtpSpacingFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // remove any spaces typed manually
    String digitsOnly = newValue.text.replaceAll(" ", "");

    // limit max 6 digits
    if (digitsOnly.length > 6) digitsOnly = digitsOnly.substring(0, 6);

    // create spaced string: "1   2   3   ..."
    String spaced = digitsOnly.split("").join("   ");

    return TextEditingValue(
      text: spaced,
      selection: TextSelection.collapsed(offset: spaced.length),
    );
  }
}

class DollarPrefixFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Always make sure text starts with "$"
    String text = newValue.text;

    // Prevent removing "$"
    if (!text.startsWith("\$")) {
      text = "\$" + text.replaceAll("\$", "");
    }

    // Extract numeric part (after $)
    String numberPart = text.substring(1);

    // Allow only digits + decimal point
    final filtered = numberPart.replaceAll(RegExp(r'[^0-9.]'), '');

    // Avoid multiple decimals
    final parts = filtered.split('.');
    if (parts.length > 2) {
      numberPart = parts[0] + "." + parts[1];
    } else {
      numberPart = filtered;
    }

    final finalText = "\$" + numberPart;

    return TextEditingValue(
      text: finalText,
      selection: TextSelection.collapsed(offset: finalText.length),
    );
  }
}

class DollarThousandFormatter extends TextInputFormatter {
  final NumberFormat formatter = NumberFormat("#,##0.##");

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text;

    // --- 1️⃣ Ensure "$" is always present ---
    if (!text.startsWith("\$")) {
      text = "\$" + text.replaceAll("\$", "");
    }

    // --- 2️⃣ Extract numeric portion only ---
    String numberPart = text.substring(1).replaceAll(",", "");

    // Allow only digits + one decimal point
    numberPart = numberPart.replaceAll(RegExp(r'[^0-9.]'), '');

    // Avoid multiple decimals
    if (numberPart.split('.').length > 2) {
      numberPart = numberPart.substring(0, numberPart.length - 1);
    }

    // --- 3️⃣ Format integer part ---
    String formatted = "";
    if (numberPart.contains(".")) {
      // Decimal number
      final parts = numberPart.split(".");
      final intPart = parts[0];

      // Format only integer part
      String formattedInt =
          intPart.isEmpty ? "" : formatter.format(int.parse(intPart));

      formatted = "\$" + formattedInt + "." + parts[1];
    } else {
      // Integer only
      formatted =
          numberPart.isEmpty
              ? "\$"
              : "\$" + formatter.format(int.parse(numberPart));
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}

String formatPrice(String? value) {
  double number = double.tryParse(value ?? "0") ?? 0;

  String formatWithSuffix(double num, double divisor, String suffix) {
    double v = num / divisor;
    String str = v.toStringAsFixed(2);

    // Remove trailing zeros
    if (str.endsWith("00")) {
      str = v.toStringAsFixed(0); // e.g., 2.00 → 2
    } else if (str.endsWith("0")) {
      str = v.toStringAsFixed(1); // e.g., 2.50 → 2.5
    }

    return "\$${str}${suffix}";
  }

  if (number >= 1_000_000_000) {
    return formatWithSuffix(number, 1_000_000_000, "B");
  } else if (number >= 1_000_000) {
    return formatWithSuffix(number, 1_000_000, "M");
  } else if (number >= 1_000) {
    return formatWithSuffix(number, 1_000, "K");
  } else {
    return "\$${number.toStringAsFixed(2)}";
  }
}

List tempImage = [
  ImagePath.propertyTempImage5,
  ImagePath.propertyTempImage1,
  ImagePath.propertyTempImage2,
  ImagePath.propertyTempImage3,
  ImagePath.propertyTempImage4,
  ImagePath.propertyTempImage,
];

List<String> getShuffledImages() {
  final shuffled = List<String>.from(tempImage); // create copy
  shuffled.shuffle(); // shuffle in-place
  return shuffled;
}

List verificationOptionList = [
  {"title": "Driver's license", "image": ImagePath.carIcon, "isBackside": true},
  {"title": "Passport", "image": ImagePath.passportIcon, "isBackside": true},
  // {
  //   "title": "Identity Card",
  //   "image": ImagePath.identityCardIcon,
  //   "isBackside": true,
  // },
  {
    "title": "Citizenship / Status Card",
    "image": ImagePath.citizenshipIcon,
    "isBackside": true,
  },
];

List immigrationOptionList = [
  {
    "title": "Residence / Work / Study Permit",
    "image": ImagePath.newHome,
    "isBackside": true,
  },
  {
    "title": "Permanent Resident Card",
    "image": ImagePath.newScratchCard,
    "isBackside": true,
  },
  {
    "title": "Immigration or Entry Document",
    "image": ImagePath.uploadIcon3,
    "isBackside": true,
  },
  {
    "title": "Visitor / Student Authorization",
    "image": ImagePath.newStudent,
    "isBackside": true,
  },
];

List<String> canadianBanks = [
  "Royal Bank of Canada (RBC)",
  "Toronto-Dominion Bank (TD Canada Trust)",
  "Bank of Nova Scotia (Scotiabank)",
  "Bank of Montreal (BMO)",
  "Canadian Imperial Bank of Commerce (CIBC)",
  "National Bank of Canada",
  "HSBC Bank Canada",
  "Tangerine Bank",
  "Simplii Financial",
  "Laurentian Bank of Canada",
  "ATB Financial",
  "EQ Bank",
  "Desjardins",
  "Manulife Bank",
  "Alterna Bank",
  "Coast Capital Savings",
  "FirstOntario Credit Union",
  "Meridian Credit Union",
  "Motusbank",
  "Vancity Credit Union",
];

List<String> countryList = [
  "Afghanistan",
  "Albania",
  "Algeria",
  "Andorra",
  "Angola",
  "Antigua and Barbuda",
  "Argentina",
  "Armenia",
  "Australia",
  "Austria",
  "Azerbaijan",
  "Bahamas",
  "Bahrain",
  "Bangladesh",
  "Barbados",
  "Belarus",
  "Belgium",
  "Belize",
  "Benin",
  "Bhutan",
  "Bolivia",
  "Bosnia and Herzegovina",
  "Botswana",
  "Brazil",
  "Brunei",
  "Bulgaria",
  "Burkina Faso",
  "Burundi",
  "Cabo Verde",
  "Cambodia",
  "Cameroon",
  "Canada",
  "Central African Republic",
  "Chad",
  "Chile",
  "China",
  "Colombia",
  "Comoros",
  "Congo (Congo-Brazzaville)",
  "Costa Rica",
  "Croatia",
  "Cuba",
  "Cyprus",
  "Czech Republic",
  "Democratic Republic of the Congo",
  "Denmark",
  "Djibouti",
  "Dominica",
  "Dominican Republic",
  "Ecuador",
  "Egypt",
  "El Salvador",
  "Equatorial Guinea",
  "Eritrea",
  "Estonia",
  "Eswatini",
  "Ethiopia",
  "Fiji",
  "Finland",
  "France",
  "Gabon",
  "Gambia",
  "Georgia",
  "Germany",
  "Ghana",
  "Greece",
  "Grenada",
  "Guatemala",
  "Guinea",
  "Guinea-Bissau",
  "Guyana",
  "Haiti",
  "Honduras",
  "Hungary",
  "Iceland",
  "India",
  "Indonesia",
  "Iran",
  "Iraq",
  "Ireland",
  "Israel",
  "Italy",
  "Ivory Coast",
  "Jamaica",
  "Japan",
  "Jordan",
  "Kazakhstan",
  "Kenya",
  "Kiribati",
  "Kuwait",
  "Kyrgyzstan",
  "Laos",
  "Latvia",
  "Lebanon",
  "Lesotho",
  "Liberia",
  "Libya",
  "Liechtenstein",
  "Lithuania",
  "Luxembourg",
  "Madagascar",
  "Malawi",
  "Malaysia",
  "Maldives",
  "Mali",
  "Malta",
  "Marshall Islands",
  "Mauritania",
  "Mauritius",
  "Mexico",
  "Micronesia",
  "Moldova",
  "Monaco",
  "Mongolia",
  "Montenegro",
  "Morocco",
  "Mozambique",
  "Myanmar",
  "Namibia",
  "Nauru",
  "Nepal",
  "Netherlands",
  "New Zealand",
  "Nicaragua",
  "Niger",
  "Nigeria",
  "North Korea",
  "North Macedonia",
  "Norway",
  "Oman",
  "Pakistan",
  "Palau",
  "Palestine State",
  "Panama",
  "Papua New Guinea",
  "Paraguay",
  "Peru",
  "Philippines",
  "Poland",
  "Portugal",
  "Qatar",
  "Romania",
  "Russia",
  "Rwanda",
  "Saint Kitts and Nevis",
  "Saint Lucia",
  "Saint Vincent and the Grenadines",
  "Samoa",
  "San Marino",
  "Sao Tome and Principe",
  "Saudi Arabia",
  "Senegal",
  "Serbia",
  "Seychelles",
  "Sierra Leone",
  "Singapore",
  "Slovakia",
  "Slovenia",
  "Solomon Islands",
  "Somalia",
  "South Africa",
  "South Korea",
  "South Sudan",
  "Spain",
  "Sri Lanka",
  "Sudan",
  "Suriname",
  "Sweden",
  "Switzerland",
  "Syria",
  "Taiwan",
  "Tajikistan",
  "Tanzania",
  "Thailand",
  "Timor-Leste",
  "Togo",
  "Tonga",
  "Trinidad and Tobago",
  "Tunisia",
  "Turkey",
  "Turkmenistan",
  "Tuvalu",
  "Uganda",
  "Ukraine",
  "United Arab Emirates",
  "United Kingdom",
  "United States of America",
  "Uruguay",
  "Uzbekistan",
  "Vanuatu",
  "Vatican City",
  "Venezuela",
  "Vietnam",
  "Yemen",
  "Zambia",
  "Zimbabwe",
];

List<String> occupationList =
    """
 3D Artist\nAI Engineer\nAR/VR Developer\nAcademic Advisor\nAccountant\nAccounting Manager\nAccounts Coordinator\nAccounts Payable Clerk\nAccounts Receivable Clerk\nActuary\nAddiction Counselor\nAdministrative Assistant\nAdministrative Coordinator\nAdministrative Officer\nAdministrative Services Manager\nAdmissions Counselor\nAdvertising Copywriter\nAdvertising Manager\nAdvertising Specialist\nAerospace Engineer\nAerospace Technician\nAerospace Technologist\nAfter-School Program Coordinator\nAgricultural Engineer\nAgricultural Technician\nAgricultural Technologist\nAgronomist\nAir Traffic Controller\nAircraft Mechanic\nAircraft Technician\nAirline Pilot\nAlarm Technician\nAmbulance Dispatcher\nAnalyst (General)\nAnesthesiologist\nAnesthetist\nAnimal Caretaker\nAnimal Control Officer\nAnimal Trainer\nAnthropologist\nApp Developer\nApplication Support Analyst\nAppliance Repair Technician\nAquaculture Technician\nArborist\nArchaeological Technician\nArchaeologist\nArchitect\nArchivist\nArt Director\nArt Teacher\nArt Therapist\nArtist\nAssembler\nAsphalt Paver\nAssistant Controller\nAthletic Trainer\nAuctioneer\nAudiologist\nAudio Engineer\nAudio Technician\nAudio Visual Technician\nAuditor\nAutomation Engineer\nAutomotive Engineer\nAvionics Engineer\nBack-End Developer\nBaggage Handler\nBaker\nBakery Manager\nBanquet Server\nBarber\nBarista\nBartender\nBeekeeper\nBellhop\nBenefits Administrator\nBeverage Manager\nBiochemist\nBiological Technician\nBiologist\nBiomedical Engineer\nBiomedical Technician\nBiostatistician\nBlacksmith\nBlockchain Architect\nBlockchain Developer\nBlogger\nBoat Mechanic\nBoilermaker\nBookkeeper\nBorder Patrol Agent\nBotanical Researcher\nBotanist\nBoutique Manager\nBrand Manager\nBroadcast Journalist\nBroadcast Technician\nBroker\nBudget Analyst\nBuilding Inspector\nBuilding Maintenance Worker\nBuilding Services Engineer\nBus Driver\nBusiness Analyst\nBusiness Controller\nBusiness Development Manager\nBusiness Operations Manager\nBusiness Systems Analyst\nButcher\nButler\nCAD Technician\nCable Installer\nCall Center Agent\nCamera Operator\nCargo Agent\nCaretaker\nCardiologist\nCardiothoracic Surgeon\nCareer Coach\nCarpenter\nCartographer\nCase Manager\nCashier\nCatering Manager\nCell Biologist\nCentral Sterile Technician\nChauffeur\nChef\nChemical Engineer\nChemical Technician\nChemist\nChief Accountant\nChiropractor\nCity Planner\nCivil Engineer\nClaims Adjuster\nClinic Manager\nClinical Dietitian\nClinical Nurse Specialist\nClinical Pharmacist\nClinical Psychologist\nClinical Research Associate\nClinical Research Scientist\nCoach\nCommercial Diver\nCommercial Pilot\nCommunications Technician\nCompliance Analyst\nCompliance Officer\nComposer\nCompositor\nComputer Hardware Engineer\nComputer Operator\nComputer Vision Engineer\nConcierge\nConcierge Supervisor\nConservation Officer\nConstruction Estimator\nConstruction Laborer\nConstruction Manager\nConsultant\nContent Creator\nContent Editor\nContent Strategist\nContracts Administrator\nCopy Editor\nCopywriter\nCorrectional Officer\nCosmetologist\nCost Accountant\nCost Controller\nCost Estimator\nCostume Designer\nCostume Supervisor\nCourt Clerk\nCourt Interpreter\nCourt Reporter\nCreative Director\nCreative Producer\nCrime Scene Investigator\nCriminal Investigator\nCriminologist\nCRM Administrator\nCRM Developer\nCrop Advisor\nCulinary Instructor\nCurator\nCustoms Broker\nCustoms Officer\nCustomer Service Representative\nCustomer Success Manager\nCyber Threat Analyst\nCybersecurity Analyst\nCybersecurity Engineer\nDairy Farmer\nData Analyst\nData Engineer\nData Governance Analyst\nData Modeler\nData Protection Officer\nData Quality Analyst\nData Scientist\nData Warehouse Developer\nDatabase Administrator\nDeckhand\nDelivery Driver\nDental Assistant\nDental Hygienist\nDental Surgeon\nDentist\nDermatologist\nDermatology Nurse\nDesign Engineer\nDesigner\nDesktop Support Technician\nDetective\nDevelopment Officer\nDevOps Engineer\nDiagnostic Medical Sonographer\nDiesel Mechanic\nDigital Content Manager\nDigital Marketing Manager\nDigital Marketing Specialist\nDirector of Operations\nDirector of Photography\nDistribution Center Associate\nDiver\nDock Worker\nDog Groomer\nDog Trainer\nDoorman\nDraftsperson\nDrama Teacher\nDrilling Engineer\nDriver\nDrywall Installer\nE-Commerce Manager\nEarly Childhood Educator\nEHS Specialist\nEcologist\nEconomist\nEditor\nEditorial Assistant\nEducation Coordinator\nElectrical Engineer\nElectrical Lineman\nElectrician\nElectronic Technician\nElementary School Teacher\nElevator Installer\nEmergency Medical Technician\nEmergency Physician\nEmergency Room Nurse\nEmbedded Systems Engineer\nEndocrinologist\nEnergy Analyst\nEnergy Auditor\nEngineering Manager\nEnterprise Architect\nEnvironmental Compliance Officer\nEnvironmental Consultant\nEnvironmental Engineer\nEnvironmental Health Officer\nEnvironmental Scientist\nEpidemiologist\nESL Teacher\nEstimator\nEvent Coordinator\nEvent Designer\nEvent Planner\nExecutive Assistant\nExecutive Chef\nExecutive Director\nFacilities Manager\nFactory Worker\nFamily Nurse Practitioner\nFamily Physician\nFamily Therapist\nFarmer\nFashion Buyer\nFashion Designer\nFashion Stylist\nFence Installer\nField Operations Manager\nField Service Engineer\nField Technician\nFile Clerk\nFinance Manager\nFinancial Advisor\nFinancial Analyst\nFinancial Controller\nFire Alarm Technician\nFire Inspector\nFirefighter\nFirewatch\nFisher\nFitness Instructor\nFleet Manager\nFloor Installer\nFlooring Installer\nFlorist\nFood Safety Auditor\nFood Scientist\nFood Service Manager\nFood Technologist\nForklift Operator\nForensic Accountant\nForensic Anthropologist\nForensic Examiner\nForensic Scientist\nForeman\nForester\nFreight Broker\nFreight Coordinator\nFreight Forwarder\nFront Desk Agent\nFront Office Manager\nFrontend Developer\nFull-Stack Developer\nFundraiser\nFurniture Installer\nGame Designer\nGame Developer\nGame Programmer\nGames Artist\nGarage Door Technician\nGardener\nGas Fitter\nGate Agent\nGeneral Contractor\nGeneral Practitioner\nGenetic Counselor\nGeneticist\nGeographer\nGeological Engineer\nGeologist\nGlazier\nGolf Course Groundskeeper\nGovernment Administrator\nGrant Coordinator\nGrants Manager\nGrants Writer\nGraphic Designer\nGreenhouse Worker\nGroundskeeper\nGunsmith\nHair Stylist\nHazardous Materials Technician\nHead Chef\nHealth and Safety Coordinator\nHealth Educator\nHealth Information Technician\nHealthcare Administrator\nHeating Technician\nHeavy Equipment Operator\nHelp Desk Analyst\nHelp Desk Technician\nHigh School Teacher\nHome Care Nurse\nHome Health Aide\nHome Inspector\nHomeless Services Coordinator\nHorticulturist\nHospital Pharmacist\nHospitality Manager\nHotel Concierge\nHotel Front Desk Supervisor\nHotel Manager\nHousekeeper\nHousekeeping Supervisor\nHR Assistant\nHR Generalist\nHR Manager\nHVAC Balancer\nHVAC Installer\nHVAC Technician\nHydraulic Engineer\nHydrologist\nICU Nurse\nIllustration Artist\nIllustrator\nImmigration Caseworker\nImmigration Officer\nImport/Export Specialist\nIndustrial Designer\nIndustrial Electrician\nIndustrial Engineer\nIndustrial Hygienist\nIndustrial Mechanic\nInformation Architect\nInformation Security Analyst\nInformation Systems Manager\nInjection Molding Technician\nInside Sales Representative\nInstrument Technician\nInstructional Coach\nInstructional Designer\nInsulation Installer\nInsurance Agent\nInsurance Broker\nInsurance Underwriter\nIntelligence Analyst\nIntegration Developer\nInterior Designer\nInterpreter\nInvestigator\nInvestment Analyst\nInvestment Banker\nIT Asset Manager\nIT Auditor\nIT Business Analyst\nIT Consultant\nIT Director\nIT Project Manager\nIT Support Specialist\nJanitor\nJeweler\nJournalist\nJudge\nJunior Accountant\nKindergarten Teacher\nKitchen Manager\nLab Manager\nLaboratory Assistant\nLaboratory Technician\nLand Surveyor\nLandscape Designer\nLandscaper\nLawn Care Technician\nLaw Clerk\nLawyer\nLean Consultant\nLegal Assistant\nLegal Counsel\nLegal Secretary\nLibrarian\nLicensed Practical Nurse\nLifeguard\nLighting Designer\nLighting Technician\nLine Cook\nLiteracy Specialist\nLoan Officer\nLoan Processor\nLocksmith\nLogistics Analyst\nLogistics Coordinator\nLogistics Manager\nLogistics Planner\nMachine Operator\nMachinist\nMaintenance Electrician\nMaintenance Mechanic\nMaintenance Planner\nMaintenance Technician\nMakeup Artist\nManagement Accountant\nManagement Analyst\nManagement Consultant\nManicurist\nManufacturing Engineer\nManufacturing Technician\nMarine Biologist\nMarine Engineer\nMarine Geophysicist\nMariner\nMarket Research Analyst\nMarketing Analyst\nMarketing Coordinator\nMarketing Director\nMarketing Manager\nMaterials Chemist\nMaterials Engineer\nMaterials Scientist\nMathematician\nMechanical Designer\nMechanical Engineer\nMechanical Technician\nMeat Cutter\nMedia Buyer\nMedical Assistant\nMedical Biller\nMedical Claims Examiner\nMedical Coder\nMedical Equipment Technician\nMedical Illustrator\nMedical Interpreter\nMedical Laboratory Technologist\nMedical Office Assistant\nMedical Records Clerk\nMedical Secretary\nMedical Technologist\nMedical Transcriptionist\nMental Health Counselor\nMeteorologist\nMicrobiologist\nMidwife\nMining Engineer\nMobile App Developer\nModel\nMolecular Biologist\nMortgage Advisor\nMortgage Broker\nMotion Graphics Designer\nMotor Vehicle Inspector\nMover\nMusic Director\nMusic Producer\nMusic Teacher\nMusician\nNail Technician\nNetwork Administrator\nNetwork Architect\nNetwork Engineer\nNeurologist\nNeurosurgeon\nNight Auditor\nNonprofit Program Manager\nNotary Public\nNuclear Engineer\nNuclear Medicine Technologist\nNurse\nNurse Anesthetist\nNurse Practitioner\nNursing Assistant\nNursing Supervisor\nNutrition Scientist\nNutritionist\nObstetrician-Gynecologist\nOccupational Health & Safety Specialist\nOccupational Health Nurse\nOccupational Therapist\nOccupational Therapy Assistant\nOcean Engineer\nOffice Administrator\nOffice Clerk\nOffice Coordinator\nOffice Manager\nOncologist\nOperations Analyst\nOperations Director\nOperations Manager\nOphthalmic Technician\nOphthalmologist\nOptician\nOptometrist\nOral Surgeon\nOrder Picker\nOrthodontist\nOrthopedic Surgeon\nOutdoor Adventure Guide\nPackage Handler\nPainter\nPaleontologist\nParalegal\nParamedic\nPark Ranger\nParking Attendant\nParking Enforcement Officer\nParole Officer\nParts Advisor\nParts Manager\nPastry Assistant\nPastry Chef\nPathologist\nPatient Care Coordinator\nPatient Transporter\nPayroll Administrator\nPayroll Manager\nPediatric Nurse\nPediatrician\nPenetration Tester\nPersonal Assistant\nPersonal Shopper\nPersonal Trainer\nPest Control Technician\nPet Sitter\nPharmacist\nPharmacy Aide\nPharmacy Assistant\nPharmacy Technician\nPhlebotomist\nPhotojournalist\nPhotographer\nPhysical Therapist\nPhysiatrist\nPhysician\nPhysician Assistant\nPhysicist\nPiano Teacher\nPilot\nPipefitter\nPlasterer\nPlumber\nPodiatrist\nPolicy Analyst\nPool Attendant\nPool Technician\nPorter\nPost-Production Supervisor\nPostal Worker\nPower Plant Operator\nPowerline Technician\nPractice Manager\nPreschool Teacher\nPrincipal\nPrint Production Specialist\nPrivate Investigator\nProbation Officer\nProcurement Analyst\nProcurement Manager\nProcurement Specialist\nProduct Analyst\nProduct Designer\nProduct Manager\nProduct Owner\nProduction Assistant\nProduction Designer\nProduction Manager\nProduction Planner\nProfessor\nProgram Coordinator\nProgram Manager\nProgrammer\nProject Coordinator\nProject Manager\nProject Scheduler\nProofreader\nProperty Administrator\nProperty Manager\nProsthetist\nPsychiatric Nurse\nPsychiatrist\nPsychologist\nPublic Administrator\nPublic Affairs Specialist\nPublic Defender\nPublic Health Inspector\nPublic Health Nurse\nPublic Relations Manager\nPublic Relations Specialist\nPublicist\nPurchasing Agent\nQuality Assurance Analyst\nQuality Assurance Manager\nQuality Control Inspector\nQuality Engineer\nQuantity Surveyor\nQuarry Manager\nQuantum Researcher\nRadiation Safety Officer\nRadiation Therapist\nRadiographer\nRadiologic Technologist\nRailway Conductor\nRanch Manager\nReal Estate Agent\nReal Estate Appraiser\nReal Estate Coordinator\nReception Supervisor\nReceptionist\nRecreation Coordinator\nRecruiter\nRefrigeration Technician\nRegistered Nurse\nRegulatory Affairs Specialist\nRehabilitation Counselor\nRelocation Specialist\nRelease Manager\nResearch Assistant\nResearch Coordinator\nResearch Fellow\nResearch Scientist\nReservation Agent\nRestaurant Manager\nRestaurant Supervisor\nRetail Buyer\nRetail Manager\nRetail Sales Associate\nRevenue Analyst\nRevenue Cycle Specialist\nRisk Analyst\nRisk Manager\nRobotics Engineer\nRoofer\nRoute Planner
 Safety Coordinator\nSafety Engineer\nSafety Trainer\nSailor\nSales Administrator\nSales Associate\nSales Consultant\nSales Engineer\nSales Manager\nSales Operations Analyst\nSanitation Worker\nScaffolder\nScaffold Erector\nSchool Counselor\nSchool Psychologist\nSchool Secretary\nScience Writer\nScrum Master\nSeamstress\nSecurity Guard\nSecurity Operations Center Analyst\nSecurity Systems Installer\nSecurity Systems Technician\nServer\nService Technician\nSet Designer\nSheet Metal Worker\nSheriff’s Deputy\nShip Captain\nShipping Coordinator\nShop Foreman\nSign Installer\nSite Reliability Engineer\nSki Instructor\nSocial Media Manager\nSocial Worker\nSoftware Architect\nSoftware Developer\nSoftware Engineer\nSoftware Tester\nSoil Scientist\nSolar PV Installer\nSolutions Architect\nSommelier\nSound Designer\nSound Engineer\nSous Chef\nSpecial Education Aide\nSpecial Education Teacher\nSpeech-Language Pathologist\nStage Manager\nStadium Usher\nStatistical Analyst\nStatistician\nSterile Processing Technician\nStore Manager\nStructural Engineer\nSubstance Abuse Counselor\nSubstitute Teacher\nSupply Chain Analyst\nSupply Chain Manager\nSupply Planner\nSurvey Technician\nSurveyor\nSwimming Instructor\nSurgical Technologist\nSystems Administrator\nSystems Analyst\nSystems Engineer
 Tailor\nTalent Acquisition Specialist\nTattoo Artist\nTax Advisor\nTax Preparer\nTeacher\nTechnical Support Specialist\nTechnical Writer\nTechnician\nTechnologist\nTelecommunications Technician\nTelemarketer\nTelevision Producer\nTest Automation Engineer\nTheater Lighting Technician\nTherapist\nTicketing Agent\nTiler\nTour Guide\nTour Manager\nToxicologist\nTraffic Engineer\nTraffic Signal Technician\nTrain Conductor\nTranslator\nTransportation Planner\nTravel Agent\nTravel Consultant\nTravel Nurse\nTreasury Analyst\nTruck Driver
 UI Designer\nUltrasound Technician\nUnderwriter\nUnit Clerk\nUpholsterer\nUrban Planner\nUtility Locator
 Valet Attendant\nVehicle Inspector\nVenue Manager\nVeterinarian\nVeterinary Assistant\nVideo Editor\nVideo Game Designer\nVideo Producer\nVideographer\nVineyard Worker\nVirtual Assistant\nVirtual Event Coordinator\nVisual Designer\nViticulturist\nVolunteer Coordinator
 Waiter / Waitress\nWarehouse Associate\nWarehouse Manager\nWaste Management Specialist\nWastewater Operator\nWatchmaker\nWater Treatment Technician\nWatershed Manager\nWeb Designer\nWeb Developer\nWelder\nWildlife Biologist\nWildlife Officer\nWind Turbine Technician\nWindow Installer\nWinemaker\nWound Care Nurse\nWriter
 X-Ray Technician\n
 Yard Jockey\n
 Zookeeper\nZoological Technician\nZoologist"""
        .split("\n")
        .map((e) => e.trim())
        .toList();

Future<DateTime?> showCustomDatePicker({
  required BuildContext context,
  DateTime? initialDate,
  required DateTime firstDate,
  required DateTime lastDate,
}) async {
  DateTime selectedDate = initialDate ?? DateTime.now();

  return showDialog<DateTime>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return Theme(
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            primary: AppColors.newPrimaryColor, // selected circle color
            onPrimary: Colors.white, // text color on selected date
            onSurface: AppColors.primaryText, // normal text color
          ),
          textButtonTheme: TextButtonThemeData(
            style: TextButton.styleFrom(
              foregroundColor: AppColors.newPrimaryColor,
            ),
          ),
        ),
        child: StatefulBuilder(
          builder: (context, setStateCalendar) {
            return AlertDialog(
              contentPadding: EdgeInsets.zero,
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(28.r),
              ),
              insetPadding: EdgeInsets.zero,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  20.verticalSpace,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      'Select Date',
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                  ),
                  32.verticalSpace,
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24.0),
                    child: Text(
                      intl.DateFormat('EEE, MMM, d yyyy').format(selectedDate),
                      style: AppTextStyleSU.regular30(AppColors.primaryText),
                    ),
                  ),
                  12.verticalSpace,
                  Container(
                    height: 1.5,
                    width: double.infinity,
                    color: AppColors.fieldBorderColor,
                  ),
                ],
              ),
              titlePadding: const EdgeInsets.all(0),
              content: SizedBox(
                height: 344.h,
                width: 361.w,
                child: CalendarDatePicker(
                  initialDate: selectedDate,
                  firstDate: firstDate,
                  lastDate: lastDate,
                  currentDate: selectedDate,
                  initialCalendarMode: DatePickerMode.day,
                  onDateChanged: (date) {
                    setStateCalendar(() => selectedDate = date);
                  },
                  onDisplayedMonthChanged: (monthDate) {
                    if (monthDate.isBefore(firstDate)) {
                      return;
                    }
                    setStateCalendar(() {
                      selectedDate = DateTime(
                        monthDate.year,
                        monthDate.month,
                        1,
                      );
                    });
                  },
                ),
              ),
              actionsPadding: EdgeInsets.fromLTRB(16, 0, 16, 16),
              actionsAlignment: MainAxisAlignment.spaceBetween,
              actions: [
                Row(
                  children: [
                    // CANCEL - TextButton (Outlined style)
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, null),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          foregroundColor: AppColors.primaryColor,
                          backgroundColor: Colors.transparent,
                        ),
                        child: Text(
                          'Cancel',
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ),

                    16.horizontalSpace,

                    // CONFIRM - TextButton (Filled style)
                    Expanded(
                      child: TextButton(
                        onPressed: () => Navigator.pop(context, selectedDate),
                        style: TextButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 16,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16.r),
                          ),
                          foregroundColor: AppColors.primaryColor,
                          backgroundColor: Colors.transparent,
                        ),
                        child: Text(
                          'Confirm',
                          style: AppTextStyleSU.semiBold18(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      );
    },
  );
}

final List fullPhotosList = [
  ImagePath.tempPropertyKitchenImage,
  ImagePath.tempLivingRoomIcon,
  ImagePath.tempLivingRoomImage1,
  ImagePath.tempLivingRoomImage2,
  ImagePath.tempPropertyKitchenImage,
  ImagePath.tempPropertyKitchenImage2,
  ImagePath.tempPropertyKitchenImage3,
  ImagePath.tempBedRoomIcon,
  ImagePath.tempBathroomImage1,
  ImagePath.tempBathroomImage2,
  ImagePath.tempBathroomIcon,
  ImagePath.denImage,
  ImagePath.tempLaundryIcon,
  ImagePath.tempEntranceImage,
  ImagePath.outdoorAmenitiesImage,
  ImagePath.recreationalAmenitiesImage,
  ImagePath.recreationalAmenitiesImage,
  ImagePath.outdoorAmenitiesImage,
];

final List serviceList = [
  {
    'title': 'Repairs & Install',
    'image': ImagePath.serviceImage,
    'serviceList': [
      {'title': "Plumbing", 'image': ImagePath.serviceImage},
      {'title': "Electrical", 'image': ImagePath.serviceImage},
      {'title': "Hot Water Tank", 'image': ImagePath.serviceImage},
      {'title': "Appliances", 'image': ImagePath.serviceImage},
      {'title': "Drain Issues", 'image': ImagePath.serviceImage},
    ],
  },
  {'title': 'Electrical & Plumbing', 'image': ImagePath.serviceImage},
  {'title': 'Heating & Cooling', 'image': ImagePath.serviceImage},
  {'title': 'Cleaning & Exterior', 'image': ImagePath.serviceImage},
  {'title': 'Inspection & Safety', 'image': ImagePath.serviceImage},
];
