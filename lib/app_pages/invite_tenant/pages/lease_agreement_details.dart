import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class LeaseAgreementDetails extends StatelessWidget {
  final String? propertyId;

  const LeaseAgreementDetails({this.propertyId, super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          AppLocalizations.of(context).inviteTenantOfferToLeaseTitle,
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          children: [
            24.verticalSpace,
            Image.asset(ImagePath.leaseAgreementImage),
            24.verticalSpace,
            Text(
              AppLocalizations.of(context).inviteTenantLeaseAgreementThankYou,
              style: AppTextStyleSU.semiBold18(
                AppColors.primaryText,
                textHeight: 24 / 18,
              ),
              textAlign: TextAlign.center,
            ),
            24.verticalSpace,
            Spacer(),
            RichText(
              textAlign: TextAlign.start,
              text: TextSpan(
                text:
                    AppLocalizations.of(context).inviteTenantLeaseSentToNextParty,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).inviteTenantMyStays,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.primaryText,
                      textHeight: 20 / 16,
                    ),
                  ),
                ],
              ),
            ),
            36.verticalSpace,
            AppCommonButton(
              width: double.infinity,
              text: AppLocalizations.of(context).done,
              backgroundColor: AppColors.newPrimaryColor,
              onPressed: () {
                Navigator.pushAndRemoveUntil(
                  context,
                  OfferReservationView.route(
                    '',
                    propertyId ?? '',
                  ),
                  (route) =>
                      route.settings.name == AppRoutes.bottomNavigationBarView,
                );
              },
            ),
            42.verticalSpace,
          ],
        ),
      ),
    );
  }
}
