import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:google_places_flutter/google_places_flutter.dart';
import 'package:google_places_flutter/model/place_type.dart';
import 'package:google_places_flutter/model/prediction.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_cubit.dart';
import 'package:revun/app_pages/current_residence/cubit/current_residence_state.dart';
import 'package:revun/app_pages/personal_information/personal_information_view.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' show googleApiKey;
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:widget_to_marker/widget_to_marker.dart';

class CurrentResidenceView1 extends StatefulWidget {
  const CurrentResidenceView1({super.key});

  @override
  State<CurrentResidenceView1> createState() => _CurrentResidenceView1State();
}

class _CurrentResidenceView1State extends State<CurrentResidenceView1> {
  final TextEditingController controller = TextEditingController();
  final TextEditingController aptOrUnitController = TextEditingController();
  final TextEditingController streetAddressController = TextEditingController();
  final TextEditingController cityController = TextEditingController();
  final TextEditingController provinceController = TextEditingController();
  final TextEditingController postalCodeController = TextEditingController();
  final TextEditingController countryController = TextEditingController();

  // Add FocusNodes for text fields
  late FocusNode googlePlacesFocusNode;
  final FocusNode aptOrUnitFocusNode = FocusNode();
  final FocusNode streetAddressFocusNode = FocusNode();
  final FocusNode cityFocusNode = FocusNode();
  final FocusNode provinceFocusNode = FocusNode();
  final FocusNode postalCodeFocusNode = FocusNode();
  final FocusNode countryFocusNode = FocusNode();

  // Track which fields are enabled for editing
  bool streetAddressEnabled = true;
  bool cityEnabled = true;
  bool provinceEnabled = true;
  bool postalCodeEnabled = true;
  bool countryEnabled = true;

  bool _hasInitialized = false;
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus =
        googlePlacesFocusNode.hasFocus ||
        aptOrUnitFocusNode.hasFocus ||
        streetAddressFocusNode.hasFocus ||
        cityFocusNode.hasFocus ||
        provinceFocusNode.hasFocus ||
        postalCodeFocusNode.hasFocus ||
        countryFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  // Google Map controller and state
  GoogleMapController? _mapController;
  final LatLng _defaultLatLng = const LatLng(43.6668, -79.3852);
  LatLng _selectedLatLng = const LatLng(43.6668, -79.3852);
  final Set<Marker> _markers = {};

  @override
  void initState() {
    super.initState();

    Future.microtask(() {
      final type =
          context.read<CurrentResidenceCubit>().state.selectedPropertyType;
      final type2 =
          context.read<CurrentResidenceCubit>().state.selectedPropertyType2;
      print('Selected Property Type: $type');
      print('Selected Property Type 2: $type2');
    });

    googlePlacesFocusNode = FocusNode();
    googlePlacesFocusNode.addListener(_updateKeyboardVisibility);
    aptOrUnitFocusNode.addListener(_updateKeyboardVisibility);
    streetAddressFocusNode.addListener(_updateKeyboardVisibility);
    cityFocusNode.addListener(_updateKeyboardVisibility);
    provinceFocusNode.addListener(_updateKeyboardVisibility);
    postalCodeFocusNode.addListener(_updateKeyboardVisibility);
    countryFocusNode.addListener(_updateKeyboardVisibility);
    _selectedLatLng = _defaultLatLng;
    _initializeMarker();
  }

  Future<void> _initializeMarker() async {
    final marker = await _createMarker(_defaultLatLng);
    if (mounted) {
      setState(() {
        _markers.add(marker);
      });
    }
  }

  Future<Marker> _createMarker(LatLng position) async {
    final icon = await _createCustomMarkerIcon();
    return Marker(
      markerId: const MarkerId('selected-location'),
      position: position,
      icon: icon,
      // icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueAzure),
    );
  }

  Future<void> _updateMapLocation(LatLng latLng) async {
    final marker = await _createMarker(latLng);
    setState(() {
      _selectedLatLng = latLng;
      _markers
        ..clear()
        ..add(marker);
    });
    _mapController?.animateCamera(CameraUpdate.newLatLngZoom(latLng, 15));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    // Only initialize once
    if (_hasInitialized) return;
    _hasInitialized = true;

    // Check route arguments to see if we're coming from AddLocationView
    final routeArgs = ModalRoute.of(context)?.settings.arguments;
    final isFromAddLocationView =
        routeArgs is Map<String, dynamic> &&
        routeArgs['fromAddLocationView'] == true;
    // Edit mode: opened from the address summary to update an existing address.
    // We must NOT reset the cubit (state is already pre-filled) and we want the
    // fields editable and populated.
    final isEditMode =
        routeArgs is Map<String, dynamic> && routeArgs['isEditMode'] == true;

    // Only init (reset) if NOT coming from AddLocationView and NOT editing.
    // If coming from AddLocationView, state is already set with the location data
    if (!isFromAddLocationView && !isEditMode) {
      context.read<CurrentResidenceCubit>().init();
    }

    // Edit mode: pull saved data, pre-fill controllers, keep fields editable.
    if (isEditMode) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final cubit = context.read<CurrentResidenceCubit>();
        final saved = context.read<AccountDetailsCubit>().getCurrentResidence();
        if (saved != null) {
          cubit.autoFillCurrentResidence(saved);
        }
        final s = cubit.state;
        if (s.streetAddress?.isNotEmpty == true) {
          streetAddressController.text = s.streetAddress!;
        }
        if (s.aptOrUnit?.isNotEmpty == true) {
          aptOrUnitController.text = s.aptOrUnit!;
        }
        if (s.city?.isNotEmpty == true) cityController.text = s.city!;
        if (s.province?.isNotEmpty == true) {
          provinceController.text = s.province!;
        }
        if (s.postalCode?.isNotEmpty == true) {
          postalCodeController.text = s.postalCode!;
        }
        if (s.country?.isNotEmpty == true) countryController.text = s.country!;

        // Build the location search field text from the saved components.
        final searchParts = <String>[
          if (s.streetAddress?.isNotEmpty == true) s.streetAddress!,
          if (s.city?.isNotEmpty == true) s.city!,
          if (s.province?.isNotEmpty == true) s.province!,
          if (s.country?.isNotEmpty == true) s.country!,
        ];
        if (searchParts.isNotEmpty) {
          controller.text = searchParts.join(', ');
        }

        // Keep all fields editable so the user can update existing info.
        streetAddressEnabled = true;
        cityEnabled = true;
        provinceEnabled = true;
        postalCodeEnabled = true;
        countryEnabled = true;

        if (mounted) setState(() {});
      });
      return;
    }

    // Check for passed location data from AddLocationView and update from state
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final cubit = context.read<CurrentResidenceCubit>();
      final state = cubit.state;

      // Check if data is from AddLocationView
      if (isFromAddLocationView) {
        print(
          '=== CurrentResidenceView1: Received data from AddLocationView ===',
        );
        print('Selected Location: ${routeArgs['selectedLocation'] ?? "null"}');
        print('Street Address from state: ${state.streetAddress ?? "null"}');
        print('City from state: ${state.city ?? "null"}');
        print('Province from state: ${state.province ?? "null"}');
        print('Postal Code from state: ${state.postalCode ?? "null"}');
        print('Country from state: ${state.country ?? "null"}');
        print('Apt/Unit from state: ${state.aptOrUnit ?? "null"}');
        print(
          '===============================================================',
        );

        // Update Google Places controller from route arguments
        final selectedLocation = routeArgs['selectedLocation'] as String?;
        if (selectedLocation != null && selectedLocation.isNotEmpty) {
          controller.text = selectedLocation;
          controller.selection = TextSelection.fromPosition(
            TextPosition(offset: selectedLocation.length),
          );
          print('Google Places controller updated: $selectedLocation');
        }

        // Update map with lat/lng from arguments
        final latitude = routeArgs['latitude'] as double?;
        final longitude = routeArgs['longitude'] as double?;
        if (latitude != null && longitude != null) {
          _updateMapLocation(LatLng(latitude, longitude));
          print('Map updated with location: $latitude, $longitude');
          _fetchPostalFromLatLng(latitude, longitude);
        }

        // Update individual field controllers from cubit state
        // Use a delay to ensure state is fully updated after navigation
        Future.delayed(const Duration(milliseconds: 300), () {
          final currentState = cubit.state;

          print('=== Auto-filling all fields from cubit state ===');
          print('Current state values:');
          print('  Street Address: ${currentState.streetAddress ?? "null"}');
          print('  City: ${currentState.city ?? "null"}');
          print('  Province: ${currentState.province ?? "null"}');
          print('  Postal Code: ${currentState.postalCode ?? "null"}');
          print('  Country: ${currentState.country ?? "null"}');
          print('  Apt/Unit: ${currentState.aptOrUnit ?? "null"}');

          // Update Street Address and disable it
          if (currentState.streetAddress != null &&
              currentState.streetAddress!.isNotEmpty) {
            streetAddressController.text = currentState.streetAddress!;
            streetAddressEnabled = false; // Disable to show grey background
            print(
              '✓ Street Address filled: ${currentState.streetAddress} (disabled)',
            );
          } else {
            print('✗ Street Address: empty');
          }

          // Update City and disable it
          if (currentState.city != null && currentState.city!.isNotEmpty) {
            cityController.text = currentState.city!;
            cityEnabled = false; // Disable to show grey background
            print('✓ City filled: ${currentState.city} (disabled)');
          } else {
            print('✗ City: empty');
          }

          // Update Province and disable it
          if (currentState.province != null &&
              currentState.province!.isNotEmpty) {
            provinceController.text = currentState.province!;
            provinceEnabled = false; // Disable to show grey background
            print('✓ Province filled: ${currentState.province} (disabled)');
          } else {
            print('✗ Province: empty');
          }

          // Update Postal Code and disable it
          if (currentState.postalCode != null &&
              currentState.postalCode!.isNotEmpty) {
            postalCodeController.text = currentState.postalCode!;
            postalCodeEnabled = false; // Disable to show grey background
            print(
              '✓ Postal Code filled: ${currentState.postalCode} (disabled)',
            );
          } else {
            print('✗ Postal Code: empty');
          }

          // Update Country and disable it
          if (currentState.country != null &&
              currentState.country!.isNotEmpty) {
            countryController.text = currentState.country!;
            countryEnabled = false; // Disable to show grey background
            print('✓ Country filled: ${currentState.country} (disabled)');
          } else {
            print('✗ Country: empty');
          }

          // Apt/Unit is optional - only fill if available (but keep it enabled)
          if (currentState.aptOrUnit != null &&
              currentState.aptOrUnit!.isNotEmpty) {
            aptOrUnitController.text = currentState.aptOrUnit!;
            // Apt/Unit stays enabled as it's optional and user might want to edit
            print('✓ Apt/Unit filled: ${currentState.aptOrUnit} (enabled)');
          } else {
            // Clear Apt/Unit if not available (it's optional)
            aptOrUnitController.clear();
            print('○ Apt/Unit: empty (optional - not required)');
          }

          print(
            '=== All fields auto-filled from state (auto-filled fields are disabled) ===',
          );
          setState(() {});
        });
      } else {
        // No data from AddLocationView - values will come from BlocListener
        print(
          '=== CurrentResidenceView1: No data from AddLocationView, using state ===',
        );
        print('Street Address from state: ${state.streetAddress ?? "null"}');
        print('City from state: ${state.city ?? "null"}');
        print('Province from state: ${state.province ?? "null"}');
        print('Postal Code from state: ${state.postalCode ?? "null"}');
        print('Country from state: ${state.country ?? "null"}');
        print('Apt/Unit from state: ${state.aptOrUnit ?? "null"}');
        print(
          '===============================================================',
        );
      }
    });
  }

  void _autoFillFromGooglePlaces(Prediction prediction) {
    String description = prediction.description ?? '';
    List<String> parts =
        description.split(',').map((part) => part.trim()).toList();

    // Helper function to check if a string looks like a street address
    bool isStreetAddress(String text) {
      // Check if it contains numbers (street numbers) or common street indicators
      return text.contains(RegExp(r'\d')) ||
          text.toLowerCase().contains('street') ||
          text.toLowerCase().contains('avenue') ||
          text.toLowerCase().contains('road') ||
          text.toLowerCase().contains('drive') ||
          text.toLowerCase().contains('lane') ||
          text.toLowerCase().contains('boulevard') ||
          text.toLowerCase().contains('way') ||
          text.toLowerCase().contains('place') ||
          text.toLowerCase().contains('court') ||
          text.toLowerCase().contains('circle') ||
          text.toLowerCase().contains('crescent');
    }

    // Helper function to check if a string looks like a city
    bool _isCity(String text) {
      // Cities usually don't contain numbers and are not too short
      return text.length > 2 &&
          !text.contains(RegExp(r'\d')) &&
          !text.contains(RegExp(r'^[A-Z]{2}$')); // Not a province code
    }

    // Helper function to check if a string looks like a province/state
    bool _isProvince(String text) {
      // Province codes are usually 2 letters
      return text.length == 2 && text.contains(RegExp(r'^[A-Z]{2}$'));
    }

    // Helper function to check if a string looks like a country
    bool _isCountry(String text) {
      List<String> countryNames = [
        'India',
        'Canada',
        'United States',
        'United Kingdom',
        'Australia',
        'Germany',
        'France',
        'Japan',
        'China',
        'Brazil',
        'Mexico',
        'Italy',
        'Spain',
        'Netherlands',
        'Sweden',
        'Norway',
        'Denmark',
        'Finland',
        'Switzerland',
        'Austria',
        'Belgium',
        'Poland',
        'Russia',
        'South Korea',
        'Thailand',
        'Singapore',
        'Malaysia',
        'Indonesia',
        'Philippines',
        'Vietnam',
        'New Zealand',
        'South Africa',
        'Egypt',
        'Nigeria',
        'Kenya',
        'Argentina',
        'Chile',
        'Colombia',
        'Peru',
        'Venezuela',
        'Uruguay',
        'Paraguay',
        'Bolivia',
        'Ecuador',
        'Guyana',
        'Suriname',
        'French Guiana',
      ];
      return countryNames.contains(text);
    }

    // Process each part and determine what it is
    String? streetAddress;
    String? city;
    String? province;
    String? country;

    for (int i = 0; i < parts.length; i++) {
      String part = parts[i];
      print('Processing part $i: "$part"');

      if (isStreetAddress(part) && streetAddress == null) {
        streetAddress = part;
        print('Identified as street address: $part');
      } else if (_isCity(part) && city == null) {
        city = part;
        print('Identified as city: $part');
      } else if (_isProvince(part) && province == null) {
        province = part;
        print('Identified as province: $part');
      } else if (_isCountry(part) && country == null) {
        country = part;
        print('Identified as country: $part');
      } else if (i == parts.length - 1 && country == null) {
        // Last part is usually country if not identified yet
        country = part;
        print('Identified as country (last part): $part');
      }
    }

    // Handle street address
    if (streetAddress != null && streetAddress.isNotEmpty) {
      streetAddressController.text = streetAddress;
      context.read<CurrentResidenceCubit>().onStreetAddressChanged(
        streetAddress,
      );
      streetAddressEnabled = false; // Disable to show grey
      print('Street address auto-filled: $streetAddress');
    } else {
      streetAddressController.clear();
      context.read<CurrentResidenceCubit>().onStreetAddressChanged('');
      streetAddressEnabled = true; // Enable for manual entry
      print('Street address cleared - user can enter manually');
    }

    // Handle city
    if (city != null && city.isNotEmpty) {
      cityController.text = city;
      context.read<CurrentResidenceCubit>().onCityChanged(city);
      cityEnabled = false; // Disable to show grey
      print('City auto-filled: $city');
    } else {
      cityController.clear();
      context.read<CurrentResidenceCubit>().onCityChanged('');
      cityEnabled = true; // Enable for manual entry
      print('City cleared - user can enter manually');
    }

    // Handle province
    if (province != null && province.isNotEmpty) {
      provinceController.text = province;
      context.read<CurrentResidenceCubit>().onProvinceChanged(province);
      provinceEnabled = false; // Disable to show grey
      print('Province auto-filled: $province');
    } else {
      provinceController.clear();
      context.read<CurrentResidenceCubit>().onProvinceChanged('');
      provinceEnabled = true; // Enable for manual entry
      print('Province cleared - user can enter manually');
    }

    // Extract postal code
    _extractPostalCodeFromPrediction(prediction);

    // Handle country
    if (country != null && country.isNotEmpty) {
      countryController.text = country;
      context.read<CurrentResidenceCubit>().onCountryChanged(country);
      countryEnabled = false; // Disable to show grey
      print('Country auto-filled: $country');
    } else {
      countryController.clear();
      context.read<CurrentResidenceCubit>().onCountryChanged('');
      countryEnabled = true; // Enable for manual entry
      print('Country cleared - user can enter manually');
    }

    // Update the state to reflect disabled fields
    setState(() {});
  }

  void _extractPostalCodeFromPrediction(Prediction prediction) {
    print('=== Extracting postal code from prediction ===');
    print('Prediction description: ${prediction.description}');

    // Extract postal code from the prediction description
    // Canadian: A1A 1A1, US ZIP: 12345 or 12345-6789
    final canadianRegex = RegExp(r'\b[A-Za-z]\d[A-Za-z]\s?\d[A-Za-z]\d\b');
    final usZipRegex = RegExp(r'\b\d{5}(?:-\d{4})?\b');

    String? postalCode =
        canadianRegex.firstMatch(prediction.description ?? '')?.group(0) ??
        usZipRegex.firstMatch(prediction.description ?? '')?.group(0);

    if (postalCode != null) {
      // Normalize Canadian format to include space; keep US ZIP as-is
      final isCanadian = canadianRegex.hasMatch(postalCode);
      if (isCanadian) {
        postalCode = postalCode.replaceAll(' ', '');
        if (postalCode.length == 6) {
          postalCode =
              '${postalCode.substring(0, 3)} ${postalCode.substring(3)}';
        }
      }

      print('Extracted postal code: $postalCode');

      // Update the postal code controller
      postalCodeController.text = postalCode;

      // Update the cubit state
      context.read<CurrentResidenceCubit>().onPostalCodeChanged(postalCode);

      // Disable the field to show grey appearance
      postalCodeEnabled = false;

      print('Postal code updated in controller and cubit');
    } else {
      // Clear field if no postal code found
      postalCodeController.clear();
      context.read<CurrentResidenceCubit>().onPostalCodeChanged('');
      postalCodeEnabled = true; // Enable for manual entry
      print('Postal code cleared - user can enter manually');
    }
  }

  Future<void> _fetchPostalFromLatLng(double lat, double lng) async {
    try {
      final res = await Dio().get(
        'https://maps.googleapis.com/maps/api/geocode/json',
        queryParameters: {'latlng': '$lat,$lng', 'key': googleApiKey},
      );
      final results = res.data['results'];
      print('=== Fetching address details from lat/lng ===');
      print('Response: $res');
      if (results is List && results.isNotEmpty) {
        final comps = results.first['address_components'];
        if (comps is List) {
          String? postalCode;
          String? country;
          String? city;
          String? province;
          String? streetAddress;

          for (final comp in comps) {
            final types = (comp['types'] as List?)?.cast<String>() ?? const [];
            final longName = comp['long_name'] as String?;

            if (types.contains('postal_code') && postalCode == null) {
              postalCode = longName;
            } else if (types.contains('country') && country == null) {
              country = longName;
            } else if (types.contains('locality') && city == null) {
              city = longName;
            } else if (types.contains('administrative_area_level_1') &&
                province == null) {
              province = longName;
            } else if (types.contains('route') && streetAddress == null) {
              streetAddress = longName;
            }
          }

          // Update postal code
          if (postalCode != null && postalCode.isNotEmpty) {
            postalCodeController.text = postalCode;
            context.read<CurrentResidenceCubit>().onPostalCodeChanged(
              postalCode,
            );
            setState(() {
              postalCodeEnabled = false;
            });
            print('✓ Postal code updated from geocoding: $postalCode');
          }

          // Update country (most important fix)
          if (country != null && country.isNotEmpty) {
            countryController.text = country;
            context.read<CurrentResidenceCubit>().onCountryChanged(country);
            setState(() {
              countryEnabled = false;
            });
            print('✓ Country updated from geocoding: $country');
          }

          // Update city if not already set or if current value seems wrong
          if (city != null && city.isNotEmpty) {
            final currentCity = cityController.text;
            // Only update if current city looks like a sublocality (e.g., "Sector 43-A")
            if (currentCity.isEmpty ||
                currentCity.contains('Sector') ||
                currentCity.contains('sublocality')) {
              cityController.text = city;
              context.read<CurrentResidenceCubit>().onCityChanged(city);
              setState(() {
                cityEnabled = false;
              });
              print('✓ City updated from geocoding: $city');
            }
          }

          // Update province if not already set or if current value seems wrong
          if (province != null && province.isNotEmpty) {
            final currentProvince = provinceController.text;
            // Only update if current province looks like a sublocality (e.g., "Sector 43")
            if (currentProvince.isEmpty ||
                currentProvince.contains('Sector') ||
                currentProvince.contains('sublocality')) {
              provinceController.text = province;
              context.read<CurrentResidenceCubit>().onProvinceChanged(province);
              setState(() {
                provinceEnabled = false;
              });
              print('✓ Province updated from geocoding: $province');
            }
          }
        }
      }
    } catch (e) {
      print('Error fetching address from lat/lng: $e');
    }
  }

  // Helper method to handle form submission
  void _handleFormSubmit() {
    final state = context.read<CurrentResidenceCubit>().state;
    if (context.read<CurrentResidenceCubit>().isForm1Valid &&
        controller.text.isNotEmpty &&
        !state.isLoading) {
      // prevent double clicks during loading
      context.read<CurrentResidenceCubit>().onNextButton1Pressed(context);
    } else if (!state.isLoading) {
      context.read<CurrentResidenceCubit>().validateForm1(controller);
    }
  }

  @override
  void dispose() {
    controller.dispose();
    aptOrUnitController.dispose();
    streetAddressController.dispose();
    cityController.dispose();
    provinceController.dispose();
    postalCodeController.dispose();
    countryController.dispose();

    // Dispose FocusNodes
    googlePlacesFocusNode.removeListener(_updateKeyboardVisibility);
    aptOrUnitFocusNode.removeListener(_updateKeyboardVisibility);
    streetAddressFocusNode.removeListener(_updateKeyboardVisibility);
    cityFocusNode.removeListener(_updateKeyboardVisibility);
    provinceFocusNode.removeListener(_updateKeyboardVisibility);
    postalCodeFocusNode.removeListener(_updateKeyboardVisibility);
    countryFocusNode.removeListener(_updateKeyboardVisibility);
    googlePlacesFocusNode.dispose();
    aptOrUnitFocusNode.dispose();
    streetAddressFocusNode.dispose();
    cityFocusNode.dispose();
    provinceFocusNode.dispose();
    postalCodeFocusNode.dispose();
    countryFocusNode.dispose();

    // Dispose map controller
    _mapController?.dispose();

    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CurrentResidenceCubit, CurrentResidenceState>(
      listener: (context, state) {
        print('=== BlocListener triggered ===');
        print('State streetAddress: "${state.streetAddress ?? "empty"}"');
        print('Controller streetAddress: "${streetAddressController.text}"');

        // Update controllers when state changes from auto-fill or Google Places selection
        if (state.streetAddress != null &&
            state.streetAddress != streetAddressController.text) {
          streetAddressController.text = state.streetAddress!;
          print(
            'Updated Street Address Controller: ${streetAddressController.text}',
          );
        }
        if (state.city != null && state.city != cityController.text) {
          cityController.text = state.city!;
          print('Updated City Controller: ${cityController.text}');
        }
        if (state.province != null &&
            state.province != provinceController.text) {
          provinceController.text = state.province!;
          print('Updated Province Controller: ${provinceController.text}');
        }
        if (state.postalCode != null &&
            state.postalCode != postalCodeController.text) {
          postalCodeController.text = state.postalCode!;
          print('Updated Postal Code Controller: ${postalCodeController.text}');
        }
        if (state.country != null && state.country != countryController.text) {
          countryController.text = state.country!;
          print('Updated Country Controller: ${countryController.text}');
        }
        if (state.aptOrUnit != null &&
            state.aptOrUnit != aptOrUnitController.text) {
          aptOrUnitController.text = state.aptOrUnit!;
          print('Updated Apt/Unit Controller: ${aptOrUnitController.text}');
        }

        // Update Google Places controller when all address fields are filled (from AddLocationView)
        // Build full address from state components
        if (state.streetAddress != null &&
            state.streetAddress!.isNotEmpty &&
            state.city != null &&
            state.city!.isNotEmpty &&
            state.province != null &&
            state.province!.isNotEmpty &&
            state.country != null &&
            state.country!.isNotEmpty) {
          String fullAddress = state.streetAddress!;
          if (state.aptOrUnit != null && state.aptOrUnit!.isNotEmpty) {
            fullAddress += ', ${state.aptOrUnit!}';
          }
          fullAddress += ', ${state.city!}';
          fullAddress += ', ${state.province!}';
          if (state.postalCode != null && state.postalCode!.isNotEmpty) {
            fullAddress += ' ${state.postalCode!}';
          }
          fullAddress += ', ${state.country!}';

          // Only update if it's different to avoid overwriting user input
          if (controller.text != fullAddress) {
            controller.text = fullAddress;
            controller.selection = TextSelection.fromPosition(
              TextPosition(offset: fullAddress.length),
            );
            print('Updated Google Places Controller: $fullAddress');

            // Disable fields when auto-filled from AddLocationView
            if (!streetAddressEnabled && !cityEnabled && !provinceEnabled) {
              // Fields are already disabled, just ensure they stay disabled
            } else {
              // First time auto-fill - disable the fields
              streetAddressEnabled = false;
              cityEnabled = false;
              provinceEnabled = false;
              postalCodeEnabled = false;
              countryEnabled = false;
            }
          }
        }
      },
      builder: (context, state) {
        var border = OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(
            color:
                state.locationError != null
                    ? AppColors.errorColor
                    // : controller.text.isNotEmpty
                    // ? AppColors.lightText
                    : AppColors.backButtonBorderColor,
            width: 1.5,
          ),
        );

        return Scaffold(
          resizeToAvoidBottomInset: false,
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).currentResidenceTitle,
          ),
          body: BlocBuilder<CurrentResidenceCubit, CurrentResidenceState>(
            builder: (context, state) {
              return Stack(
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 14.w),
                    child: Column(
                      children: [
                        Expanded(
                          child: ListView(
                            // resizeToAvoidBottomInset is false so the list isn't
                            // shrunk by the keyboard. Add the keyboard inset
                            // (minus a little) to the bottom so a focused field
                            // can scroll clear of the keyboard and the toolbar.
                            padding: EdgeInsets.only(
                              bottom: (MediaQuery.of(
                                        context,
                                      ).viewInsets.bottom -
                                      40.h)
                                  .clamp(0.0, double.infinity),
                            ),
                            children: [
                              20.verticalSpace,
                              // Text(
                              //   "Current address",
                              //   style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                              // ),
                              // 16.verticalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).currentResidenceYourLocation,
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor2,
                                ),
                              ),
                              8.verticalSpace,
                              GooglePlaceAutoCompleteTextField(
                                focusNode: googlePlacesFocusNode,
                                showError: false,
                                textEditingController: controller,
                                googleAPIKey: googleApiKey,

                                inputDecoration: InputDecoration(
                                  border: border,
                                  disabledBorder: border,
                                  focusedBorder: border,
                                  enabledBorder: border,
                                  errorBorder: border,
                                  focusedErrorBorder: border,

                                  suffixIcon: SizedBox(
                                    height: 38.h,
                                    width: 38.w,
                                    child: Center(
                                      child: SvgIcon(
                                        assetPath: ImagePath.googleMapPinIcon,
                                        height: 38.h,
                                        width: 38.w,
                                      ),
                                    ),
                                  ),
                                ),
                                boxDecoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12.r),
                                  // border: Border.all(
                                  //   color: AppColors.backButtonBorderColor,
                                  //   width: 1,
                                  // ),
                                ),
                                itemClick: (Prediction prediction) {
                                  controller.text =
                                      prediction.description ?? '';
                                  controller
                                      .selection = TextSelection.fromPosition(
                                    TextPosition(
                                      offset:
                                          (prediction.description?.length ?? 0),
                                    ),
                                  );
                                  context
                                      .read<CurrentResidenceCubit>()
                                      .onSelectGooglePlace(prediction);

                                  // Auto-fill all fields with new Google Places data
                                  _autoFillFromGooglePlaces(prediction);

                                  // Update map with selected location
                                  final lat = double.tryParse(
                                    prediction.lat ?? '',
                                  );
                                  final lng = double.tryParse(
                                    prediction.lng ?? '',
                                  );
                                  if (lat != null && lng != null) {
                                    _updateMapLocation(LatLng(lat, lng));
                                    _fetchPostalFromLatLng(lat, lng);
                                  }

                                  // After selecting from Google Places, move focus to Apt/Unit field
                                  FocusScope.of(
                                    context,
                                  ).requestFocus(aptOrUnitFocusNode);
                                },
                                getPlaceDetailWithLatLng: (
                                  Prediction prediction,
                                ) {
                                  controller.text =
                                      prediction.description ?? '';
                                  controller
                                      .selection = TextSelection.fromPosition(
                                    TextPosition(
                                      offset:
                                          (prediction.description?.length ?? 0),
                                    ),
                                  );
                                  context
                                      .read<CurrentResidenceCubit>()
                                      .onSelectGooglePlace(prediction);

                                  _autoFillFromGooglePlaces(prediction);

                                  final lat = double.tryParse(
                                    prediction.lat ?? '',
                                  );
                                  final lng = double.tryParse(
                                    prediction.lng ?? '',
                                  );
                                  if (lat != null && lng != null) {
                                    _updateMapLocation(LatLng(lat, lng));
                                    _fetchPostalFromLatLng(lat, lng);
                                  }

                                  FocusScope.of(
                                    context,
                                  ).requestFocus(aptOrUnitFocusNode);
                                },
                                itemBuilder: (
                                  context,
                                  index,
                                  Prediction prediction,
                                ) {
                                  return Container(
                                    padding: EdgeInsets.all(10),
                                    child: Row(
                                      children: [
                                        Icon(Icons.location_on),
                                        SizedBox(width: 7),
                                        Expanded(
                                          child: Text(
                                            prediction.description ?? "",
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                },
                                seperatedBuilder: Divider(),
                                placeType: PlaceType.geocode,
                                isLatLngRequired: true,
                                isCrossBtnShown: false,
                              ),
                              24.verticalSpace,
                              MyAccountTextField(
                                hasError:
                                    state.streetAddressError != null &&
                                    state.streetAddressError!.isError,
                                controller: streetAddressController,
                                focusNode: streetAddressFocusNode,
                                isEnabled: streetAddressEnabled,
                                textInputAction: TextInputAction.next,
                                backgroundColor: AppColors.dividerColor,
                                borderColor: AppColors.dividerColor,
                                onSubmitted: (_) {
                                  // Move focus to city field
                                  FocusScope.of(
                                    context,
                                  ).requestFocus(cityFocusNode);
                                },
                                labelWidget: RichText(
                                  text: TextSpan(
                                    text:
                                        AppLocalizations.of(
                                          context,
                                        ).currentResidenceStreetAddress,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.subTextColor2,
                                    ),
                                    children: [],
                                  ),
                                ),
                                onTap: () {
                                  setState(() {
                                    // Always enable when tapped, regardless of current state
                                    streetAddressEnabled = true;
                                  });
                                },
                                onChanged: (value) {
                                  context
                                      .read<CurrentResidenceCubit>()
                                      .onStreetAddressChanged(value);
                                },
                              ),

                              24.verticalSpace,
                              Row(
                                children: [
                                  Expanded(
                                    child: MyAccountTextField(
                                      hasError:
                                          state.aptOrUnitError != null &&
                                          state.aptOrUnitError!.isError,
                                      controller: aptOrUnitController,
                                      focusNode: aptOrUnitFocusNode,
                                      isEnabled: true,
                                      // Force always enabled
                                      textInputAction: TextInputAction.next,
                                      onSubmitted: (_) {
                                        // Move focus to street address field
                                        FocusScope.of(
                                          context,
                                        ).requestFocus(streetAddressFocusNode);
                                      },
                                      labelWidget: RichText(
                                        text: TextSpan(
                                          text:
                                              AppLocalizations.of(
                                                context,
                                              ).currentResidenceAptUnitNumber,
                                          style: AppTextStyleSU.regular16(
                                            AppColors.subTextColor2,
                                          ),
                                          children: [
                                            // Show asterisk if property type is Condominium or Apartment
                                            if (state.selectedPropertyType ==
                                                    "Condominium" ||
                                                state.selectedPropertyType ==
                                                    "Apartment")
                                              TextSpan(
                                                text: " *",
                                                style: AppTextStyleSU.regular16(
                                                  AppColors.errorColor,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                      onChanged: (value) {
                                        context
                                            .read<CurrentResidenceCubit>()
                                            .onAptOrUnitChanged(value);
                                      },
                                    ),
                                  ),
                                  16.horizontalSpace,
                                  Expanded(
                                    child: MyAccountTextField(
                                      hasError:
                                          state.cityError != null &&
                                          state.cityError!.isError,
                                      controller: cityController,
                                      focusNode: cityFocusNode,
                                      isEnabled: cityEnabled,
                                      labelText:
                                          AppLocalizations.of(
                                            context,
                                          ).currentResidenceCityLabel,
                                      backgroundColor: AppColors.dividerColor,
                                      borderColor: AppColors.dividerColor,
                                      labelTextSize: 16.sp,
                                      textInputAction: TextInputAction.next,
                                      onSubmitted: (_) {
                                        // Move focus to province field
                                        FocusScope.of(
                                          context,
                                        ).requestFocus(provinceFocusNode);
                                      },
                                      onTap: () {
                                        setState(() {
                                          // Always enable when tapped, regardless of current state
                                          cityEnabled = true;
                                        });
                                      },
                                      onChanged: (value) {
                                        print(
                                          '=== City field changed to: "$value" ===',
                                        );
                                        print(
                                          '=== City field isEnabled: ${state.cityIsDisabled == false} ===',
                                        );
                                        print(
                                          '=== City field cityIsDisabled: ${state.cityIsDisabled} ===',
                                        );
                                        context
                                            .read<CurrentResidenceCubit>()
                                            .onCityChanged(value);
                                      },
                                    ),
                                  ),
                                ],
                              ),

                              24.verticalSpace,
                              MyAccountTextField(
                                hasError:
                                    state.postalCodeError != null &&
                                    state.postalCodeError!.isError,
                                controller: postalCodeController,
                                focusNode: postalCodeFocusNode,
                                isEnabled: postalCodeEnabled,
                                textInputAction: TextInputAction.next,
                                onSubmitted: (_) {
                                  // Move focus to country field
                                  FocusScope.of(
                                    context,
                                  ).requestFocus(countryFocusNode);
                                },
                                backgroundColor: AppColors.dividerColor,
                                borderColor: AppColors.dividerColor,
                                labelWidget: RichText(
                                  text: TextSpan(
                                    text:
                                        AppLocalizations.of(
                                          context,
                                        ).currentResidencePostalZipCode,
                                    style: AppTextStyleSU.regular16(
                                      AppColors.subTextColor2,
                                    ),
                                    children: [
                                      // TextSpan(
                                      //   text: " (Format: A1A 1A1)",
                                      //   style: AppTextStyleSU.regular14(
                                      //     AppColors.lightText,
                                      //   ).copyWith(fontStyle: FontStyle.italic),
                                      // ),
                                    ],
                                  ),
                                ),
                                onChanged: (value) {
                                  context
                                      .read<CurrentResidenceCubit>()
                                      .onPostalCodeChanged(value);
                                },
                              ),

                              24.verticalSpace,
                              Row(
                                children: [
                                  Expanded(
                                    child: MyAccountTextField(
                                      hasError:
                                          state.provinceError != null &&
                                          state.provinceError!.isError,
                                      controller: provinceController,
                                      focusNode: provinceFocusNode,
                                      isEnabled: provinceEnabled,
                                      labelText:
                                          AppLocalizations.of(
                                            context,
                                          ).currentResidenceProvinceTerritory,
                                      labelTextSize: 16.sp,
                                      backgroundColor: AppColors.dividerColor,
                                      borderColor: AppColors.dividerColor,
                                      textInputAction: TextInputAction.next,
                                      onSubmitted: (_) {
                                        // Move focus to postal code field
                                        FocusScope.of(
                                          context,
                                        ).requestFocus(postalCodeFocusNode);
                                      },
                                      onTap: () {
                                        setState(() {
                                          // Always enable when tapped, regardless of current state
                                          provinceEnabled = true;
                                        });
                                      },
                                      onChanged: (value) {
                                        context
                                            .read<CurrentResidenceCubit>()
                                            .onProvinceChanged(value);
                                      },
                                    ),
                                  ),
                                  16.horizontalSpace,
                                  Expanded(
                                    child: MyAccountTextField(
                                      hasError:
                                          state.countryError != null &&
                                          state.countryError!.isError,
                                      controller: countryController,
                                      focusNode: countryFocusNode,
                                      isEnabled: countryEnabled,
                                      labelText:
                                          AppLocalizations.of(
                                            context,
                                          ).currentResidenceCountry,
                                      labelTextSize: 16.sp,
                                      backgroundColor: AppColors.dividerColor,
                                      borderColor: AppColors.dividerColor,
                                      textInputAction: TextInputAction.done,
                                      onSubmitted: (_) {
                                        // Submit form when done is pressed on last field
                                        _handleFormSubmit();
                                      },
                                      onTap: () {
                                        setState(() {
                                          // Always enable when tapped, regardless of current state
                                          countryEnabled = true;
                                        });
                                      },
                                      onChanged: (value) {
                                        context
                                            .read<CurrentResidenceCubit>()
                                            .onCountryChanged(value);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                              24.verticalSpace,
                              // Google Map Container
                              Center(
                                child: Container(
                                  width: 361.w,
                                  height: 466.h,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(16.r),
                                    border: Border.all(
                                      color: AppColors.backButtonBorderColor,
                                      width: 1.5,
                                    ),
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(16.r),
                                    child: Stack(
                                      children: [
                                        GoogleMap(
                                          initialCameraPosition: CameraPosition(
                                            target: _selectedLatLng,
                                            zoom: 14.7,
                                          ),
                                          markers: _markers,
                                          onMapCreated: (controller) {
                                            _mapController = controller;
                                            Future.microtask(() {
                                              _mapController?.animateCamera(
                                                CameraUpdate.newLatLngZoom(
                                                  _selectedLatLng,
                                                  15,
                                                ),
                                              );
                                            });
                                          },

                                          myLocationButtonEnabled: false,
                                          zoomControlsEnabled: false,
                                          compassEnabled: false,
                                          mapToolbarEnabled: false,
                                          scrollGesturesEnabled: false,
                                          zoomGesturesEnabled: false,
                                          tiltGesturesEnabled: false,
                                          rotateGesturesEnabled: false,
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        16.verticalSpace,
                        AppCommonButtonContainer(
                          height: 50.h,
                          onPressed: () {
                            _handleFormSubmit();
                          },
                          backgroundColor:
                              context
                                          .read<CurrentResidenceCubit>()
                                          .isForm1Valid &&
                                      controller.text.isNotEmpty
                                  ? AppColors.newPrimaryColor
                                  : AppColors.lightWhiteTextColor,
                          text: '',
                          borderRadius: BorderRadius.circular(16.r),
                          child:
                              state.isLoading
                                  ? LoadingIndicator()
                                  : Text(
                                    AppLocalizations.of(
                                      context,
                                    ).currentResidenceNext,
                                    style: AppTextStyleSU.semiBold18(
                                      context
                                                  .read<CurrentResidenceCubit>()
                                                  .isForm1Valid &&
                                              controller.text.isNotEmpty
                                          ? AppColors.textWhiteColor
                                          : AppColors.buttonDisabledColor,
                                    ),
                                  ),
                        ),
                        16.verticalSpace,
                        24.verticalSpace,
                      ],
                    ),
                  ),
                  if (_isKeyboardVisible)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: KeyboardToolbar(
                        inBottomNavigationBar: true,
                        focusNodes: [
                          googlePlacesFocusNode,
                          aptOrUnitFocusNode,
                          streetAddressFocusNode,
                          cityFocusNode,
                          postalCodeFocusNode,
                          provinceFocusNode,
                          countryFocusNode,
                        ],
                        onDone: _handleFormSubmit,
                        doneLabel:
                            AppLocalizations.of(context).currentResidenceNext,
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Future<BitmapDescriptor> _createCustomMarkerIcon() async {
    return await Container(
      // width: 50,
      // height: 50,
      decoration: BoxDecoration(
        // color: AppColors.primaryColor,
        // shape: BoxShape.circle,
        // border: Border.all(color: Colors.white, width: 3),
        // boxShadow: [
        //   BoxShadow(
        //     color: Colors.black.withOpacity(0.3),
        //     blurRadius: 4,
        //     offset: const Offset(0, 2),
        //   ),
        // ],
      ),
      child: Icon(
        Icons.location_on,
        color: AppColors.primaryButtonColor,
        size: 50.sp,
      ),
    ).toBitmapDescriptor(
      logicalSize: const Size(50, 50),
      imageSize: const Size(150, 150),
    );
  }
}
