import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/models/stays/stays_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class StaysView extends StatefulWidget {

  final bool showTitle;
  const StaysView({this.showTitle = true, super.key});

  @override
  State<StaysView> createState() => _StaysViewState();
}

class _StaysViewState extends State<StaysView> {
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(1);

  List<StaysModel> stays = [
    StaysModel(
      photo: "assets/images/stays/stay1.png",
      status: "Pending",
      term: "12 months",
      amount: 12000,
    ),
    StaysModel(
      photo: "assets/images/stays/stay2.png",
      status: "Accepted",
      term: "6 months",
      amount: 6000,
    ),
    StaysModel(
      photo: "assets/images/stays/stay3.png",
      status: "Declined",
      term: "24 months",
      amount: 24000,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if(widget.showTitle)
            Row(
            children: [
              8.horizontalSpace,
              Text(
                AppLocalizations.of(context).staysTitle,
                style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
              ),
              const Spacer(),
              Icon(Icons.arrow_forward_ios, size: 16),
            ],
          ),
          if(widget.showTitle)
            26.verticalSpace,
          _tabBars(),
          26.verticalSpace,
          ValueListenableBuilder(
            valueListenable: _selectedIndex,
            builder: (context, value, child) {
              return _staysList();
            }
          ),
        ],
      ),
    );
  }

  Widget _tabBars() {
    final tabs = [
      " ${AppLocalizations.of(context).staysTabOffers} ",
      " ${AppLocalizations.of(context).staysTabActive} ",
      " ${AppLocalizations.of(context).staysTabMovedOut} ",
    ];

    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, value, _) {
        return Row(
          children: List.generate(tabs.length, (index) {
            final bool isActive = value == index;

            final TextSpan span = TextSpan(
              text: tabs[index],
              style:
                  isActive
                      ? AppTextStyleSU.semiBold16(AppColors.primaryColor)
                      : AppTextStyleSU.regular16(AppColors.secondaryText),
            );

            final TextPainter textPainter = TextPainter(
              text: span,
              maxLines: 1,
              textDirection: TextDirection.ltr,
            )..layout();

            final double textWidth = textPainter.width;

            return GestureDetector(
              onTap: () => _selectedIndex.value = index,
              child: Padding(
                padding: EdgeInsets.only(right: 24.w),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RichText(text: span),
                    12.verticalSpace,
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 250),
                      height: 2.h,
                      width: isActive ? textWidth : 0,
                      decoration: BoxDecoration(
                        color: AppColors.primaryColor,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _staysList() {
    if (stays.isEmpty || _selectedIndex.value != 1) {
      return Center(
        child: Text(
          AppLocalizations.of(context).staysNoOffersToShow,
          style: AppTextStyleSU.regular18(AppColors.subTextColor),
        ),
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(0),
      shrinkWrap: true,
      primary: false,
      itemBuilder: (context, index) {
        final stay = stays[index];
        return Container(
          height: 120.h,
          padding: EdgeInsets.all(16.w),
          decoration: BoxDecoration(
            color: AppColors.textWhiteColor,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.lightGrayBorderColor, width: 1.5),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Image.asset(
                stay.photo,
                width: 88.w,
                height: 88.h,
                fit: BoxFit.cover,
              ),
              16.horizontalSpace,
              Column(
                children: [
                  const Spacer(),
                  SizedBox(
                  width: getScreenWidth() - 173.w,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context).staysStatus,
                          style: AppTextStyleSU.regular16(AppColors.subTextColor),
                        ),
                        Text(
                          stay.status,
                          style: AppTextStyleSU.regular16(_getStatusColor(stay.status)),
                        ),
                      ],
                    ),
                  ),
                  13.verticalSpace,
                  SizedBox(
                    width: getScreenWidth() - 173.w,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context).staysTerm,
                          style: AppTextStyleSU.regular16(AppColors.subTextColor),
                        ),
                        Text(
                          stay.term,
                          style: AppTextStyleSU.regular16(AppColors.primaryText),
                        ),
                      ],
                    ),
                  ),
                  13.verticalSpace,
                  SizedBox(
                    width: getScreenWidth() - 173.w,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Amount",
                          style: AppTextStyleSU.regular16(AppColors.subTextColor),
                        ),
                        Text(
                          "\$${stay.amount}",
                          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(),
                ],
              ),
            ],
          ),
        );
      },
      separatorBuilder: (context, index) => 16.verticalSpace,
      itemCount: widget.showTitle ? stays.length : 1,
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case "pending":
        return AppColors.blueSegment;
      case "accepted":
        return AppColors.primaryText;
      case "declined":
        return AppColors.errorColor;
      default:
        return AppColors.primaryText;
    }
  }
}
