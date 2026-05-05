import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/keys_access/order_extra_keys/order_keys_models.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/keys_access/order_extra_keys/select_keys_view.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class OrderKeysIntroView extends StatelessWidget {
  const OrderKeysIntroView({super.key});

  static const Color _blue = Color(0xFF176FEB);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _primary = Color(0xFF001D3D);
  static const Color _offWhite = Color(0xFFF9FAFB);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          "Order New Keys",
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
                                text: "Key Concierge ",
                                style: TextStyle(color: _primary),
                              ),
                              TextSpan(
                                text: "Service",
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
                    "We arrange the full process for you, including pickup of the original key, professional duplication, and secure return.",
                    style: AppTextStyleSU.regular16(
                      _subtext,
                    ).copyWith(height: 22 / 16),
                  ),
                  24.verticalSpace,
                  Text(
                    "Service Details",
                    style: AppTextStyleSU.semiBold18(
                      _primary,
                    ).copyWith(height: 28 / 18),
                  ),
                  16.verticalSpace,
                  _detailRow(
                    icon: Icons.attach_money,
                    boldText: "Pricing: ",
                    body: "\$19.99 per key + \$149.99 service fee + HST",
                  ),
                  16.verticalSpace,
                  _detailRow(
                    icon: Icons.calendar_month_outlined,
                    boldText: "How It Works: ",
                    body:
                        "A maintenance technician will attend the property, retrieve the original key, coordinate the duplication, and return both the original key and the new copy securely.",
                  ),
                  16.verticalSpace,
                  _detailRow(
                    icon: Icons.lock_outline,
                    boldText: "Quality Assurance: ",
                    body:
                        "Each key is professionally cut and checked before being returned.",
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
                            text: "Important Note: ",
                            style: AppTextStyleSU.semiBold14(
                              _subtext,
                            ).copyWith(height: 20 / 14),
                          ),
                          const TextSpan(
                            text:
                                "The service fee covers pickup, secure handling, coordination, duplication, and return of the original key. Please ensure the original key is available at the scheduled time to avoid a \$49 missed visit fee.",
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
  }

  Widget _detailRow({
    required IconData icon,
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
          child: Icon(icon, color: _primary, size: 20.w),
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
            child: Text("Next", style: AppTextStyleSU.semiBold18(Colors.white)),
          ),
        ),
      ),
    );
  }
}
