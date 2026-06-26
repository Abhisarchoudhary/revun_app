import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class CreateWishlistPopWidget extends StatefulWidget {
  final Function(String?) onCreatePressed;

  /// When true the copy reads "Library" instead of "Wishlist" — used by the
  /// Tours (reel) tab, which calls saved sets "libraries".
  final bool isReel;
  const CreateWishlistPopWidget({
    super.key,
    required this.onCreatePressed,
    this.isReel = false,
  });
  @override
  State<CreateWishlistPopWidget> createState() =>
      _CreateWishlistPopWidgetState();
}

class _CreateWishlistPopWidgetState extends State<CreateWishlistPopWidget> {
  final _formKey = GlobalKey<FormState>();
  final wishListNameController = TextEditingController();
  bool isButtonEnabled = false;

  @override
  void initState() {
    super.initState();
    wishListNameController.addListener(() {
      setState(() {
        isButtonEnabled = wishListNameController.text.isNotEmpty;
      });
    });
  }

  @override
  void dispose() {
    wishListNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                margin: EdgeInsets.symmetric(horizontal: 16.w),
                padding: EdgeInsets.all(24.w),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  children: [
                    Text(
                      widget.isReel
                          ? "Create Library"
                          : AppLocalizations.of(context).commonCreateWishlist,
                      style: AppTextStyleSU.semiBold20(
                        AppColors.textBlackColor,
                      ),
                    ),
                    40.verticalSpace,
                    AppTextField(
                      controller: wishListNameController,
                      hintText: widget.isReel
                          ? "Library name"
                          : AppLocalizations.of(context).commonWishlistName,
                      borderColor: AppColors.backButtonBorderColor,
                      focusedColor: AppColors.backButtonBGColor,
                      fillColor: AppColors.textWhiteColor,
                      hintStyle: AppTextStyleSU.regular16(AppColors.lightText),
                      validator: (value) {
                        // if (value!.isEmpty) {
                        //   return 'Please enter wishlist name';
                        // }
                        // return null;
                      },
                    ),
                    24.verticalSpace,
                    Row(
                      children: [
                        Expanded(child: AppCommonTextButton(
                          borderRadius: BorderRadius.circular(16.r),
                          text: AppLocalizations.of(context).commonCancel, onPressed: () => NavigationService.goBack,
                          fontStyle: AppTextStyleSU.regular18(AppColors.primaryText),
                        )),
                        16.horizontalSpace,
                        Expanded(
                          child: AppCommonTextButton(
                            text: AppLocalizations.of(context).commonCreate,
                            onPressed: () {
                              if (_formKey.currentState!.validate()) {
                                widget.onCreatePressed(
                                  wishListNameController.text,
                                );
                              }
                            },
                            width: double.infinity,
                            isDisabled: !isButtonEnabled,
                            // fontStyle: AppTextStyleSU.semiBold18(
                            //   isButtonEnabled
                            //       ? AppColors.textWhiteColor
                            //       : AppColors.textWhiteColor,
                            // ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
