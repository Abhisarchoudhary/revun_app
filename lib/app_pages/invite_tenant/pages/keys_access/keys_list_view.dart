import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/order_keys_intro_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class KeysListView extends StatelessWidget {
  const KeysListView({super.key});

  static const Color _blue = Color(0xFF176FEB);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _primary = Color(0xFF001D3D);
  static const Color _border = Color(0xFFF3F4F6);
  static const Color _red = Color(0xFFEB1C26);
  static const Color _redBg = Color(0x0AEB1C26);

  static const List<_KeyItem> _keys = [
    _KeyItem("Front Door", 1),
    _KeyItem("Back Door", 1),
    _KeyItem("Bedroom Door", 1),
    _KeyItem("Security Gate", 1),
    _KeyItem("Garage", 1),
    _KeyItem("Basement", 1),
    _KeyItem("Storage Unit", 1),
    _KeyItem("Utility Room", 1),
    _KeyItem("Common Area", 1),
    _KeyItem("Laundry Room", 1),
    _KeyItem("Electrical Panel", 1),
    _KeyItem("Water Shutoff", 1),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).keysListTitle,
          style: AppTextStyleSU.semiBold16(_primary),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            AppLocalizations.of(context).keysListIncludedKeysTitle,
                            style: AppTextStyleSU.semiBold20(_primary),
                          ),
                        ),
                        Container(
                          width: 32.w,
                          height: 32.w,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: _border,
                            borderRadius: BorderRadius.circular(8.r),
                          ),
                          child: Text(
                            "12",
                            style: AppTextStyleSU.regular16(_primary),
                          ),
                        ),
                      ],
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    AppLocalizations.of(context).keysListIncludedKeysDescription,
                    style: AppTextStyleSU.regular14(_subtext)
                        .copyWith(height: 19.6 / 14),
                  ),
                  16.verticalSpace,
                  _grid(),
                  24.verticalSpace,
                  _additionalKey(context),
                  16.verticalSpace,
                  _legalNote(context),
                ],
              ),
            ),
          ),
          _bottom(context),
        ],
      ),
    );
  }

  Widget _grid() {
    return Wrap(
      spacing: 8.w,
      runSpacing: 8.h,
      children: _keys.map((k) => _tile(k)).toList(),
    );
  }

  Widget _tile(_KeyItem k) {
    return Container(
      width: 173.w,
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: _border, width: 1),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              k.label,
              style: AppTextStyleSU.regular14(_subtext),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            "${k.count}",
            style: AppTextStyleSU.regular14(_primary),
          ),
        ],
      ),
    );
  }

  Widget _additionalKey(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).keysListAdditionalKeyTitle,
                  style: AppTextStyleSU.semiBold18(_primary)
                      .copyWith(height: 24 / 18),
                ),
                8.verticalSpace,
                Text(
                  AppLocalizations.of(context).keysListSecurelyCutKey,
                  style: AppTextStyleSU.regular14(_subtext)
                      .copyWith(height: 20 / 14),
                ),
                8.verticalSpace,
                RichText(
                  text: TextSpan(
                    style: AppTextStyleSU.regular16(_subtext)
                        .copyWith(height: 20 / 16),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(context).keysListServiceFeePrefix,
                      ),
                      TextSpan(
                        text: "\$149.99 + HST",
                        style: AppTextStyleSU.semiBold16(_subtext)
                            .copyWith(height: 20 / 16),
                      ),
                      TextSpan(
                        text: AppLocalizations.of(context).keysListServiceFeeSuffix,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          8.horizontalSpace,
          Padding(
            padding: EdgeInsets.symmetric(vertical: 4.h),
            child: Column(
              children: [
                RichText(
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "\$19",
                        style: TextStyle(
                          fontFamily: 'Helvetica',
                          fontWeight: FontWeight.w700,
                          fontSize: 20.sp,
                          color: _blue,
                          height: 1,
                        ),
                      ),
                      TextSpan(
                        text: ".99",
                        style: TextStyle(
                          fontFamily: 'Helvetica',
                          fontWeight: FontWeight.w700,
                          fontSize: 12.sp,
                          color: _blue,
                          height: 1,
                        ),
                      ),
                    ],
                  ),
                ),
                4.verticalSpace,
                Text(
                  AppLocalizations.of(context).keysListPerKey,
                  style: AppTextStyleSU.regular14(_subtext),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _legalNote(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(12.w),
      decoration: BoxDecoration(
        color: _redBg,
        borderRadius: BorderRadius.circular(10.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppLocalizations.of(context).keysLegalAcknowledgmentTitle,
            style: AppTextStyleSU.semiBold16(_red),
          ),
          4.verticalSpace,
          Text(
            AppLocalizations.of(context).keysLegalAcknowledgmentBody,
            style: AppTextStyleSU.regular14(_subtext)
                .copyWith(height: 20 / 14),
          ),
        ],
      ),
    );
  }

  Widget _bottom(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            SizedBox(
              width: 120.w,
              height: 42.h,
              child: GestureDetector(
                onTap: () {},
                behavior: HitTestBehavior.opaque,
                child: Center(
                  child: Text(
                    AppLocalizations.of(context).keysListLearnMore,
                    style: AppTextStyleSU.semiBold16(_blue),
                  ),
                ),
              ),
            ),
            10.horizontalSpace,
            Expanded(
              child: GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OrderKeysIntroView(),
                    ),
                  );
                },
                child: Container(
                  height: 42.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _blue,
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Text(
                    AppLocalizations.of(context).keysListOrderExtraKeys,
                    style: AppTextStyleSU.semiBold16(Colors.white),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _KeyItem {
  final String label;
  final int count;
  const _KeyItem(this.label, this.count);
}
