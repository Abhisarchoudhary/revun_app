import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

import 'add_tenants/personal_information_adults.dart';

class UserInformationView extends StatefulWidget {
  final String userName;
  final String? userImage;
  final String? tenantId;

  const UserInformationView({
    super.key,
    required this.userName,
    this.userImage,
    this.tenantId,
  });

  @override
  State<UserInformationView> createState() => _UserInformationViewState();
}

class _UserInformationViewState extends State<UserInformationView> {
  String? incomeSource;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).userInformationTitle,
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            32.verticalSpace,
            // Profile avatar with verified badge
            Stack(
              children: [
                CircleAvatar(
                  radius: 80.r,
                  backgroundColor: AppColors.fieldBorderColor,
                  backgroundImage: AssetImage(ImagePath.person6),
                ),
                Positioned(
                  bottom: 8,
                  right: 8,
                  child: SvgIcon(
                    assetPath: ImagePath.verifiedBlueIcon,
                    height: 28.h,
                    width: 28.w,
                  ),
                ),
              ],
            ),
            16.verticalSpace,
            Text(
              widget.userName,
              style: AppTextStyleSU.semiBold20(AppColors.primaryText),
            ),
            24.verticalSpace,
            // Income question
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                AppLocalizations.of(context).userInformationIncomeQuestion,
                style: AppTextStyleSU.regular16(AppColors.secondaryText),
              ),
            ),
            8.verticalSpace,
            _buildIncomeDropdown(),
            16.verticalSpace,
            const Spacer(),
            Text(
              AppLocalizations.of(context).userInformationIncomeHint,
              style: AppTextStyleSU.regular16(
                AppColors.subTextColor,
                textHeight: 20 / 14,
              ),
            ),
            26.verticalSpace,
            Padding(
              padding: EdgeInsets.fromLTRB(0.w, 12.h, 0.w, 42.h),
              child: AppCommonButton(
                width: double.infinity,
                isDisabled: incomeSource == null,
                text: AppLocalizations.of(context).continueButton,
                backgroundColor: AppColors.newPrimaryColor,
                onPressed: () async {
                  final completed = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PersonalInformationAdultsView(
                        isFromAddAdult: incomeSource == "Yes",
                        hasNoIncome: incomeSource != "Yes",
                        tenantId: widget.tenantId,
                      ),
                    ),
                  );

                  if (completed == true && mounted) {
                    Navigator.pop(context, {
                      "name": widget.userName,
                      "isCompleted": true,
                    });
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildIncomeDropdown() {
    var border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(8.r),
      borderSide: BorderSide(
        color: AppColors.backButtonBorderColor,
        width: 1.5,
      ),
    );

    return DropdownButtonFormField<String>(
      initialValue: incomeSource,
      isExpanded: true,
      decoration: InputDecoration(
        border: border,
        enabledBorder: border,
        focusedBorder: border,
        contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 16.h),
      ),
      hint: Text(
        AppLocalizations.of(context).userInformationSelect,
        style: AppTextStyleSU.regular16(AppColors.lightText),
      ),
      items:
          ['Yes', 'No']
              .map(
                (item) => DropdownMenuItem(
                  value: item,
                  child: Text(
                    item == 'Yes'
                        ? AppLocalizations.of(context).yes
                        : AppLocalizations.of(context).no,
                  ),
                ),
              )
              .toList(),
      onChanged: (value) {
        setState(() {
          incomeSource = value;
        });
      },
      icon: Icon(Icons.keyboard_arrow_down, color: AppColors.primaryColor),
      style: AppTextStyleSU.regular16(AppColors.textBlackColor),
      dropdownColor: Colors.white,
    );
  }
}
