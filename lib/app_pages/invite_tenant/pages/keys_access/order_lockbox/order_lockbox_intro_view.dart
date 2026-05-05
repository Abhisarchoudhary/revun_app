import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/keys_access/order_lockbox/order_lockbox_payment_view.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class OrderLockboxIntroView extends StatelessWidget {
  const OrderLockboxIntroView({super.key});

  static const Color _primary = Color(0xFF001D3D);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _blue = Color(0xFF176FEB);
  static const Color _heroBg = Color(0xFFE8F0FE);

  static const double lockboxPrice = 49.99;

  static const String _cloudIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14.5652 8.33323H14.5835C15.5781 8.33323 16.5319 8.72832 17.2351 9.43158C17.9384 10.1348 18.3335 11.0887 18.3335 12.0832C18.3335 13.0778 17.9384 14.0316 17.2351 14.7349C16.5319 15.4381 15.5781 15.8332 14.5835 15.8332H5.83349C4.76295 15.8334 3.7334 15.4216 2.95836 14.6831C2.18333 13.9446 1.72228 12.9361 1.67083 11.8668C1.61939 10.7975 1.9815 9.7494 2.68206 8.93991C3.38262 8.13041 4.36787 7.62162 5.43349 7.51906M14.5652 8.33323C14.5768 8.196 14.5829 8.05712 14.5835 7.91656C14.5853 6.73421 14.1301 5.59689 13.3131 4.74226C12.496 3.88763 11.3803 3.38181 10.1991 3.33049C9.01785 3.27918 7.86248 3.68634 6.97439 4.46689C6.0863 5.24745 5.53422 6.341 5.43349 7.51906M14.5652 8.33323C14.4813 9.25108 14.1226 10.1223 13.536 10.8332M5.43349 7.51906C5.56516 7.50628 5.69849 7.49989 5.83349 7.49989C6.77183 7.49989 7.63766 7.80989 8.33349 8.33323" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _resetIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.5908 2.91185C14.0142 2.12768 12.0833 1.66602 10 1.66602C7.91667 1.66602 5.98667 2.12768 4.40917 2.91185C3.63583 3.29685 3.24917 3.48935 2.875 4.09435C2.50083 4.69935 2.5 5.28518 2.5 6.45602V9.36435C2.5 14.1002 6.285 16.7335 8.4775 17.861C9.08917 18.1752 9.39417 18.3327 10 18.3327C10.6058 18.3327 10.9108 18.1752 11.5225 17.861C13.7142 16.7327 17.5 14.0993 17.5 9.36352V6.45602C17.5 5.28518 17.5 4.69935 17.125 4.09435C16.75 3.48935 16.3642 3.29685 15.5908 2.91185Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.99935 7.4987V8.33203M9.16602 7.91536C9.16602 8.13638 9.25381 8.34834 9.41009 8.50462C9.56637 8.6609 9.77834 8.7487 9.99935 8.7487C10.2204 8.7487 10.4323 8.6609 10.5886 8.50462C10.7449 8.34834 10.8327 8.13638 10.8327 7.91536C10.8327 7.69435 10.7449 7.48239 10.5886 7.32611C10.4323 7.16983 10.2204 7.08203 9.99935 7.08203C9.77834 7.08203 9.56637 7.16983 9.41009 7.32611C9.25381 7.48239 9.16602 7.69435 9.16602 7.91536Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M10.625 11.6667H9.375L10 8.75L10.625 11.6667Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  static const String _installIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.666 9.16602H18.3327C17.9135 4.95518 14.3518 1.66602 10.0202 1.66602C5.40602 1.66602 1.66602 5.39685 1.66602 9.99935C1.66602 14.6018 5.40602 18.3327 10.0202 18.3327C13.4452 18.3327 16.3893 16.276 17.6785 13.3327" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M11.8737 9.15036V7.65786C11.8737 6.6487 11.0345 5.83203 9.9987 5.83203C8.96286 5.83203 8.1237 6.6487 8.1237 7.65703V9.15036M9.9987 14.1654C8.38786 14.1654 7.08203 12.8937 7.08203 11.3262C7.08203 9.7587 8.38786 8.4862 9.9987 8.4862C11.6095 8.4862 12.9154 9.75786 12.9154 11.3262C12.9154 12.8945 11.6095 14.1654 9.9987 14.1654Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round"/>
</svg>''';

  static const String _agentIcon =
      '''<svg width="20" height="20" viewBox="0 0 20 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M14.9993 9.1651C14.6726 8.49843 13.7893 7.51926 11.9743 7.56093C11.9743 7.56093 10.5351 7.49843 8.90762 7.49843C7.28095 7.49843 6.51929 7.53593 5.21595 7.56093C4.38179 7.5401 2.79595 7.7276 2.06595 9.45676C1.58595 10.9151 1.56595 13.9793 1.85762 15.5209C1.92012 16.3126 2.33762 17.4176 3.63095 18.0009C4.42262 18.4176 5.69595 18.2509 6.65595 18.3343M4.98595 6.83093C4.94429 4.85176 4.86095 3.28926 7.15512 1.99676C7.92679 1.68426 9.07429 1.41343 10.4926 2.0801C11.9735 2.97593 12.1585 3.92426 12.2868 4.16343C12.641 5.10176 12.4535 6.4351 12.4951 6.97676" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round"/>
<path d="M12.916 16.4462C12.916 16.6913 12.8675 16.9339 12.7734 17.1602C12.6792 17.3865 12.5412 17.5919 12.3673 17.7647C12.1934 17.9374 11.9871 18.074 11.7602 18.1667C11.5333 18.2593 11.2903 18.3062 11.0452 18.3045C10.0152 18.3045 9.16602 17.4828 9.16602 16.4462C9.16734 15.949 9.36604 15.4728 9.71843 15.1221C10.0708 14.7714 10.548 14.5751 11.0452 14.5762C12.0752 14.5762 12.916 15.4095 12.916 16.4462Z" stroke="#001D3D" stroke-width="1.25"/>
<path d="M12.6875 14.8257L14.3458 13.2074M14.3458 13.2074L15.5217 12.0765C15.7917 11.8465 16.3333 11.3082 16.9775 11.924L18.3333 13.2074M14.3458 13.2074L15.6875 14.4957" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round"/>
</svg>''';

  static const String _shipIcon =
      '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M4 8.99805C4 5.13205 7.582 1.99805 12 1.99805C16.418 1.99805 20 5.13205 20 8.99805M4 8.99805H20M4 8.99805L12 14.998L20 8.99805M12.008 17.498H11.999M8 17.331C8 15.401 8.345 14.998 10 14.998H14C15.655 14.998 16 15.401 16 17.331V19.665C16 21.595 15.655 21.998 14 21.998H10C8.345 21.998 8 21.595 8 19.665V17.331Z" stroke="#176FEB" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          "Order a Lockbox",
          style: AppTextStyleSU.semiBold16(_primary),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.only(bottom: 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  16.verticalSpace,
                  _hero(),
                  24.verticalSpace,
                  _featureRow(_cloudIcon, "Weather-resistant metal body"),
                  16.verticalSpace,
                  _featureRow(_resetIcon, "Resettable security code"),
                  16.verticalSpace,
                  _featureRow(
                    _installIcon,
                    "Easy to install on a door handle or railing",
                  ),
                  16.verticalSpace,
                  _featureRow(
                    _agentIcon,
                    "Ideal for showings, maintenance, and agent access",
                  ),
                  24.verticalSpace,
                  _shipRow(),
                ],
              ),
            ),
          ),
          _bottomCta(context),
        ],
      ),
    );
  }

  Widget _hero() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(26.w, 0.h, 16.w, 0.h),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(0.23, 1.00),
          end: Alignment(1.00, 0.04),
          colors: [const Color(0xFFE8F6FF), const Color(0xFF809CE4)],
        ),
      ),
      child: Stack(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                24.verticalSpace,
                RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontFamily: 'Helvetica',
                      fontWeight: FontWeight.w700,
                      fontSize: 22.sp,
                      height: 28 / 22,
                    ),
                    children: [
                      TextSpan(
                        text: "Secure Your\nProperty with a\n",
                        style: TextStyle(color: _primary),
                      ),
                      TextSpan(text: "Lockbox", style: TextStyle(color: _blue)),
                    ],
                  ),
                ),
                28.verticalSpace,
                Text(
                  "Safe and convenient key access for authorized\nagents, maintenance staff, and showings.",
                  style: AppTextStyleSU.regular16(
                    _subtext,
                  ).copyWith(height: 20 / 14),
                ),
                24.verticalSpace,
              ],
            ),
          ),
          Positioned(
            top: 4,
            right: 16,
            child: Image.asset(
              "assets/images/lockbox_ordering.png",
              width: 140.w,
              height: 140.w,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),
    );
  }

  Widget _featureRow(String icon, String label) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        children: [
          SvgPicture.string(icon, width: 24.w, height: 24.w),
          16.horizontalSpace,
          Expanded(
            child: Text(
              label,
              style: AppTextStyleSU.regular16(
                _primary,
              ).copyWith(height: 22 / 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _shipRow() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SvgPicture.string(_shipIcon, width: 24.w, height: 24.w),
          16.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Ship to Property",
                  style: AppTextStyleSU.regular18(_primary),
                ),
                4.verticalSpace,
                Text(
                  "The lockbox will be shipped directly to the property address.",
                  style: AppTextStyleSU.regular16(
                    _subtext,
                  ).copyWith(height: 20 / 14),
                ),
                4.verticalSpace,
                Text(
                  "Delivery fee: \$49.99 + HST",
                  style: AppTextStyleSU.semiBold16(_primary),
                ),
              ],
            ),
          ),
          12.horizontalSpace,
          Text(
            "\$${lockboxPrice.toStringAsFixed(2)}",
            style: AppTextStyleSU.semiBold20(_blue),
          ),
        ],
      ),
    );
  }

  Widget _bottomCta(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: () => _continue(context),
          child: Container(
            height: 50.h,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: _blue,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              "Continue",
              style: AppTextStyleSU.semiBold18(Colors.white),
            ),
          ),
        ),
      ),
    );
  }

  void _continue(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OrderLockboxPaymentView()),
    );
  }
}
