import 'package:flutter/material.dart';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:rypm_app/app_pages/my_investments/maintenance/maintenance_screen.dart';
import 'package:rypm_app/app_pages/my_investments/services/services_view.dart';
import 'package:rypm_app/app_pages/my_investments/tours/tours_view.dart';
import 'package:rypm_app/app_pages/my_investments/transactions/transactions_graph.dart';
import 'package:rypm_app/app_pages/my_investments/transactions/transactions_screen.dart';
import 'package:rypm_app/app_pages/property_details/cubit/property_detail_cubit.dart';
import 'package:rypm_app/app_pages/property_details/cubit/property_detail_state.dart';
import 'package:rypm_app/app_pages/property_details/owner_profile_view.dart';
import 'package:rypm_app/common_widget/app_loader.dart';
import 'package:rypm_app/extensions/screen_dimensions.dart';
import 'package:rypm_app/models/properties_list_model.dart';
import 'package:rypm_app/models/property_details_model.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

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
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);
  double netIncome = 0.0;
  double income = 0.0;
  double expenses = 0.0;

  List<PropertiesListData> compareProperty = [];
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
    super.initState();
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

  bool isTimelineExpanded = false;
  // bool isPropertyLiked = false;
  final date = '10/02/24';
  final time = '9:55 AM';
  final ScrollController _scrollController = ScrollController();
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
                          leadingWidth: 70.w,
                          leading: Padding(
                            padding: const EdgeInsets.all(6),
                            child: GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: SvgIcon(
                                assetPath: ImagePath.backIcon,
                                height: 40.h,
                                width: 40.w,
                              ),
                            ),
                          ),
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
              "For Rent",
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
        Container(
          height: 112,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border(
              bottom: BorderSide(color: Colors.transparent, width: 1),
            ),
          ),
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          alignment: Alignment.center,
          child: Row(
            children: [
              Expanded(
                child: _buildActionButton(
                  icon:
                      '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 15L21.75 21.75M15 15H10.5L9 10.5L10.5 9L15 10.5V15ZM34.8885 10.1115L30.9471 14.0529C30.353 14.647 30.056 14.944 29.9447 15.2865C29.8468 15.5877 29.8468 15.9123 29.9447 16.2135C30.056 16.556 30.353 16.853 30.9471 17.4471L31.3029 17.8029C31.897 18.397 32.194 18.694 32.5365 18.8053C32.8377 18.9032 33.1623 18.9032 33.4635 18.8053C33.806 18.694 34.103 18.397 34.6971 17.8029L38.3839 14.1161C38.781 15.0823 39 16.1406 39 17.25C39 21.8063 35.3063 25.5 30.75 25.5C30.2007 25.5 29.6639 25.4463 29.1446 25.3439C28.4154 25.2001 28.0508 25.1282 27.8298 25.1502C27.5948 25.1736 27.479 25.2089 27.2708 25.3203C27.0749 25.4251 26.8785 25.6215 26.4855 26.0145L15.75 36.75C14.5074 37.9926 12.4926 37.9926 11.25 36.75C10.0074 35.5073 10.0074 33.4926 11.25 32.25L21.9855 21.5145C22.3785 21.1215 22.5749 20.9251 22.6797 20.7292C22.7911 20.521 22.8264 20.4052 22.8498 20.1702C22.8718 19.9492 22.7999 19.5846 22.6561 18.8554C22.5537 18.3361 22.5 17.7993 22.5 17.25C22.5 12.6937 26.1937 9 30.75 9C32.2583 9 33.672 9.40473 34.8885 10.1115ZM24.0001 28.4999L32.25 36.7498C33.4926 37.9925 35.5073 37.9925 36.75 36.7498C37.9926 35.5072 37.9926 33.4925 36.75 32.2498L29.963 25.4629C29.4825 25.4175 29.0141 25.3308 28.5612 25.2065C27.9776 25.0463 27.3374 25.1626 26.9095 25.5905L24.0001 28.4999Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                  title: "Maintenance",
                  badge: null,
                  onTap: () {
                    Navigator.of(context).push(MaintenanceScreen.route());
                  },
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: _buildActionButton(
                  icon:
                      '''<svg width="48" height="48" fill=none viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
<path d="M34.6055 9.0498C36.0317 9.0498 37.1924 10.2104 37.1924 11.6367V12.7021L37.2256 12.7139C38.2293 13.0699 38.9502 14.0285 38.9502 15.1523V36.3633C38.9502 37.7896 37.7896 38.9502 36.3633 38.9502H11.6367C10.2104 38.9502 9.0498 37.7896 9.0498 36.3633V15.1523C9.0498 14.0285 9.77073 13.0699 10.7744 12.7139L10.8076 12.7021V11.6367C10.8076 10.2104 11.9683 9.0498 13.3945 9.0498C14.8208 9.0498 15.9814 10.2104 15.9814 11.6367V12.5654H17.8975V11.6367C17.8975 10.2104 19.0581 9.0498 20.4844 9.0498C21.9106 9.0498 23.0713 10.2104 23.0713 11.6367V12.5654H24.9287V11.6367C24.9287 10.2104 26.0894 9.0498 27.5156 9.0498C28.9419 9.0498 30.1025 10.2104 30.1025 11.6367V12.5654H32.0186V11.6367C32.0186 10.2104 33.1792 9.0498 34.6055 9.0498ZM15.833 14.2568C15.477 15.2605 14.5184 15.9814 13.3945 15.9814C12.3674 15.9814 11.4779 15.3795 11.0605 14.5098L11.0303 14.4453L10.9805 14.4961C10.8123 14.6642 10.708 14.8962 10.708 15.1523V36.3633C10.708 36.8755 11.1245 37.292 11.6367 37.292H36.3633C36.8755 37.292 37.292 36.8755 37.292 36.3633V15.1523C37.292 14.8961 37.1875 14.6642 37.0195 14.4961L36.9697 14.4453L36.9395 14.5098C36.5221 15.3795 35.6325 15.9814 34.6055 15.9814C33.4817 15.9814 32.523 15.2605 32.167 14.2568L32.1553 14.2236H29.9658L29.9541 14.2568C29.5981 15.2605 28.6395 15.9814 27.5156 15.9814C26.3918 15.9814 25.4331 15.2605 25.0771 14.2568L25.0654 14.2236H22.9346L22.9229 14.2568C22.5668 15.2605 21.6082 15.9814 20.4844 15.9814C19.3605 15.9814 18.4019 15.2605 18.0459 14.2568L18.0342 14.2236H15.8447L15.833 14.2568ZM13.3945 10.708C12.8823 10.708 12.4658 11.1245 12.4658 11.6367V13.3945C12.4658 13.9068 12.8823 14.3232 13.3945 14.3232C13.9068 14.3232 14.3232 13.9068 14.3232 13.3945V11.6367C14.3232 11.1245 13.9068 10.708 13.3945 10.708ZM20.4844 10.708C19.9721 10.708 19.5557 11.1245 19.5557 11.6367V13.3945C19.5557 13.9068 19.9721 14.3232 20.4844 14.3232C20.9966 14.3232 21.4131 13.9068 21.4131 13.3945V11.6367C21.4131 11.1245 20.9966 10.708 20.4844 10.708ZM27.5156 10.708C27.0034 10.708 26.5869 11.1245 26.5869 11.6367V13.3945C26.5869 13.9068 27.0034 14.3232 27.5156 14.3232C28.0279 14.3232 28.4443 13.9068 28.4443 13.3945V11.6367C28.4443 11.1245 28.0279 10.708 27.5156 10.708ZM34.6055 10.708C34.0932 10.708 33.6768 11.1245 33.6768 11.6367V13.3945C33.6768 13.9068 34.0932 14.3232 34.6055 14.3232C35.1177 14.3232 35.5342 13.9068 35.5342 13.3945V11.6367C35.5342 11.1245 35.1177 10.708 34.6055 10.708Z" fill="#001D3D" stroke="white" stroke-width="0.1"/>
<path d="M15.0312 23.8477V22.5C16.3008 22.3763 17.1862 22.1712 17.6875 21.8848C18.1888 21.5918 18.5632 20.9049 18.8105 19.8242H20.1973V33.75H18.3223V23.8477H15.0312ZM26.7207 30.1855C26.8379 31.1882 27.3034 31.8815 28.1172 32.2656C28.5339 32.4609 29.0156 32.5586 29.5625 32.5586C30.6042 32.5586 31.3757 32.2266 31.877 31.5625C32.3783 30.8984 32.6289 30.1628 32.6289 29.3555C32.6289 28.3789 32.3294 27.6237 31.7305 27.0898C31.138 26.556 30.4251 26.2891 29.5918 26.2891C28.9863 26.2891 28.4655 26.4062 28.0293 26.6406C27.5996 26.875 27.2318 27.2005 26.9258 27.6172L25.4023 27.5293L26.4668 20H33.7324V21.6992H27.7852L27.1895 25.5859C27.515 25.3385 27.8242 25.153 28.1172 25.0293C28.638 24.8145 29.2402 24.707 29.9238 24.707C31.2064 24.707 32.2936 25.1204 33.1855 25.9473C34.0775 26.7741 34.5234 27.8223 34.5234 29.0918C34.5234 30.4134 34.1133 31.5788 33.293 32.5879C32.4792 33.597 31.1771 34.1016 29.3867 34.1016C28.2474 34.1016 27.2383 33.7826 26.3594 33.1445C25.487 32.5 24.9987 31.5137 24.8945 30.1855H26.7207Z" fill="#001D3D"/>
</svg>
''',
                  title: "Tours",
                  badge: "01",
                  onTap: () {
                    Navigator.of(context).push(ToursView.route());
                  },
                ),
              ),
              12.horizontalSpace,
              Expanded(
                child: _buildActionButton(
                  icon:
                      '''<svg width="48" height="48" fill=none viewBox="0 0 48 48" xmlns="http://www.w3.org/2000/svg">
<path d="M20.4425 40.0021C22.0114 40.0021 23.2834 38.7302 23.2834 37.1612C23.2834 35.5922 22.0114 34.3203 20.4425 34.3203C18.8735 34.3203 17.6016 35.5922 17.6016 37.1612C17.6016 38.7302 18.8735 40.0021 20.4425 40.0021Z" stroke="#001D3D" stroke-width="2"/>
<path d="M33.7003 40.0021C35.2693 40.0021 36.5412 38.7302 36.5412 37.1612C36.5412 35.5922 35.2693 34.3203 33.7003 34.3203C32.1313 34.3203 30.8594 35.5922 30.8594 37.1612C30.8594 38.7302 32.1313 40.0021 33.7003 40.0021Z" stroke="#001D3D" stroke-width="2"/>
<path d="M8.13281 8.75H11.9207L18.557 29.5833H33.7009" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M17.0814 24.848L13.4375 13.4844H37.1249C37.2751 13.4842 37.4231 13.5197 37.5568 13.588C37.6905 13.6563 37.806 13.7553 37.8939 13.8771C37.9818 13.9988 38.0395 14.1397 38.0622 14.2881C38.0849 14.4365 38.072 14.5881 38.0245 14.7306L34.8674 24.2003C34.8046 24.3887 34.6841 24.5527 34.523 24.669C34.3619 24.7852 34.1683 24.8478 33.9696 24.848H17.0814Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                  title: "Services",
                  badge: null,
                  onTap: () {
                    Navigator.of(context).push(ServicesView.route());
                  },
                ),
              ),
            ],
          ),
        ),
        32.verticalSpace,
        _buildStaysSection(),
        32.verticalSpace,
        _buildTransactionsSection(),
        32.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: meetTheTeamWidget(),
        ),
      ],
    );
  }

  Widget _buildStaysSection(){
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Stays",
                style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
          26.verticalSpace,
          _tabBars(),
          26.verticalSpace,
          Center(
            child: Text(
              "No offers yet.",
              style: AppTextStyleSU.regular18(
                AppColors.subTextColor
              ),
            ),
          ),
          26.verticalSpace,
        ],
      ),
    );
  }

  Widget _tabBars() {
    final tabs = [" Offers ", " Active ", " Moved-Out "];

    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, value, _) {
        return Row(
          children: List.generate(tabs.length, (index) {
            final bool isActive = value == index;

            final TextSpan span = TextSpan(
              text: tabs[index],
              style:
              isActive
                  ? AppTextStyleSU.semiBold16(AppColors.primaryColor)
                  : AppTextStyleSU.regular16(AppColors.secondaryText),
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
        );
      },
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
                      "Property Transactions",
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
            Text(
              "Transactions will appear once rent or expenses are processed.",
              style: AppTextStyleSU.regular14(
                AppColors.subTextColor,
                textHeight: 20 / 16,
              ),
            ),
          16.verticalSpace,
          Text(
            "Net income",
            style: AppTextStyleSU.regular14(AppColors.subTextColor),
          ),
          8.verticalSpace,
          Text(
            "\$${netIncome.toStringAsFixed(2)}",
            style: AppTextStyleSU.semiBold24(AppColors.primaryText),
          ),
          16.verticalSpace,
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Income",
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                    8.verticalSpace,
                    Text(
                      "\$${income.toStringAsFixed(2)}",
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
                      "Expenses",
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                    8.verticalSpace,
                    Text(
                      "\$${expenses.toStringAsFixed(2)}",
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

  Widget _buildActionButton({
    required String icon,
    required String title,
    String? badge,
    required VoidCallback onTap,
  }) => InkWell(
    onTap: onTap,
    child: Container(
      height: 112,
      decoration: BoxDecoration(
        color: AppColors.textWhiteColor,
        borderRadius: BorderRadius.circular(12.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryColor.withValues(alpha: 0.14),
            blurRadius: 4,
            spreadRadius: 0,
            offset: const Offset(0, 0),
          ),
        ],
      ),
      child: Stack(
        alignment: AlignmentGeometry.center,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(vertical: 5.7.h, horizontal: 12.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedContainer(
                  duration: Duration(milliseconds: 100),
                  curve: Curves.ease,
                  width: 48,
                  height: 48,
                  margin: EdgeInsets.only(bottom: 8.h),
                  child: SvgPicture.string(icon, fit: BoxFit.contain),
                ),
                Text(
                  title,
                  style: AppTextStyleSU.regular14(AppColors.subTextColor),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Color(0x1AE7000B),
                  shape: BoxShape.circle,
                ),
                child: Text(badge, style: AppTextStyleSU.regular12(Colors.red)),
              ),
            ),
        ],
      ),
    ),
  );

  Widget meetTheTeamWidget() {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => OwnerProfileScreen()),
        );
      },
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Meet The Team",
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
                    "Property Manager",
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
                    "Listing Agent",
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

  Widget rowDistribution(String title, Color color) {
    return Row(
      children: [
        Container(
          height: 15.h,
          width: 15.h,
          decoration: BoxDecoration(
            color: color, // replace with your desired color
            shape: BoxShape.circle,
          ),
        ),
        3.horizontalSpace,
        Text(title, style: AppTextStyleSU.regular14(AppColors.primaryText)),
      ],
    );
  }

  Widget overlayIcon({required String iconPath}) {
    return Container(
      height: 30,
      width: 30,
      padding: EdgeInsets.all(7),
      decoration: BoxDecoration(
        color: AppColors.iconOverlayColor,
        borderRadius: BorderRadius.circular(100),
      ),
      child: SvgPicture.asset(iconPath),
    );
  }
}
