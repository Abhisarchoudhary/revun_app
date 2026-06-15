import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/order_keys_models.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/select_keys_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class OrderKeysIntroView extends StatefulWidget {
  const OrderKeysIntroView({super.key, this.tenantStayId, this.propertyId});

  /// The stay/property this order belongs to — threaded through to the work
  /// order submit at the end of the flow.
  final String? tenantStayId;
  final String? propertyId;

  @override
  State<OrderKeysIntroView> createState() => _OrderKeysIntroViewState();
}

class _OrderKeysIntroViewState extends State<OrderKeysIntroView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<EventSchedulingCubit>().initializeConsultation();
    });
  }

  static const Color _blue = Color(0xFF176FEB);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _primary = Color(0xFF001D3D);
  static const Color _offWhite = Color(0xFFF9FAFB);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: CommonAppbar(
            titleWidget: Text(
              AppLocalizations.of(context).orderKeysIntroOrderNewKeys,
              style: AppTextStyleSU.semiBold16(_primary),
            ),
            actions: [
              Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: IconButton(
                  onPressed: () {},
                  icon: Icon(Icons.more_vert, color: _primary, size: 24.w),
                ),
              ),
            ],
          ),
          body: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: TextStyle(
                                  fontFamily: 'Helvetica',
                                  fontWeight: FontWeight.w700,
                                  fontSize: 24.sp,
                                  height: 32 / 24,
                                ),
                                children: [
                                  TextSpan(
                                    text: AppLocalizations.of(
                                      context,
                                    ).orderKeysIntroKeyConcierge,
                                    style: TextStyle(color: _primary),
                                  ),
                                  TextSpan(
                                    text: AppLocalizations.of(
                                      context,
                                    ).orderKeysIntroService,
                                    style: TextStyle(color: _blue),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          8.horizontalSpace,
                          SvgPicture.string(
                            '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<mask id="path-1-inside-1_30985_12793" fill="white">
<path d="M0 20C0 8.95431 8.95431 0 20 0C31.0457 0 40 8.95431 40 20C40 31.0457 31.0457 40 20 40C8.95431 40 0 31.0457 0 20Z"/>
</mask>
<path d="M0 20C0 8.95431 8.95431 0 20 0C31.0457 0 40 8.95431 40 20C40 31.0457 31.0457 40 20 40C8.95431 40 0 31.0457 0 20Z" fill="#176FEB" fill-opacity="0.04"/>
<path d="M0 20M40 20M40 20M0 20M20 0M40 20M20 40M0 20M20 40V38.4C9.83796 38.4 1.6 30.162 1.6 20H0H-1.6C-1.6 31.9293 8.07065 41.6 20 41.6V40ZM40 20H38.4C38.4 30.162 30.162 38.4 20 38.4V40V41.6C31.9293 41.6 41.6 31.9293 41.6 20H40ZM20 0V1.6C30.162 1.6 38.4 9.83796 38.4 20H40H41.6C41.6 8.07065 31.9293 -1.6 20 -1.6V0ZM20 0V-1.6C8.07065 -1.6 -1.6 8.07065 -1.6 20H0H1.6C1.6 9.83796 9.83796 1.6 20 1.6V0Z" fill="#176FEB" mask="url(#path-1-inside-1_30985_12793)"/>
<path d="M25.4001 14.8008L24.2001 16.0853M23.2907 22.4221C24.4156 22.4218 25.5102 22.0574 26.4109 21.3835C27.3116 20.7095 27.97 19.7622 28.2878 18.6831C28.6055 17.604 28.5656 16.451 28.1739 15.3965C27.7822 14.342 27.0597 13.4426 26.1145 12.8326C25.1693 12.2226 24.0521 11.9349 22.9299 12.0124C21.8077 12.0899 20.7406 12.5285 19.8882 13.2626C19.0359 13.9967 18.444 14.9869 18.2009 16.0853C17.9579 17.1836 18.0768 18.3311 18.5399 19.3563L12 25.8962V28.5017H14.6055V26.7647H16.3426V25.0277H18.0796L21.1454 21.9618C21.8003 22.2571 22.5264 22.4221 23.2907 22.4221Z" stroke="#176FEB" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                          ),
                        ],
                      ),
                      16.verticalSpace,
                      Text(
                        AppLocalizations.of(
                          context,
                        ).orderKeysIntroWeArrangeFullProcess,
                        style: AppTextStyleSU.regular16(
                          _subtext,
                        ).copyWith(height: 22 / 16),
                      ),
                      24.verticalSpace,
                      Text(
                        AppLocalizations.of(context).orderKeysIntroServiceDetails,
                        style: AppTextStyleSU.semiBold18(
                          _primary,
                        ).copyWith(height: 28 / 18),
                      ),
                      16.verticalSpace,
                      _detailRow(
                        icon:
                            '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M2.62988 9.16602C1.88531 10.305 1.55542 11.6655 1.6956 13.019C1.83579 14.3725 2.43752 15.6365 3.39971 16.5987C4.3619 17.5609 5.62591 18.1626 6.97941 18.3028C8.33291 18.443 9.69342 18.1131 10.8324 17.3685M11.6657 14.9993C13.4338 14.9993 15.1295 14.297 16.3798 13.0467C17.63 11.7965 18.3324 10.1008 18.3324 8.33268C18.3324 6.56457 17.63 4.86888 16.3798 3.61864C15.1295 2.36839 13.4338 1.66602 11.6657 1.66602C9.8976 1.66602 8.20191 2.36839 6.95167 3.61864C5.70142 4.86888 4.99904 6.56457 4.99904 8.33268C4.99904 10.1008 5.70142 11.7965 6.95167 13.0467C8.20191 14.297 9.8976 14.9993 11.6657 14.9993Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round"/>
<path d="M13.1408 6.83612C12.9608 6.07612 12.0442 5.39029 10.9433 5.90279C9.8425 6.41695 9.6675 8.06779 11.3325 8.24279C12.085 8.32195 12.5758 8.15112 13.0242 8.63529C13.4742 9.11945 13.5575 10.467 12.4092 10.8303C11.2608 11.1936 10.1242 10.6261 10 9.82029M11.6533 5.00195V5.72695M11.6533 10.942V11.6686" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        boldText: AppLocalizations.of(
                          context,
                        ).orderKeysIntroPricingLabel,
                        body: AppLocalizations.of(
                          context,
                        ).orderKeysIntroPricingBody,
                      ),
                      16.verticalSpace,
                      _detailRow(
                        icon:
                            '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M13.3333 1.66602V3.362M6.66667 1.66602V3.36183M2.5 8.33268H17.5M10.8333 3.33268H9.16667C6.02417 3.33268 4.4525 3.33268 3.47667 4.30935C2.50083 5.28602 2.5 6.85685 2.5 9.99935V11.666C2.5 14.8085 2.5 16.3802 3.47667 17.356C4.45333 18.3318 6.02417 18.3327 9.16667 18.3327H10.8333C13.9758 18.3327 15.5475 18.3327 16.5233 17.356C17.4992 16.3793 17.5 14.8085 17.5 11.666V9.99935C17.5 6.85685 17.5 5.28518 16.5233 4.30935C15.5467 3.33352 13.9758 3.33268 10.8333 3.33268Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.99602 11.666H10.0027M9.99602 14.9993H10.0027M13.3252 11.666H13.3327M6.66602 11.666H6.67352M6.66602 14.9993H6.67352" stroke="#001D3D" stroke-width="1.66667" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        boldText: AppLocalizations.of(
                          context,
                        ).orderKeysIntroHowItWorksLabel,
                        body: AppLocalizations.of(
                          context,
                        ).orderKeysIntroHowItWorksBody,
                      ),
                      16.verticalSpace,
                      _detailRow(
                        icon:
                            '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.666 9.16602H18.3327C17.9135 4.95518 14.3518 1.66602 10.0202 1.66602C5.40602 1.66602 1.66602 5.39685 1.66602 9.99935C1.66602 14.6018 5.40602 18.3327 10.0202 18.3327C13.4452 18.3327 16.3893 16.276 17.6785 13.3327" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.8737 9.15036V7.65786C11.8737 6.6487 11.0345 5.83203 9.9987 5.83203C8.96286 5.83203 8.1237 6.6487 8.1237 7.65703V9.15036M9.9987 14.1654C8.38786 14.1654 7.08203 12.8937 7.08203 11.3262C7.08203 9.7587 8.38786 8.4862 9.9987 8.4862C11.6095 8.4862 12.9154 9.75786 12.9154 11.3262C12.9154 12.8945 11.6095 14.1654 9.9987 14.1654Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round"/>
</svg>
''',
                        boldText: AppLocalizations.of(
                          context,
                        ).orderKeysIntroQualityAssuranceLabel,
                        body: AppLocalizations.of(
                          context,
                        ).orderKeysIntroQualityAssuranceBody,
                      ),
                      16.verticalSpace,
                      Container(
                        width: double.infinity,
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 16.h,
                        ),
                        decoration: BoxDecoration(
                          color: _offWhite,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: RichText(
                          text: TextSpan(
                            style: AppTextStyleSU.regular14(
                              _subtext,
                            ).copyWith(height: 20 / 14),
                            children: [
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).orderKeysIntroImportantNoteLabel,
                                style: AppTextStyleSU.semiBold14(
                                  _subtext,
                                ).copyWith(height: 20 / 14),
                              ),
                              TextSpan(
                                text: AppLocalizations.of(
                                  context,
                                ).orderKeysIntroImportantNoteBody,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              _bottomNext(context),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow({
    required String icon,
    required String boldText,
    required String body,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 40.w,
          height: 40.w,
          alignment: Alignment.center,
          child: SvgPicture.string(icon),
        ),
        8.horizontalSpace,
        Expanded(
          child: RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular16(
                _primary,
              ).copyWith(height: 22 / 16),
              children: [
                TextSpan(
                  text: boldText,
                  style: AppTextStyleSU.semiBold16(
                    _primary,
                  ).copyWith(height: 22 / 16),
                ),
                TextSpan(text: body),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _bottomNext(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: () {
            final data = OrderExtraKeysData(
              selections: kKeyOptions.map((o) => KeySelection(o)).toList(),
              tenantStayId: widget.tenantStayId,
              propertyId: widget.propertyId,
            );
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => SelectKeysView(data: data)),
            );
          },
          child: Container(
            height: 50.h,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              AppLocalizations.of(context).next,
              style: AppTextStyleSU.semiBold18(Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
