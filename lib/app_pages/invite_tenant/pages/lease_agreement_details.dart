import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/models/offer/offer.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class LeaseAgreementDetails extends StatelessWidget {
  const LeaseAgreementDetails({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text(
          "Offer to Lease",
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
              "Thank you for completing and signing your offer to lease documents.",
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
                    "Your offer to lease documents have been sent to the next party for signing. You can view this offer anytime in ",
                style: AppTextStyleSU.regular16(
                  AppColors.primaryText,
                  textHeight: 20 / 16,
                ),
                children: [
                  TextSpan(
                    text: 'My Stays',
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
              text: "Done",
              backgroundColor: AppColors.newPrimaryColor,
              onPressed: () {
                int removed = 0;
                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder:
                        (context) => OfferReservationView(
                          Offer(
                            id: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                            createdAt: DateTime.parse(
                              "2026-01-16T13:06:41.298Z",
                            ),
                            moveInDate: DateTime.parse(
                              "2026-01-16T13:06:41.298Z",
                            ),
                            expiresIn: "19h 59m",
                            status: OfferStatus.pending.getFormattedStatus(),
                            agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                            propertyId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                            offerAmount: 1650,
                            property: Property(
                              id: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                              name: "Remembrance Road, Brampton, ON L7A 0G1",
                              address: "Remembrance Road",
                              latitude: "43.6969828",
                              longitude: "-79.8499702",
                              thumbnailImage: null,
                              city: "Brampton",
                              isTaskScheduled: false,
                            ),
                          ),
                        ),
                  ),
                  (route) =>
                      route.settings.name == AppRoutes.bottomNavigationBarView,
                );
                // Navigator.push(
                //   context,
                //   MaterialPageRoute(
                //     builder:
                //         (context) => OfferReservationView(
                //           Offer(
                //             id: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                //             createdAt: DateTime.parse(
                //               "2026-01-16T13:06:41.298Z",
                //             ),
                //             moveInDate: DateTime.parse(
                //               "2026-01-16T13:06:41.298Z",
                //             ),
                //             expiresIn: "19h 59m",
                //             status: OfferStatus.pending.getFormattedStatus(),
                //             agentId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                //             propertyId: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                //             offerAmount: 1650,
                //             property: Property(
                //               id: "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                //               name: "Remembrance Road, Brampton, ON L7A 0G1",
                //               address: "Remembrance Road",
                //               latitude: "43.6969828",
                //               longitude: "-79.8499702",
                //               thumbnailImage: null,
                //               city: "Brampton",
                //               isTaskScheduled: false,
                //             ),
                //           ),
                //         ),
                //   ),
                // );
              },
            ),
            42.verticalSpace,
          ],
        ),
      ),
    );
  }
}
