import 'package:flutter/material.dart';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/my_investments/properties_listing/pinned_header_options_delegate.dart';
import 'package:revun/app_pages/my_investments/properties_listing/stays/stays_view.dart';
import 'package:revun/app_pages/my_investments/properties_listing/units/units_view.dart';
import 'package:revun/app_pages/my_investments/transactions/transactions_graph.dart';
import 'package:revun/app_pages/my_investments/transactions/transactions_screen.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_cubit.dart';
import 'package:revun/app_pages/property_details/cubit/property_detail_state.dart';
import 'package:revun/app_pages/profile_view/profile_screen.dart';
import 'package:revun/common_widget/app_loader.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/extensions/num_extension.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/models/property_details_model.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';

class PropertyListingDetail extends StatefulWidget {
  final String propertyId;
  const PropertyListingDetail(this.propertyId, {super.key});

  static MaterialPageRoute route(String propertyId) => MaterialPageRoute(
    builder:
        (context) => BlocProvider(
          create: (context) => PropertyDetailCubit(),
          child: PropertyListingDetail(propertyId),
        ),
  );

  @override
  State<PropertyListingDetail> createState() => _PropertyListingDetailState();
}

class _PropertyListingDetailState extends State<PropertyListingDetail> {
  double netIncome = 200900.0;
  double income = 246900.0;
  double expenses = 85621.0;

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isPinned = ValueNotifier(false);

  @override
  void initState() {
    context.read<PropertyDetailCubit>().loadProperty(widget.propertyId);
    context.read<PropertyDetailCubit>().loadSimilarProperties(
      widget.propertyId,
    );
    context.read<PropertyDetailCubit>().addPropertyMarker();
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      FocusScope.of(context).unfocus();
    });
    _scrollController.addListener(() {
      if (_scrollController.hasClients) {
        final isNowPinned = _scrollController.offset > (393.h - kToolbarHeight);
        if (isNowPinned != _isPinned.value) {
          _isPinned.value = isNowPinned;
        }
      }
    });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (_) {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        body: Stack(
          children: [
            BlocBuilder<PropertyDetailCubit, PropertyDetailState>(
              builder: (context, state) {
                return state.propertyDetailsModel?.data == null
                    ? AppLoader()
                    : CustomScrollView(
                      controller: _scrollController,
                      slivers: [
                        SliverAppBar(
                          pinned: true,
                          expandedHeight: 393.h,
                          backgroundColor: Colors.white,
                          surfaceTintColor: Colors.white,
                          elevation: 0,
                          leading: ValueListenableBuilder<bool>(
                            valueListenable: _isPinned,
                            builder: (context, value, child) {
                              return Padding(
                                padding: EdgeInsets.only(
                                  left: 8.w,
                                  bottom: _isPinned.value ? 5.h : 0.h,
                                ),
                                child: IconButton(
                                  padding: EdgeInsets.zero,
                                  onPressed: () => Navigator.pop(context),
                                  icon: SvgIcon(
                                    assetPath:
                                        value
                                            ? ImagePath.backThemeIcon
                                            : ImagePath.backIcon,
                                    height: 40.h,
                                    width: 40.w,
                                  ),
                                ),
                              );
                            },
                          ),
                          titleSpacing: 0,
                          centerTitle: false,
                          title: ValueListenableBuilder<bool>(
                            valueListenable: _isPinned,
                            builder: (context, value, child) {
                              if (!value) return const SizedBox.shrink();

                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  SvgPicture.string(
                                    '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M10 1.875C6.89453 1.875 4.375 4.27305 4.375 7.22656C4.375 10.625 8.125 16.0105 9.50195 17.8707C9.55911 17.9492 9.63402 18.0131 9.72058 18.0572C9.80713 18.1012 9.90288 18.1242 10 18.1242C10.0971 18.1242 10.1929 18.1012 10.2794 18.0572C10.366 18.0131 10.4409 17.9492 10.498 17.8707C11.875 16.0113 15.625 10.6277 15.625 7.22656C15.625 4.27305 13.1055 1.875 10 1.875Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10 9.375C11.0355 9.375 11.875 8.53553 11.875 7.5C11.875 6.46447 11.0355 5.625 10 5.625C8.96447 5.625 8.125 6.46447 8.125 7.5C8.125 8.53553 8.96447 9.375 10 9.375Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                                  ),
                                  8.horizontalSpace,
                                  Expanded(
                                    child: Text(
                                      state
                                              .propertyDetailsModel
                                              ?.data
                                              ?.address ??
                                          "",
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),

                          actions: [
                            ValueListenableBuilder(
                              valueListenable: _isPinned,
                              builder: (context, value, child) {
                                return IconButton(
                                  onPressed: () {
                                    // Handle menu action
                                  },
                                  icon: SvgIcon(
                                    assetPath: ImagePath.more,
                                    height: 18.h,
                                    width: 4.w,
                                    color: _isPinned.value ? AppColors.primaryText : AppColors.textWhiteColor,
                                  ),
                                );
                              },
                            ),
                            12.horizontalSpace,
                          ],

                          flexibleSpace: FlexibleSpaceBar(
                            background: InkWell(
                              onTap:
                                  () => NavigationService.navigateTo(
                                    AppRoutes.photosAndVideosView,
                                  ),
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  ClipRRect(
                                    child: PageView.builder(
                                      itemCount: fullPhotosList.length,
                                      itemBuilder: (context, index) {
                                        return Image.asset(
                                          fullPhotosList[index],
                                          fit: BoxFit.cover,
                                          height: 393.h,
                                        );
                                      },
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0.h,
                                    right: 0.w,
                                    child: ClipRRect(
                                      child: BackdropFilter(
                                        filter: ImageFilter.blur(
                                          sigmaX: 12,
                                          sigmaY: 12,
                                        ),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 16,
                                            vertical: 10,
                                          ),
                                          width: getScreenWidth(),
                                          decoration: BoxDecoration(
                                            color: AppColors.iconOverlayColor,
                                          ),
                                          child: _myPropertyDetail(
                                            state.propertyDetailsModel?.data,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        SliverToBoxAdapter(child: SizedBox(height: 32.h)),
                        SliverPersistentHeader(
                          pinned: true,
                          delegate: PinnedHeaderOptionsDelegate(),
                        ),
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: EdgeInsets.only(bottom: 90.h),
                            child: _buildDetailsSection(
                              context,
                              state.propertyDetailsModel?.data,
                            ),
                          ),
                        ),
                      ],
                    );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _myPropertyDetail(PropertyDetailsData? data) => Row(
    children: [
      Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SvgPicture.string(
            '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M20 10.25C16.2734 10.25 13.25 13.1277 13.25 16.6719C13.25 20.75 17.75 27.2127 19.4023 29.4448C19.4709 29.5391 19.5608 29.6157 19.6647 29.6686C19.7686 29.7215 19.8835 29.749 20 29.749C20.1165 29.749 20.2314 29.7215 20.3353 29.6686C20.4392 29.6157 20.5291 29.5391 20.5977 29.4448C22.25 27.2136 26.75 20.7533 26.75 16.6719C26.75 13.1277 23.7266 10.25 20 10.25Z" stroke="white" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20 19.25C21.2426 19.25 22.25 18.2426 22.25 17C22.25 15.7574 21.2426 14.75 20 14.75C18.7574 14.75 17.75 15.7574 17.75 17C17.75 18.2426 18.7574 19.25 20 19.25Z" stroke="white" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
            colorFilter: const ColorFilter.mode(Colors.white, BlendMode.srcIn),
          ),
          Container(
            constraints: BoxConstraints(maxWidth: 200.w),
            child: Text(
              data?.address ?? "",
              style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      Spacer(),
      ClipRRect(
        borderRadius: BorderRadius.circular(14.r),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: Container(
            width: 80.w,
            height: 32.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.blueSegment.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(14.r),
              border: Border.all(color: AppColors.blueSegment, width: 1.5),
            ),
            child: Text(
              AppLocalizations.of(context).propertyListingForRent,
              style: AppTextStyleSU.regular14(AppColors.textWhiteColor),
            ),
          ),
        ),
      ),
    ],
  );

  Widget _buildDetailsSection(BuildContext context, PropertyDetailsData? data) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        32.verticalSpace,
        UnitsView(),
        42.verticalSpace,
        StaysView(),
        48.verticalSpace,
        _buildTransactionsSection(),
        32.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: meetTheTeamWidget(),
        ),
      ],
    );
  }

  Widget _buildTransactionsSection() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            behavior: HitTestBehavior.translucent,
            onTap: () {
              Navigator.of(context).push(TransactionsScreen.route());
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    SvgPicture.string(
                      '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M29 29H12.6C12.0399 29 11.7599 29 11.546 28.891C11.3578 28.7951 11.2049 28.6422 11.109 28.454C11 28.2401 11 27.9601 11 27.4V11M29 15L23.5657 20.4343C23.3677 20.6323 23.2687 20.7313 23.1545 20.7684C23.0541 20.8011 22.9459 20.8011 22.8455 20.7684C22.7313 20.7313 22.6323 20.6323 22.4343 20.4343L20.5657 18.5657C20.3677 18.3677 20.2687 18.2687 20.1545 18.2316C20.0541 18.1989 19.9459 18.1989 19.8455 18.2316C19.7313 18.2687 19.6323 18.3677 19.4343 18.5657L15 23M29 15H25M29 15V19" stroke="#001D3D" stroke-width="1.75" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                    ),
                    8.horizontalSpace,
                    Text(
                      AppLocalizations.of(context).propertyListingPropertyTransactions,
                      style: AppTextStyleSU.regular20(AppColors.primaryText),
                    ),
                  ],
                ),
                Icon(Icons.arrow_forward_ios, size: 16),
              ],
            ),
          ),
          16.verticalSpace,
          if (income == 0 && expenses == 0)
            Padding(
              padding: const EdgeInsets.only(left: 8.0),
              child: Text(
                AppLocalizations.of(context).propertyListingTransactionsEmpty,
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor,
                  textHeight: 20 / 16,
                ),
              ),
            ),
          16.verticalSpace,
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Text(
              AppLocalizations.of(context).propertyListingNetIncome,
              style: AppTextStyleSU.regular14(AppColors.subTextColor),
            ),
          ),
          8.verticalSpace,
          Padding(
            padding: const EdgeInsets.only(left: 8.0),
            child: Text(
              "\$${netIncome.toCurrency()}",
              style: AppTextStyleSU.regular24(AppColors.primaryText),
            ),
          ),
          16.verticalSpace,
          Row(
            children: [
              8.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).propertyListingIncome,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                    8.verticalSpace,
                    Text(
                      "\$${income.toCurrency()}",
                      style: AppTextStyleSU.regular20(AppColors.blueSegment),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppLocalizations.of(context).propertyListingExpenses,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                    8.verticalSpace,
                    Text(
                      "\$${expenses.toCurrency()}",
                      style: AppTextStyleSU.regular20(AppColors.errorColor),
                    ),
                  ],
                ),
              ),
            ],
          ),
          40.verticalSpace,
          // Simple Chart Placeholder
          SizedBox(
            height: 186.h,
            width: double.infinity,
            child: TransactionsGraph(),
          ),
          34.verticalSpace,
        ],
      ),
    );
  }

  Widget meetTheTeamWidget() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ProfileScreen()),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).propertyListingMeetTheTeam,
            style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
          ),
          28.verticalSpace,
          Row(
            children: [
              Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 108.h,
                        width: 108.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage(ImagePath.profileImageRounded),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 4,
                        child: SvgIcon(
                          assetPath: ImagePath.verifiedBlueIcon,
                          height: 24.h,
                          width: 24.w,
                        ),
                      ),
                    ],
                  ),
                  8.verticalSpace,
                  Text(
                    "Tony S",
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  ),
                  8.verticalSpace,
                  Text(
                    AppLocalizations.of(context).propertyListingPropertyManager,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                ],
              ),
              18.horizontalSpace,
              Column(
                children: [
                  Stack(
                    children: [
                      Container(
                        height: 108.h,
                        width: 108.w,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage(ImagePath.profileImage2),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        bottom: 10,
                        right: 4,
                        child: SvgIcon(
                          assetPath: ImagePath.verifiedBlueIcon,
                          height: 24.h,
                          width: 24.w,
                        ),
                      ),
                    ],
                  ),
                  8.verticalSpace,
                  Text(
                    "Alex M",
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  ),
                  8.verticalSpace,
                  Text(
                    AppLocalizations.of(context).propertyListingListingAgent,
                    style: AppTextStyleSU.regular14(AppColors.subTextColor),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.dark,
        statusBarBrightness: Brightness.light,
      ),
    );
    super.dispose();
  }
}
