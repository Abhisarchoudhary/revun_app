import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class WithdrawPaidByWalletRow extends StatelessWidget {
  const WithdrawPaidByWalletRow({super.key});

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
<path d="M20.1663 7.79102H1.83301M1.83301 11.4577H5.08413C5.5793 11.4577 5.82689 11.4577 6.0663 11.5004C6.2788 11.5382 6.4861 11.601 6.68392 11.6874C6.90679 11.7847 7.1128 11.922 7.52481 12.1967L8.05787 12.552C8.46988 12.8267 8.67589 12.964 8.89876 13.0613C9.09658 13.1477 9.30388 13.2105 9.51638 13.2483C9.75579 13.291 10.0034 13.291 10.4986 13.291H11.5008C11.996 13.291 12.2436 13.291 12.483 13.2483C12.6955 13.2105 12.9028 13.1477 13.1006 13.0613C13.3235 12.964 13.5295 12.8267 13.9415 12.552L14.4745 12.1967C14.8865 11.922 15.0926 11.7846 15.3154 11.6874C15.5132 11.601 15.7206 11.5382 15.9331 11.5004C16.1725 11.4577 16.42 11.4577 16.9152 11.4577H20.1663M1.83301 6.59935L1.83301 15.3993C1.83301 16.4261 1.83301 16.9395 2.03283 17.3317C2.2086 17.6766 2.48906 17.9571 2.83403 18.1329C3.2262 18.3327 3.73958 18.3327 4.76634 18.3327L17.233 18.3327C18.2598 18.3327 18.7732 18.3327 19.1653 18.1329C19.5103 17.9571 19.7908 17.6766 19.9665 17.3317C20.1663 16.9395 20.1663 16.4261 20.1663 15.3993V6.59935C20.1663 5.57259 20.1663 5.05921 19.9665 4.66703C19.7908 4.32207 19.5103 4.04161 19.1653 3.86584C18.7732 3.66602 18.2598 3.66602 17.233 3.66602L4.76634 3.66602C3.73958 3.66602 3.2262 3.66602 2.83403 3.86584C2.48906 4.0416 2.2086 4.32207 2.03283 4.66703C1.83301 5.0592 1.83301 5.57259 1.83301 6.59935Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
          ),
        ),
        8.horizontalSpace,
        Text(
          AppLocalizations.of(context).withdrawWallet,
          style: AppTextStyleSU.regular16(AppColors.primaryText),
        ),
      ],
    );
  }
}
