import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_investments/properties_listing/property_listing_detail.dart';
import 'package:revun/common_widget/property_list_widget.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/properties_list_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class PropertiesList extends StatefulWidget {
  const PropertiesList({super.key});

  static MaterialPageRoute route() =>
      MaterialPageRoute(builder: (context) => PropertiesList());
  @override
  State<PropertiesList> createState() => _PropertiesListState();
}

class _PropertiesListState extends State<PropertiesList> {
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);
  List<PropertiesListData> properties = [
    PropertiesListData(
      id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
      address: "422 Cherry Street, Toronto, ON M5A 4T3",
      bedrooms: "1",
      bathrooms: "1",
      updatedAt: DateTime.parse("2026-05-13T10:01:08.173Z"),
      latitude: "43.6494",
      longitude: "-79.3551",
      price: 2500,
      thumbnailUrl:
          "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
      propertyType: "Apartment",
      city: "Toronto",
      province: "Ontario",
      postalCode: "M5A 4T3",
      parkingGarage: 1,
      squareFeet: 650,
      propertyCondition: "New",
      availableDate: DateTime.parse("2026-06-01T00:00:00.000Z"),
      propertyStatus: "Vacant",
      liked: false,
      isNewProperty: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        flexibleSpace: SafeArea(
          child: Row(
            children: [
              IconButton(
                icon: Padding(
                  padding: EdgeInsets.only(left: 4.0, bottom: 4.0),
                  child: SvgPicture.asset(
                    ImagePath.backThemeIcon,
                    height: 40.h,
                    width: 40.w,
                  ),
                ),
                onPressed: () => Navigator.pop(context),
              ),
              Expanded(
                child: TextField(
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).propertiesListSearchProperty,
                    hintStyle: AppTextStyleSU.regular16(
                      AppColors.activeBorderColor,
                    ),
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(left: 16.0, right: 8.0),
                      child: Icon(Icons.search, color: AppColors.secondaryText),
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 0,
                      minHeight: 0,
                    ),
                    filled: true,
                    fillColor: Color(0xFFF9FAFB),
                    border: OutlineInputBorder(
                      borderSide: BorderSide.none,
                      borderRadius: BorderRadius.circular(100),
                    ),
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  NavigationService.navigateTo(AppRoutes.myPropertyMapView);
                },
                child: SvgPicture.string(
                  '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M21 18.7489V26.9989M27 20.9989V29.2489M27.503 32.7479L32.378 30.3099C32.759 30.1199 33 29.7299 33 29.3039V16.8189C33 15.9829 32.12 15.4389 31.372 15.8129L27.503 17.7469C27.3469 17.8254 27.1747 17.8662 27 17.8662C26.8253 17.8662 26.6531 17.8254 26.497 17.7469L21.503 15.2509C21.3467 15.1732 21.1745 15.1328 21 15.1328C20.8255 15.1328 20.6533 15.1732 20.497 15.2509L15.622 17.6879C15.4355 17.7818 15.2787 17.9255 15.1689 18.1031C15.0591 18.2806 15.0006 18.4852 15 18.6939V31.1789C15 32.0149 15.88 32.5589 16.628 32.1849L20.497 30.2509C20.6531 30.1725 20.8253 30.1316 21 30.1316C21.1747 30.1316 21.3469 30.1725 21.503 30.2509L26.497 32.7479C26.814 32.9059 27.187 32.9059 27.503 32.7479Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                ),
              ),
              16.horizontalSpace,
            ],
          ),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _tabBars(context),
            ValueListenableBuilder(
              valueListenable: _selectedIndex,
              builder: (context, value, child) {
                return _body(context);
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabBars(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tabs = [
      " ${l10n.propertiesTabAll}",
      " ${l10n.propertiesTabCondos}",
      " ${l10n.propertiesTabHouses}",
      " ${l10n.propertiesTabApartments}",
    ];
    final tabValues = [properties.length, 0, 0, 0];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: ValueListenableBuilder<int>(
        valueListenable: _selectedIndex,
        builder: (context, value, _) {
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: List.generate(tabs.length, (index) {
                final bool isActive = value == index;

                final String countText =
                    tabValues[index] > 0
                        ? "  ${tabValues[index] > 9 ? tabValues[index] : "0${tabValues[index]}"} "
                        : " ";

                final TextSpan span = TextSpan(
                  text: tabs[index],
                  style:
                      isActive
                          ? AppTextStyleSU.semiBold16(AppColors.primaryColor)
                          : AppTextStyleSU.regular16(AppColors.secondaryText),
                  children: [
                    if (countText.isNotEmpty)
                      TextSpan(
                        text: countText,
                        style: AppTextStyleSU.regular16(
                          AppColors.secondaryText,
                        ),
                      ),
                  ],
                );

                final TextPainter textPainter = TextPainter(
                  text: span,
                  maxLines: 1,
                  textDirection: TextDirection.ltr,
                )..layout();

                final double textWidth = textPainter.width;

                return GestureDetector(
                  onTap: () => _selectedIndex.value = index,
                  child: Padding(
                    padding: EdgeInsets.only(right: 24.w),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(text: span),
                        12.verticalSpace,
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          height: 2.h,
                          width: isActive ? textWidth : 0,
                          decoration: BoxDecoration(
                            color: AppColors.primaryColor,
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          );
        },
      ),
    );
  }

  Widget _body(BuildContext context) {
    if (_selectedIndex.value > 0) {
      return Container(
        alignment: Alignment.center,
        width: getScreenWidth(),
        margin: const EdgeInsets.only(top: 100),
        child: Text(
          AppLocalizations.of(context).propertiesListNoPropertiesFound,
          style: AppTextStyleSU.semiBold16(AppColors.secondaryText),
        ),
      );
    }

    return Expanded(
      child: ListView.separated(
        shrinkWrap: true,
        primary: true,
        itemCount: properties.length,
        separatorBuilder: (context, index) => 24.verticalSpace,
        itemBuilder: (context, index) {
          final property = properties[index];
          return PropertyListWidget(
            key: PageStorageKey(index),
            propertyId: property.id,
            price: (property.price ?? 0).toDouble(),
            onTap: () {
              Navigator.of(
                context,
              ).push(PropertyListingDetail.route(property.id ?? ""));
            },
            showCheckBox: false,
            image: property.thumbnailUrl ?? '',
            address: [
              property.address,
              property.city,
              property.province,
            ].join(', '),
            bed: property.bedrooms ?? '0',
            bath: property.bathrooms ?? '0',
            isFavourite: property.liked ?? false,
            showAnimation: false,
            myProperty: true,
          );
        },
      ),
    );
  }
}
