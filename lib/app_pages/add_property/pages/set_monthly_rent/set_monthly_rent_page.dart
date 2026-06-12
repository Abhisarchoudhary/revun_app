import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/add_property/pages/ownership/ownership_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class SetMonthlyRentPage extends StatefulWidget {
  /// When true, shows "Save" button and pops back instead of continuing flow
  final bool isEditMode;

  const SetMonthlyRentPage({super.key, this.isEditMode = false});

  @override
  State<SetMonthlyRentPage> createState() => _SetMonthlyRentPageState();
}

class _SetMonthlyRentPageState extends State<SetMonthlyRentPage> {
  final TextEditingController _priceController = TextEditingController();
  final FocusNode _priceFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _priceFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }
  bool _utilitiesIncluded = false;
  final double _recommendedPrice = 1650;
  bool _isFirstTap = true;
  String _displayPrice = "00";

  // Sample similar listings data
  final List<Map<String, dynamic>> _similarListings = [
    {
      'image': ImagePath.tempSetPriceImage1,
      'price': '\$1,650',
      'location': 'Portland St. Mississauga, ON',
      'beds': 2,
      'baths': 2,
      'dom': 44,
      'match': 86,
    },
    {
      'image': ImagePath.tempSetPriceImage2,
      'price': '\$1,650',
      'location': 'Portland St. Mississauga, ON',
      'beds': 2,
      'baths': 2,
      'dom': 44,
      'match': 86,
    },
  ];

  @override
  void initState() {
    super.initState();
    _priceFocusNode.addListener(_updateKeyboardVisibility);
    if (widget.isEditMode) {
      // Pre-populate from cubit state
      final state = context.read<AddPropertyCubit>().state;
      final pricing = state.pricingInfoState;
      if (pricing != null) {
        if (pricing.price != null && pricing.price!.isNotEmpty) {
          _priceController.text = pricing.price!;
          _displayPrice = _formatPrice(pricing.price!);
          _isFirstTap = false;
        }
        _utilitiesIncluded = pricing.utilityIncluded;
      }
    }
  }

  @override
  void dispose() {
    _priceController.dispose();
    _priceFocusNode.removeListener(_updateKeyboardVisibility);
    _priceFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertySetPriceTitle,
        onBackPressed: () => Navigator.pop(context),
      ),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        24.verticalSpace,
                        // Title
                        _buildTitleSection(),
                        12.verticalSpace,
                        // Subtitle
                        _buildSubtitle(),
                        16.verticalSpace,
                        // Utilities toggle row
                        _buildUtilitiesRow(),
                        32.verticalSpace,
                        // Price input
                        _buildPriceInput(),
                        16.verticalSpace,
                        // Recommended Rent
                        _buildRecommendedSection(),
                        48.verticalSpace,
                        // Similar rentals title
                        _buildSimilarListingsTitle(),
                        16.verticalSpace,
                        // Similar listings carousel
                        _buildSimilarListingsCarousel(),
                        24.verticalSpace,
                      ],
                    ),
                  ),
                ),
              ),
              _buildBottomSection(),
            ],
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_priceFocusNode]),
            ),
        ],
      ),
    );
  }

  Widget _buildTitleSection() {
    return RichText(
      text: TextSpan(
        style: AppTextStyleSU.semiBold24(
          AppColors.primaryColor,
          textHeight: 32 / 24,
        ),
        children: [
          TextSpan(
            text: AppLocalizations.of(context).addPropertySetMonthlyRentTitlePrefix,
          ),
          TextSpan(
            text: AppLocalizations.of(context).addPropertySetMonthlyRentTitleHighlight,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF005CE6), // Blue
              textHeight: 32 / 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      AppLocalizations.of(context).addPropertySetMonthlyRentSubtitle,
      style: AppTextStyleSU.regular16(
        const Color(0xFF6A7282),
        textHeight: 22 / 16,
      ),
    );
  }

  Widget _buildUtilitiesRow() {
    return Row(
      children: [
        // Electric home icon
        SvgIcon(
          assetPath: ImagePath.electricHomeIcon,
          width: 32.w,
          height: 32.h,
          color: AppColors.primaryColor,
        ),
        8.horizontalSpace,
        // Text
        Expanded(
          child: Text(
            AppLocalizations.of(context).addPropertyUtilitiesIncludedInRent,
            style: AppTextStyleSU.regular16(
              AppColors.primaryColor,
              textHeight: 16 / 16,
            ),
          ),
        ),
        // Custom Toggle Switch
        _buildCustomToggle(),
      ],
    );
  }

  Widget _buildCustomToggle() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _utilitiesIncluded = !_utilitiesIncluded;
        });
        context.read<AddPropertyCubit>().setPricingPageUtilityIncludedToggle();
      },
      child: Container(
        width: 44.w,
        height: 28.h,
        padding: EdgeInsets.all(2.w),
        decoration: BoxDecoration(
          color:
              _utilitiesIncluded
                  ? const Color(0xFFD1E0FF) // Light blue background
                  : const Color(0xFFE5E7EB), // Grey background
          borderRadius: BorderRadius.circular(20.r),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment:
              _utilitiesIncluded ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            width: 24.w,
            height: 24.h,
            decoration: BoxDecoration(
              color:
                  _utilitiesIncluded
                      ? const Color(0xFF005CE6) // Blue circle
                      : Colors.white,
              shape: BoxShape.circle,
            ),
            child:
                _utilitiesIncluded
                    ? Center(
                      child: Icon(
                        Icons.check_rounded,
                        size: 16.sp,
                        color: Colors.white,
                      ),
                    )
                    : null,
          ),
        ),
      ),
    );
  }

  String _formatPrice(String value) {
    if (value.isEmpty || value == "00") return "00";
    // Remove any existing commas and leading zeros
    String cleanValue = value
        .replaceAll(',', '')
        .replaceFirst(RegExp(r'^0+'), '');
    if (cleanValue.isEmpty) return "00";
    // Format with commas
    final number = int.tryParse(cleanValue) ?? 0;
    final formatter = NumberFormat('#,###');
    return formatter.format(number);
  }

  Widget _buildPriceInput() {
    return Center(
      child: GestureDetector(
        onTap: () {
          // Show keyboard by focusing the hidden TextField
          FocusScope.of(context).requestFocus(_priceFocusNode);
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 19.h),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Dollar sign and price display
              Text(
                "\$ $_displayPrice",
                style: TextStyle(
                  fontFamily: 'Helvetica',
                  fontSize: 48.sp,
                  fontWeight: FontWeight.w700,
                  height: 58 / 48,
                  color: AppColors.primaryColor,
                ),
              ),
              // Vertical divider (cursor line)
              Container(
                height: 48.h,
                width: 1,
                margin: EdgeInsets.only(left: 2.w),
                color: AppColors.primaryColor,
              ),
              // Hidden TextField for input
              SizedBox(
                width: 1,
                child: TextField(
                  controller: _priceController,
                  focusNode: _priceFocusNode,
                  keyboardType: TextInputType.number,
                  inputFormatters: [
                    FilteringTextInputFormatter.digitsOnly,
                    LengthLimitingTextInputFormatter(7), // Max 9,999,999
                  ],
                  decoration: const InputDecoration(border: InputBorder.none),
                  onChanged: (value) {
                    setState(() {
                      if (_isFirstTap) {
                        _isFirstTap = false;
                        _displayPrice = _formatPrice(value);
                      } else {
                        _displayPrice = _formatPrice(value);
                      }
                    });
                    // Save to cubit
                    context.read<AddPropertyCubit>().setPricingPagePriceChanged(
                      value.replaceAll(',', ''),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRecommendedSection() {
    // "Recommended Rent: $1,650 Per Month" centered, blue italic
    return Center(
      child: RichText(
        text: TextSpan(
          style: AppTextStyleSU.regular14(
            const Color(0xFF005CE6),
            textHeight: 18 / 14,
          ).copyWith(fontStyle: FontStyle.italic),
          children: [
            TextSpan(
              text: AppLocalizations.of(context).addPropertyRecommendedRentLabel,
            ),
            TextSpan(
              text: "\$${NumberFormat('#,###').format(_recommendedPrice)}",
              style: AppTextStyleSU.semiBold14(
                const Color(0xFF005CE6),
                textHeight: 18 / 14,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
            TextSpan(
              text: AppLocalizations.of(context).addPropertyPerMonthSuffix,
              style: AppTextStyleSU.semiBold14(
                const Color(0xFF005CE6),
                textHeight: 18 / 14,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimilarListingsTitle() {
    return Text(
      AppLocalizations.of(context).addPropertySimilarRentalsTitle,
      style: AppTextStyleSU.semiBold16(
        AppColors.primaryColor,
        textHeight: 19 / 16,
      ),
    );
  }

  Widget _buildSimilarListingsCarousel() {
    return SizedBox(
      height: 216.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: _similarListings.length,
        separatorBuilder: (_, __) => 12.horizontalSpace,
        itemBuilder: (context, index) {
          return _buildListingCard(_similarListings[index]);
        },
      ),
    );
  }

  Widget _buildListingCard(Map<String, dynamic> listing) {
    // Same card design as SetPricePage
    return Container(
      width: 300.w,
      height: 216.h,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          children: [
            // Background image
            Image.asset(
              listing['image'],
              width: 300.w,
              height: 216.h,
              fit: BoxFit.cover,
              errorBuilder:
                  (context, error, stackTrace) => Container(
                    width: 300.w,
                    height: 216.h,
                    color: Colors.grey[300],
                    child: Icon(Icons.home, size: 48.sp, color: Colors.grey),
                  ),
            ),
            // Badges (DOM / Match) - kept commented out based on reference
            /*
            Positioned(
              left: 12.w,
              top: 12.h,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: AppColors.primaryColor,
                  borderRadius: BorderRadius.circular(16.r),
                ),
                child: Text(
                  "DOM: ${listing['dom']} Days",
                  style: AppTextStyleSU.semiBold14(
                    Colors.white,
                    textHeight: 14 / 14,
                  ),
                ),
              ),
            ),
            */

            // Bottom info section
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16.r),
                  bottomRight: Radius.circular(16.r),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 3.55, sigmaY: 3.55),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 16.w,
                      vertical: 10.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primaryColor.withValues(alpha: 0.3),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Price
                        Text(
                          listing['price'],
                          style: AppTextStyleSU.semiBold18(
                            Colors.white,
                            textHeight: 18 / 18,
                          ),
                        ),
                        8.verticalSpace,
                        // Location row
                        Row(
                          children: [
                            SvgIcon(
                              assetPath: ImagePath.ionLocationOutline,
                              width: 16.w,
                              height: 16.h,
                              color: Colors.white,
                            ),
                            4.horizontalSpace,
                            Text(
                              listing['location'],
                              style: AppTextStyleSU.regular16(
                                Colors.white,
                                textHeight: 16 / 16,
                              ),
                            ),
                          ],
                        ),
                      ],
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

  Widget _buildBottomSection() {
    final bool isValid =
        _priceController.text.isNotEmpty &&
        _priceController.text != "00" &&
        _priceController.text != "0";

    return Container(
      height: 110.h,
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        children: [
          12.verticalSpace,
          // Next Button
          AppCommonButtonContainer(
            text: widget.isEditMode
                ? AppLocalizations.of(context).save
                : AppLocalizations.of(context).next,
            height: 50.h,
            onPressed: () async {
              if (isValid) {
                if (widget.isEditMode) {
                  final success =
                      await context
                          .read<AddPropertyCubit>()
                          .submitFullProperty();
                  if (success && context.mounted) {
                    Navigator.of(context).popUntil((route) {
                      return route.isFirst ||
                          route.settings.name == 'EditPropertyDetailsPage';
                    });
                  }
                } else {
                  // Navigate to Ownership page
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const OwnershipPage(),
                    ),
                  );
                }
              }
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor:
                isValid ? AppColors.primaryColor : const Color(0xFFE5E7EB),
            textColor: isValid ? Colors.white : const Color(0xFF9AA2B0),
          ),
          if (!widget.isEditMode) ...[
            12.verticalSpace,
            // Progress bar
            _buildProgressBar(),
            16.verticalSpace,
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // Shows progress similar to existing screens
    // Adjust active indices as needed for this step in the flow
    return Row(
      children: List.generate(5, (index) {
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
            decoration: BoxDecoration(
              color:
                  index <=
                          2 // 3 segments active (0, 1, 2)
                      ? AppColors.primaryColor
                      : const Color(0xFFE5E7EB),
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
