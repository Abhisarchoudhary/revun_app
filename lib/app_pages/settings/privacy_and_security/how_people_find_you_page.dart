import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/privacy_and_security/cubit/login_activity_cubit.dart';
import 'package:revun/app_pages/settings/privacy_and_security/cubit/login_activity_state.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/settings/privacy_security_settings.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class HowPeopleFindYouPage extends StatelessWidget {
  const HowPeopleFindYouPage({super.key});

  static const _optionKeys = [
    'phone_number',
    'email_address',
    'people_you_may_know',
  ];

  String _localizedTitle(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context);
    switch (key) {
      case 'phone_number':
        return l10n.settingsHowPeopleFindYouPhoneTitle;
      case 'email_address':
        return l10n.settingsHowPeopleFindYouEmailTitle;
      case 'people_you_may_know':
        return l10n.settingsHowPeopleFindYouPeopleTitle;
      default:
        return key;
    }
  }

  String _localizedSubtitle(BuildContext context, String key) {
    final l10n = AppLocalizations.of(context);
    switch (key) {
      case 'phone_number':
        return l10n.settingsHowPeopleFindYouPhoneSubtitle;
      case 'email_address':
        return l10n.settingsHowPeopleFindYouEmailSubtitle;
      case 'people_you_may_know':
        return l10n.settingsHowPeopleFindYouPeopleSubtitle;
      default:
        return '';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).settingsHowPeopleFindYouTitle,
      ),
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
                  itemCount: _optionKeys.length,
                  shrinkWrap: true,
                  separatorBuilder: (_, __) => SizedBox(height: 24.h),
                  itemBuilder: (context, index) {
                    final key = _optionKeys[index];
                    final value = _valueForKey(hpfu, key);
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _localizedTitle(context, key),
                                style: AppTextStyleSU.regular18(
                                  AppColors.primaryColor,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                _localizedSubtitle(context, key),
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
                  AppLocalizations.of(context).settingsHowPeopleFindYouNote,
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
