import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/add_property/pages/property_status/property_status_page.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class SetPricePage extends StatefulWidget {
  const SetPricePage({super.key});

  @override
  State<SetPricePage> createState() => _SetPricePageState();
}

class _SetPricePageState extends State<SetPricePage> {
  final TextEditingController _priceController = TextEditingController();
  final FocusNode _priceFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  void _updateKeyboardVisibility() {
    final hasFocus = _priceFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void initState() {
    super.initState();
    _priceFocusNode.addListener(_updateKeyboardVisibility);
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
                        // Recommended & CAD
                        _buildRecommendedSection(),
                        48.verticalSpace,
                        // Similar listings title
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
            text: AppLocalizations.of(context).addPropertySetPriceTitlePrefix,
          ),
          TextSpan(
            text: AppLocalizations.of(context).addPropertySetPriceTitleHighlight,
            style: AppTextStyleSU.semiBold24(
              const Color(0xFF0052B3),
              textHeight: 32 / 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtitle() {
    return Text(
      AppLocalizations.of(context).addPropertyChangeAnytime,
      style: AppTextStyleSU.regular16(
        const Color(0xFF6A7282),
        textHeight: 16 / 16,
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
            AppLocalizations.of(context).addPropertyUtilitiesIncludedInPrice,
            style: AppTextStyleSU.regular16(
              AppColors.primaryColor,
              textHeight: 16 / 16,
            ),
          ),
        ),
        // Custom Toggle Switch matching Figma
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
      },
      child: Container(
        width: 40.w,
        height: 24.h,
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.5.h),
        decoration: BoxDecoration(
          color: _utilitiesIncluded
              ? AppColors.primaryColor  // #001D3D when active
              : const Color(0xFF99A1AF), // Grey when inactive
          borderRadius: BorderRadius.circular(75.r),
        ),
        child: AnimatedAlign(
          duration: const Duration(milliseconds: 200),
          alignment: _utilitiesIncluded
              ? Alignment.centerRight
              : Alignment.centerLeft,
          child: Container(
            width: 20.w,
            height: 20.h,
            decoration: const BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
            ),
            child: _utilitiesIncluded
                ? Center(
                    child: Icon(
                      Icons.check_rounded,
                      size: 14.sp,
                      color: AppColors.primaryColor,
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
    String cleanValue = value.replaceAll(',', '').replaceFirst(RegExp(r'^0+'), '');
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
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16.r),
          ),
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
                  decoration: const InputDecoration(
                    border: InputBorder.none,
                  ),
                  onChanged: (value) {
                    setState(() {
                      if (_isFirstTap) {
                        _isFirstTap = false;
                        // Clear the "00" on first input
                        _displayPrice = _formatPrice(value);
                      } else {
                        _displayPrice = _formatPrice(value);
                      }
                    });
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
    return Center(
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 6.w, vertical: 9.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Recommended text
            Text(
              AppLocalizations.of(context).addPropertyRecommended,
              style: AppTextStyleSU.semiBold14(
                const Color(0xFF0052B3),
                textHeight: 17 / 14,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
            4.horizontalSpace,
            // Recommended price
            Text(
              "\$${_recommendedPrice.toInt()}",
              style: AppTextStyleSU.semiBold16(
                const Color(0xFF0052B3),
                textHeight: 18 / 16,
              ).copyWith(fontStyle: FontStyle.italic),
            ),
            8.horizontalSpace,
            // CAD with dropdown
            Row(
              children: [
                Text(
                  AppLocalizations.of(context).addPropertyCurrencyCad,
                  style: AppTextStyleSU.semiBold16(
                    AppColors.primaryColor,
                    textHeight: 19 / 16,
                  ),
                ),
                4.horizontalSpace,
                Icon(
                  Icons.keyboard_arrow_down,
                  size: 16.sp,
                  color: AppColors.primaryColor,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSimilarListingsTitle() {
    return Text(
      AppLocalizations.of(context).addPropertyCheckSimilarListings,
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
    return Container(
      width: 300.w,
      height: 216.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
      ),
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
              errorBuilder: (context, error, stackTrace) => Container(
                width: 300.w,
                height: 216.h,
                color: Colors.grey[300],
                child: Icon(Icons.home, size: 48.sp, color: Colors.grey),
              ),
            ),
            // DOM badge (top left)
            // Positioned(
            //   left: 12.w,
            //   top: 12.h,
            //   child: Container(
            //     padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            //     decoration: BoxDecoration(
            //       color: AppColors.primaryColor,
            //       borderRadius: BorderRadius.circular(16.r),
            //     ),
            //     child: Text(
            //       "DOM: ${listing['dom']} Days",
            //       style: AppTextStyleSU.semiBold14(
            //         Colors.white,
            //         textHeight: 14 / 14,
            //       ),
            //     ),
            //   ),
            // ),
            // Match badge (top right)
            // Positioned(
            //   right: 12.w,
            //   top: 12.h,
            //   child: Container(
            //     padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
            //     decoration: BoxDecoration(
            //       color: AppColors.primaryColor.withValues(alpha: 0.5),
            //       borderRadius: BorderRadius.circular(16.r),
            //     ),
            //     child: Text(
            //       "${listing['match']}% Match",
            //       style: AppTextStyleSU.regular14(
            //         Colors.white,
            //         textHeight: 14 / 14,
            //       ),
            //     ),
            //   ),
            // ),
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
                    padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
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
            // Bed/Bath icons (overlaying bottom section)
            // Positioned(
            //   left: 16.w,
            //   bottom: 60.h,
            //   child: Row(
            //     children: [
            //       // Beds
            //       Image.asset(
            //         ImagePath.newBedroom,
            //         width: 24.w,
            //         height: 24.h,
            //       ),
            //       3.horizontalSpace,
            //       Text(
            //         "${listing['beds']}",
            //         style: AppTextStyleSU.regular14(
            //           Colors.white,
            //           textHeight: 14 / 14,
            //         ),
            //       ),
            //       12.horizontalSpace,
            //       // Baths
            //       Image.asset(
            //         ImagePath.newBathroom,
            //         width: 24.w,
            //         height: 24.h,
            //       ),
            //       3.horizontalSpace,
            //       Text(
            //         "${listing['baths']}",
            //         style: AppTextStyleSU.regular14(
            //           Colors.white,
            //           textHeight: 14 / 14,
            //         ),
            //       ),
            //     ],
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomSection() {
    final bool isValid = _priceController.text.isNotEmpty && 
                         _priceController.text != "00" && 
                         _priceController.text != "0";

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
            text: AppLocalizations.of(context).save,
            height: 50.h,
            onPressed: () {
              if (isValid) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const PropertyStatusPage(),
                  ),
                );
              }
            },
            borderRadius: BorderRadius.circular(16.r),
            borderColor: Colors.transparent,
            backgroundColor: isValid
                ? AppColors.primaryColor
                : const Color(0xFFE5E7EB),
            textColor: isValid ? Colors.white : const Color(0xFF9AA2B0),
          ),
          12.verticalSpace,
          // Progress bar
          _buildProgressBar(),
          16.verticalSpace,
        ],
      ),
    );
  }

  Widget _buildProgressBar() {
    // CSS: First segment full + second half active (1.5 segments)
    return Row(
      children: List.generate(6, (index) {
        return Expanded(
          child: index == 1
              // Second segment - half filled
              ? Container(
                  height: 4.h,
                  margin: EdgeInsets.only(right: 5.w),
                  child: Row(
                    children: [
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(4.75.r),
                              bottomLeft: Radius.circular(4.75.r),
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFE5E7EB),
                            borderRadius: BorderRadius.only(
                              topRight: Radius.circular(4.75.r),
                              bottomRight: Radius.circular(4.75.r),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                )
              // Other segments - full color
              : Container(
                  height: 4.h,
                  margin: EdgeInsets.only(right: index < 5 ? 5.w : 0),
                  decoration: BoxDecoration(
                    color: index == 0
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
