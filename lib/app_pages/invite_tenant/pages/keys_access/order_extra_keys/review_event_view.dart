import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_cubit.dart';
import 'package:revun/app_pages/event_scheduling/cubit/event_scheduling_state.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/keys_access_view.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/event_scheduled_dialog.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/order_keys_models.dart';
import 'package:revun/app_pages/invite_tenant/pages/keys_access/order_extra_keys/payment_view.dart';
import 'package:revun/app_pages/schedule_tour/schedule_tour_view.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class ReviewEventView extends StatelessWidget {
  const ReviewEventView({super.key, required this.data});

  final OrderExtraKeysData data;

  static const Color _blue = AppColors.newPrimaryColor;
  static const Color _primary = AppColors.primaryColor;

  static const List<String> _weekdaysFull = [
    'Monday',
    'Tuesday',
    'Wednesday',
    'Thursday',
    'Friday',
    'Saturday',
    'Sunday',
  ];
  static const List<String> _months = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  String _dateLabelFromState(EventSchedulingState state) {
    final d = state.selectedDateTime ?? data.scheduledDate;
    if (d == null) return '';
    return "${_weekdaysFull[(d.weekday - 1) % 7]}, ${_months[d.month - 1]} ${d.day}, ${d.year}";
  }

  String _timeLabelFromState(EventSchedulingState state) {
    final t = state.selectedTimeSlot;
    if (t != null) return "${DateFormat('h:mm a').format(t)} (Local Time)";
    if (data.scheduledTime != null) {
      return "${data.scheduledTime} (Local Time)";
    }
    return '';
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<EventSchedulingCubit, EventSchedulingState>(
      builder: (context, state) {
        return Scaffold(
          backgroundColor: Colors.white,
          appBar: CommonAppbar(
            titleWidget: Text(
              AppLocalizations.of(context).orderKeysScheduleTitle,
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
                      RichText(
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
                              ).orderKeysReviewConfirmYour,
                              style: TextStyle(color: _primary),
                            ),
                            TextSpan(
                              text: AppLocalizations.of(context).orderKeysEvent,
                              style: TextStyle(color: _blue),
                            ),
                          ],
                        ),
                      ),
                      16.verticalSpace,
                      _iconRow(
                        '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M9.00038 11.25C6.62282 11.25 4.50847 12.398 3.16237 14.1795C2.87265 14.5629 2.7278 14.7546 2.73253 15.0137C2.7362 15.2139 2.8619 15.4664 3.0194 15.59C3.22327 15.75 3.50578 15.75 4.0708 15.75H13.93C14.495 15.75 14.7775 15.75 14.9814 15.59C15.1389 15.4664 15.2646 15.2139 15.2682 15.0137C15.273 14.7546 15.1281 14.5629 14.8384 14.1795C13.4923 12.398 11.3779 11.25 9.00038 11.25Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M9.00038 9C10.8643 9 12.3754 7.48896 12.3754 5.625C12.3754 3.76104 10.8643 2.25 9.00038 2.25C7.13642 2.25 5.62538 3.76104 5.62538 5.625C5.62538 7.48896 7.13642 9 9.00038 9Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                        AppLocalizations.of(context).orderKeysInPersonWorkOrder,
                      ),
                      6.verticalSpace,
                      _iconRow(
                        '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M15.75 6.6H2.25M15.75 6.6V12.9C15.75 14.1601 15.75 14.7902 15.5048 15.2715C15.289 15.6948 14.9448 16.039 14.5215 16.2548C14.0402 16.5 13.4101 16.5 12.15 16.5H5.85C4.58988 16.5 3.95982 16.5 3.47852 16.2548C3.05516 16.039 2.71095 15.6948 2.49524 15.2715C2.25 14.7902 2.25 14.1601 2.25 12.9V6.6M15.75 6.6C15.75 5.33988 15.75 4.70982 15.5048 4.22852C15.289 3.80516 14.9448 3.46095 14.5215 3.24524C14.0402 3 13.4101 3 12.15 3H5.85C4.58988 3 3.95982 3 3.47852 3.24524C3.05516 3.46095 2.71095 3.80516 2.49524 4.22852C2.25 4.70982 2.25 5.33988 2.25 6.6M12 1.5V3M6 1.5V3" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M5.25 9.33301C5.37681 9.33301 5.46969 9.37268 5.5498 9.45215C5.62859 9.53039 5.66788 9.62191 5.66699 9.74805C5.66599 9.87731 5.62535 9.97117 5.54688 10.0508C5.47105 10.1277 5.3807 10.1675 5.25195 10.167H5.25C5.12168 10.167 5.03 10.1269 4.95215 10.0488C4.87362 9.97002 4.83331 9.87728 4.83301 9.74902C4.83275 9.62215 4.87243 9.53066 4.95117 9.45215C5.03067 9.37292 5.12309 9.33301 5.25 9.33301Z" stroke="#001D3D" stroke-width="0.666667"/>
<path d="M9 9.33301C9.12681 9.33301 9.21969 9.37268 9.2998 9.45215C9.37859 9.53039 9.41788 9.62191 9.41699 9.74805C9.41599 9.87731 9.37535 9.97117 9.29688 10.0508C9.22105 10.1277 9.1307 10.1675 9.00195 10.167H9C8.87168 10.167 8.78 10.1269 8.70215 10.0488C8.62362 9.97002 8.58331 9.87728 8.58301 9.74902C8.58275 9.62215 8.62243 9.53066 8.70117 9.45215C8.78067 9.37292 8.87309 9.33301 9 9.33301Z" stroke="#001D3D" stroke-width="0.666667"/>
<path d="M12.75 9.33301C12.8768 9.33301 12.9697 9.37268 13.0498 9.45215C13.1286 9.53039 13.1679 9.62191 13.167 9.74805C13.166 9.87731 13.1254 9.97117 13.0469 10.0508C12.971 10.1277 12.8807 10.1675 12.752 10.167H12.75C12.6217 10.167 12.53 10.1269 12.4521 10.0488C12.3736 9.97002 12.3333 9.87728 12.333 9.74902C12.3327 9.62215 12.3724 9.53066 12.4512 9.45215C12.5307 9.37292 12.6231 9.33301 12.75 9.33301Z" stroke="#001D3D" stroke-width="0.666667"/>
</svg>
''',
                        _dateLabelFromState(state),
                      ),
                      6.verticalSpace,
                      _iconRow(
                        '''<svg width="18" height="18" viewBox="0 0 18 18" fill="none" xmlns="http://www.w3.org/2000/svg">
<g clip-path="url(#clip0_32307_77126)">
<path d="M9 4.5V9L12 10.5M16.5 9C16.5 13.1421 13.1421 16.5 9 16.5C4.85786 16.5 1.5 13.1421 1.5 9C1.5 4.85786 4.85786 1.5 9 1.5C13.1421 1.5 16.5 4.85786 16.5 9Z" stroke="#001D3D" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</g>
<defs>
<clipPath id="clip0_32307_77126">
<rect width="18" height="18" fill="white"/>
</clipPath>
</defs>
</svg>
''',
                        _timeLabelFromState(state),
                      ),
                      20.verticalSpace,
                      _keysImage(),
                      20.verticalSpace,
                      Text(
                        AppLocalizations.of(context).orderKeysLocationDetails,
                        style: AppTextStyleSU.semiBold18(_primary),
                      ),
                      10.verticalSpace,
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SvgPicture.string(
                            '''<svg width="16" height="20" viewBox="0 0 16 20" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M8 5.5C5.51562 5.5 3.5 7.41844 3.5 9.78125C3.5 12.5 6.5 16.8084 7.60156 18.2966C7.64729 18.3594 7.70722 18.4105 7.77646 18.4457C7.84571 18.481 7.9223 18.4994 8 18.4994C8.0777 18.4994 8.15429 18.481 8.22354 18.4457C8.29278 18.4105 8.35271 18.3594 8.39844 18.2966C9.5 16.8091 12.5 12.5022 12.5 9.78125C12.5 7.41844 10.4844 5.5 8 5.5Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M8 11.5C8.82843 11.5 9.5 10.8284 9.5 10C9.5 9.17157 8.82843 8.5 8 8.5C7.17157 8.5 6.5 9.17157 6.5 10C6.5 10.8284 7.17157 11.5 8 11.5Z" stroke="#001D3D" stroke-width="1.25" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                          ),
                          8.horizontalSpace,
                          Expanded(
                            child: Text(
                              AppLocalizations.of(
                                context,
                              ).orderKeysSampleAddress,
                              style: AppTextStyleSU.regular16(
                                _primary,
                              ).copyWith(height: 22 / 16),
                            ),
                          ),
                        ],
                      ),
                      20.verticalSpace,
                      Text(
                        AppLocalizations.of(context).orderKeysMeetingWith,
                        style: AppTextStyleSU.semiBold18(_primary),
                      ),
                      10.verticalSpace,
                      Row(
                        children: [
                          Stack(
                            children: [
                              CircleAvatar(
                                radius: 24.r,
                                backgroundColor: AppColors.backButtonBGColor,
                                child: Image.asset(ImagePath.person7),
                              ),
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: SvgPicture.string(
                                  '''<svg width="16" height="16" viewBox="0 0 16 16" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M7.3367 0.877779C7.71444 0.540254 8.28542 0.540253 8.66316 0.877779L10.0724 2.13703C10.2406 2.28725 10.4547 2.37595 10.6798 2.3886L12.5667 2.49469C13.0725 2.52313 13.4762 2.92687 13.5047 3.43264L13.6108 5.31958C13.6234 5.54468 13.7121 5.75881 13.8623 5.92693L15.1216 7.33621C15.4591 7.71395 15.4591 8.28493 15.1216 8.66267L13.8623 10.072C13.7121 10.2401 13.6234 10.4542 13.6108 10.6793L13.5047 12.5662C13.4762 13.072 13.0725 13.4758 12.5667 13.5042L10.6798 13.6103C10.4547 13.6229 10.2406 13.7116 10.0724 13.8619L8.66316 15.1211C8.28542 15.4586 7.71444 15.4586 7.3367 15.1211L5.92742 13.8619C5.7593 13.7116 5.54517 13.6229 5.32007 13.6103L3.43313 13.5042C2.92736 13.4758 2.52362 13.072 2.49518 12.5662L2.38909 10.6793C2.37644 10.4542 2.28774 10.2401 2.13752 10.072L0.878267 8.66267C0.540742 8.28493 0.540742 7.71395 0.878267 7.33621L2.13752 5.92693C2.28774 5.75881 2.37644 5.54468 2.38909 5.31958L2.49518 3.43264C2.52362 2.92687 2.92736 2.52313 3.43313 2.49469L5.32006 2.3886C5.54516 2.37595 5.7593 2.28725 5.92742 2.13703L7.3367 0.877779Z" fill="#0086FF"/>
<path d="M11.3858 5.49274C11.2491 5.34423 11.0688 5.26172 10.8775 5.26172C10.6863 5.26172 10.5059 5.34423 10.3693 5.49274L7.01937 9.16703L5.98652 8.03394C5.8499 7.88543 5.66956 7.80292 5.47829 7.80292C5.28703 7.80292 5.10669 7.88543 4.97007 8.03394C4.69683 8.33096 4.69683 8.815 4.97007 9.11203L6.51114 10.8062C6.64776 10.9547 6.8281 11.0372 7.01937 11.0372C7.21064 11.0372 7.39098 10.9547 7.5276 10.8062L11.3858 6.57632C11.659 6.2793 11.659 5.79526 11.3858 5.49274Z" fill="white"/>
</svg>
''',
                                ),
                              ),
                            ],
                          ),
                          12.horizontalSpace,
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Morgan J",
                                style: AppTextStyleSU.semiBold16(
                                  AppColors.primaryText,
                                ),
                              ),
                              4.verticalSpace,
                              Text(
                                AppLocalizations.of(context).orderKeysPlumber,
                                style: AppTextStyleSU.regular14(
                                  AppColors.subTextColor,
                                ),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Image.asset(
                            "assets/images/bridge_point.png",
                            width: 48,
                            height: 48,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              _bottom(context, state),
            ],
          ),
        );
      },
    );
  }

  /// Creates the ORDER_EXTRA_KEYS work order (status SUBMITTED). Returns the new
  /// work order id, or null in placeholder mode / on failure.
  Future<String?> _submitWorkOrder(EventSchedulingState state) async {
    final stayId = data.tenantStayId;
    if (stayId == null || stayId.isEmpty) return null;

    final scheduled =
        state.selectedTimeSlot ?? state.selectedDateTime ?? data.scheduledDate;
    final requestedKeys = data.requestedKeys;

    final response = await MyStaysService.createKeyWorkOrder(
      tenantStayId: stayId,
      type: 'ORDER_EXTRA_KEYS',
      requestedKeys: requestedKeys.isEmpty ? null : requestedKeys,
      keyLocation: data.keyLocationValue,
      needsLockbox: data.addLockboxToOrder,
      scheduledDate: scheduled?.toUtc().toIso8601String(),
      scheduledTime: data.scheduledTime,
      scopeOfWork: 'Order extra keys',
    );

    final responseData = response?['data'];
    if (responseData is Map<String, dynamic>) {
      return responseData['id']?.toString();
    }
    return response?['id']?.toString();
  }

  Widget _iconRow(String icon, String text) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(top: 2.h),
          child: SvgPicture.string(icon),
        ),
        8.horizontalSpace,
        Expanded(
          child: Text(
            text,
            style: AppTextStyleSU.regular16(_primary).copyWith(height: 22 / 16),
          ),
        ),
      ],
    );
  }

  Widget _keysImage() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12.r),
      child: Stack(
        children: [
          Image.asset(
            "assets/images/number_of_keys.png",
            width: double.infinity,
            height: 248.h,
            fit: BoxFit.cover,
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ClipRRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 7.1, sigmaY: 7.1),
                child: Container(
                  height: 44.h,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 12.h,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primaryColor.withValues(alpha: 0.3),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Number of Keys",
                          style: AppTextStyleSU.semiBold18(Colors.white),
                        ),
                      ),
                      Text(
                        data.totalKeys.toString().padLeft(2, '0'),
                        style: AppTextStyleSU.semiBold24(Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottom(BuildContext context, EventSchedulingState state) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
      child: SafeArea(
        top: false,
        child: GestureDetector(
          onTap: () async {
            // Create the work order (status SUBMITTED) before payment.
            final workOrderId = await _submitWorkOrder(state);
            if (!context.mounted) return;
            await Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => PaymentView(data: data)),
            );
            if (!context.mounted) return;
            await showDialog(
              context: context,
              barrierColor: AppColors.primaryColor.withValues(alpha: 0.2),
              builder: (_) => EventScheduledDialog(data: data),
            );
            if (!context.mounted) return;
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder:
                    (_) => TaskDetailsView(
                      taskId:
                          workOrderId ?? "d8961913-0fdc-44e0-b412-b631a3b87749",
                      taskType: TaskType.keysOrder,
                    ),
              ),
              (route) => route.settings.name == KeysAccessView.name,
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
              AppLocalizations.of(context).orderKeysConfirmEvent,
              style: AppTextStyleSU.semiBold18(Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}
