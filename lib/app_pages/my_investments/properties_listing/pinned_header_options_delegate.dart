import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_investments/maintenance/maintenance_screen.dart';
import 'package:revun/app_pages/my_investments/offers/offers_view.dart';
import 'package:revun/app_pages/my_investments/services/services_view.dart';
import 'package:revun/app_pages/my_investments/tours/tours_view.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class PinnedHeaderOptionsDelegate extends SliverPersistentHeaderDelegate {
  PinnedHeaderOptionsDelegate();

  @override
  double get minExtent => 72.h;

  @override
  double get maxExtent => 112.h;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final bool isPinned = shrinkOffset > 0;

    return Container(
      height: maxExtent,
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow:
            isPinned
                ? [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ]
                : [],
        border: Border(
          bottom: BorderSide(
            color: isPinned ? AppColors.fieldBorderColor : Colors.transparent,
            width: 1,
          ),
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
              title: AppLocalizations.of(context).propertiesOptionMaintenance,
              badge: null,
              onTap: () {
                Navigator.of(context).push(MaintenanceScreen.route());
              },
              isPinned: isPinned,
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
              title: AppLocalizations.of(context).propertiesOptionTours,
              badge: "01",
              onTap: () {
                Navigator.of(context).push(ToursView.route());
              },
              isPinned: isPinned,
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
              title: AppLocalizations.of(context).propertiesOptionServices,
              badge: null,
              onTap: () {
                Navigator.of(context).push(ServicesView.route());
              },
              isPinned: isPinned,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required String icon,
    required String title,
    String? badge,
    required VoidCallback onTap,
    required bool isPinned,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: maxExtent,
        decoration: BoxDecoration(
          color: AppColors.textWhiteColor,
          borderRadius: BorderRadius.circular(12.r),
          boxShadow: isPinned ? null : [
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
              padding: EdgeInsets.symmetric(
                vertical: isPinned ? 3.7.h : 5.7.h,
                horizontal: 12.w,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: Duration(milliseconds: 100),
                    curve: Curves.ease,
                    width: isPinned ? 28 : 48,
                    height: isPinned ? 28 : 48,
                    margin: EdgeInsets.only(bottom: isPinned ? 4.h : 8.h),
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
                  child: Text(
                    badge,
                    style: AppTextStyleSU.regular12(Colors.red),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  bool shouldRebuild(covariant SliverPersistentHeaderDelegate oldDelegate) {
    return false;
  }
}
