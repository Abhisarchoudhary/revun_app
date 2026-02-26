import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/auth/cubit/auth_cubit.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/cubit/account_detail_cubit.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/cubit/account_detail_state.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/enter_email_page.dart';
import 'package:rypm_app/app_pages/settings/common_authentication_screen.dart';
import 'package:rypm_app/app_pages/settings/accounts_detail/reset_password_page.dart';
import 'package:rypm_app/common_widget/app_common_outline_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/ios_date_formatter.dart';

/// Common email detail page for both flows:
/// 1) Has default email: show Change -> Auth -> EnterEmail -> CommonOtp
/// 2) No email: show Add email -> EnterEmail -> CommonOtp
class EmailNotddedPage extends StatefulWidget {
  const EmailNotddedPage({super.key});

  @override
  State<EmailNotddedPage> createState() => _EmailNotddedPageState();
}

class _EmailNotddedPageState extends State<EmailNotddedPage> {
  @override
  void initState() {
    super.initState();
    context.read<AccountDetailCubit>().fetchEmailHistory();
  }

  void _navigateToEnterEmail() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => BlocProvider.value(
              value: context.read<AccountDetailCubit>(),
              child: const EnterEmailPage(),
            ),
      ),
    );
  }

  void _navigateToAuthThenEnterEmail() {
    final hasPassword = context
            .read<AuthCubit>()
            .state
            .userData
            ?.hasPassword ??
        false;
    if (!hasPassword) {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => const ChangePasswordScreen(),
        ),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => AuthenticationScreen(
              title: 'Verification',
              onPasswordVerified: () {
                Navigator.pop(context);
                if (mounted) _navigateToEnterEmail();
              },
            ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final userData = context.read<AccountDetailCubit>().state.userData;
    // final hasEmail = (userData?.email ?? '').trim().isNotEmpty;

    return Scaffold(
      appBar: CommonAppbar(title: 'Email'),
      body: BlocBuilder<AccountDetailCubit, AccountDetailState>(
        // buildWhen:
        //     (prev, curr) =>
        //         prev.emailHistory != curr.emailHistory ||
        //         prev.isLoading != curr.isLoading,
        builder: (context, state) {
          if (state.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }
          final history = state.emailHistory;
          final currentEmail = history?.currentEmail ?? userData?.email ?? '';
          final hasEmail =
              state.emailHistory?.currentEmail?.isNotEmpty ?? false;
          final historyItems = history?.history ?? [];
          // debugPrint("historyItems----- ${historyItems.first.email}");
          // debugPrint("currentEmail----- $currentEmail");
          // debugPrint("hasEmail----- $hasEmail");
          // debugPrint("userData----- ${userData?.email}");

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                16.verticalSpace,
                if (hasEmail) ...[
                  Text(
                    'Email',
                    style: AppTextStyleSU.regular18(AppColors.primaryColor),
                  ),
                  SizedBox(height: 8.h),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          currentEmail,
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: _navigateToAuthThenEnterEmail,
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Change',
                          style: AppTextStyleSU.semiBold14(
                            AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  Text(
                    'Your email is not added',
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  Text(
                    'There was no email added at the time of sign up. You can add it now and even change it later.',
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.5),
                  ),
                  30.verticalSpace,
                  AppCommonOutlineButton(
                    text: 'Add email',
                    onPressed: _navigateToEnterEmail,
                    height: 50.h,
                    width: double.infinity,
                    borderWidth: 2.0,
                    borderColor: AppColors.outlineButtonBorderColor,
                    textColor: AppColors.primaryText,
                    fontStyle: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                ],
                if (historyItems.isNotEmpty || hasEmail) ...[
                  35.verticalSpace,
                  Text(
                    'History',
                    style: AppTextStyleSU.semiBold16(AppColors.subTextColor2),
                  ),
                  20.verticalSpace,
                  ...historyItems.map(
                    (item) => _buildHistoryItem(
                      email: item.email ?? '',
                      date: item.date ?? '',
                      label: item.label ?? 'Updated to',
                    ),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildHistoryItem({
    required String email,
    required String date,
    String label = 'Updated to',
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 30.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular18(AppColors.primaryColor),
              children: [TextSpan(text: '$label '), TextSpan(text: email)],
            ),
          ),
          8.verticalSpace,
          Text(
            formatIsoDate(date),
            style: AppTextStyleSU.regular16(AppColors.subTextColor2),
          ),
        ],
      ),
    );
  }
}
