import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

import 'select_property_for_work_screen.dart';

class TenantServicesScreen extends StatelessWidget {
  const TenantServicesScreen({super.key});

  static Route route() => MaterialPageRoute(
    builder: (_) => const TenantServicesScreen(),
    settings: const RouteSettings(name: '/tenant_services_screen'),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: const CommonAppbar(title: 'Services'),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
        child: Column(
          children: [
            _ServiceCard(
              title: 'Tenant Insurance',
              subtitle: 'Liability, contents, and rental coverage',
              imagePath: ImagePath.insurance,
              badge: const _Badge(
                label: 'Recommended',
                color: Color(0xFF005CE6),
              ),
              onTap: () {},
            ),
            16.verticalSpace,
            _ServiceCard(
              title: 'Internet, TV & Phone',
              subtitle: 'Bell, Rogers, Telus, and more',
              imagePath: ImagePath.phoneInternetCable,
              badge: const _Badge(
                label: 'Popular',
                color: Color(0xFFEB1C26),
              ),
              onTap: () {},
            ),
            16.verticalSpace,
            _ServiceCard(
              title: 'Maintenance',
              subtitle: 'Cleaning, repairs, handyman help, and more',
              imagePath: ImagePath.maintenance,
              onTap: () {
                Navigator.push(
                  context,
                  SelectPropertyForWorkScreen.route(),
                );
              },
            ),
            16.verticalSpace,
            _ServiceCard(
              title: 'Moving Help',
              subtitle: 'Movers, truck help, packing, and more',
              imagePath: ImagePath.movers,
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final String imagePath;
  final _Badge? badge;
  final VoidCallback onTap;

  const _ServiceCard({
    required this.title,
    required this.subtitle,
    required this.imagePath,
    this.badge,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16.r),
        child: SizedBox(
          height: 160.h,
          width: double.infinity,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(imagePath, fit: BoxFit.cover),
              Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    stops: [0.0, 0.45],
                    colors: [
                      Color(0xE0000000),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 16.w,
                bottom: 16.h,
                right: 16.w,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppTextStyleSU.semiBold20(Colors.white),
                    ),
                    4.verticalSpace,
                    Text(
                      subtitle,
                      style: AppTextStyleSU.regular14(
                        Colors.white.withValues(alpha: 0.9),
                      ),
                    ),
                  ],
                ),
              ),
              if (badge != null)
                Positioned(
                  top: 16.h,
                  right: 16.w,
                  child: badge!,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 4.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(100.r),
        boxShadow: [
          BoxShadow(
            color: color.withValues(alpha: 0.15),
            blurRadius: 4,
          ),
        ],
      ),
      child: Text(
        label,
        style: AppTextStyleSU.semiBold12(color),
      ),
    );
  }
}
