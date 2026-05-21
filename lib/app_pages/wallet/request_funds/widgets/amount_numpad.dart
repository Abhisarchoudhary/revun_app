import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class AmountNumpad extends StatelessWidget {
  final ValueChanged<String> onKey;
  final VoidCallback onBackspace;

  const AmountNumpad({
    super.key,
    required this.onKey,
    required this.onBackspace,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: const Color(0xFFCBD5DF),
      padding: EdgeInsets.fromLTRB(6.w, 8.h, 6.w, 12.h),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _row(['1', '2', '3']),
            _row(['4', '5', '6']),
            _row(['7', '8', '9']),
            Row(
              children: [
                _key('.', onTap: () => onKey('.')),
                _key('0', onTap: () => onKey('0')),
                _key(
                  '',
                  onTap: onBackspace,
                  child: SvgPicture.string(
                    '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8 6L2 12L8 18H22V6H8Z" stroke="#001D3D" stroke-width="1.6" stroke-linejoin="round"/>
<path d="M13 10L17 14M17 10L13 14" stroke="#001D3D" stroke-width="1.6" stroke-linecap="round"/>
</svg>
''',
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(List<String> keys) => Row(
    children: keys.map((k) => _key(k, onTap: () => onKey(k))).toList(),
  );

  Widget _key(String label, {required VoidCallback onTap, Widget? child}) {
    return Expanded(
      child: Padding(
        padding: EdgeInsets.all(4.w),
        child: Material(
          color: child == null ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(8.r),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(8.r),
            child: SizedBox(
              height: 48.h,
              child: Center(
                child:
                    child ??
                    Text(
                      label,
                      style: AppTextStyleSU.regular24(AppColors.primaryText),
                    ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
