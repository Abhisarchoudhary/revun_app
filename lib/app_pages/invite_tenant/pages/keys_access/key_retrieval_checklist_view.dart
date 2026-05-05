import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class KeyRetrievalChecklistView extends StatefulWidget {
  const KeyRetrievalChecklistView({super.key});

  @override
  State<KeyRetrievalChecklistView> createState() =>
      _KeyRetrievalChecklistViewState();
}

class _KeyRetrievalChecklistViewState extends State<KeyRetrievalChecklistView> {
  static const Color _blue = Color(0xFF176FEB);
  static const Color _subtext = Color(0xFF6A7282);
  static const Color _primary = Color(0xFF001D3D);

  static const List<String> _items = [
    "Front Door",
    "Back Door",
    "Bedroom Door",
    "Security Gate",
    "Garage",
    "Basement",
    "Storage Unit",
    "Utility Room",
    "Common Area",
    "Laundry Room",
    "Electrical Panel",
    "Water Shutoff",
  ];

  late final List<bool> _checked = List.filled(_items.length, true);

  Future<void> _onConfirm() async {
    final agreed = await showDialog<bool>(
      context: context,
      barrierColor: const Color(0x33001D3D),
      builder: (_) => const _LiabilityNoticeDialog(),
    );
    if (agreed == true && mounted) {
      Navigator.pop(context, true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        titleWidget: Text(
          "Key Retrieval",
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
              padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 24.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.symmetric(horizontal: 4.w),
                    child: Text(
                      "I confirm that I have received:",
                      style: AppTextStyleSU.semiBold20(_primary),
                    ),
                  ),
                  16.verticalSpace,
                  ...List.generate(_items.length, (i) {
                    return Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: _row(i),
                    );
                  }),
                ],
              ),
            ),
          ),
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
            child: SafeArea(
              top: false,
              child: GestureDetector(
                onTap: _onConfirm,
                child: Container(
                  height: 50.h,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _blue,
                    borderRadius: BorderRadius.circular(16.r),
                  ),
                  child: Text(
                    "Confirm Retrieval",
                    style: AppTextStyleSU.semiBold18(Colors.white),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _row(int i) {
    return GestureDetector(
      onTap: () => setState(() => _checked[i] = !_checked[i]),
      behavior: HitTestBehavior.opaque,
      child: Container(
        padding: EdgeInsets.fromLTRB(8.w, 9.h, 12.w, 9.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            _checkbox(_checked[i]),
            8.horizontalSpace,
            Expanded(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 8.w),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        _items[i],
                        style: AppTextStyleSU.regular14(_subtext),
                      ),
                    ),
                    Text("1", style: AppTextStyleSU.regular18(_primary)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _checkbox(bool selected) {
    return Container(
      width: 20.w,
      height: 20.w,
      decoration: BoxDecoration(
        color: selected ? _primary : Colors.white,
        borderRadius: BorderRadius.circular(4.r),
        border: Border.all(color: selected ? _primary : _subtext, width: 1.5),
      ),
      child:
          selected ? Icon(Icons.check, size: 14.w, color: Colors.white) : null,
    );
  }
}

class _LiabilityNoticeDialog extends StatelessWidget {
  const _LiabilityNoticeDialog();

  static const Color _blue = Color(0xFF176FEB);
  static const Color _primary = Color(0xFF001D3D);

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Padding(
        padding: EdgeInsets.all(20.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            RichText(
              textAlign: TextAlign.center,
              text: TextSpan(
                style: TextStyle(
                  fontFamily: 'Helvetica',
                  fontWeight: FontWeight.w700,
                  fontSize: 24.sp,
                  height: 1,
                  color: _primary,
                ),
                children: [
                  const TextSpan(text: "Lockbox Liability "),
                  TextSpan(text: "Notice", style: TextStyle(color: _blue)),
                ],
              ),
            ),
            24.verticalSpace,
            Text(
              "You've confirmed receipt of your keys and now control the lockbox. From now on, you're fully responsible for the keys, lockbox, and code.\nRevun, the owner, management, and related parties aren't liable for any loss, theft, damage, misuse, unauthorized access, or issues with the keys, lockbox, or property. Any use of the code or lockbox is considered authorized by you.",
              textAlign: TextAlign.justify,
              style: AppTextStyleSU.regular14(
                _primary,
              ).copyWith(height: 20 / 14),
            ),
            24.verticalSpace,
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular16(
                  _primary,
                ).copyWith(height: 22 / 16),
                children: [
                  const TextSpan(text: "By continuing, you "),
                  TextSpan(
                    text: "accept",
                    style: AppTextStyleSU.semiBold16(
                      _primary,
                    ).copyWith(height: 22 / 16),
                  ),
                  const TextSpan(
                    text:
                        " full responsibility and release all related parties from any liability related to the lockbox, keys, code, and access to the property.",
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            GestureDetector(
              onTap: () {
                Navigator.pop(context, true);
              },
              child: Container(
                width: double.infinity,
                height: 42.h,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Text("Agree", style: AppTextStyleSU.semiBold16(_blue)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
