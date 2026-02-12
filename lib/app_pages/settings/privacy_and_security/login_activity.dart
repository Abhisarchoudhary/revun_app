import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/settings/privacy_and_security/cubit/login_activity_cubit.dart';
import 'package:rypm_app/app_pages/settings/privacy_and_security/cubit/login_activity_state.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/config/preferences_manager.dart';
import 'package:rypm_app/models/settings/session_model.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/constants.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';

class LoginActivityScreen extends StatefulWidget {
  const LoginActivityScreen({super.key});

  @override
  State<LoginActivityScreen> createState() => _LoginActivityScreenState();
}

class _LoginActivityScreenState extends State<LoginActivityScreen> {
  bool _hasInitialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasInitialized) {
      _hasInitialized = true;
      context.read<LoginActivityCubit>().fetchSessions();
    }
  }

  static String _formatLastLogin(Session session) {
    final raw = session.loginTime;
    if (raw == null || raw.isEmpty) return '—';
    try {
      final dt = DateTime.tryParse(raw);
      if (dt != null) {
        return 'Last logged in at ${_formatTime(dt)},\n${_formatDate(dt)}.';
      }
    } catch (_) {}
    return raw;
  }

  static String _formatTime(DateTime dt) {
    final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
    final ampm = dt.hour >= 12 ? 'pm' : 'am';
    final min = dt.minute.toString().padLeft(2, '0');
    return '$hour:$min $ampm';
  }

  static String _formatDate(DateTime dt) {
    final d = dt.day.toString().padLeft(2, '0');
    final m = dt.month.toString().padLeft(2, '0');
    return '$d/$m/${dt.year}';
  }

  Future<void> _onLogoutAllConfirmed(BuildContext context) async {
    final cubit = context.read<LoginActivityCubit>();
    Navigator.of(context).pop();
    final ok = await cubit.logoutCurrent();
    if (!context.mounted) return;
    if (ok) {
      await PreferencesManager.remove(PreferencesKeys.accessToken);
      token = null;
      NavigationService.navigateToAndRemoveAll(AppRoutes.loginView);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(cubit.state.errorMessage ?? 'Logout failed'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Login activity"),
      body: BlocConsumer<LoginActivityCubit, LoginActivityState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
              ),
            );
            context.read<LoginActivityCubit>().clearErrorAndLogoutFlags();
          }
        },
        builder: (context, state) {
          if (state.isLoading &&
              (state.sessions == null || state.sessions!.isEmpty)) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.errorMessage != null &&
              (state.sessions == null || state.sessions!.isEmpty)) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      state.errorMessage ?? 'Failed to load sessions',
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed:
                          () =>
                              context
                                  .read<LoginActivityCubit>()
                                  .fetchSessions(),
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          }

          final sessions = state.sessions ?? [];
          print('sessions: $sessions');

          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(
                horizontal: 24.0,
                vertical: 10,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  18.verticalSpace,
                  Text(
                    'Login activity',
                    style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                  ),
                  18.verticalSpace,
                  Text(
                    "You've logged on this device within the last 30 days. You might see multiple logins.",
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.4),
                  ),
                  30.verticalSpace,
                  ...sessions.map(
                    (session) => Padding(
                      padding: EdgeInsets.only(bottom: 16.h),
                      child: _buildDeviceCard(context, session),
                    ),
                  ),

                  16.verticalSpace,
                  Center(
                    child: TextButton(
                      onPressed:
                          () =>
                              showLogoutDialog2(context, _onLogoutAllConfirmed),
                      child: Text(
                        'Log out of all devices',
                        style: AppTextStyleSU.semiBold16(
                          AppColors.subTextColor2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildDeviceCard(BuildContext context, Session session) {
    final deviceName =
        session.deviceName?.isNotEmpty == true
            ? session.deviceName!
            : (session.deviceType ?? 'Unknown device');
    final lastLogin = _formatLastLogin(session);
    final location =
        session.location?.isNotEmpty == true ? session.location! : '—';

    return CustomPaint(
      painter: DashedBorderPainter(
        color: AppColors.backButtonBorderColor,
        strokeWidth: 1.0,
        dashPattern: const [6, 4],
        radius: const Radius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(16),
        width: double.infinity,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 48.sp,
              height: 48.sp,
              decoration: const BoxDecoration(
                color: AppColors.selectedBGColor,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: SvgPicture.asset(
                  ImagePath.settingsPhoneIcon,
                  height: 26.h,
                  width: 26.w,
                ),
              ),
            ),
            SizedBox(width: 16.w),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          deviceName,
                          style: AppTextStyleSU.regular16(
                            AppColors.primaryColor,
                          ).copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (session.isCurrent == true) ...[
                        SizedBox(width: 8.w),
                        Text(
                          '(This device)',
                          style: AppTextStyleSU.regular14(
                            AppColors.subTextColor2,
                          ),
                        ),
                      ],
                    ],
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    lastLogin,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.4),
                  ),
                  SizedBox(height: 8.h),
                  Text(
                    location,
                    style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                  ),
                ],
              ),
            ),
            TextButton(
              onPressed:
                  () => showLogoutDialog(
                    context,
                    session,
                    session.deviceName ?? 'Unknown device',
                  ),
              style: TextButton.styleFrom(
                padding: EdgeInsets.zero,
                minimumSize: const Size(50, 30),
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                alignment: Alignment.topRight,
              ),
              child: Text(
                'Logout',
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                ).copyWith(fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Future<void> _onSessionLogout(BuildContext context, Session session) async {
  final cubit = context.read<LoginActivityCubit>();
  if (session.isCurrent == true) {
    final ok = await cubit.logoutCurrent();
    if (!context.mounted) return;
    if (ok) {
      await PreferencesManager.remove(PreferencesKeys.accessToken);
      token = null;
      NavigationService.navigateToAndRemoveAll(AppRoutes.loginView);
    }
  } else {
    if (session.id == null) return;
    await cubit.logoutSession(session.id!);
  }
}

class DashedBorderPainter extends CustomPainter {
  final Color color;
  final double strokeWidth;
  final List<double> dashPattern;
  final Radius radius;

  DashedBorderPainter({
    required this.color,
    this.strokeWidth = 1.0,
    required this.dashPattern,
    this.radius = Radius.zero,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint =
        Paint()
          ..color = color
          ..strokeWidth = strokeWidth
          ..style = PaintingStyle.stroke;
    final rrect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, size.width, size.height),
      radius,
    );
    final path = Path()..addRRect(rrect);
    canvas.drawPath(_toDashedPath(path), paint);
  }

  Path _toDashedPath(Path originalPath) {
    final dashedPath = Path();
    final metrics = originalPath.computeMetrics();
    for (final metric in metrics) {
      double distance = 0.0;
      int index = 0;
      bool draw = true;
      while (distance < metric.length) {
        final len = dashPattern[index % dashPattern.length];
        if (draw) {
          dashedPath.addPath(
            metric.extractPath(distance, distance + len),
            Offset.zero,
          );
        }
        distance += len;
        draw = !draw;
        index++;
      }
    }
    return dashedPath;
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

void showLogoutDialog(
  BuildContext context,
  Session session,
  String deviceName,
) {
  showDialog(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 24.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Logout from $deviceName?',
                textAlign: TextAlign.center,
                style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
              ),
              // const SizedBox(height: 16),
              // Text(
              //   'You will be logged out from this device too. You can still access your information by logging in.',
              //   textAlign: TextAlign.center,
              //   style: AppTextStyleSU.regular16(
              //     AppColors.primaryColor,
              //   ).copyWith(height: 1.5),
              // ),
              32.verticalSpace,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTextStyleSU.medium16(AppColors.primaryColor),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => _onSessionLogout(context, session),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                      ),
                      child: Text(
                        'Logout',
                        style: AppTextStyleSU.medium16(AppColors.primaryColor),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}

void showLogoutDialog2(
  BuildContext context,
  Future<void> Function(BuildContext) onLogoutConfirmed,
) {
  showDialog(
    context: context,
    builder: (dialogContext) {
      return Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24.0),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'Logout from all devices?',
                textAlign: TextAlign.center,
                style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
              ),
              const SizedBox(height: 16),
              Text(
                'You will be logged out from this device too. You can still access your information by logging in.',
                textAlign: TextAlign.center,
                style: AppTextStyleSU.regular16(
                  AppColors.primaryColor,
                ).copyWith(height: 1.5),
              ),
              const SizedBox(height: 32),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: TextButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                      ),
                      child: Text(
                        'Cancel',
                        style: AppTextStyleSU.medium16(AppColors.primaryColor),
                      ),
                    ),
                  ),
                  Expanded(
                    child: TextButton(
                      onPressed: () => onLogoutConfirmed(context),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.primaryColor,
                      ),
                      child: Text(
                        'Logout',
                        style: AppTextStyleSU.medium16(AppColors.primaryColor),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    },
  );
}
