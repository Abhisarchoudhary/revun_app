import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/key_location_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/order_keys_models.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class SelectKeysView extends StatefulWidget {
  const SelectKeysView({super.key, required this.data});

  final OrderExtraKeysData data;

  @override
  State<SelectKeysView> createState() => _SelectKeysViewState();
}

class _SelectKeysViewState extends State<SelectKeysView> {
  static const Color _blue = Color(0xFF176FEB);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _primary = Color(0xFF001D3D);
  static const Color _border = Color(0xFFF3F4F6);
  static const Color _offWhite = Color(0xFFF9FAFB);
  static const Color _muted = Color(0xFF9AA2B0);

  /// A tenant can order at most this many extra keys per request.
  static const int _maxKeys = 2;

  int get _total => widget.data.totalKeys;

  bool get _limitReached => _total >= _maxKeys;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          AppLocalizations.of(context).selectKeysTitle,
          style: AppTextStyleSU.semiBold16(_primary),
        ),
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 8.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        AppLocalizations.of(context).selectKeysSelectedKeys,
                        style: AppTextStyleSU.semiBold20(_primary),
                      ),
                    ),
                    Container(
                      width: 52.w,
                      height: 32.h,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _border,
                        borderRadius: BorderRadius.circular(8.r),
                      ),
                      child: Text(
                        "$_total/$_maxKeys",
                        style: AppTextStyleSU.regular16(_primary),
                      ),
                    ),
                  ],
                ),
                16.verticalSpace,
                Text(
                  AppLocalizations.of(context).selectKeysSubtitle,
                  style: AppTextStyleSU.regular16(
                    _subtext,
                  ).copyWith(height: 20 / 14),
                ),
                8.verticalSpace,
                Text(
                  _limitReached
                      ? "You've reached the maximum of $_maxKeys extra keys."
                      : "You can order up to $_maxKeys extra keys.",
                  style: AppTextStyleSU.regular14(
                    _limitReached ? _blue : _muted,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.separated(
              padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
              itemCount: widget.data.selections.length,
              separatorBuilder: (_, __) => 8.verticalSpace,
              itemBuilder: (_, i) {
                final sel = widget.data.selections[i];
                final selected = sel.count > 0;
                return Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 20.w,
                    vertical: 20.h,
                  ),
                  decoration: BoxDecoration(
                    color: selected ? Colors.white : _offWhite,
                    border: Border.all(
                      color: selected ? _border : Colors.transparent,
                      width: 1,
                    ),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Row(
                    children: [
                      SvgPicture.string(sel.option.icon),
                      12.horizontalSpace,
                      Expanded(
                        child: Text(
                          sel.option.label,
                          style: AppTextStyleSU.regular16(_primary),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      SizedBox(
                        width: 107,
                        child: Row(
                          children: [
                            _circleBtn(
                              icon: Icons.remove,
                              enabled: sel.count > 0,
                              onTap: () {
                                if (sel.count > 0) {
                                  setState(() => sel.count--);
                                }
                              },
                            ),
                            Expanded(
                              child: Text(
                                "${sel.count}",
                                textAlign: TextAlign.center,
                                style: AppTextStyleSU.regular16(_primary),
                              ),
                            ),
                            _circleBtn(
                              icon: Icons.add,
                              enabled: !_limitReached,
                              onTap: () {
                                if (!_limitReached) {
                                  setState(() => sel.count++);
                                }
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          _bottomNext(),
        ],
      ),
    );
  }

  Widget _circleBtn({
    required IconData icon,
    required bool enabled,
    required VoidCallback onTap,
  }) {
    final color = enabled ? _primary : _muted;
    return GestureDetector(
      onTap: enabled ? onTap : null,
      behavior: HitTestBehavior.opaque,
      child: Container(
        width: 28.w,
        height: 28.w,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: color),
        ),
        child: Icon(icon, color: color, size: 16.w),
      ),
    );
  }

  Widget _bottomNext() {
    final enabled = _total > 0;
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap:
              enabled
                  ? () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => KeyLocationView(data: widget.data),
                      ),
                    );
                  }
                  : null,
          child: Container(
            height: 50.h,
            width: double.infinity,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: enabled ? _blue : _border,
              borderRadius: BorderRadius.circular(16.r),
            ),
            child: Text(
              AppLocalizations.of(context).next,
              style: AppTextStyleSU.semiBold18(enabled ? Colors.white : _muted),
            ),
          ),
        ),
      ),
    );
  }
}
