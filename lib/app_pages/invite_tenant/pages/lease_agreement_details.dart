import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class LeaseAgreementDetails extends StatelessWidget {
  const LeaseAgreementDetails({super.key});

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
                    Offer(
                      id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                      createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
                      moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
                      expiresIn: "19h 59m",
                      status: OfferStatus.pending.getFormattedStatus(),
                      agentId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                      propertyId: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                      offerAmount: 1650,
                      property: Property(
                        id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
                        name: "422 Cherry Street, Toronto, ON M5A 4T3",
                        address: "422 Cherry Street, Toronto, ON M5A 4T3",
                        latitude: "43.6494",
                        longitude: "-79.3551",
                        thumbnailImage:
                            "https://res.cloudinary.com/triconresidential/images/f_auto,q_auto/v1744060380/website_uploads/cherry-house-banner/cherry-house-banner.jpg",
                        city: "Toronto",
                        isTaskScheduled: false,
                      ),
                    ),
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
