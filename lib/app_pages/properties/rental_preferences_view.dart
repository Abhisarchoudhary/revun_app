
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/api/api_service/property_services.dart';
import 'package:rypm_app/app_pages/properties/cubit/map_cubit.dart';
import 'package:rypm_app/app_pages/properties/cubit/rental_preferences_cubit.dart';
import 'package:rypm_app/app_pages/properties/cubit/rental_preferences_state.dart';
import 'package:rypm_app/app_pages/properties/widgets/bottom_buttons_widget.dart';
import 'package:rypm_app/app_pages/properties/widgets/counter_section_widget.dart';
import 'package:rypm_app/app_pages/properties/widgets/find_roommate_section_widget.dart';
import 'package:rypm_app/app_pages/properties/widgets/furnished_section_widget.dart';
import 'package:rypm_app/app_pages/properties/widgets/location_section_widget.dart';
import 'package:rypm_app/app_pages/properties/widgets/move_in_date_section_widget.dart';
import 'package:rypm_app/app_pages/properties/widgets/price_section_widget.dart';
import 'package:rypm_app/app_pages/properties/widgets/property_features_section_widget.dart';
import 'package:rypm_app/app_pages/properties/widgets/property_type_section_widget.dart';
import 'package:rypm_app/models/rental_preferences_model.dart';
import 'package:rypm_app/utils/debouncer.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

import '../../common_widget/app_bar_common.dart';
import '../../utils/strings.dart';

class RentalPreferencesView extends StatefulWidget {
  const RentalPreferencesView({super.key});

  @override
  State<RentalPreferencesView> createState() => _RentalPreferencesViewState();
}

class _RentalPreferencesViewState extends State<RentalPreferencesView> {
  // Global key for location section widget
  final GlobalKey<LocationSectionWidgetState> _locationSectionKey =
  GlobalKey<LocationSectionWidgetState>();
  final Debouncer _debouncer = Debouncer(milliseconds: 2000);

  // Property features data mapped to model field names
  final Map<String, Map<String, String>> propertyFeatures = {
    "Parking & Transportation": {
      "Remote garage": "remoteGarage",
      "Visitors parking": "visitorParking",
      "Parking garage": "parkingGarage",
      "Subway access": "subwayAccess",
      "Bus transit": "busTransit",
      "Car wash": "carWash",
      "EV charging station": "evChargingStation",
      "Bike storage": "bikeStorage",
      "Parking security": "parkingSecurity",
      "Wheelchair Access": "wheelchairAccess",
    },
    "Outdoor Amenities": {
      "Barbecue area": "barbecueArea",
      "Rooftop Patio": "rooftopPatio",
      "Outdoor Pool": "outdoorPool",
      "Outdoor Games": "outdoorGames",
      "Patio": "patio",
      "Child Play Area": "childPlayArea",
      "Cabanas": "cabanas",
      "Fire pit": "firePit",
      "Jacuzzi": "jacuzzi",
      "Garden/Lawn": "gardenLawn",
      "Sports Facilities": "sportsFacility",
      "Outdoor light": "outdoorLight",
      "Fencing": "fencing",
    },
    "Recreational Amenities": {
      "Meeting room": "meetingRoom",
      "Gym": "gym",
      "Games room": "gameRoom",
      "Library": "dataLibrary",
      "Billiards room": "billiardsRoom",
      "Steam room": "steamRoom",
      "Basketball": "basketball",
      "Indoor pool": "indoorPool",
      "Piano lounge": "pianoLounge",
      "Child play area": "childPlayArea",
      "Golf Range": "golfRange",
      "Yoga/Pilates Room": "yogaPilatesRoom",
      "Rec Room": "recRoom",
      "Party room": "partyRoom",
      "Movie room": "movieRoom",
      "Whirlpool": "whirlpool",
      "Sauna": "sauna",
      "Outdoor pool": "outdoorPool",
      "Tennis": "tennis",
      "Bowling alley": "bowlingAlley",
      "Mini Bar": "miniBar",
    },
    "Laundry & HVAC": {
      "Central HVAC": "centralHVAC",
      "Heating &\nA/C Unit": "heatingAndAcUnit",
      "Washer & Dryer": "washerAndDryer",
      "Water Heater Tank": "waterHeaterTank",
    },
    // "Building Features": {
    //   "Keyless entry": "keylessEntry",
    //   "Buzzer system": "buzzerSystem",
    //   "Onsite staff": "onsiteStaff",
    //   "Elevator": "elevator",
    //   "Security onsite": "securityOnsite",
    //   "Concierge service": "conciergeService",
    //   "Bicycle storage": "bicycleStorage",
    //   "Guest suite": "guestSuite",
    //   "Laundry facility": "laundryFacility",
    //   "Lawn snow": "lawnSnow",
    //   "Pet spa": "petSpa",
    // },
  };

  // Included Utilities data mapped to model field names
  final Map<String, Map<String, String>> includedUtilities = {
    "Included Utilities": {
      "Electricity": "electricityNotCoveredByRent",
      "Water": "waterNotCoveredByRent",
      "Gas": "gasNotCoveredByRent",
      "Hot water tank": "hotWaterTankNotCoveredByRent",
      "Internet": "internetNotCoveredByRent",
      "Cable TV": "cableTvNotCoveredByRent",
    },
  };

  @override
  void initState() {
    super.initState();
    // Load initial data from MapCubit
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mapState = context.read<MapCubit>().state;

      // Create initial Data object based on mapState
      final initialData = RentalPreferencesData(
        id: null,
        tenantId: null,
        priceMin: mapState.currentRangeValues?.start.toInt() ?? 1500,
        priceMax: mapState.currentRangeValues?.end.toInt() ?? 9999,
        bedrooms: mapState.bedroom ?? "Any",
        bathrooms: mapState.bathroom ?? "Any",
        parking: mapState.parking ?? "Any",
        propertyType: mapState.selectedPropertyTypes,
        moveInDate: mapState.moveInDate,
        furnished: false,
        city: "",
        localities: [],
        // Initialize all boolean fields to false
        remoteGarage: false,
        visitorParking: false,
        parkingGarage: false,
        subwayAccess: false,
        busTransit: false,
        carWash: false,
        evChargingStation: false,
        bikeStorage: false,
        parkingSecurity: false,
        wheelchairAccess: false,
        barbecueArea: false,
        rooftopPatio: false,
        outdoorPool: false,
        outdoorGames: false,
        patio: false,
        childPlayArea: false,
        cabanas: false,
        firePit: false,
        jacuzzi: false,
        gardenLawn: false,
        sportsFacility: false,
        outdoorLight: false,
        fencing: false,
        meetingRoom: false,
        gym: false,
        gameRoom: false,
        // dataLibrary: false,
        billiardsRoom: false,
        steamRoom: false,
        basketball: false,
        indoorPool: false,
        pianoLounge: false,
        golfRange: false,
        yogaPilatesRoom: false,
        recRoom: false,
        partyRoom: false,
        movieRoom: false,
        whirlpool: false,
        sauna: false,
        tennis: false,
        bowlingAlley: false,
        miniBar: false,
        keylessEntry: false,
        buzzerSystem: false,
        onsiteStaff: false,
        elevator: false,
        securityOnsite: false,
        conciergeService: false,
        bicycleStorage: false,
        guestSuite: false,
        laundryFacility: false,
        lawnSnow: false,
        petSpa: false,
        electricityNotCoveredByRent: false,
        waterNotCoveredByRent: false,
        gasNotCoveredByRent: false,
        hotWaterTankNotCoveredByRent: false,
        centralHVAC: false,
        waterHeaterTank: false,
        washerAndDryer: false,
        heatingAndAcUnit: false,
        internetNotCoveredByRent: false,
        cableTvNotCoveredByRent: false,
        createdAt: null,
        updatedAt: null,
      );

      // context.read<RentalPreferencesCubit>().loadInitialData(initialData);
      loadInitialFilter();
    });
  }

  loadInitialFilter() async {
    final initialData = await PropertyServices.getRentalPreferences();
    context.read<RentalPreferencesCubit>().loadInitialData(initialData?.data);
  }

  // Helper method to get feature value from data model
  bool getFeatureValue(RentalPreferencesData? data, String fieldName) {
    if (data == null) return false;

    switch (fieldName) {
      case "remoteGarage": return data.remoteGarage ?? false;
      case "visitorParking": return data.visitorParking ?? false;
      case "parkingGarage": return data.parkingGarage ?? false;
      case "subwayAccess": return data.subwayAccess ?? false;
      case "busTransit": return data.busTransit ?? false;
      case "carWash": return data.carWash ?? false;
      case "evChargingStation": return data.evChargingStation ?? false;
      case "bikeStorage": return data.bikeStorage ?? false;
      case "parkingSecurity": return data.parkingSecurity ?? false;
      case "wheelchairAccess": return data.wheelchairAccess ?? false;
      case "barbecueArea": return data.barbecueArea ?? false;
      case "rooftopPatio": return data.rooftopPatio ?? false;
      case "outdoorPool": return data.outdoorPool ?? false;
      case "outdoorGames": return data.outdoorGames ?? false;
      case "patio": return data.patio ?? false;
      case "childPlayArea": return data.childPlayArea ?? false;
      case "cabanas": return data.cabanas ?? false;
      case "firePit": return data.firePit ?? false;
      case "jacuzzi": return data.jacuzzi ?? false;
      case "gardenLawn": return data.gardenLawn ?? false;
      case "sportsFacility": return data.sportsFacility ?? false;
      case "outdoorLight": return data.outdoorLight ?? false;
      case "fencing": return data.fencing ?? false;
      case "meetingRoom": return data.meetingRoom ?? false;
      case "gym": return data.gym ?? false;
      case "gameRoom": return data.gameRoom ?? false;
      // case "dataLibrary": return data.dataLibrary ?? false;
      case "billiardsRoom": return data.billiardsRoom ?? false;
      case "steamRoom": return data.steamRoom ?? false;
      case "basketball": return data.basketball ?? false;
      case "indoorPool": return data.indoorPool ?? false;
      case "pianoLounge": return data.pianoLounge ?? false;
      case "golfRange": return data.golfRange ?? false;
      case "yogaPilatesRoom": return data.yogaPilatesRoom ?? false;
      case "recRoom": return data.recRoom ?? false;
      case "partyRoom": return data.partyRoom ?? false;
      case "movieRoom": return data.movieRoom ?? false;
      case "whirlpool": return data.whirlpool ?? false;
      case "sauna": return data.sauna ?? false;
      case "tennis": return data.tennis ?? false;
      case "bowlingAlley": return data.bowlingAlley ?? false;
      case "miniBar": return data.miniBar ?? false;
      case "keylessEntry": return data.keylessEntry ?? false;
      case "buzzerSystem": return data.buzzerSystem ?? false;
      case "onsiteStaff": return data.onsiteStaff ?? false;
      case "elevator": return data.elevator ?? false;
      case "securityOnsite": return data.securityOnsite ?? false;
      case "conciergeService": return data.conciergeService ?? false;
      case "bicycleStorage": return data.bicycleStorage ?? false;
      case "guestSuite": return data.guestSuite ?? false;
      case "laundryFacility": return data.laundryFacility ?? false;
      case "lawnSnow": return data.lawnSnow ?? false;
      case "petSpa": return data.petSpa ?? false;
      case "electricityNotCoveredByRent": return data.electricityNotCoveredByRent ?? false;
      case "waterNotCoveredByRent": return data.waterNotCoveredByRent ?? false;
      case "gasNotCoveredByRent": return data.gasNotCoveredByRent ?? false;
      case "hotWaterTankNotCoveredByRent": return data.hotWaterTankNotCoveredByRent ?? false;
      case "centralHVAC": return data.centralHVAC ?? false;
      case "heatingAndAcUnit": return data.heatingAndAcUnit ?? false;
      case "washerAndDryer": return data.washerAndDryer ?? false;
      case "waterHeaterTank": return data.waterHeaterTank ?? false;
      case "internetNotCoveredByRent": return data.internetNotCoveredByRent ?? false;
      case "cableTvNotCoveredByRent": return data.cableTvNotCoveredByRent ?? false;
      default: return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RentalPreferencesCubit, RentalPreferencesState>(
      listenWhen: (previous, current) => previous.data?.bathrooms != current.data?.bathrooms
      || previous.data?.bedrooms != current.data?.bedrooms || previous.data?.priceMin != current.data?.priceMin || previous.data?.priceMax != current.data?.priceMax
       || previous.data?.parking != current.data?.parking || previous.data?.propertyType != current.data?.propertyType || previous.data?.moveInDate != current.data?.moveInDate || previous.data?.furnished != current.data?.furnished,
      listener: (context, state) {
        print("Rental Preferences Updated ==> ${state.data?.propertyType}");
        context.read<RentalPreferencesCubit>().activateClearAllButtonToggle(true);
        // Save values to MapCubit whenever they change
        // _debouncer.run(() {
        //   context.read<MapCubit>().updateFilterValues(
        //     isClearFilter: false,
        //     bedroom: state.data?.bedrooms,
        //     bathroom: state.data?.bathrooms,
        //     currentRangeValues: RangeValues(
        //       (state.data?.priceMin ?? 0).toDouble(),
        //       (state.data?.priceMax ?? 0).toDouble(),
        //     ),
        //     parking: state.data?.parking,
        //     selectedPropertyTypes: state.data?.propertyType,
        //     moveInDate: state.data?.moveInDate?.toString(),
        //   );
        // });
        _debouncer.run(() {
          if(mounted) {
            context.read<MapCubit>().setFilterSelection(false,context).then((value) {
              context.read<MapCubit>().loadPropertiesList();
            },);
          }
        },);
      },
      child: BlocBuilder<RentalPreferencesCubit, RentalPreferencesState>(
        builder: (context, state) {
          return Scaffold(
            appBar: AppBarCommon(
              assetPath: ImagePath.backThemeIcon,
              iconHeight: 40,
              onBack: () {
                // Save text field values before navigating
                _locationSectionKey.currentState?.saveCurrentValues();

                // Save all current values to the cubit
                context.read<RentalPreferencesCubit>().saveAllValues();

                // Update MapCubit with all current values
                context.read<MapCubit>().updateFilterValues(
                  isClearFilter: false,
                  bedroom: state.data?.bedrooms,
                  bathroom: state.data?.bathrooms,
                  currentRangeValues: RangeValues(
                    (state.data?.priceMin ?? 0).toDouble(),
                    (state.data?.priceMax ?? 0).toDouble(),
                  ),
                  parking: state.data?.parking,
                  selectedPropertyTypes: state.data?.propertyType,
                  moveInDate: state.data?.moveInDate?.toString(),
                );

                // Add a small delay to ensure state is saved before navigation
                Future.delayed(const Duration(milliseconds: 100), () {
                  NavigationService.goBack;
                });
              },
              titleText: Strings.rentalPreferences,
            ),
            bottomNavigationBar: Padding(
              // padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
              child: BottomButtonsWidget(
                onSaveValues: () {
                  _locationSectionKey.currentState?.saveCurrentValues();
                },
              ),
            ),
            body: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,

                  // Location Section
                  LocationSectionWidget(key: _locationSectionKey),

                  35.verticalSpace,

                  // Property Type Section
                  PropertyTypeSectionWidget(),

                  24.verticalSpace,

                  // Price Section
                  PriceSectionWidget(),

                  30.verticalSpace,

                  // Move-In Date Section
                  MoveInDateSectionWidget(),

                  16.verticalSpace,

                  // Bedrooms, Bathrooms, Parking Section
                  BedroomBathroomParkingSectionWidget(),

                  32.verticalSpace,

                  // Furnished Section
                  FurnishedSectionWidget(),

                  32.verticalSpace,

                  // Property Features Section
                  PropertyFeaturesSectionWidget(
                    propertyFeatures: propertyFeatures,
                    getFeatureValue: (fieldName) => getFeatureValue(state.data, fieldName),
                  ),

                  16.verticalSpace,

                  // Included Utilities Section
                  // IncludedUtilitiesSectionWidget(
                  //   includedUtilities: includedUtilities,
                  //   getFeatureValue: (fieldName) => getFeatureValue(state.data, fieldName),
                  // ),
                  //
                  // 32.verticalSpace,

                  FindRoommateSectionWidget(),
                  32.verticalSpace,
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
