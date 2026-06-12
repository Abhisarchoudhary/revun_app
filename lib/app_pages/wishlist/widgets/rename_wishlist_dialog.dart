import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/common_widget/app_common_text_button.dart';
import 'package:revun/common_widget/app_textfield.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';

class RenameWishlistDialog extends StatefulWidget {
  final Function(String?) onCreatePressed;
  final String wishlistName;

  /// Customisable text so this dialog can be reused beyond wishlists
  /// (defaults keep the original wishlist behaviour unchanged).
  final String dialogTitle;
  final String hintText;
  final String emptyErrorText;

  const RenameWishlistDialog({
    super.key,
    required this.onCreatePressed,
    required this.wishlistName,
    this.dialogTitle = "Rename This Wishlist",
    this.hintText = "Rename Wishlist",
    this.emptyErrorText = "Please enter wishlist name",
  });

  @override
  State<RenameWishlistDialog> createState() => _RenameWishlistDialogState();
}

class _RenameWishlistDialogState extends State<RenameWishlistDialog> {
  late TextEditingController wishListNameController;

  bool isButtonEnabled = true;

  @override
  void initState() {
    wishListNameController = TextEditingController(text: widget.wishlistName);
      wishListNameController.addListener(() {
        setState(() {
          isButtonEnabled = wishListNameController.text.isNotEmpty;
        });
      });
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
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
                    widget.dialogTitle,
                    style: AppTextStyleSU.semiBold20(
                      AppColors.textBlackColor,
                    ),
                  ),
                  40.verticalSpace,
                  // SizedBox(
                  //   height: 40.h,
                  //   child: AppTextField(
                  //     controller: wishListNameController,
                  //     hintText: 'Wishlist name',
                  //     borderColor: AppColors.backButtonBorderColor,
                  //   ),
                  // ),
                  AppTextField(
                    autoFocus: true,
                    controller: wishListNameController,
                    hintText: widget.hintText,
                    borderColor: AppColors.backButtonBorderColor,
                    focusedColor: AppColors.backButtonBGColor,
                    fillColor: AppColors.textWhiteColor,
                    validator: (value) {
                      if (value!.isEmpty) {
                        return widget.emptyErrorText;
                      }
                      return null;
                    },
                  ),
                  24.verticalSpace,

                  Row(
                    children: [
                      Expanded(child: AppCommonTextButton(
                        borderRadius: BorderRadius.circular(16.r),
                        fontStyle: AppTextStyleSU.regular18(AppColors.primaryText),
                        text: AppLocalizations.of(context).cancel, onPressed: () => NavigationService.goBack,)),
                      16.horizontalSpace,
                      Expanded(
                        child: AppCommonTextButton(
                          text: AppLocalizations.of(context).wishlistRename,
                          onPressed: () {
                            if (wishListNameController.text.isNotEmpty) {
                              widget.onCreatePressed(wishListNameController.text.trim());
                            } else {
                              ShowAppMessage.showToast(
                                widget.emptyErrorText,
                                type: ToastType.error,
                              );
                            }
                          },
                          isDisabled: !isButtonEnabled,
                          width: double.infinity,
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
    );
  }
}
