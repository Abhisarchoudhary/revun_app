import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/app_locales.dart';
import 'package:revun/l10n/cubit/locale_cubit.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class ChooseLanguageView extends StatefulWidget {
  const ChooseLanguageView({super.key});

  @override
  State<ChooseLanguageView> createState() => _ChooseLanguageViewState();
}

class _ChooseLanguageViewState extends State<ChooseLanguageView> {
  /// Languages come from the central registry so the picker and
  /// `MaterialApp.supportedLocales` never drift apart.
  final List<AppLanguage> languageList = AppLocales.all;

  int? selectedLanguageIndex;

  @override
  void initState() {
    super.initState();
    // Preselect the currently active language.
    final current = context.read<LocaleCubit>().state;
    final idx = languageList.indexWhere((l) => l.locale == current);
    if (idx != -1) selectedLanguageIndex = idx;
  }

  /// Leading flag: PNG asset when available, otherwise an emoji-flag fallback.
  Widget _languageLeading(AppLanguage lang) {
    if (lang.assetIcon != null) {
      return Image.asset(lang.assetIcon!, height: 32.h, width: 32.h);
    }
    return SizedBox(
      height: 32.h,
      width: 32.h,
      child: Center(
        child: Text(
          lang.emojiFlag ?? '🏳️',
          style: TextStyle(fontSize: 26.sp),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: CommonAppbar(title: l10n.chooseLanguageTitle),
      bottomNavigationBar: Visibility(
        visible: selectedLanguageIndex != null,
        replacement: const SizedBox.shrink(),
        child: SafeArea(
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.h),
            child: AppCommonButton(
              text: l10n.save,
              onPressed: () async {
                if (selectedLanguageIndex == null) return;
                final localeCubit = context.read<LocaleCubit>();
                await localeCubit.setLocale(
                  languageList[selectedLanguageIndex!].locale,
                );
                NavigationService.goBack();
              },
              backgroundColor: AppColors.newPrimaryColor,
            ),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            Text(
              l10n.choosePreferredLanguageTitle,
              style: AppTextStyleSU.semiBold24(AppColors.primaryText),
            ),
            16.verticalSpace,
            Text(
              l10n.chooseLanguageSubtitle,
              style: AppTextStyleSU.regular16(
                AppColors.primaryText,
                textHeight: 1.5,
              ),
            ),
            Visibility(
              visible: selectedLanguageIndex != null,
              replacement: 24.verticalSpace,
              child: 12.verticalSpace,
            ),
            Visibility(
              visible: selectedLanguageIndex != null,
              child: Text(
                l10n.yourSelection,
                style: AppTextStyleSU.semiBold18(AppColors.primaryText),
              ),
            ),
            Visibility(
              visible: selectedLanguageIndex != null,
              child: 12.verticalSpace,
            ),
            selectedLanguageIndex != null
                ? Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.newPrimaryColor),
                    borderRadius: BorderRadius.circular(48.r),
                  ),
                  child: Row(
                    children: [
                      _languageLeading(languageList[selectedLanguageIndex!]),
                      12.horizontalSpace,
                      Text(
                        languageList[selectedLanguageIndex!].name,
                        style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                      ),
                      const Spacer(),
                      Container(
                        height: 16.h,
                        width: 16.w,
                        decoration: BoxDecoration(
                          color: AppColors.newPrimaryColor,
                          border: Border.all(color: AppColors.newPrimaryColor),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.check,
                          color: Colors.white,
                          size: 13.sp,
                        ),
                      ),
                      8.horizontalSpace,
                    ],
                  ),
                )
                : const SizedBox.shrink(),
            Visibility(
              visible: selectedLanguageIndex != null,
              child: 24.verticalSpace,
            ),
            Text(
              l10n.allLanguages,
              style: AppTextStyleSU.semiBold18(AppColors.primaryText),
            ),
            12.verticalSpace,
            AppTextField(
              hintText: l10n.searchHere,
              borderRadius: 8.r,
              borderColor: AppColors.fieldBorderColor,
              hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: 16.w),
                child: SvgPicture.asset(
                  ImagePath.newSearchIcon,
                  height: 16.h,
                  width: 15.h,
                  fit: BoxFit.fill,
                ),
              ),
              prefixIconConstraints: BoxConstraints(
                maxHeight: 24,
                maxWidth: 40.w,
              ),
            ),
            16.verticalSpace,
            Expanded(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: languageList.length,
                separatorBuilder: (context, index) => 4.verticalSpace,
                itemBuilder: (context, index) {
                  final isSelected = selectedLanguageIndex == index;
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        selectedLanguageIndex = index;
                      });
                    },
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border:
                            isSelected
                                ? Border.all(color: AppColors.newPrimaryColor)
                                : null,
                        borderRadius: BorderRadius.circular(48.r),
                      ),
                      child: Row(
                        children: [
                          _languageLeading(languageList[index]),
                          12.horizontalSpace,
                          Text(
                            languageList[index].name,
                            style: AppTextStyleSU.semiBold18(
                              AppColors.primaryText,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            height: 16.h,
                            width: 16.w,
                            decoration: BoxDecoration(
                              color:
                                  isSelected ? AppColors.newPrimaryColor : null,
                              border: Border.all(
                                color: AppColors.newPrimaryColor,
                              ),
                              shape: BoxShape.circle,
                            ),
                            child:
                                isSelected
                                    ? Icon(
                                      Icons.check,
                                      color: Colors.white,
                                      size: 13.sp,
                                    )
                                    : null,
                          ),
                          8.horizontalSpace,
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
