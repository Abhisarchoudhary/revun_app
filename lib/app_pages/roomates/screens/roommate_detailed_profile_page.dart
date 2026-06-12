import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

class RoommateDetailedProfilePage extends StatefulWidget {
  final String name;
  const RoommateDetailedProfilePage({super.key, required this.name});

  @override
  State<RoommateDetailedProfilePage> createState() =>
      _RoommateDetailedProfilePageState();
}

class _RoommateDetailedProfilePageState
    extends State<RoommateDetailedProfilePage> {
  bool _isExpanded = false;
  bool _isRoommateExpanded = false;
  bool _isRoommateExpanded2 = false;
  bool _isRoommateExpanded3 = false;
  bool _isRoommateExpanded4 = false;
  bool _isRoommateExpanded5 = false;

  Map<String, String> get userDetails => {
    "Name": "${widget.name}",
    "Gender": "Male",
    "Age": "21",
    "Occupation": "Software Engineer",
    "Move-In": "15 May 2024",
    "Stay Duration": "6–12 Months",
    "Budget": "\$1000 - \$2000 CAD/Month",
  };

  final Map<String, String> propertyPreference = {
    "Bedrooms": "02",
    "Bathrooms": "02",
    "Parking": "01",
  };

  // Amenity data structure matching rental preferences
  final Map<String, List<String>> amenityData = {
    "Parking & Transportation": [
      "Remote garage",
      "Subway access",
      "Bus transit",
      "EV charging station",
    ],
    "Outdoor Amenities": ["Outdoor Pool", "Patio", "Cabanas"],
    "Recreational Amenities": ["Gym", "Indoor pool", "Sauna", "Mini Bar"],
    "Laundry & HVAC": ["Central HVAC", "Washer & Dryer"],
    "Included Utilities": ["Electricity", "Water", "Internet"],
  };
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // backgroundColor: AppColors.greyColor.withOpacity(0.1),
      appBar: CommonAppbar(title: widget.name),
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              24.verticalSpace,
              Text(
                AppLocalizations.of(context).roommateProfileInfo,
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              20.verticalSpace,
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.backButtonBorderColor),
                ),
                child: Column(
                  children: [
                    12.verticalSpace,
                    ...userDetails.entries.toList().asMap().entries.map(
                      (entry) => InfoRowWidget(
                        title: entry.value.key,
                        value: entry.value.value,
                        showDivider: entry.key < userDetails.length - 1,
                      ),
                    ),
                    12.verticalSpace,
                  ],
                ),
              ),
              24.verticalSpace,
              Container(
                padding: EdgeInsets.all(16.w),
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.backButtonBorderColor),
                ),
                child: Column(
                  children: [
                    6.verticalSpace,
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context).roommateLocation,
                          style: AppTextStyleSU.regular18(
                            AppColors.primaryText,
                          ),
                        ),
                        Text(
                          'Toronto',
                          style: AppTextStyleSU.semiBold16(
                            AppColors.primaryText,
                          ),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.textWhiteColor,
                            borderRadius: BorderRadius.circular(24.r),
                            border: Border.all(color: AppColors.lightText),
                          ),
                          child: Text(
                            "Queen St",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                        16.horizontalSpace,
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 20.w,
                            vertical: 12.h,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.textWhiteColor,
                            borderRadius: BorderRadius.circular(24.r),
                            border: Border.all(color: AppColors.lightText),
                          ),
                          child: Text(
                            "Portland St",
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryText,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              30.verticalSpace,
              Text(
                AppLocalizations.of(context).roommatePropertyPreference,
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              30.verticalSpace,
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.backButtonBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    12.verticalSpace,
                    ...propertyPreference.entries.toList().asMap().entries.map(
                      (entry) => InfoRowWidget(
                        title: entry.value.key,
                        value: entry.value.value,
                        showDivider: entry.key < userDetails.length - 1,
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        AppLocalizations.of(context).roommatePropertyType,
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ),
                    10.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12.r),
                            child: Image.asset(
                              "assets/svg_icons/RYPM App V2 Frame (4).png",
                              width: 325.w,
                              height: 124.h,
                              fit: BoxFit.cover,
                            ),
                          ),
                        ],
                      ),
                    ),
                    16.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Text(
                        AppLocalizations.of(context).roommateApartmentBuilding,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                    ),
                    16.verticalSpace,
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            AppLocalizations.of(context).roommateFurnishing,
                            style: AppTextStyleSU.regular18(
                              AppColors.primaryText,
                            ),
                          ),
                          Text(
                            AppLocalizations.of(context).roommateSemiFurnished,
                            style: AppTextStyleSU.semiBold16(
                              AppColors.primaryText,
                            ),
                          ),
                        ],
                      ),
                    ),
                    16.verticalSpace,
                    // Show more button when collapsed
                    if (!_isExpanded)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isExpanded = true;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowMore,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    // Expanded content using rental preferences pattern
                    if (_isExpanded) ...[
                      20.verticalSpace,
                      ...amenityData.entries.map(
                        (entry) => _buildAmenitySection(entry.key, entry.value),
                      ),
                      // 20.verticalSpace,
                      // Show less button at bottom
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isExpanded = false;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowLess,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      24.verticalSpace,
                    ],
                  ],
                ),
              ),
              30.verticalSpace,
              Text(
                AppLocalizations.of(context).roommatePreferences,
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              30.verticalSpace,
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.backButtonBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.verticalSpace,
                    _buildRoommatePreferenceSection(
                      AppLocalizations.of(context).roommateQuestionWorkStudySetup,
                      [
                        "Office worker",
                        "Freelancer",
                        "I work from home",
                        "Student",
                      ],
                      ["Freelancer", "I work from home"],
                    ),
                    if (!_isRoommateExpanded)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRoommateExpanded = true;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowMore,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_isRoommateExpanded) ...[
                      _buildRoommatePreferenceSection(
                        "What's your sleep schedule?",
                        ["Early bird", "Night owl", "It varies"],
                        ["Night owl"],
                      ),
                      _buildRoommatePreferenceSection(
                        "Weekday vibe at home?",
                        ["Independent", "Mostly quiet", "Social", "Active"],
                        ["Independent", "Mostly quiet"],
                      ),
                      _buildRoommatePreferenceSection(
                        "Weekend vibe at home?",
                        ["Chill at home", "Go out", "Mix of both"],
                        ["Chill at home"],
                      ),
                      _buildRoommatePreferenceSection(
                        "How often do you host guests?",
                        ["Never", "Occasionally", "Frequently"],
                        ["Occasionally"],
                      ),
                      _buildRoommatePreferenceSection(
                        "Do you keep quiet hours?",
                        ["Before 10 PM", "After midnight", "No restrictions"],
                        ["After midnight"],
                      ),

                      // Show less button at bottom
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRoommateExpanded = false;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowLess,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      20.verticalSpace,
                    ],
                  ],
                ),
              ),
              30.verticalSpace,
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.backButtonBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.verticalSpace,
                    _buildRoommatePreferenceSection(
                      "What's your cleanliness level?",
                      [
                        "Office worker",
                        "Freelancer",
                        "I work from home",
                        "Student",
                      ],
                      ["Moderately tidy"],
                    ),
                    if (!_isRoommateExpanded2)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRoommateExpanded2 = true;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowMore,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_isRoommateExpanded2) ...[
                      _buildRoommatePreferenceSection(
                        "How do you prefer to split chores?",
                        ["Early bird", "Night owl", "It varies"],
                        ["Do your own thing"],
                      ),
                      _buildRoommatePreferenceSection(
                        "What are your kitchen habits?",
                        ["Independent", "Mostly quiet", "Social", "Active"],
                        ["Cook daily", "Fine sharing basics"],
                      ),
                      _buildRoommatePreferenceSection(
                        "Do you have dietary needs or allergies?",
                        ["Chill at home", "Go out", "Mix of both"],
                        ["No restrictions"],
                      ),

                      // Show less button at bottom
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRoommateExpanded2 = false;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowLess,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      20.verticalSpace,
                    ],
                  ],
                ),
              ),
              30.verticalSpace,
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.backButtonBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.verticalSpace,
                    _buildRoommatePreferenceSection(
                      "Do you currently have pets?",
                      [
                        "Office worker",
                        "Freelancer",
                        "I work from home",
                        "Student",
                      ],
                      ["No"],
                    ),
                    if (!_isRoommateExpanded3)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRoommateExpanded3 = true;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowMore,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_isRoommateExpanded3) ...[
                      _buildRoommatePreferenceSection(
                        "What pets are you okay living with?",
                        ["Early bird", "Night owl", "It varies"],
                        ["Birds", "Cats", "Dogs", "Fish", "Rabbits/rodents"],
                      ),
                      _buildRoommatePreferenceSection(
                        "What are your pet boundaries?",
                        ["Independent", "Mostly quiet", "Social", "Active"],
                        ["Open to pet care", "Out of bedrooms"],
                      ),
                      _buildRoommatePreferenceSection(
                        "Do you have pet allergies?",
                        ["Chill at home", "Go out", "Mix of both"],
                        ["None"],
                      ),
                      _buildRoommatePreferenceSection(
                        "What's your stance on smoking & substances?",
                        ["Chill at home", "Go out", "Mix of both"],
                        ["Smoke outside only", "Vaping outside only"],
                      ),

                      // Show less button at bottom
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRoommateExpanded3 = false;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowLess,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      20.verticalSpace,
                    ],
                  ],
                ),
              ),
              30.verticalSpace,
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.backButtonBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.verticalSpace,
                    _buildRoommatePreferenceSection(
                      "What social vibe do you prefer at home?",
                      [
                        "Office worker",
                        "Freelancer",
                        "I work from home",
                        "Student",
                      ],
                      ["Friendly/respectful"],
                    ),
                    if (!_isRoommateExpanded4)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRoommateExpanded4 = true;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowMore,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_isRoommateExpanded4) ...[
                      _buildRoommatePreferenceSection(
                        "How do you prefer to communicate?",
                        ["Early bird", "Night owl", "It varies"],
                        ["Face-to-face"],
                      ),
                      _buildRoommatePreferenceSection(
                        "What are your deal-breakers?",
                        ["Independent", "Mostly quiet", "Social", "Active"],
                        [
                          "Due payments",
                          "Smoking indoors",
                          "Strong fragrances",
                        ],
                      ),

                      _buildRoommatePreferenceSection(
                        "What are your hobbies & interests?",
                        ["Chill at home", "Go out", "Mix of both"],
                        [
                          "Art/creative",
                          "Fitness & gym",
                          "Gaming",
                          "Music",
                          "Travel",
                        ],
                      ),

                      // Show less button at bottom
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRoommateExpanded4 = false;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowLess,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      20.verticalSpace,
                    ],
                  ],
                ),
              ),
              30.verticalSpace,
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: AppColors.backButtonBorderColor),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    20.verticalSpace,
                    _buildRoommatePreferenceSection(
                      "What are your political views?",
                      [
                        "Office worker",
                        "Freelancer",
                        "I work from home",
                        "Student",
                      ],
                      ["Conservative"],
                    ),
                    if (!_isRoommateExpanded5)
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRoommateExpanded5 = true;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowMore,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_isRoommateExpanded5) ...[
                      _buildRoommatePreferenceSection(
                        "What are your religious views?",
                        ["Early bird", "Night owl", "It varies"],
                        ["Prefer not to say"],
                      ),
                      _buildRoommatePreferenceSection(
                        "What is your ethnicity?",
                        ["Independent", "Mostly quiet", "Social", "Active"],
                        ["Prefer not to say"],
                      ),

                      // Show less button at bottom
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 6.w),
                        child: GestureDetector(
                          onTap: () {
                            setState(() {
                              _isRoommateExpanded5 = false;
                            });
                          },
                          child: Container(
                            width: double.infinity,
                            padding: EdgeInsets.symmetric(vertical: 12.h),
                            child: Text(
                              AppLocalizations.of(context).roommateShowLess,
                              textAlign: TextAlign.center,
                              style: AppTextStyleSU.semiBold14(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ),
                      40.verticalSpace,
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: _buildBottomActionBar(),
    );
  }

  Widget _buildRoommatePreferenceSection(
    String question,
    List<String> options,
    List<String> selectedOptions,
  ) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            question,
            textAlign: TextAlign.start,
            style: AppTextStyleSU.semiBold18(
              AppColors.primaryText,
              textHeight: 24 / 18,
            ),
          ),
          12.verticalSpace,
          GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: selectedOptions.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14.h,
              crossAxisSpacing: 14.w,
              childAspectRatio: 3.2,
            ),
            itemBuilder: (context, index) {
              final amenity = selectedOptions[index];
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 10.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(48.r),
                  border: Border.all(color: AppColors.lightGrayBorderColor),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        amenity,
                        textAlign: TextAlign.center,
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                        ).copyWith(height: 18 / 16),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Wrap(
          //   spacing: 8.w,
          //   runSpacing: 8.h,
          //   children: options.map((option) {
          //     bool isSelected = selectedOptions.contains(option);
          //     return Container(
          //       padding: EdgeInsets.symmetric(
          //         horizontal: 16.w,
          //         vertical: 8.h,
          //       ),
          //       decoration: BoxDecoration(
          //         borderRadius: BorderRadius.circular(16.r),
          //         border: Border.all(
          //           color: AppColors.lightGrayBorderColor,
          //         ),
          //       ),
          //       child: Text(
          //         option,
          //         style: AppTextStyleSU.regular14(
          //           isSelected ? AppColors.primaryColor : AppColors.primaryText,
          //         ),
          //       ),
          //     );
          //   }).toList(),
          // ),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildAmenitySection(String category, List<String> amenities) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            category,
            style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          ),
          16.verticalSpace,
          GridView.builder(
            physics: const NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemCount: amenities.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14.h,
              crossAxisSpacing: 14.w,
              childAspectRatio: 2.9,
            ),
            itemBuilder: (context, index) {
              final amenity = amenities[index];
              return Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(48.r),
                  border: Border.all(color: AppColors.lightGrayBorderColor),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Container(
                      height: 35.h,
                      width: 35.w,
                      alignment: Alignment.center,
                      child: SvgIcon(
                        assetPath: _getIconForAmenity(amenity),
                        height: 32.w,
                        width: 32.w,
                      ),
                    ),
                    10.horizontalSpace,
                    Expanded(
                      child: Text(
                        amenity,
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryText,
                        ).copyWith(height: 18 / 16),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          20.verticalSpace,
        ],
      ),
    );
  }

  String _getIconForAmenity(String feature) {
    // Map each feature to its corresponding icon (only using icons that actually exist)
    switch (feature) {
      // Parking & Transportation (these icons exist)
      case "Remote garage":
        return ImagePath.remoteGarage;
      case "Visitors parking":
        return ImagePath.buildingVisitorsParkingIcon;
      case "Parking garage":
        return ImagePath.buildingParkingGarageIcon;
      case "Bus Transit":
        return ImagePath.buildingBusTransitIcon;
      case "Car wash":
        return ImagePath.buildingCarWashIcon;
      case "Subway access":
        return ImagePath.buildingSubwayAccessIcon;
      case "Bus transit":
        return ImagePath.buildingBusTransitIcon;
      case "EV charging station":
        return ImagePath.buildingEVChargingPointIcon;
      case "Bike storage":
        return ImagePath.buildingBikeStorageIcon;
      case "Parking security":
        return ImagePath.buildingParkingSecurityIcon;
      case "Wheelchair Access":
        return ImagePath.wheelchairAccessIcon;

      // For features without specific icons, use category-based icons
      // Outdoor Amenities - use parking garage icon
      case "Barbecue area":
        return ImagePath.barbecueAreaIcon;
      case "Rooftop Patio":
        return ImagePath.rooftopPatioIcon;
      case "Outdoor Pool":
        return ImagePath.outdoorPoolAmenitiesIcon;
      case "Outdoor Games":
        return ImagePath.outdoorGames;
      case "Patio":
        return ImagePath.patioIcon;
      case "Child Play Area":
        return ImagePath.childPlayAreaAmenitiesIcon;
      case "Cabanas":
        return ImagePath.cabanasIcon;
      case "Fire pit":
        return ImagePath.buildingFirePitIcon;
      case "Jacuzzi":
        return ImagePath.buildingJacuzziIcon;
      case "Garden/Lawn":
        return ImagePath.buildingGardenIcon;
      case "Sports Facilities":
        return ImagePath.buildingSportsFacilitiesIcon;
      case "Outdoor light":
        return ImagePath.buildingOutdoorLightIcon;
      case "Fencing":
        return ImagePath.buildingFencingIcon;

      case "Meeting room":
        return ImagePath.meetingRoomIcon;
      case "Gym":
        return ImagePath.gymIcon;
      case "Games room":
        return ImagePath.gamesRoomIcon;
      case "Library":
        return ImagePath.libraryIcon;
      case "Billiards room":
        return ImagePath.billiardsRoomIcon;
      case "Steam room":
        return ImagePath.steamRoomIcon;
      case "Basketball":
        return ImagePath.basketballIcon;
      case "Indoor pool":
        return ImagePath.indoorPoolIcon;
      case "Piano lounge":
        return ImagePath.pianoLoungeIcon;
      case "Child play area":
        return ImagePath.childPlayAreaAmenitiesIcon;
      case "Golf Range":
        return ImagePath.golfRangeIcon;
      case "Yoga/Pilates Room":
        return ImagePath.yogaRoomIcon;
      case "Rec Room":
        return ImagePath.recRoomIcon; // Use games room icon for rec room
      case "Party room":
        return ImagePath.partyRoomIcon;
      case "Movie room":
        return ImagePath.movieRoomIcon; // Use games room for movie room
      case "Whirlpool":
        return ImagePath.whirlpoolIcon; // Use indoor pool for whirlpool
      case "Sauna":
        return ImagePath.saunaIcon; // Use steam room for sauna
      case "Outdoor pool":
        return ImagePath.outdoorPool2;
      case "Tennis":
        return ImagePath.tennisCourtIcon; // Use sports facilities for tennis
      case "Bowling alley":
        return ImagePath
            .bowlingAlleyIcon; // Use sports facilities for bowling alley
      case "Mini Bar":
        return ImagePath
            .buildingMiniBarIcon; // Use subway access for recreational amenities

      // Laundry & HVAC - use bike storage icon
      case "Central HVAC":
        return ImagePath.centralHVACIcon;
      case "Heating & A/C Unit":
        return ImagePath.heatingIcon;
      case "Washer & Dryer":
        return ImagePath.washerIcon;
      case "Water Heater Tank":
        return ImagePath.waterHeaterIcon;

      case "Electricity":
        return ImagePath.electricityIcon;
      case "Water":
        return ImagePath.unitWaterIcon;
      case "Gas":
        return ImagePath.unitGasIcon;
      case "Hot water tank":
        return ImagePath.unitHotWaterTankIcon;
      case "Internet":
        return ImagePath.unitInternetIcon;
      case "Cable TV":
        return ImagePath.unitCableTVIcon;

      // Default fallback
      default:
        return ImagePath.remoteGarage; // Use remote garage as default
    }
  }

  Widget _buildBottomActionBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 19.h),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Container(
            width: 50.w,
            height: 50.h,
            padding: EdgeInsets.all(8.h),
            decoration: BoxDecoration(
              color: AppColors.textWhiteColor,
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.backButtonBorderColor),
            ),
            child: SvgIcon(
              assetPath:
                  "assets/svg_icons/roomates/Undo Rounded Icon from RYPM App V2.svg",
              height: 19.43.h,
              width: 20.77.w,
            ),
          ),
          // _buildActionButton(
          //   backgroundColor: AppColors.textWhiteColor,
          //   icon: Icons.undo,
          //   label: "Undo",
          //   onTap: () {
          //     // TODO: Implement undo functionality
          //   },
          // ),
          6.horizontalSpace,
          _buildActionButton(
            borderColor: AppColors.primaryColor,
            textColor: AppColors.primaryColor,
            icon: Icons.close,
            label: "Dislike",
            width: 120.w,
            backgroundColor: AppColors.textWhiteColor,
            // backgroundColor: Colors.red,
            onTap: () {
              // TODO: Implement dislike functionality
            },
          ),
          6.horizontalSpace,
          _buildActionButton(
            textColor: AppColors.textWhiteColor,
            icon: Icons.star,
            width: 159.w,
            label: "Like",
            backgroundColor: AppColors.primaryColor,
            onTap: () {
              // TODO: Implement like functionality
            },
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    String? label,
    Color? backgroundColor,
    Color? borderColor,
    Color? textColor,
    double? width,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50.h,
        width: width,
        alignment: Alignment.center,
        padding: EdgeInsets.symmetric(horizontal: 15.w, vertical: 12.h),
        decoration: BoxDecoration(
          color: backgroundColor ?? AppColors.lightGreen.withOpacity(0.1),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: borderColor ?? Colors.transparent),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: textColor ?? AppColors.backButtonBGColor,
              size: 20.w,
            ),
            if (label != null) ...[
              8.horizontalSpace,
              Padding(
                padding: EdgeInsets.only(top: 5.h),
                child: Text(
                  label,
                  style: AppTextStyleSU.semiBold16(
                    textColor ?? AppColors.primaryColor,
                    // backgroundColor != null
                    //     ? Colors.white
                    //     : textColor ?? AppColors.primaryColor,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class InfoRowWidget extends StatelessWidget {
  final String title;
  final String value;
  final bool showDivider;

  const InfoRowWidget({
    super.key,
    required this.title,
    required this.value,
    this.showDivider = true,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
              Flexible(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
              ),
            ],
          ),
          if (showDivider) ...[SizedBox(height: 6.h), CustomDivider()],
        ],
      ),
    );
  }
}
