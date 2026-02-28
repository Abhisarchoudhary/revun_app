import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';

class TenantsDetailsView extends StatefulWidget {
  const TenantsDetailsView({super.key});

  @override
  State<TenantsDetailsView> createState() => _TenantsDetailsViewState();
}

class _TenantsDetailsViewState extends State<TenantsDetailsView> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Details",actions: [
        Icon(Icons.more_vert_outlined),
        16.horizontalSpace,
      ],),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.h),
        child: Column(
          children: [
            16.verticalSpace,
            Container(
              height: 120.h,
              width: 120.w,
              decoration: BoxDecoration(
                color: AppColors.backButtonBGColor,
                shape: BoxShape.circle,
                image: DecorationImage(image: AssetImage("assets/my_stays/name.png"))
              ),
            )
          ],
        ),
      ),
    );
  }
}
