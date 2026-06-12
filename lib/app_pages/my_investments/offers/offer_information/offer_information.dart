import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/add_property/pages/signature/signature_page.dart';
import 'package:revun/app_pages/my_investments/offers/counter_offer/counter_offer_view.dart';
import 'package:revun/app_pages/my_investments/offers/offer_action_dialogs/offer_action_bottom_sheet.dart';
import 'package:revun/app_pages/my_investments/offers/offer_action_dialogs/offer_decline_confirmation_dialog.dart';
import 'package:revun/app_pages/my_investments/offers/offer_information/offer_documents_tab.dart';
import 'package:revun/app_pages/my_investments/offers/offer_information/offer_information_tab.dart';
import 'package:revun/app_pages/my_investments/offers/offer_information/people_pets_tab.dart';
import 'package:revun/app_pages/my_investments/offers/t_and_c_pages/t_and_c_offer_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/extensions/screen_dimensions.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/offer/offer.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/constants.dart';

class OfferInformation extends StatefulWidget {
  const OfferInformation({super.key});

  @override
  State<OfferInformation> createState() => _OfferInformationState();

  static Route route() {
    return MaterialPageRoute(
      builder: (_) => OfferInformation(),
      settings: RouteSettings(name: "/offer_information"),
    );
  }
}

class _OfferInformationState extends State<OfferInformation> {
  final Offer offer = Offer(
    id: "e0fb8cbb-b471-4c3b-8054-19f6c1c79bb2",
    createdAt: DateTime.parse("2026-01-16T13:06:41.298Z"),
    moveInDate: DateTime.parse("2026-01-16T13:06:41.298Z"),
    expiresIn: "19h 59m",
    status: "Pending",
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
  );
  final ValueNotifier<int> _selectedIndex = ValueNotifier<int>(0);

  late List<String> images;

  @override
  void initState() {
    super.initState();
    images = getShuffledImages();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).offerInformationTitle,
      ),
      body: Stack(
        children: [
          Column(children: [_tabBars(), 32.verticalSpace, _body()]),
          Column(
            children: [
              const Spacer(),
              ClipRRect(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(8.r),
                  topRight: Radius.circular(8.r),
                ),
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
                  child: Container(
                    color: AppColors.primaryColor.withValues(alpha: 0.5),
                    child: SafeArea(
                      top: false,
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: 16.w,
                          vertical: 16.h,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  OfferActionBottomSheet.showSheet(
                                    context,
                                    onDecline: () {
                                      OfferDeclineConfirmationDialog.show(
                                        context,
                                      );
                                    },
                                    onCounter: () {
                                      Navigator.of(context).push(
                                        CounterOfferView.route(
                                          onNextPressed: () {
                                            Navigator.of(context).push(
                                              TAndCOfferView.route(
                                                AppLocalizations.of(
                                                  context,
                                                ).offerInformationOfferToLease,
                                                submitText:
                                                    AppLocalizations.of(
                                                      context,
                                                    ).next,
                                                then: MaterialPageRoute(
                                                  builder:
                                                      (ctx) => SignatureScreen(
                                                        submitText:
                                                            AppLocalizations.of(
                                                              context,
                                                            ).offerInformationSendCounterOffer,
                                                        onSubmit:
                                                            (
                                                              String signature,
                                                              String signatureType,
                                                            ) {},
                                                      ),
                                                ),
                                              ),
                                            );
                                          },
                                          counterOfferType:
                                              CounterOfferType.tenants,
                                        ),
                                      );
                                    },
                                  );
                                },
                                child: Container(
                                  height: 50.h,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                      color: AppColors.textWhiteColor,
                                      width: 1.5,
                                    ),
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).offerInformationDecline,
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.textWhiteColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 15.w),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  Navigator.of(context).push(
                                    TAndCOfferView.route(
                                      AppLocalizations.of(
                                        context,
                                      ).offerInformationOfferToLease,
                                      submitText:
                                          AppLocalizations.of(
                                            context,
                                          ).offerInformationAgree,
                                      then: TAndCOfferView.route(
                                        AppLocalizations.of(
                                          context,
                                        ).offerInformationLeaseAgreement,
                                        submitText:
                                            AppLocalizations.of(
                                              context,
                                            ).offerInformationAgree,
                                        then: MaterialPageRoute(
                                          builder:
                                              (ctx) => SignatureScreen(
                                                submitText:
                                                    AppLocalizations.of(
                                                      context,
                                                    ).done,
                                                onSubmit: (String signature, String signatureType) {},
                                              ),
                                        ),
                                      ),
                                    ),
                                  );
                                },
                                child: Container(
                                  height: 50.h,
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryColor,
                                    borderRadius: BorderRadius.circular(16.r),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    AppLocalizations.of(
                                      context,
                                    ).offerInformationAccept,
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.textWhiteColor,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tabBars() {
    final tabs = [
      " ${AppLocalizations.of(context).offerInformationTabInformation} ",
      " ${AppLocalizations.of(context).offerInformationTabDocuments} ",
      " ${AppLocalizations.of(context).offerInformationTabPeoplePets} ",
    ];

    return ValueListenableBuilder<int>(
      valueListenable: _selectedIndex,
      builder: (context, value, _) {
        return SizedBox(
          width: getScreenWidth(),
          child: Row(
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

              return Expanded(
                child: GestureDetector(
                  onTap: () => _selectedIndex.value = index,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.center,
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
          ),
        );
      },
    );
  }

  Widget _body() => ValueListenableBuilder(
    valueListenable: _selectedIndex,
    builder: (_, __, ___) {
      switch (_selectedIndex.value) {
        case 0:
          return OfferInformationTab();
        case 1:
          return OfferDocumentsTab();
        case 2:
          return PeoplePetsTab();
      }
      return SizedBox.shrink();
    },
  );
}
