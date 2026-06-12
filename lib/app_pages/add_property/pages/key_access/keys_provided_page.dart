import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/add_property_cubit.dart';
import 'package:revun/app_pages/add_property/add_property_state.dart';
import 'package:revun/app_pages/add_property/pages/included_furniture/included_furniture_page.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/add_property/pages/property_dashboard/property_dashboard_page.dart';
import 'package:revun/app_pages/bottom_navigation_bar_view.dart';
import 'package:revun/app_pages/chat/chat_view.dart';
import 'package:revun/app_pages/properties/properties_view.dart';
import 'package:revun/app_pages/add_property/pages/key_access/property_listed_dialog.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

class KeysProvidedPage extends StatefulWidget {
  final bool isEditMode;

  const KeysProvidedPage({super.key, this.isEditMode = false});

  @override
  State<KeysProvidedPage> createState() => _KeysProvidedPageState();
}

class _KeysProvidedPageState extends State<KeysProvidedPage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).addPropertyKeysProvided,
      ),
      body: BlocBuilder<AddPropertyCubit, AddPropertyState>(
        builder: (context, state) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16.w),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      8.verticalSpace,
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).addPropertyKeysYouWill,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.primaryColor,
                                textHeight: 32 / 24,
                              ),
                            ),
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).addPropertyProvide,
                              style: AppTextStyleSU.semiBold24(
                                const Color(0xFF005CE6),
                                textHeight: 32 / 24,
                              ),
                            ),
                          ],
                        ),
                      ),
                      12.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).addPropertyKeysProvidedSubtitle,
                        style: AppTextStyleSU.regular14(
                          const Color(0xFF6A7282),
                          textHeight: 20 / 14,
                        ),
                      ),
                      28.verticalSpace,
                      Padding(
                        padding: EdgeInsets.symmetric(horizontal: 16.w),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              AppLocalizations.of(context).addPropertySelected,
                              style: AppTextStyleSU.semiBold18(
                                AppColors.primaryColor,
                                textHeight: 16 / 18,
                              ),
                            ),
                            Container(
                              height: 24.h,
                              width: 24.w,
                              decoration: BoxDecoration(
                                color: AppColors.backButtonBorderColor,
                                borderRadius: BorderRadius.circular(8.r),
                              ),
                              child: Center(
                                child: Text(
                                  (state.keyAccessState?.totalKeysProvided ?? 0)
                                      .addPrefixzero,
                                  style: AppTextStyleSU.regular14(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: ListView.separated(
                          padding: EdgeInsets.only(top: 16.h),
                          itemBuilder: (context, itemIndex) {
                            final item =
                                state.keyAccessState!.keysProvided![itemIndex]!;
                            return Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 16.w,
                                vertical: 12.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8.r),
                                border: Border.all(
                                  color: AppColors.backButtonBorderColor,
                                  width: 1.5.w,
                                ),
                              ),
                              child: Row(
                                children: [
                                  // Icon without background
                                  SizedBox(
                                    height: 40.h,
                                    width: 40.w,
                                    child: Center(
                                      child: SvgIcon(
                                        assetPath: item.image,
                                        height: 30.h,
                                        width: 30.w,
                                      ),
                                    ),
                                  ),
                                  11.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      item.title,
                                      style: AppTextStyleSU.medium16(
                                        AppColors.primaryText,
                                      ),
                                    ),
                                  ),
                                  SizedBox(
                                    height: 40.h,
                                    width: 110.w,
                                    child: Row(
                                      children: [
                                        12.horizontalSpace,
                                        InkWell(
                                          onTap:
                                              (item.locations?.length ?? 0) <= 0
                                                  ? null
                                                  : () {
                                                    context
                                                        .read<
                                                          AddPropertyCubit
                                                        >()
                                                        .removeKeyLocation(
                                                          itemIndex,
                                                        );
                                                  },
                                          child: Opacity(
                                            opacity:
                                                (item.locations?.length ?? 0) <=
                                                        0
                                                    ? 0.3
                                                    : 1.0,
                                            child: SvgIcon(
                                              assetPath: ImagePath.minusIcon,
                                              height: 28.h,
                                              width: 28.w,
                                            ),
                                          ),
                                        ),
                                        Spacer(),
                                        Text(
                                          "${item.locations?.length ?? 0}",
                                          style: AppTextStyleSU.regular14(
                                            AppColors.primaryText,
                                            textHeight: 1.8,
                                          ),
                                        ),
                                        Spacer(),
                                        InkWell(
                                          onTap: () {
                                            context
                                                .read<AddPropertyCubit>()
                                                .addKeyLocation(itemIndex);
                                          },
                                          child: SvgIcon(
                                            assetPath: ImagePath.plusIcon,
                                            height: 28.h,
                                            width: 28.w,
                                          ),
                                        ),
                                        12.horizontalSpace,
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                          separatorBuilder:
                              (context, index) => 16.verticalSpace,
                          itemCount:
                              state.keyAccessState?.keysProvided?.length ?? 0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              // Bottom section matching KeyAccessPage
              Container(
                height: 110.h,
                padding: EdgeInsets.symmetric(horizontal: 16.w),
                decoration: const BoxDecoration(color: Colors.white),
                child: Column(
                  children: [
                    12.verticalSpace,
                    AppCommonButtonContainer(
                      text:
                          widget.isEditMode
                              ? AppLocalizations.of(context).save
                              : AppLocalizations.of(context).next,
                      height: 50.h,
                      isDisabled: false,
                      onPressed: () async {
                        if (widget.isEditMode) {
                          final success =
                              await context
                                  .read<AddPropertyCubit>()
                                  .submitFullProperty();
                          if (success && context.mounted) {
                            Navigator.of(context).popUntil((route) {
                              return route.isFirst ||
                                  route.settings.name ==
                                      'EditPropertyDetailsPage';
                            });
                          }
                        } else {
                          final success =
                              await context
                                  .read<AddPropertyCubit>()
                                  .submitFullProperty();
                          if (success && mounted) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => BottomNavigationBarView(
                                      initialIndex: 4,
                                      pages: [
                                        PropertiesView(),
                                        Center(
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            ).addPropertyPageUnderBuild,
                                          ),
                                        ),
                                        Center(
                                          child: Text(
                                            AppLocalizations.of(
                                              context,
                                            ).addPropertyPageUnderBuild,
                                          ),
                                        ),
                                        ChatView(),
                                        PropertyDashboardPage(),
                                      ],
                                      onPageLoadDialog:
                                          (context) =>
                                              const PropertyListedDialog(),
                                    ),
                              ),
                            );
                          }
                        }
                      },
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    if (!widget.isEditMode) ...[
                      12.verticalSpace,
                      _buildProgressBar(),
                      16.verticalSpace,
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildProgressBar() {
    // 5 segments, all 5 active
    return Row(
      children: List.generate(5, (index) {
        return Expanded(
          child: Container(
            height: 4.h,
            margin: EdgeInsets.only(right: index < 4 ? 5.w : 0),
            decoration: BoxDecoration(
              color: AppColors.primaryColor,
              borderRadius: BorderRadius.circular(4.75.r),
            ),
          ),
        );
      }),
    );
  }
}
