import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/add_property/pages/signature/signature_page.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/lease_agreement_details.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/offer_reservation_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/models/offer/offer.dart';
import 'package:rypm_app/models/tour_and_task/tour_and_task.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

import '../../../utils/svg_icon.dart';

class OfferToLeaseView extends StatefulWidget {
  final bool directlyOpenOfferDetail;
  final String offerStatus;

  const OfferToLeaseView({
    this.directlyOpenOfferDetail = false,
    this.offerStatus = "Pending",
    super.key,
  });

  @override
  State<OfferToLeaseView> createState() => _OfferToLeaseViewState();
}

class _OfferToLeaseViewState extends State<OfferToLeaseView> {
  final ValueNotifier<bool> _isExpanded = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _isExpanded.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        titleWidget: Text(
          "Agreement to Lease",
          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
        ),
        leading: Padding(
          padding: const EdgeInsets.only(left: 16.0),
          child: InkWell(
            onTap: () {
              Navigator.pop(context);
            },
            borderRadius: BorderRadius.circular(50),
            child: SizedBox(
              height: 40.h,
              width: 40.w,
              child: Center(
                child: SvgIcon(
                  assetPath: ImagePath.backThemeIcon,
                  height: 40.h,
                  width: 40.w,
                ),
              ),
            ),
          ),
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: ValueListenableBuilder<bool>(
          valueListenable: _isExpanded,
          builder: (context, isExpanded, _) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "Review ",
                        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      ),
                      TextSpan(
                        text: "Agreement to Lease",
                        style: AppTextStyleSU.semiBold24(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ],
                  ),
                ),
                24.verticalSpace,
                if (isExpanded)
                  Expanded(child: _buildPdfContainer(isExpanded))
                else
                  SizedBox(
                    height: 536.h,
                    child: _buildPdfContainer(isExpanded),
                  ),
              ],
            );
          },
        ),
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.only(
          left: 16.w,
          right: 16.w,
          bottom: 42.h,
          top: 12.h,
        ),
        child: AppCommonButton(
          backgroundColor: AppColors.newPrimaryColor,
          borderColor: AppColors.newPrimaryColor,
          text: 'Click to sign',
          borderRadius: BorderRadius.circular(16.r),
          width: double.infinity,
          height: 50.h,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder:
                    (_) => SignatureScreen(
                      submitText: "Submit",
                      onSubmit: (String signature) {
                        if (widget.directlyOpenOfferDetail) {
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
                                      status: widget.offerStatus,
                                      agentId:
                                          "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                                      propertyId:
                                          "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                                      offerAmount: 1650,
                                      property: Property(
                                        id:
                                            "4c7d8a2c-d062-4c9e-8b20-3be8e7683bbf",
                                        name:
                                            "Remembrance Road, Brampton, ON L7A 0G1",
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
                                route.settings.name ==
                                AppRoutes.bottomNavigationBarView,
                          );
                        } else {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (ctx) => LeaseAgreementDetails(),
                            ),
                          );
                        }
                      },
                      showSteps: false,
                    ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildPdfContainer(bool isExpanded) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          SizedBox(
            width: double.infinity,
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16.r),
              child: SfPdfViewer.asset(
                'assets/legal/ontario_agreement_to_lease_res.pdf',
                canShowPageLoadingIndicator: true,
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GestureDetector(
              onTap: () => _isExpanded.value = !_isExpanded.value,
              child: ClipRRect(
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(16.r),
                  bottomRight: Radius.circular(16.r),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 2, sigmaY: 2),
                  child: Container(
                    height: 48.h,
                    color: Colors.white,
                    alignment: Alignment.center,
                    child: Text(
                      isExpanded ? "Show Less" : "Show more",
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
