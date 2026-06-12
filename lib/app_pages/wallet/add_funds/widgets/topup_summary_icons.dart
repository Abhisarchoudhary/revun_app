import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class TopUpReceivedByRevunRow extends StatelessWidget {
  const TopUpReceivedByRevunRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32.w,
          height: 32.w,
          padding: EdgeInsets.all(8.w),
          decoration: const BoxDecoration(
            color: Color(0xFFF0F5FA),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: SvgPicture.asset(ImagePath.logoIcon, width: 24, height: 24),
        ),
        8.horizontalSpace,
        Text('Revun', style: AppTextStyleSU.regular16(AppColors.primaryText)),
      ],
    );
  }
}

class TopUpPaidToWalletRow extends StatelessWidget {
  const TopUpPaidToWalletRow({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 32.w,
          height: 32.w,
          decoration: const BoxDecoration(
            color: Color(0xFFF6F7F8),
            shape: BoxShape.circle,
          ),
          alignment: Alignment.center,
          child: SvgPicture.string(
            '''<svg width="22" height="22" viewBox="0 0 22 22" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.0417 19.4081C15.7678 19.5319 15.4729 19.6028 15.1727 19.6171C14.1909 19.6666 12.8159 19.7096 11 19.7096C9.18408 19.7096 7.80908 19.6661 6.82733 19.6166C6.52711 19.6025 6.23226 19.5317 5.95833 19.4081M18.1042 16.9042C17.7535 17.1293 17.3498 17.2586 16.9336 17.2791C15.6557 17.3488 13.7092 17.4175 11 17.4175C8.29079 17.4175 6.34425 17.3488 5.06642 17.2791C4.65015 17.2586 4.24654 17.1293 3.89583 16.9042M1.55742 12.9309C1.67017 14.0744 2.59233 14.8962 3.74046 14.959C5.21675 15.0401 7.59092 15.1263 11 15.1263C14.4091 15.1263 16.7833 15.0401 18.26 14.959C19.4077 14.8962 20.3298 14.0744 20.4426 12.9309C20.5398 11.9459 20.625 10.5553 20.625 8.70964C20.625 6.86393 20.5398 5.47334 20.4426 4.48839C20.3298 3.34439 19.4077 2.52305 18.2595 2.46026C16.7833 2.37914 14.4091 2.29297 11 2.29297C7.59092 2.29297 5.21675 2.37914 3.74 2.46026C2.59233 2.52305 1.67017 3.34484 1.55742 4.48839C1.46025 5.4738 1.375 6.86393 1.375 8.70964C1.375 10.5553 1.46025 11.9459 1.55742 12.9309Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M12.8346 6.65172C12.8346 6.65172 12.1013 6.09026 11.0013 6.09026C10.0846 6.09026 9.16797 6.65172 9.16797 7.39972C9.16797 9.27064 12.8346 8.14818 12.8346 10.0191C12.8346 10.7671 11.918 11.3286 11.0013 11.3286M11.0013 11.3286C9.9013 11.3286 9.16797 10.7671 9.16797 10.7671M11.0013 11.3286V12.3763M11.0013 6.09072V5.04297M16.9596 8.70964H16.5013M5.5013 8.70964H5.04297" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          ),
        ),
        8.horizontalSpace,
        Text(
          AppLocalizations.of(context).walletLabel,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ],
    );
  }
}
