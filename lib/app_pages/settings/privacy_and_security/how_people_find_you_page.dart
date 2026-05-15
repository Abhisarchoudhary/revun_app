import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/settings/privacy_and_security/cubit/login_activity_cubit.dart';
import 'package:rypm_app/app_pages/settings/privacy_and_security/cubit/login_activity_state.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/models/settings/privacy_security_settings.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class HowPeopleFindYouPage extends StatelessWidget {
  const HowPeopleFindYouPage({super.key});

  static const _options = [
    (
      'phone_number',
      'Phone number',
      'Enabling this would make you searchable using your phone number.',
    ),
    (
      'email_address',
      'Email address',
      'Enabling this would make you searchable using your email address.',
    ),
    (
      'people_you_may_know',
      'People you may know',
      'Your profile will be suggested to others where there is a match.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: 'How people find you'),
      body: BlocBuilder<LoginActivityCubit, LoginActivityState>(
        buildWhen:
            (a, b) =>
                a.privacySettings?.privacy?.howPeopleFindYou !=
                b.privacySettings?.privacy?.howPeopleFindYou,
        builder: (context, state) {
          final hpfu = state.privacySettings?.privacy?.howPeopleFindYou;
          return Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 20.h),
            child: Column(
              children: [
                ListView.separated(
                  itemCount: _options.length,
                  shrinkWrap: true,
                  separatorBuilder: (_, __) => SizedBox(height: 24.h),
                  itemBuilder: (context, index) {
                    final (key, title, subtitle) = _options[index];
                    final value = _valueForKey(hpfu, key);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: AppTextStyleSU.regular18(
                                  AppColors.primaryColor,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                subtitle,
                                style: AppTextStyleSU.regular14(
                                  AppColors.subTextColor2,
                                ).copyWith(height: 1.4),
                              ),
                            ],
                          ),
                        ),
                        16.horizontalSpace,
                        SizedBox(
                          width: 50,
                          child: Switch(
                            value: value,
                            onChanged: (v) => _onToggle(context, key, v, hpfu),
                            activeThumbColor: AppColors.newPrimaryColor,
                            activeTrackColor: AppColors.primaryBlurColor,
                            inactiveThumbColor: Colors.white,
                            inactiveTrackColor: Colors.grey.shade300,
                            trackOutlineColor: WidgetStateProperty.all(
                              Colors.transparent,
                            ),
                            thumbIcon: WidgetStateProperty.resolveWith<Icon?>((
                              s,
                            ) {
                              if (s.contains(WidgetState.selected)) {
                                return const Icon(
                                  Icons.check,
                                  color: AppColors.textWhiteColor,
                                  size: 16,
                                );
                              }
                              return const Icon(
                                Icons.circle,
                                color: Colors.transparent,
                                size: 16,
                              );
                            }),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                4.verticalSpace,
                Text(
                  'Your assigned Property Manager and active Landlord/Tenant will always be able to find and contact you regardless of these settings.',
                  style: AppTextStyleSU.regular14(
                    AppColors.subTextColor2,
                  ).copyWith(height: 1.4),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  bool _valueForKey(HowPeopleFindYou? hpfu, String key) {
    if (hpfu == null) return true;
    switch (key) {
      case 'phone_number':
        return hpfu.phoneNumber ?? true;
      case 'email_address':
        return hpfu.emailAddress ?? true;
      case 'people_you_may_know':
        return hpfu.peopleYouMayKnow ?? true;
      default:
        return true;
    }
  }

  Future<void> _onToggle(
    BuildContext context,
    String key,
    bool value,
    HowPeopleFindYou? current,
  ) async {
    final cubit = context.read<LoginActivityCubit>();
    final payload = {
      'phone_number': current?.phoneNumber ?? true,
      'email_address': current?.emailAddress ?? true,
      'people_you_may_know': current?.peopleYouMayKnow ?? true,
    };
    payload[key] = value;
    await cubit.updatePrivacySecuritySettings({
      'privacy': {'how_people_find_you': payload},
    });
  }
}
