import 'package:flutter/material.dart';
import 'dart:ui';

import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:rypm_app/app_pages/my_investments/properties_listing/stays/stays_view.dart';
import 'package:rypm_app/app_pages/my_investments/transactions/transactions_screen.dart';
import 'package:rypm_app/app_pages/property_details/owner_profile_view.dart';
import 'package:rypm_app/extensions/screen_dimensions.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

class UnitDetailView extends StatefulWidget {
  const UnitDetailView({super.key});

  static MaterialPageRoute route() =>
      MaterialPageRoute(builder: (context) => UnitDetailView());

  @override
  State<UnitDetailView> createState() => _UnitDetailViewState();
}

class _UnitDetailViewState extends State<UnitDetailView> {
  double income = 0.0;
  double expenses = 0.0;

  final ScrollController _scrollController = ScrollController();
  final ValueNotifier<bool> _isPinned = ValueNotifier(false);

  final ValueNotifier<String> _selectedIndex = ValueNotifier("Stays");

  @override
  void initState() {
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      FocusScope.of(context).unfocus();
    });
    _scrollController.addListener(() {
      if (_scrollController.hasClients) {
        final isNowPinned = _scrollController.offset > (320.h - kToolbarHeight);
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
        body: CustomScrollView(
          controller: _scrollController,
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 320.h,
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
              centerTitle: true,
              title: ValueListenableBuilder<bool>(
                valueListenable: _isPinned,
                builder: (context, value, child) {
                  if (!value) return const SizedBox.shrink();
                  return Center(
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvgPicture.string(
                          '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.5 9.98646V12.0781C2.5 14.8281 2.5 16.2031 3.35417 17.0573C4.20833 17.9115 5.58333 17.9115 8.33333 17.9115H11.6667C14.4167 17.9115 15.7917 17.9115 16.6458 17.0573C17.5 16.2031 17.5 14.8281 17.5 12.0781V9.98646C17.5 8.58479 17.5 7.88479 17.2033 7.27812C16.9067 6.67146 16.3533 6.24146 15.2483 5.38146L13.5817 4.08562C11.8608 2.74729 11 2.07812 10 2.07812C9 2.07812 8.13917 2.74729 6.41833 4.08562L4.75167 5.38146C3.64583 6.24146 3.09333 6.67146 2.79667 7.27812C2.5 7.88479 2.5 8.58479 2.5 9.98646Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.6654 12.4948C11.6654 12.0528 11.4898 11.6288 11.1772 11.3163C10.8646 11.0037 10.4407 10.8281 9.9987 10.8281C9.55667 10.8281 9.13275 11.0037 8.82019 11.3163C8.50763 11.6288 8.33203 12.0528 8.33203 12.4948C8.33203 12.9368 8.50763 13.3607 8.82019 13.6733C9.13275 13.9859 9.55667 14.1615 9.9987 14.1615C10.4407 14.1615 10.8646 13.9859 11.1772 13.6733C11.4898 13.3607 11.6654 12.9368 11.6654 12.4948Z" stroke="#001D3D" stroke-width="1.5" stroke-linejoin="round"/>
</svg>
''',
                        ),
                        8.horizontalSpace,
                        Text(
                          "Unit 704 - 75 Portland",
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                          ),
                        ),
                      ],
                    ),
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
                              height: 320.h,
                            );
                          },
                        ),
                      ),
                      Positioned(
                        bottom: 0.h,
                        right: 0.w,
                        child: ClipRRect(
                          child: BackdropFilter(
                            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              width: getScreenWidth(),
                              decoration: BoxDecoration(
                                color: AppColors.iconOverlayColor,
                              ),
                              child: _myPropertyDetail(),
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
                child: _buildDetailsSection(context),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _myPropertyDetail() => Row(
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
              "Unit 704 - 75 Portland St. Mississauga, ON, M5V 2M9, Canada",
              style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
              maxLines: 1,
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

  Widget _buildDetailsSection(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        32.verticalSpace,
        _headerOptions(),
        32.verticalSpace,
        _buildChosenSelectedItem(),
        48.verticalSpace,
        _buildTransactionsSection(),
        48.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: meetTheTeamWidget(),
        ),
        48.verticalSpace,
      ],
    );
  }

  Widget _headerOptions() => ValueListenableBuilder(
    valueListenable: _selectedIndex,
    builder: (context, value, child) {
      return Container(
        height: 112,
        decoration: BoxDecoration(color: Colors.white),
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        alignment: Alignment.center,
        child: Row(
          children: [
            Expanded(
              child: _buildActionButton(
                icon:
                    '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<mask id="mask0_316_145941" style="mask-type:luminance" maskUnits="userSpaceOnUse" x="9" y="9" width="30" height="30">
<path d="M38.9727 38.9727V9.02734H9.02734V38.9727H38.9727Z" fill="white" stroke="white" stroke-width="0.0546875"/>
</mask>
<g mask="url(#mask0_316_145941)">
<path d="M27.5156 32.8516C25.574 32.8516 24 34.4256 24 36.3672V38.125H31.0313V36.3672C31.0313 34.4256 29.4572 32.8516 27.5156 32.8516Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M29.5625 30.8008C29.5625 31.9334 28.6443 32.8516 27.5117 32.8516C26.3791 32.8516 25.4609 31.9334 25.4609 30.8008C25.4609 29.6682 26.3791 28.75 27.5117 28.75C28.6443 28.75 29.5625 29.6682 29.5625 30.8008Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M20.4844 32.8516C22.426 32.8516 24 34.4256 24 36.3672V38.125H16.9688V36.3672C16.9688 34.4256 18.5428 32.8516 20.4844 32.8516Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M18.4297 30.8008C18.4297 31.9334 19.3479 32.8516 20.4805 32.8516C21.6131 32.8516 22.5312 31.9334 22.5312 30.8008C22.5312 29.6682 21.6131 28.75 20.4805 28.75C19.3479 28.75 18.4297 29.6682 18.4297 30.8008Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M38.1172 38.125H9.875" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12.8594 21.342V38.125H35.125V21.342" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M33.9531 16.5938V9.88863H30.4375V14.543" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24.8858 11.2932C24.3384 10.974 23.6616 10.974 23.1142 11.2932L10.8097 18.4708C10.2696 18.7859 9.9375 19.3641 9.9375 19.9894C9.9375 21.3462 11.4093 22.1916 12.5813 21.5078L24 14.8467L35.4187 21.5078C36.5907 22.1916 38.0625 21.3462 38.0625 19.9894C38.0625 19.3641 37.7304 18.7859 37.1903 18.4708L24.8858 11.2932Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M24 20.6751C23.1958 19.8709 21.8919 19.8709 21.0876 20.6751C20.2833 21.4794 20.2833 22.7833 21.0876 23.5876L24 26.5L26.9125 23.5876C27.7167 22.7833 27.7167 21.4794 26.9125 20.6751C26.1082 19.8709 24.8043 19.8709 24 20.6751Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round" stroke-linejoin="round"/>
</g>
</svg>
''',
                title: "Stays",
                badge: null,
                onTap: () {
                  _selectedIndex.value = "Stays";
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
                  _selectedIndex.value = "Tours";
                },
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: _buildActionButton(
                icon:
                    '''<svg width="48" height="48" viewBox="0 0 48 48" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15 15L21.75 21.75M15 15H10.5L9 10.5L10.5 9L15 10.5V15ZM34.8885 10.1115L30.9471 14.0529C30.353 14.647 30.056 14.944 29.9447 15.2865C29.8468 15.5877 29.8468 15.9123 29.9447 16.2135C30.056 16.556 30.353 16.853 30.9471 17.4471L31.3029 17.8029C31.897 18.397 32.194 18.694 32.5365 18.8053C32.8377 18.9032 33.1623 18.9032 33.4635 18.8053C33.806 18.694 34.103 18.397 34.6971 17.8029L38.3839 14.1161C38.781 15.0823 39 16.1406 39 17.25C39 21.8063 35.3063 25.5 30.75 25.5C30.2007 25.5 29.6639 25.4463 29.1446 25.3439C28.4154 25.2001 28.0508 25.1282 27.8298 25.1502C27.5948 25.1736 27.479 25.2089 27.2708 25.3203C27.0749 25.4251 26.8785 25.6215 26.4855 26.0145L15.75 36.75C14.5074 37.9926 12.4926 37.9926 11.25 36.75C10.0074 35.5073 10.0074 33.4926 11.25 32.25L21.9855 21.5145C22.3785 21.1215 22.5749 20.9251 22.6797 20.7292C22.7911 20.521 22.8264 20.4052 22.8498 20.1702C22.8718 19.9492 22.7999 19.5846 22.6561 18.8554C22.5537 18.3361 22.5 17.7993 22.5 17.25C22.5 12.6937 26.1937 9 30.75 9C32.2583 9 33.672 9.40473 34.8885 10.1115ZM24.0001 28.4999L32.25 36.7498C33.4926 37.9925 35.5073 37.9925 36.75 36.7498C37.9926 35.5072 37.9926 33.4925 36.75 32.2498L29.963 25.4629C29.4825 25.4175 29.0141 25.3308 28.5612 25.2065C27.9776 25.0463 27.3374 25.1626 26.9095 25.5905L24.0001 28.4999Z" stroke="#001D3D" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                title: "Maintenance",
                badge: "02",
                onTap: () {
                  _selectedIndex.value = "Maintenance";
                },
              ),
            ),
          ],
        ),
      );
    },
  );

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
        border: Border.all(
          color:
              (_selectedIndex.value == title)
                  ? AppColors.primaryColor
                  : AppColors.lightGrayBorderColor,
          width: 1.5,
        ),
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
                  style: AppTextStyleSU.regular16(
                    (title == "Stays")
                        ? AppColors.primaryText
                        : AppColors.subTextColor,
                  ),
                ),
              ],
            ),
          ),
          if (badge != null)
            Positioned(
              top: 8,
              right: 8,
              child: Container(
                alignment: Alignment.center,
                padding: EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: Color(0xFFF9FAFB),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  badge,
                  style: AppTextStyleSU.regular12(AppColors.primaryText),
                ),
              ),
            ),
        ],
      ),
    ),
  );

  Widget _buildChosenSelectedItem() {
    return ValueListenableBuilder(
      valueListenable: _selectedIndex,
      builder: (_, __, ___) {
        switch (_selectedIndex.value) {
          case "Stays":
            return StaysView(showTitle: false);
          case "Tours":
            return _buildToursView();
          case "Maintenance":
            return _buildEmptyMaintenanceCard();
          default:
            return SizedBox.shrink();
        }
      },
    );
  }

  Widget _buildToursView() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  12.horizontalSpace,
                  Text(
                    "All tours",
                    style: AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  8.horizontalSpace,
                  SvgPicture.string(
                    '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4.66699 6.66406L8.00033 9.9974L11.3337 6.66406" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                  ),
                ],
              ),
              SvgPicture.string('''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M29.25 20.0021H16.895M12.534 20.0021H10.75M12.534 20.0021C12.534 20.5802 12.7637 21.1347 13.1725 21.5436C13.5813 21.9524 14.1358 22.1821 14.714 22.1821C15.2922 22.1821 15.8467 21.9524 16.2555 21.5436C16.6643 21.1347 16.894 20.5802 16.894 20.0021C16.894 19.4239 16.6643 18.8694 16.2555 18.4606C15.8467 18.0517 15.2922 17.8221 14.714 17.8221C14.1358 17.8221 13.5813 18.0517 13.1725 18.4606C12.7637 18.8694 12.534 19.4239 12.534 20.0021ZM29.25 13.3951H23.502M23.502 13.3951C23.502 12.8168 23.2718 12.2616 22.8628 11.8527C22.4539 11.4438 21.8993 11.2141 21.321 11.2141C20.7428 11.2141 20.1883 11.4447 19.7795 11.8536C19.3707 12.2624 19.141 12.8169 19.141 13.3951M23.502 13.3951C23.502 13.9734 23.2718 14.5275 22.8628 14.9364C22.4539 15.3453 21.8993 15.5751 21.321 15.5751C20.7428 15.5751 20.1883 15.3454 19.7795 14.9366C19.3707 14.5277 19.141 13.9732 19.141 13.3951M19.141 13.3951L10.75 13.3951M29.25 26.6091L26.145 26.6091M21.784 26.6091H10.75M21.784 26.6091C21.784 27.1872 22.0137 27.7417 22.4225 28.1506C22.8313 28.5594 23.3858 28.7891 23.964 28.7891C24.2503 28.7891 24.5338 28.7327 24.7983 28.6231C25.0627 28.5136 25.3031 28.353 25.5055 28.1506C25.7079 27.9481 25.8685 27.7078 25.9781 27.4433C26.0876 27.1788 26.144 26.8953 26.144 26.6091C26.144 26.3228 26.0876 26.0393 25.9781 25.7748C25.8685 25.5103 25.7079 25.27 25.5055 25.0676C25.3031 24.8651 25.0627 24.7046 24.7983 24.595C24.5338 24.4854 24.2503 24.4291 23.964 24.4291C23.3858 24.4291 22.8313 24.6587 22.4225 25.0676C22.0137 25.4764 21.784 26.0309 21.784 26.6091Z" stroke="#001D3D" stroke-width="1.5" stroke-miterlimit="10" stroke-linecap="round"/>
</svg>
'''),
            ],
          ),
          16.verticalSpace,
          Container(
            padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 12.h),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16.r),
              border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                /// Top Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        SvgPicture.string(
                          '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M11.9999 15C8.82977 15 6.01065 16.5306 4.21585 18.906C3.82956 19.4172 3.63641 19.6728 3.64273 20.0183C3.64761 20.2852 3.81521 20.6219 4.02522 20.7867C4.29704 21 4.67372 21 5.42708 21H18.5726C19.326 21 19.7027 21 19.9745 20.7867C20.1845 20.6219 20.3521 20.2852 20.357 20.0183C20.3633 19.6728 20.1701 19.4172 19.7839 18.906C17.9891 16.5306 15.1699 15 11.9999 15Z" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.9999 12C14.4851 12 16.4999 9.98528 16.4999 7.5C16.4999 5.01472 14.4851 3 11.9999 3C9.51457 3 7.49985 5.01472 7.49985 7.5C7.49985 9.98528 9.51457 12 11.9999 12Z" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        ),
                        12.horizontalSpace,
                        Text(
                          "In Person Tour",
                          style: AppTextStyleSU.semiBold16(AppColors.textTourColor),
                        ),
                      ],
                    ),
                    Container(
                      height: 32.h,
                      width: 95.w,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.blueSegment.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: AppColors.blueSegment,
                          width: 0.5,
                        ),
                      ),
                      child: Text(
                        "Scheduled",
                        style: AppTextStyleSU.semiBold14(AppColors.blueSegment),
                      ),
                    ),
                  ],
                ),
                26.verticalSpace,

                /// Profile + Details
                Row(
                  children: [
                    /// Profile Image
                    Stack(
                      children: [
                        Row(
                          children: [
                            Stack(
                              children: [
                                Container(
                                  height: 80.h,
                                  width: 80.w,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    image: DecorationImage(
                                      image: AssetImage(
                                        ImagePath.profileImageRounded,
                                      ),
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
                            12.horizontalSpace,
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "John D",
                                  style: AppTextStyleSU.semiBold20(
                                    AppColors.primaryColor,
                                  ),
                                ),
                                12.verticalSpace,
                                Text(
                                  "Tenant",
                                  style: AppTextStyleSU.regular14(
                                    AppColors.subTextColor,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    20.horizontalSpace,
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              SvgPicture.string(
                                '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M17.5 7.33073H2.5M17.5 7.33073V14.3307C17.5 15.7309 17.5 16.4309 17.2275 16.9657C16.9878 17.4361 16.6054 17.8186 16.135 18.0582C15.6002 18.3307 14.9001 18.3307 13.5 18.3307H6.5C5.09987 18.3307 4.3998 18.3307 3.86502 18.0582C3.39462 17.8186 3.01217 17.4361 2.77248 16.9657C2.5 16.4309 2.5 15.7309 2.5 14.3307V7.33073M17.5 7.33073C17.5 5.9306 17.5 5.23053 17.2275 4.69575C16.9878 4.22535 16.6054 3.8429 16.135 3.60321C15.6002 3.33073 14.9001 3.33073 13.5 3.33073H6.5C5.09987 3.33073 4.3998 3.33073 3.86502 3.60321C3.39462 3.8429 3.01217 4.22535 2.77248 4.69575C2.5 5.23053 2.5 5.9306 2.5 7.33073M13.3333 1.66406V3.33073M6.66667 1.66406V3.33073" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5.83301 10.333C5.98339 10.333 6.09613 10.381 6.19238 10.4766C6.28728 10.5708 6.33407 10.6814 6.33301 10.8311C6.33191 10.984 6.2838 11.0976 6.18945 11.1934C6.09773 11.2864 5.9876 11.3337 5.83496 11.333H5.83301C5.68133 11.3329 5.57026 11.2853 5.47656 11.1914C5.38218 11.0967 5.33346 10.9846 5.33301 10.833C5.33265 10.6825 5.38075 10.5711 5.47559 10.4766C5.57108 10.3814 5.68276 10.3331 5.83301 10.333Z" stroke="#6A7282" stroke-width="0.666667"/>
<path d="M9.99951 10.333C10.1499 10.333 10.2626 10.381 10.3589 10.4766C10.4538 10.5708 10.5006 10.6814 10.4995 10.8311C10.4984 10.984 10.4503 11.0976 10.356 11.1934C10.2642 11.2864 10.1541 11.3337 10.0015 11.333H9.99951C9.84783 11.3329 9.73676 11.2853 9.64307 11.1914C9.54869 11.0967 9.49997 10.9846 9.49951 10.833C9.49916 10.6825 9.54725 10.5711 9.64209 10.4766C9.73758 10.3814 9.84926 10.3331 9.99951 10.333Z" stroke="#6A7282" stroke-width="0.666667"/>
<path d="M14.1665 10.333C14.3169 10.333 14.4296 10.381 14.5259 10.4766C14.6208 10.5708 14.6676 10.6814 14.6665 10.8311C14.6654 10.984 14.6173 11.0976 14.5229 11.1934C14.4312 11.2864 14.3211 11.3337 14.1685 11.333H14.1665C14.0148 11.3329 13.9038 11.2853 13.8101 11.1914C13.7157 11.0967 13.667 10.9846 13.6665 10.833C13.6661 10.6825 13.7142 10.5711 13.8091 10.4766C13.9046 10.3814 14.0163 10.3331 14.1665 10.333Z" stroke="#6A7282" stroke-width="0.666667"/>
</svg>
''',
                              ),
                              8.horizontalSpace,
                              Text(
                                "Thu, May 15",
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                          4.verticalSpace,
                          Row(
                            children: [
                              SvgPicture.string(
                                '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.99984 4.9974V9.9974L13.3332 11.6641M18.3332 9.9974C18.3332 14.5998 14.6022 18.3307 9.99984 18.3307C5.39746 18.3307 1.6665 14.5998 1.6665 9.9974C1.6665 5.39502 5.39746 1.66406 9.99984 1.66406C14.6022 1.66406 18.3332 5.39502 18.3332 9.9974Z" stroke="#6A7282" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                              ),
                              8.horizontalSpace,
                              Text(
                                "10:30 PM",
                                style: AppTextStyleSU.regular14(
                                  AppColors.primaryText,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                20.verticalSpace,

                SizedBox(
                  width: double.infinity,
                  height: 36.h,
                  child: OutlinedButton(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: AppColors.primaryText, width: 1.5),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                    ),
                    onPressed: () {},
                    child: Text(
                      "View tour",
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyMaintenanceCard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Image.asset(
              ImagePath.createWishlistImage,
              height: 160.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            Positioned(
              bottom: 0,
              width: MediaQuery.of(context).size.width,
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(16.r),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                  child: Container(
                    height: 40.h,
                    padding: EdgeInsets.symmetric(horizontal: 8.w),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.iconOverlayColor,
                    ),
                    child: Text(
                      'Add request',
                      style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ),
            ),
            Container(
              height: 60.h,
              width: 64.h,
              decoration: BoxDecoration(
                color: AppColors.primaryColor.withOpacity(.5),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.textWhiteColor,
                  width: 1.5.w,
                ),
              ),
              child: SvgPicture.asset(
                ImagePath.addIcon,
                height: 24.h,
                width: 24.h,
                fit: BoxFit.scaleDown,
                color: AppColors.textWhiteColor,
              ),
            ),
          ],
        ),
      ),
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
                      "Unit Transactions",
                      style: AppTextStyleSU.regular20(AppColors.primaryText),
                    ),
                  ],
                ),
                Icon(Icons.arrow_forward_ios, size: 16),
              ],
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
        ],
      ),
    );
  }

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
            "The Listing Agent",
            style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
          ),
          28.verticalSpace,
          Row(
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
              16.horizontalSpace,
              Text(
                "Tony S",
                style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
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
