import 'package:flutter/material.dart';
import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/svg_icon.dart';
import 'package:rypm_app/app_pages/add_property/pages/add_more_details/add_more_details_page.dart';
import 'package:rypm_app/app_pages/add_property/add_property_state.dart';

class UtilityItem {
  final String name;
  final String iconPath;
  bool isSelected;
  String? provider;
  String? percentage;
  final List<String> providers;
  final GlobalKey textFieldKey = GlobalKey(); // Key for scroll-to-focus
  final TextEditingController searchController = TextEditingController();


  UtilityItem({
    required this.name,
    required this.iconPath,
    this.isSelected = false,
    this.provider,
    this.percentage,
    required this.providers,
  });
}

class UtilityInfoNewPage extends StatefulWidget {
  const UtilityInfoNewPage({super.key});

  @override
  State<UtilityInfoNewPage> createState() => _UtilityInfoNewPageState();
}

class MaxValueFormatter extends TextInputFormatter {
  final int maxValue;

  MaxValueFormatter(this.maxValue);

  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.text.isEmpty) {
      return newValue;
    }
    final int? value = int.tryParse(newValue.text);
    if (value == null || value > maxValue) {
      return oldValue;
    }
    return newValue;
  }
}

class _UtilityInfoNewPageState extends State<UtilityInfoNewPage> {
  late List<UtilityItem> _utilities;

  @override
  void initState() {
    super.initState();
    // Initialize utilities with real providers from utilitiesList
    _utilities = utilitiesList.map((util) => UtilityItem(
      name: util.title,
      iconPath: util.iconPath,
      providers: util.providers ?? [],
    )).toList();
  }

  @override
  void dispose() {
    for (var utility in _utilities) {
      utility.searchController.dispose();
    }
    super.dispose();
  }

  bool get _isFormValid => true; // Always valid as per design

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: "Utilities info",
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Column(
        children: [
          // Title section (fixed)
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: EdgeInsets.only(left: 16.w, top: 16.h),
              child: _buildTitle(),
            ),
          ),
          8.verticalSpace,
          // Hero Image with overlay text (fixed)
          _buildHeroImageWithOverlay(),
          // Scrollable content
          Expanded(
            child: SingleChildScrollView(
              child: _buildUtilitiesContent(),
            ),
          ),
          _buildBottomSection(),
        ],
      ),
    );
  }

  Widget _buildTitle() {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.semiBold24(
          AppColors.primaryColor,
          textHeight: 32 / 24,
        ),
        children: [
          const TextSpan(text: "Tell us more in "),
          TextSpan(
            text: "detail",
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF2972F5),
              textHeight: 32 / 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeroImageWithOverlay() {
    return Stack(
      alignment: Alignment.bottomCenter,
      children: [
        // Hero Image
        Container(
          height: 180.h,
          width: double.infinity,
          decoration: BoxDecoration(
            image: DecorationImage(
              image: AssetImage(ImagePath.utilityNewImage),
              fit: BoxFit.cover,
            ),
          ),
        ),
        // Gradient & Text Overlay
        Container(
          width: double.infinity,
          height: 80.h,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.white.withOpacity(0.0),
                Colors.white.withOpacity(0.9),
                Colors.white,
              ],
              stops: const [0.0, 0.7, 1.0],
            ),
          ),
          alignment: Alignment.bottomCenter,
          padding: EdgeInsets.only(bottom: 12.h),
          child: Text(
            "Property utilities",
            style: AppTextStyleSU.semiBold18(
              AppColors.primaryColor,
              textHeight: 16 / 18,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ],
    );
  }

  Widget _buildUtilitiesContent() {
    return Container(
      padding: EdgeInsets.all(16.w),
      color: Colors.white,
      child: Column(
        children: [
          // Info Card
          _buildInfoCard(),
          16.verticalSpace,
          // Utilities List
          ..._utilities.map((utility) => _buildUtilityItem(utility)),
        ],
      ),
    );
  }

  Widget _buildInfoCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Column(
        children: [
          Text(
            "Let's make it clear for your tenants!",
            style: AppTextStyleSU.semiBold16(
              AppColors.primaryColor,
              textHeight: 20 / 16,
            ),
            textAlign: TextAlign.center,
          ),
          8.verticalSpace,
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppTextStyleSU.regular16(
                AppColors.primaryColor,
                textHeight: 20 / 16,
              ),
              children: [
                const TextSpan(text: "Tick only the utility bills "),
                TextSpan(
                  text: "not included in the rent,",
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryColor,
                    textHeight: 20 / 16,
                  ),
                ),
                const TextSpan(
                    text:
                        " so tenants know exactly which ones they are responsible for."),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUtilityItem(UtilityItem utility) {
    return Padding(
      padding: EdgeInsets.only(bottom: 8.h),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12.r),
          border: Border.all(
            color: const Color(0xFFF3F4F6),
            width: 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Main row
            InkWell(
              onTap: () {
                setState(() {
                  utility.isSelected = !utility.isSelected;
                  if (!utility.isSelected) {
                    utility.provider = null;
                    utility.percentage = null;
                  }
                });
              },
              borderRadius: BorderRadius.circular(12.r),
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                child: Row(
                  children: [
                    // Icon in container
                    Container(
                      width: 40.w,
                      height: 40.h,
                      decoration: BoxDecoration(
                        color: Colors.transparent,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      alignment: Alignment.center,
                      child: SvgIcon(
                        assetPath: utility.iconPath,
                        width: 24.w,
                        height: 24.h,
                        color: AppColors.primaryColor,
                      ),
                    ),
                    8.horizontalSpace,
                    // Name
                    Expanded(
                      child: Text(
                        utility.name,
                        style: AppTextStyleSU.regular16(
                          AppColors.primaryColor,
                          textHeight: 16 / 16,
                        ),
                      ),
                    ),
                    // Checkbox
                    _buildCheckbox(utility.isSelected),
                  ],
                ),
              ),
            ),
            // Expanded section with animation
            AnimatedSize(
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: utility.isSelected
                  ? _buildExpandedSection(utility)
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCheckbox(bool isSelected) {
    return Container(
      width: 24.w,
      height: 24.h,
      decoration: BoxDecoration(
        color: isSelected ? AppColors.primaryColor : Colors.transparent,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(
          color: isSelected ? AppColors.primaryColor : const Color(0xFF9CA3AF),
          width: 3,
        ),
      ),
      child: isSelected
          ? Icon(
              Icons.check,
              color: Colors.white,
              size: 18.sp,
            )
          : null,
    );
  }

  Widget _buildExpandedSection(UtilityItem utility) {
    return Container(
      margin: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
      child: Row(
        children: [
          // Provider dropdown
          Expanded(
            flex: 3,
            child: LayoutBuilder(
              builder: (context, constraints) {
                return RawAutocomplete<String>(
                  optionsBuilder: (TextEditingValue textEditingValue) {
                    // Show all options if empty, otherwise filter
                    if (textEditingValue.text.isEmpty) {
                      return utility.providers;
                    }
                    return utility.providers.where((String option) {
                      return option.trim().toLowerCase().contains(
                            textEditingValue.text.trim().toLowerCase(),
                          );
                    });
                  },
                  onSelected: (String selection) {
                    setState(() {
                      utility.provider = selection;
                      // Update the text field to match selection
                      // The RawAutocomplete widget doesn't strictly require us to update the controller 
                      // if we use the default View, but since we might customize it or need validation:
                      // We will rely on onSelected to update logical state.
                    });
                  },
                  initialValue: TextEditingValue(text: utility.provider ?? ''),
                  fieldViewBuilder: (
                    BuildContext context,
                    TextEditingController textEditingController,
                    FocusNode focusNode,
                    VoidCallback onFieldSubmitted,
                  ) {
                    // Keep the local controller in sync if needed, or just let Autocomplete handle it.
                    // If utility.provider changes externally, we might need to update this controller 
                    // but for now, we trust the initialValue.
                    
                    return AnimatedBuilder(
                      animation: Listenable.merge(
                          [focusNode, textEditingController]),
                      builder: (context, child) {
                        final bool hasFocus = focusNode.hasFocus;
                        final bool hasText =
                            textEditingController.text.isNotEmpty;
                        final bool showViewMode = !hasFocus && hasText;

                        return Stack(
                          alignment: Alignment.centerLeft,
                          children: [
                            TextFormField(
                              controller: textEditingController,
                              focusNode: focusNode,
                              onFieldSubmitted: (String value) {
                                onFieldSubmitted();
                              },
                              style: AppTextStyleSU.regular14(
                                AppColors.primaryColor,
                              ),
                              decoration: InputDecoration(
                                hintText: "Provider",
                                hintStyle: AppTextStyleSU.regular14(
                                  const Color(0xFF9AA2B0),
                                ),
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12.w,
                                  vertical: 11.h,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE5E7EB),
                                    width: 1,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE5E7EB),
                                    width: 1,
                                  ),
                                ),
                                focusedBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8.r),
                                  borderSide: const BorderSide(
                                    color: AppColors.primaryColor,
                                    width: 1.5,
                                  ),
                                ),
                                filled: true,
                                fillColor: Colors.transparent,
                                prefixIcon: Icon(
                                  Icons.search,
                                  color: AppColors.primaryColor,
                                  size: 20.sp,
                                ),
                              ),
                            ),
                            if (showViewMode)
                              GestureDetector(
                                onTap: () {
                                  focusNode.requestFocus();
                                },
                                child: Container(
                                  height: 48.h, // Match standard input height
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(8.r),
                                    border: Border.all(
                                      color: const Color(0xFFE5E7EB),
                                      width: 1,
                                    ),
                                    color: Colors.white,
                                  ),
                                  padding: EdgeInsets.only(
                                    right: 12.w,
                                  ), // Left padding handled by helper row spacer
                                  alignment: Alignment.centerLeft,
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 48.h, // Approx width of prefixIcon box
                                        child: Center(
                                          child: Icon(
                                            Icons.search,
                                            color: AppColors.primaryColor,
                                            size: 20.sp,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Text(
                                          textEditingController.text,
                                          style: AppTextStyleSU.regular14(
                                            AppColors.primaryColor,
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
                        );
                      },
                    );
                  },
                  optionsViewBuilder: (
                    BuildContext context,
                    AutocompleteOnSelected<String> onSelected,
                    Iterable<String> options,
                  ) {
                    return Align(
                      alignment: Alignment.topLeft,
                      child: Material(
                        elevation: 4.0,
                        borderRadius: BorderRadius.circular(12.r),
                        color: Colors.white,
                        shadowColor: Colors.black.withOpacity(0.08),
                        child: Container(
                          width: constraints.maxWidth,
                          constraints: BoxConstraints(
                            maxHeight: 250.h,
                          ),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12.r),
                            color: Colors.white,
                          ),
                          child: RawScrollbar(
                            thumbVisibility: true,
                            thumbColor: const Color(0xFFD1D5DB),
                            radius: Radius.circular(4.r),
                            thickness: 4,
                            child: ListView.builder(
                              padding: EdgeInsets.zero,
                              shrinkWrap: true,
                              itemCount: options.length,
                              itemBuilder: (BuildContext context, int index) {
                                final String option = options.elementAt(index);
                                return InkWell(
                                  onTap: () {
                                    onSelected(option);
                                  },
                                  child: Padding(
                                    padding: EdgeInsets.symmetric(
                                      horizontal: 16.w,
                                      vertical: 12.h,
                                    ),
                                    child: Text(
                                      option,
                                      style: AppTextStyleSU.regular14(
                                        AppColors.primaryColor,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          8.horizontalSpace,
          // Percentage input
          Expanded(
            flex: 2,
            child: Container(
              height: 40.h,
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8.r),
                border: Border.all(
                  color: const Color(0xFFE5E7EB),
                  width: 1,
                ),
              ),
              child: Row(
                key: utility.textFieldKey, // Key for scroll-to-focus
                children: [
                  Expanded(
                    child: Focus(
                      onFocusChange: (hasFocus) {
                        if (hasFocus) {
                          // Scroll to make this field visible when keyboard opens
                          Future.delayed(const Duration(milliseconds: 300), () {
                            final context = utility.textFieldKey.currentContext;
                            if (context != null) {
                              Scrollable.ensureVisible(
                                context,
                                duration: const Duration(milliseconds: 300),
                                curve: Curves.easeInOut,
                                alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
                              );
                            }
                          });
                        }
                      },
                      child: TextField(
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(3),
                          MaxValueFormatter(100),
                        ],
                        style: AppTextStyleSU.regular14(
                          AppColors.primaryColor,
                        ),
                        decoration: const InputDecoration(
                          hintText: "Included",
                          hintStyle: TextStyle(
                            fontFamily: 'Helvetica',
                            fontSize: 14,
                            fontWeight: FontWeight.w400,
                            color: Color(0xFF9AA2B0),
                          ),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          contentPadding: EdgeInsets.zero,
                          isDense: true,
                        ),
                        onChanged: (value) {
                          utility.percentage = value;
                        },
                      ),
                    ),
                    ),
                  4.horizontalSpace,
                  Text(
                    "%",
                    style: AppTextStyleSU.semiBold14(
                      AppColors.primaryColor,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomSection() {
    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(
        color: Colors.white,
      ),
      child: Column(
        children: [
          12.verticalSpace,
          // Save Button
          AppCommonButtonContainer(
            text: "Save",
            height: 50.h,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const AddMoreDetailsPage(),
                ),
              );
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: _isFormValid
                ? AppColors.primaryColor
                : const Color(0xFFE5E7EB),
            textColor: _isFormValid ? Colors.white : const Color(0xFF9AA2B0),
          ),
          12.verticalSpace,
          // Progress Bar
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // 2 segments full (progress bar shows 2/6)
    return Row(
      children: List.generate(6, (index) {
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
            decoration: BoxDecoration(
              color: index < 2 ? AppColors.primaryColor : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
