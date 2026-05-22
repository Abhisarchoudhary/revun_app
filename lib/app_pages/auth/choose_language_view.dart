import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/navigation.dart';

class ChooseLanguageView extends StatefulWidget {
  ChooseLanguageView({super.key});

  @override
  State<ChooseLanguageView> createState() => _ChooseLanguageViewState();
}

class _ChooseLanguageViewState extends State<ChooseLanguageView> {
  final List languageList = [
    {
      "language": "English",
      "code": "en",
      "icon": ImagePath.englishLanguageIcon,
    },
    {
      "language": "Spanish",
      "code": "es",
      "icon": ImagePath.spanishLanguageIcon,
    },
    {
      "language": "French",
      "code": "fr",
      "icon": ImagePath.frenchLanguageIcon,
    },
    {
      "language": "German",
      "code": "de",
      "icon": ImagePath.germanLanguageIcon,
    },
    {
      "language": "Chinese",
      "code": "zh",
      "icon": ImagePath.chineseLanguageIcon,
    },
    {
      "language": "Japanese",
      "code": "ja",
      "icon": ImagePath.japaneseLanguageIcon,
    },
  ];

  int? selectedLanguageIndex;

  @override
  void initState() {
    super.initState();
    final saved = PreferencesManager.getPreferredLanguage();
    if (saved != null) {
      final idx = languageList.indexWhere((e) => e['code'] == saved);
      if (idx != -1) selectedLanguageIndex = idx;
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Choose Language"),
      bottomNavigationBar: Visibility(
        visible: selectedLanguageIndex != null,
        replacement: SizedBox.shrink(),
        child: SafeArea(
            child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.h),
          child: AppCommonButton(text: "Save",
              onPressed: () async {
                if (selectedLanguageIndex != null) {
                  await PreferencesManager.savePreferredLanguage(
                    languageList[selectedLanguageIndex!]['code'],
                  );
                }
                NavigationService.goBack();
              },
          backgroundColor: AppColors.newPrimaryColor,),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            // Text("Choose Preferred Language",style: AppTextStyleSU.semiBold24(AppColors.primaryText),),
            RichText(text: TextSpan(
              text: "Choose Preferred ",
              style: AppTextStyleSU.semiBold24(AppColors.primaryText),
              children: [
                TextSpan(
                  text: "Language",
                  style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor)
                )
              ]
            ),),

            16.verticalSpace,
            Text("Select your language and Revun will update chat, help, and listings so it feels just like home.",style: AppTextStyleSU.regular16(AppColors.primaryText,textHeight: 1.5),),
            Visibility(visible: selectedLanguageIndex != null,replacement: 24.verticalSpace,child:12.verticalSpace),
            Visibility(visible: selectedLanguageIndex != null,child: Text("Your Selection",style: AppTextStyleSU.semiBold18(AppColors.primaryText),)),
            Visibility(visible: selectedLanguageIndex != null,child: 12.verticalSpace),
            selectedLanguageIndex != null ? Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.newPrimaryColor),
                borderRadius: BorderRadius.circular(48.r),
              ),
              child: Row(
                children: [
                  Image.asset(languageList[selectedLanguageIndex!]['icon'],height: 32.h,width: 32.h,),
                  12.horizontalSpace,
                  Text(languageList[selectedLanguageIndex!]['language'],style: AppTextStyleSU.semiBold18(AppColors.primaryText),),
                  const Spacer(),
                  Container(
                    height: 16.h,
                    width: 16.w,
                    decoration: BoxDecoration(
                        color: AppColors.newPrimaryColor,
                        border: Border.all(color: AppColors.newPrimaryColor),
                        shape: BoxShape.circle
                    ),
                    child: Icon(Icons.check,color: Colors.white,size: 13.sp),
                  ),
                  8.horizontalSpace
                ],
              ),
            ) : SizedBox.shrink(),
            Visibility(visible: selectedLanguageIndex != null,child: 24.verticalSpace),
            Text("All Language",style: AppTextStyleSU.semiBold18(AppColors.primaryText),),
            12.verticalSpace,
            AppTextField(
              hintText: "Search Here",
              borderRadius: 8.r,
              borderColor: AppColors.fieldBorderColor,
              hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: 16.w),
                child: SvgPicture.asset(ImagePath.newSearchIcon,height: 16.h,width: 15.h,fit: BoxFit.fill,),
              ),
              prefixIconConstraints: BoxConstraints(maxHeight: 24, maxWidth: 40.w),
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
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        border: isSelected ? Border.all(color: AppColors.newPrimaryColor) : null,
                        borderRadius: BorderRadius.circular(48.r),
                      ),
                      child: Row(
                        children: [
                          Image.asset(languageList[index]['icon'],height: 32.h,width: 32.h,),
                          12.horizontalSpace,
                          Text(languageList[index]['language'],style: AppTextStyleSU.semiBold18(AppColors.primaryText),),
                          const Spacer(),
                          Container(
                            height: 16.h,
                            width: 16.w,
                            decoration: BoxDecoration(
                                color: isSelected ? AppColors.newPrimaryColor : null,
                              border: Border.all(color: AppColors.newPrimaryColor),
                              shape: BoxShape.circle
                            ),
                            child: isSelected ? Icon(Icons.check,color: Colors.white,size: 13.sp,) : null,
                          ),
                          8.horizontalSpace
                        ],
                      ),
                    ),
                  );
                },),
            ),
          ],
        ),
      ),
    );
  }
}
