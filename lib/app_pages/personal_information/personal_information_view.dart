import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:intl_phone_field/intl_phone_field.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:revun/app_pages/invite_tenant/cubit/occupants_cubit.dart';
import 'package:revun/app_pages/personal_information/cubit/personal_information_cubit.dart';
import 'package:revun/app_pages/personal_information/cubit/personal_information_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/common_widget/loading_indicator.dart';
import 'package:revun/common_widget/step_indicator.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart' as constants;
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';
import 'package:revun/utils/svg_icon.dart';
import 'package:revun/app_pages/account_details/cubit/account_details_cubit.dart';

part 'widgets/step1_personal_information.dart';
part 'widgets/step2_personal_information.dart';
part 'widgets/text_field.dart';

class PersonalInformationView extends StatefulWidget {
  const PersonalInformationView({super.key});

  @override
  State<PersonalInformationView> createState() =>
      _PersonalInformationViewState();
}

class _PersonalInformationViewState extends State<PersonalInformationView> {
  @override
  void initState() {
    context.read<PersonalInformationCubit>().init();

    // Auto-fill personal information data if available from API
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accountDetailsCubit = context.read<AccountDetailsCubit>();
      final personalInfo = accountDetailsCubit.getPersonalInformation();
      if (personalInfo != null) {
        context.read<PersonalInformationCubit>().autoFillPersonalInformation(
          personalInfo,
        );
        print(
          'Auto-fill called for Personal Information with data: $personalInfo',
        );
      } else {
        print('No personal information data available for auto-fill');
      }
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).personalInformationTitle,
      ),
      // appBar: CommonAppbar(
      //   titleWidget: Text(
      //     "Personal Information",
      //     style: AppTextStyleSU.semiBold16(AppColors.primaryText),
      //   ),
      // ),
      body: Step1PersonalInformation(),
    );
  }
}

class PersonalInformationView2 extends StatefulWidget {
  final bool? showStepIndicator;
  const PersonalInformationView2({super.key, this.showStepIndicator});

  @override
  State<PersonalInformationView2> createState() =>
      _PersonalInformationView2State();
}

class _PersonalInformationView2State extends State<PersonalInformationView2> {
  @override
  void initState() {
    super.initState();

    print('=== PersonalInformationView2 initState called ===');

    // Auto-fill personal information data if available from API
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final accountDetailsCubit = context.read<AccountDetailsCubit>();
      final personalInfo = accountDetailsCubit.getPersonalInformation();
      print('PersonalInformationView2 - API personalInfo: $personalInfo');
      if (personalInfo != null) {
        print('PersonalInformationView2 - Calling autoFillPersonalInformation');
        context.read<PersonalInformationCubit>().autoFillPersonalInformation(
          personalInfo,
        );
      } else {
        print('PersonalInformationView2 - No personal info available');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).personalInformationTitle,
      ),
      // appBar: CommonAppbar(
      //   titleWidget: Text(
      //     "Personal Information",
      //     style: AppTextStyleSU.semiBold16(AppColors.primaryText),
      //   ),
      //   leading: InkWell(
      //     onTap: () {
      //       NavigationService.goBack();
      //     },
      //     borderRadius: BorderRadius.circular(50),
      //     child: SizedBox(
      //       height: 40.h,
      //       width: 40.w,
      //       child: Center(
      //         child: SvgIcon(
      //           assetPath: ImagePath.backThemeIcon,
      //           height: 40.h,
      //           width: 40.w,
      //         ),
      //       ),
      //     ),
      //   ),
      // ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14.0),
        child: Step2PersonalInformation(
          showStepIndicator: widget.showStepIndicator ?? true,
        ),
      ),
    );
  }
}
