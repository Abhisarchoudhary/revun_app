import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/my_investments/offers/offer_detail/offer_detail_screen.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/app_pages/my_investments/offers/offer_item.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class OffersListView extends StatelessWidget {
  final List<Offer> offers;
  const OffersListView(this.offers, {super.key});

  @override
  Widget build(BuildContext context) {
    return offers.isEmpty
        ? Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: _noOffersView(context),
    )
        : Expanded(
      child: ListView.separated(
        shrinkWrap: true,
        primary: true,
        itemCount: offers.length,
        separatorBuilder: (context, index) => 24.verticalSpace,
        itemBuilder: (context, index) {
          return OfferItem(
            key: PageStorageKey(index),
            offer: offers[index],
            onTap: () {
              Navigator.of(context).push(OfferDetailScreen.route());
            },
          );
        },
      ),
    );
  }

  Widget _noOffersView(BuildContext context) => Column(
    children: [
      Text(
        AppLocalizations.of(context).offersNoOffersYet,
        style: AppTextStyleSU.semiBold18(AppColors.secondaryText),
      ),
      24.verticalSpace,
      _findRightTenant(context),
    ],
  );

  Widget _findRightTenant(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFE8F6FF).withValues(alpha: 0.4),
            Color(0xFF809DE5).withValues(alpha: 0.4),
          ],
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Column(
                children: [
                  Text(
                    AppLocalizations.of(context).offersFindRightTenantTitle,
                    style: AppTextStyleSU.semiBold18(
                      AppColors.primaryText,
                    ).copyWith(height: 1.1),
                  ),
                  12.verticalSpace,
                  Text(
                    AppLocalizations.of(context).offersFindRightTenantBenefits,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor,
                    ).copyWith(height: 1.375),
                  ),
                  16.verticalSpace,
                ],
              ),
              const Spacer(),
              SvgPicture.asset(
                "assets/svg_icons/no_offer_couple.svg",
                height: 80,
                width: 80,
              ),
            ],
          ),
          Text(
            AppLocalizations.of(context).offersPayAfterMoveIn,
            style: AppTextStyleSU.semiBold16(
              AppColors.subTextColor,
            ).copyWith(fontStyle: FontStyle.italic),
          ),
          16.verticalSpace,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 8.0,
                  vertical: 4.0,
                ),
                child: Text(
                  AppLocalizations.of(context).offersLearnMore,
                  style: AppTextStyleSU.semiBold16(AppColors.blueSegment),
                ),
              ),
              10.horizontalSpace,
              Expanded(
                child: Container(
                  height: 42,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppColors.primaryColor,
                      width: 1.5,
                    ),
                    borderRadius: BorderRadius.circular(10),
                    color: AppColors.textWhiteColor,
                  ),
                  child: Text(
                    AppLocalizations.of(context).offersHireUs,
                    style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
