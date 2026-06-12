import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_common_dialog.dart';
import 'package:revun/l10n/gen/app_localizations.dart';

import '../../common_widget/app_bar_common.dart';
import '../../theme/app_colors.dart';
import '../../utils/app_textstyle_su.dart';
import '../../utils/email_app_opener.dart';
import '../../utils/image_path.dart';
import 'cubit/auth_cubit.dart';
import 'cubit/auth_state.dart';

class CheckYourEmailView extends StatefulWidget {
  const CheckYourEmailView({super.key});

  @override
  State<CheckYourEmailView> createState() => _CheckYourEmailViewState();
}

class _CheckYourEmailViewState extends State<CheckYourEmailView> {
  String _email = '';
  bool _expiredDialogShown = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is String) {
      _email = args;
    } else if (args is Map) {
      _email = (args['email'] as String?) ?? '';
      final showExpired = args['showExpired'] as bool? ?? false;
      if (showExpired && !_expiredDialogShown) {
        _expiredDialogShown = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) showLinkExpireDialog(context, _email);
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBarCommon(
        assetPath: ImagePath.backThemeIcon,
        iconHeight: 40,
        titleText: '',
      ),
      resizeToAvoidBottomInset: true,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.start,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(),
              Column(
                mainAxisSize: MainAxisSize.max,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  16.verticalSpace,
                  RichText(
                    text: TextSpan(
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(context).authCheckYour,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryText,
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(context).authEmail,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  Center(
                    child: Image.asset(
                      ImagePath.emailLinkImage,
                      height: 240.h,
                      width: 260.w,
                      fit: BoxFit.fill,
                    ),
                  ),
                  24.verticalSpace,
                  RichText(
                    text: TextSpan(
                      text: AppLocalizations.of(context).authMagicLinkSentPrefix,
                      style: AppTextStyleSU.regular16(
                        AppColors.primaryText,
                      ).copyWith(height: 1.25),
                      children: [
                        TextSpan(
                          text: _email,
                          style: AppTextStyleSU.regular16(
                            AppColors.newPrimaryColor,
                          ).copyWith(height: 1.25),
                        ),
                      ],
                    ),
                  ),
                  20.verticalSpace,
                  BlocBuilder<AuthCubit, AuthState>(
                    builder: (context, state) {
                      return SizedBox(
                        width: double.infinity,
                        height: 50.h,
                        child: AppCommonButton(
                          text: AppLocalizations.of(context).authOpenEmail,
                          fontStyle: AppTextStyleSU.semiBold18(
                            AppColors.textWhiteColor,
                          ),
                          onPressed: openEmailApp,
                          backgroundColor: AppColors.newPrimaryColor,
                          disabledBackgroundColor:
                              AppColors.lightGrayBorderColor,
                          borderRadius: BorderRadius.circular(16),
                          borderColor: AppColors.lightGrayBorderColor,
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void showLinkExpireDialog(BuildContext context, String email) {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.4),
      builder: (dialogCtx) => AppCommonDialog(
        title: AppLocalizations.of(context).authLinkExpiredTitle,
        titleStyle: AppTextStyleSU.semiBold18(AppColors.primaryText),
        description: AppLocalizations.of(context).authLinkExpiredDescription,
        primaryButtonText: AppLocalizations.of(context).authSendNewLink,
        bottomText: AppLocalizations.of(context).authClose,
        isDivider: false,
        bottomTextStyle: AppTextStyleSU.semiBold18(AppColors.primaryText),
        onPrimaryPressed: () async {
          Navigator.of(dialogCtx).pop();
          final cubit = context.read<AuthCubit>();
          if (email.isNotEmpty) cubit.onEmailChanged(email);
          await cubit.magicLinkRequestApiCall();
        },
        onClose: () => Navigator.of(dialogCtx).pop(),
      ),
    );
  }
}
