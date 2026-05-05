# Maintenance Detail Views Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build 7 screens for viewing maintenance request details (submitted/authorized/declined flows) with scheduling, property assessment, payment, and success states.

**Architecture:** A single `MaintenanceRequestStatusScreen` adapts its UI based on `MaintenanceTimelineStatus` (submitted/authorized/declined). The authorized flow chains through Start Date → Property Assess → Schedule Review → Success. The submitted flow offers Decline/Approve & Pay. The declined flow shows a Work Order Update card and allows self-scheduling via payment.

**Tech Stack:** Flutter, flutter_screenutil, flutter_svg, existing AppColors/AppTextStyleSU/CommonAppbar/ImagePath patterns

---

## File Structure

| File | Responsibility |
|------|---------------|
| `lib/app_pages/my_stays/maintenance/maintenance_request_status_screen.dart` | Main detail view adapting for submitted/authorized/declined |
| `lib/app_pages/my_stays/maintenance/maintenance_start_date_screen.dart` | Date picker for earliest start date |
| `lib/app_pages/my_stays/maintenance/maintenance_property_assess_screen.dart` | "Will you be present?" + key location |
| `lib/app_pages/my_stays/maintenance/maintenance_schedule_review_screen.dart` | Review & Confirm event |
| `lib/app_pages/my_stays/maintenance/maintenance_schedule_success_sheet.dart` | "Woohoo!!!" bottom sheet |
| `lib/app_pages/my_stays/maintenance/maintenance_payment_screen.dart` | Price breakdown + payment methods |
| `lib/app_pages/my_stays/maintenance/maintenance_payment_success_screen.dart` | Payment complete confirmation |
| `lib/models/maintenance_request_model.dart` | Already exists — no changes needed |

## Shared Patterns

All screens follow these conventions:
- `CommonAppbar(title: "...")` for app bar
- `flutter_screenutil` for all dimensions (`.w`, `.h`, `.sp`, `.r`)
- `AppColors` for colors, `AppTextStyleSU` for text styles
- `AppColors.primaryText` = #001D3D, `AppColors.subTextColor` = #6A7282
- `AppColors.fieldBorderColor` = #F3F4F6 for borders
- `AppColors.disableButtonColor` = #E5E7EB, `AppColors.disableButtonTextColor` = #9AA2B0
- Blue CTA: `Color(0xFF176FEB)`, white text, borderRadius 16.r, height 50.h
- Disabled CTA: `AppColors.disableButtonColor` bg, `AppColors.disableButtonTextColor` text
- Navigation: `Navigator.push` with `MaterialPageRoute`

## Color Reference

| Token | Hex | Usage |
|-------|-----|-------|
| Blue | #176FEB | CTA buttons, active timeline, links |
| Error/Red | #E7000B | Declined timeline, high priority pill |
| Green | #5EA500 | "Work Approved" banner bg |
| Icon BG | #F6F7F8 | Inactive timeline circles |
| Border | #F3F4F6 | Card borders, dividers |
| Primary Text | #001D3D | Headings, dark text |
| Sub Text | #6A7282 | Body text, descriptions |
| Active Border | #99A1AF | Inactive timeline labels |

---

### Task 1: MaintenanceRequestStatusScreen — Submitted View

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_request_status_screen.dart`

This is the biggest screen. It adapts based on `MaintenanceTimelineStatus`. Start with submitted view.

- [ ] **Step 1: Create screen scaffold with timeline**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/models/maintenance_request_model.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class MaintenanceRequestStatusScreen extends StatelessWidget {
  final MaintenanceRequest request;

  const MaintenanceRequestStatusScreen({super.key, required this.request});

  MaintenanceTimelineStatus get _status =>
      request.timelineStatus ?? MaintenanceTimelineStatus.submitted;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: 'Maintenance Request'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  12.verticalSpace,
                  _buildTimeline(),
                  32.verticalSpace,
                  if (_status == MaintenanceTimelineStatus.authorized)
                    _buildStatusBanner(
                      icon: Icons.check_circle_outline,
                      iconBgColor: const Color(0xFF5EA500).withValues(alpha: 0.1),
                      iconColor: const Color(0xFF5EA500),
                      text: 'Work Approved For Repair',
                    ),
                  if (_status == MaintenanceTimelineStatus.declined)
                    _buildStatusBanner(
                      icon: Icons.cancel_outlined,
                      iconBgColor: const Color(0xFFE7000B).withValues(alpha: 0.1),
                      iconColor: const Color(0xFFE7000B),
                      text: 'Work Declined For Repair',
                    ),
                  if (_status != MaintenanceTimelineStatus.submitted) 24.verticalSpace,
                  _buildCategoryAndPriority(),
                  24.verticalSpace,
                  Divider(height: 1, color: AppColors.fieldBorderColor),
                  24.verticalSpace,
                  if (_status == MaintenanceTimelineStatus.declined) ...[
                    _buildWorkOrderUpdateCard(),
                    24.verticalSpace,
                  ],
                  _buildScopeOfWork(),
                  24.verticalSpace,
                  if (_status == MaintenanceTimelineStatus.submitted ||
                      _status == MaintenanceTimelineStatus.declined)
                    _buildEstimatedTimeAndCost(),
                  24.verticalSpace,
                  _buildReportedIssueCard(),
                  32.verticalSpace,
                ],
              ),
            ),
          ),
          _buildBottomCTA(context),
        ],
      ),
    );
  }
```

- [ ] **Step 2: Build timeline widget (reuse logic from current_stay_screen)**

Use the same timeline logic from `maintenance_current_stay_screen.dart` — `displaySteps`, active color based on declined/normal, 3 step states (current/past/future).

```dart
  Widget _buildTimeline() {
    final steps = MaintenanceTimelineStatus.displaySteps(_status);
    final currentIndex = _status.stepIndex;
    final isDeclined = _status == MaintenanceTimelineStatus.declined;
    final activeColor = isDeclined ? const Color(0xFFE7000B) : const Color(0xFF176FEB);

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 12.h),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Positioned(
            left: 46.w,
            right: 46.w,
            child: Row(
              children: List.generate(3, (i) {
                return Expanded(
                  child: Container(
                    height: 4.h,
                    color: i < currentIndex ? activeColor : const Color(0xFFF6F7F8),
                  ),
                );
              }),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: steps.map((step) {
              final isCurrent = step.stepIndex == currentIndex;
              final isPast = step.stepIndex < currentIndex;
              Color bgColor, textColor;
              if (isCurrent) {
                bgColor = activeColor;
                textColor = activeColor;
              } else if (isPast) {
                bgColor = const Color(0xFFF6F7F8);
                textColor = AppColors.primaryText;
              } else {
                bgColor = const Color(0xFFF6F7F8);
                textColor = AppColors.activeBorderColor;
              }
              final iconColor = isCurrent ? Colors.white : AppColors.activeBorderColor;
              return SizedBox(
                width: 67.w,
                child: Column(
                  children: [
                    Container(
                      width: 36.w, height: 36.h,
                      decoration: BoxDecoration(color: bgColor, shape: BoxShape.circle),
                      child: Center(child: _getTimelineIcon(step, iconColor)),
                    ),
                    4.verticalSpace,
                    Text(step.label, style: AppTextStyleSU.regular12(textColor), textAlign: TextAlign.center),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _getTimelineIcon(MaintenanceTimelineStatus step, Color color) {
    final size = 20.w;
    switch (step) {
      case MaintenanceTimelineStatus.submitted:
        return Icon(Icons.info_outline, size: size, color: color);
      case MaintenanceTimelineStatus.authorized:
        return Icon(Icons.thumb_up_outlined, size: size, color: color);
      case MaintenanceTimelineStatus.declined:
        return Icon(Icons.thumb_down_outlined, size: size, color: color);
      case MaintenanceTimelineStatus.inProgress:
        return SvgPicture.asset(ImagePath.maintenanceToolIcon, width: size, height: size,
            colorFilter: ColorFilter.mode(color, BlendMode.srcIn));
      case MaintenanceTimelineStatus.completed:
        return Icon(Icons.check_circle_outline, size: size, color: color);
    }
  }
```

- [ ] **Step 3: Build status banner, category/priority, scope of work**

```dart
  Widget _buildStatusBanner({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String text,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: 24.h),
      child: Row(
        children: [
          Container(
            width: 40.w, height: 40.h,
            decoration: BoxDecoration(color: iconBgColor, borderRadius: BorderRadius.circular(20.r)),
            child: Icon(icon, size: 24.w, color: iconColor),
          ),
          12.horizontalSpace,
          Text(text, style: AppTextStyleSU.semiBold18(const Color(0xFF101828))),
        ],
      ),
    );
  }

  Widget _buildCategoryAndPriority() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(request.title ?? '', style: AppTextStyleSU.semiBold20(AppColors.subTextColor2)),
        if (request.priority != null) _buildPriorityPill(request.priority!),
      ],
    );
  }

  Widget _buildPriorityPill(MaintenancePriority priority) {
    Color pillColor;
    Color bgColor;
    IconData iconData;
    switch (priority) {
      case MaintenancePriority.high:
        pillColor = const Color(0xFFE7000B);
        bgColor = const Color(0xFFE7000B).withValues(alpha: 0.08);
        iconData = Icons.error_outline;
      case MaintenancePriority.medium:
        pillColor = const Color(0xFFF59E0B);
        bgColor = const Color(0xFFF59E0B).withValues(alpha: 0.08);
        iconData = Icons.warning_amber_outlined;
      case MaintenancePriority.low:
        pillColor = const Color(0xFF22C55E);
        bgColor = const Color(0xFF22C55E).withValues(alpha: 0.08);
        iconData = Icons.info_outline;
    }
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6.h),
      decoration: BoxDecoration(color: bgColor, borderRadius: BorderRadius.circular(100.r)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(iconData, size: 16.w, color: pillColor),
          4.horizontalSpace,
          Text(priority.label, style: AppTextStyleSU.semiBold14(pillColor)),
        ],
      ),
    );
  }

  Widget _buildScopeOfWork() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Scope of Work', style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
        16.verticalSpace,
        Text('Description', style: AppTextStyleSU.regular18(AppColors.primaryText)),
        4.verticalSpace,
        Text(
          request.description ?? 'The toilet in the bathroom is severely clogged and overflowing, creating a messy situation that requires immediate attention. This issue need to be addressed promptly to maintain a safe and comfortable living environment.',
          style: AppTextStyleSU.regular16(AppColors.subTextColor, textHeight: 20 / 16),
        ),
      ],
    );
  }
```

- [ ] **Step 4: Build estimated time/cost cards and work order update card**

```dart
  Widget _buildEstimatedTimeAndCost() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(child: _buildInfoCard(
              icon: Icons.access_time,
              label: 'Estimated time',
              value: '1.5 - 2',
              subValue: 'hours',
            )),
            12.horizontalSpace,
            Expanded(child: _buildInfoCard(
              icon: Icons.attach_money,
              label: 'Cost',
              value: '\$150.00',
              subValue: '+ HST',
            )),
          ],
        ),
        8.verticalSpace,
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 8.h),
          child: Row(
            children: [
              Icon(Icons.trending_up, size: 16.w, color: AppColors.subTextColor),
              8.horizontalSpace,
              Expanded(
                child: Text('Price based on similar jobs in your area',
                  style: AppTextStyleSU.regular14(AppColors.subTextColor)),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
    required String subValue,
  }) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.fieldBorderColor),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.w, color: AppColors.subTextColor),
          8.horizontalSpace,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: AppTextStyleSU.regular14(AppColors.subTextColor)),
              8.verticalSpace,
              Text(value, style: AppTextStyleSU.regular18(AppColors.primaryText)),
              Text(subValue, style: AppTextStyleSU.regular14(AppColors.subTextColor2)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWorkOrderUpdateCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        color: const Color(0xFFFFF5F5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Work Order Update', style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
          12.verticalSpace,
          Text(
            'The property owner has reviewed your maintenance request and has chosen not to approve the repair at this time.\n\nIf you would still like the issue to be fixed, you may schedule a technician privately through the app at your own expense.\n\nOnce booked, the technician can visit the property and complete the work, and all service charges will be billed directly to you.',
            style: AppTextStyleSU.regular14(AppColors.subTextColor, textHeight: 20 / 14),
          ),
          16.verticalSpace,
          SizedBox(
            width: double.infinity,
            height: 42.h,
            child: OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AppColors.primaryText, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
              ),
              child: Text('Raise A Dispute Ticket', style: AppTextStyleSU.semiBold14(AppColors.primaryText)),
            ),
          ),
        ],
      ),
    );
  }
```

- [ ] **Step 5: Build reported issue card and bottom CTAs**

```dart
  Widget _buildReportedIssueCard() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Reported Issue', style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
              Icon(Icons.keyboard_arrow_down, size: 20.w, color: AppColors.primaryText),
            ],
          ),
          16.verticalSpace,
          Row(
            children: [
              CircleAvatar(radius: 32.r, backgroundImage: const AssetImage('assets/images/maintenance2.png')),
              16.horizontalSpace,
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('John D', style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
                        4.verticalSpace,
                        Text('Tenant', style: AppTextStyleSU.regular14(AppColors.subTextColor)),
                      ],
                    ),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Created', style: AppTextStyleSU.regular14(AppColors.subTextColor)),
                        4.verticalSpace,
                        Row(
                          children: [
                            SvgPicture.asset(ImagePath.clockIcon, width: 16.w, height: 16.h,
                                colorFilter: const ColorFilter.mode(AppColors.subTextColor, BlendMode.srcIn)),
                            4.horizontalSpace,
                            Text(request.timeAgo ?? '1 hr. ago', style: AppTextStyleSU.regular14(AppColors.subTextColor)),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCTA(BuildContext context) {
    return Container(
      color: Colors.white,
      padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
      child: _status == MaintenanceTimelineStatus.submitted
          ? Row(
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text('Decline', style: AppTextStyleSU.semiBold18(const Color(0xFF176FEB))),
                ),
                12.horizontalSpace,
                Expanded(
                  child: SizedBox(
                    height: 50.h,
                    child: ElevatedButton(
                      onPressed: () => Navigator.push(context,
                          MaterialPageRoute(builder: (_) => const MaintenancePaymentScreen())),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF176FEB),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                        elevation: 0,
                      ),
                      child: Text('Approve & Pay', style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor)),
                    ),
                  ),
                ),
              ],
            )
          : _status == MaintenanceTimelineStatus.authorized
              ? SizedBox(
                  width: double.infinity, height: 50.h,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MaintenanceStartDateScreen())),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF176FEB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                      elevation: 0,
                    ),
                    child: Text('Schedule Service', style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor)),
                  ),
                )
              : SizedBox(
                  width: double.infinity, height: 50.h,
                  child: ElevatedButton(
                    onPressed: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => const MaintenanceStartDateScreen())),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF176FEB),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                      elevation: 0,
                    ),
                    child: Text('Schedule & Pay', style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor)),
                  ),
                ),
    );
  }
}
```

- [ ] **Step 6: Add forward imports for screens not yet created**

Add placeholder imports that will resolve when subsequent tasks create the files:
```dart
import 'maintenance_start_date_screen.dart';
import 'maintenance_payment_screen.dart';
```

- [ ] **Step 7: Wire card tap from maintenance_current_stay_screen.dart**

In `maintenance_current_stay_screen.dart`, wrap `_buildRequestCard` in a `GestureDetector` that navigates to `MaintenanceRequestStatusScreen(request: request)`.

- [ ] **Step 8: Run flutter analyze, fix issues**

Run: `flutter analyze lib/app_pages/my_stays/maintenance/maintenance_request_status_screen.dart`

---

### Task 2: MaintenanceStartDateScreen

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_start_date_screen.dart`

- [ ] **Step 1: Create screen with date picker**

Screen layout: CommonAppbar "Start Date" → "Earliest Start Date" title (with "Date" in blue) → hero image → description → date input field with calendar icon → bottom Next button (disabled until date selected).

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

import 'maintenance_property_assess_screen.dart';

class MaintenanceStartDateScreen extends StatefulWidget {
  const MaintenanceStartDateScreen({super.key});

  @override
  State<MaintenanceStartDateScreen> createState() => _MaintenanceStartDateScreenState();
}

class _MaintenanceStartDateScreenState extends State<MaintenanceStartDateScreen> {
  final ValueNotifier<DateTime?> _selectedDate = ValueNotifier<DateTime?>(null);

  @override
  void dispose() {
    _selectedDate.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) _selectedDate.value = picked;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: 'Start Date'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
                    child: RichText(
                      text: TextSpan(
                        style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                        children: [
                          const TextSpan(text: 'Earliest Start '),
                          TextSpan(text: 'Date', style: AppTextStyleSU.semiBold24(const Color(0xFF176FEB))),
                        ],
                      ),
                    ),
                  ),
                  24.verticalSpace,
                  ClipRRect(
                    child: Image.asset('assets/images/maintenance2.png',
                        width: double.infinity, height: 264.h, fit: BoxFit.cover),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Select a start date for your work order, So that we can deliver the best service as soon as possible.',
                          style: AppTextStyleSU.regular16(AppColors.subTextColor, textHeight: 22 / 16),
                        ),
                        32.verticalSpace,
                        Text('Earliest Start Date', style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
                        16.verticalSpace,
                        ValueListenableBuilder<DateTime?>(
                          valueListenable: _selectedDate,
                          builder: (context, date, _) {
                            return GestureDetector(
                              onTap: _pickDate,
                              child: Container(
                                height: 50.h,
                                padding: EdgeInsets.symmetric(horizontal: 12.w),
                                decoration: BoxDecoration(
                                  border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
                                  borderRadius: BorderRadius.circular(8.r),
                                ),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        date != null
                                            ? DateFormat('EEEE, MMMM d, yyyy').format(date)
                                            : 'Select date',
                                        style: date != null
                                            ? AppTextStyleSU.regular18(AppColors.primaryText)
                                            : AppTextStyleSU.regular18(AppColors.activeBorderColor),
                                      ),
                                    ),
                                    Icon(Icons.calendar_month_outlined, size: 24.w, color: AppColors.primaryText),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildBottomCTA(),
        ],
      ),
    );
  }

  Widget _buildBottomCTA() {
    return ValueListenableBuilder<DateTime?>(
      valueListenable: _selectedDate,
      builder: (context, date, _) {
        final enabled = date != null;
        return Container(
          color: Colors.white,
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
          child: SizedBox(
            width: double.infinity, height: 50.h,
            child: ElevatedButton(
              onPressed: enabled
                  ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MaintenancePropertyAssessScreen()))
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: enabled ? const Color(0xFF176FEB) : AppColors.disableButtonColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                elevation: 0,
              ),
              child: Text('Next', style: AppTextStyleSU.semiBold18(
                  enabled ? AppColors.textWhiteColor : AppColors.disableButtonTextColor)),
            ),
          ),
        );
      },
    );
  }
}
```

- [ ] **Step 2: Run flutter analyze, fix issues**

---

### Task 3: MaintenancePropertyAssessScreen

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_property_assess_screen.dart`

- [ ] **Step 1: Create screen with presence dropdown + conditional key location**

"Will you be present at the property?" — dropdown (Select/Yes/No). If "No", show Property Key Location section with key location dropdown (Lockbox/Door Code/Front desk) + conditional code input field.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

import 'maintenance_schedule_review_screen.dart';

class MaintenancePropertyAssessScreen extends StatefulWidget {
  const MaintenancePropertyAssessScreen({super.key});

  @override
  State<MaintenancePropertyAssessScreen> createState() => _MaintenancePropertyAssessScreenState();
}

class _MaintenancePropertyAssessScreenState extends State<MaintenancePropertyAssessScreen> {
  final ValueNotifier<String?> _presence = ValueNotifier<String?>(null);
  final ValueNotifier<String?> _keyLocation = ValueNotifier<String?>(null);
  final TextEditingController _codeController = TextEditingController();

  @override
  void dispose() {
    _presence.dispose();
    _keyLocation.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: 'Property Assess'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  12.verticalSpace,
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      children: [
                        const TextSpan(text: 'Will you be present at the '),
                        TextSpan(text: 'property', style: AppTextStyleSU.semiBold24(const Color(0xFF176FEB))),
                        const TextSpan(text: '?'),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  _buildDropdown(
                    notifier: _presence,
                    hint: 'Select',
                    items: ['Yes', 'No'],
                  ),
                  ValueListenableBuilder<String?>(
                    valueListenable: _presence,
                    builder: (context, val, _) {
                      if (val != 'No') return const SizedBox.shrink();
                      return Padding(
                        padding: EdgeInsets.only(top: 24.h),
                        child: _buildKeyLocationSection(),
                      );
                    },
                  ),
                ],
              ),
            ),
          ),
          _buildBottomCTA(),
        ],
      ),
    );
  }

  Widget _buildDropdown({
    required ValueNotifier<String?> notifier,
    required String hint,
    required List<String> items,
  }) {
    return ValueListenableBuilder<String?>(
      valueListenable: notifier,
      builder: (context, value, _) {
        return Container(
          height: 50.h,
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
            borderRadius: BorderRadius.circular(8.r),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: value,
              hint: Text(hint, style: AppTextStyleSU.regular18(AppColors.disableButtonTextColor)),
              isExpanded: true,
              icon: Icon(Icons.keyboard_arrow_down, size: 20.w, color: AppColors.primaryText),
              items: items.map((e) => DropdownMenuItem(value: e,
                  child: Text(e, style: AppTextStyleSU.regular18(AppColors.primaryText)))).toList(),
              onChanged: (v) => notifier.value = v,
            ),
          ),
        );
      },
    );
  }

  Widget _buildKeyLocationSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Property Key Location', style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
        16.verticalSpace,
        Row(
          children: [
            Icon(Icons.vpn_key_outlined, size: 32.w, color: AppColors.primaryText),
            12.horizontalSpace,
            Text('Key location', style: AppTextStyleSU.regular16(AppColors.primaryText)),
            const Spacer(),
            SizedBox(
              width: 180.w,
              child: _buildDropdown(
                notifier: _keyLocation,
                hint: 'Select',
                items: ['Lockbox', 'Door Code', 'Front desk'],
              ),
            ),
          ],
        ),
        16.verticalSpace,
        ValueListenableBuilder<String?>(
          valueListenable: _keyLocation,
          builder: (context, loc, _) {
            if (loc == null || loc == 'Front desk') return const SizedBox.shrink();
            final label = loc == 'Lockbox' ? 'Lockbox code' : 'Door code';
            return Row(
              children: [
                Icon(Icons.shield_outlined, size: 32.w, color: AppColors.primaryText),
                12.horizontalSpace,
                Text(label, style: AppTextStyleSU.regular16(AppColors.primaryText)),
                const Spacer(),
                SizedBox(
                  width: 180.w,
                  child: Container(
                    height: 50.h,
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    child: TextField(
                      controller: _codeController,
                      style: AppTextStyleSU.regular16(AppColors.primaryText),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        hintText: '1234',
                        hintStyle: AppTextStyleSU.regular16(AppColors.activeBorderColor),
                      ),
                      keyboardType: TextInputType.number,
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildBottomCTA() {
    return ValueListenableBuilder<String?>(
      valueListenable: _presence,
      builder: (context, val, _) {
        final enabled = val != null;
        return Container(
          color: Colors.white,
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
          child: SizedBox(
            width: double.infinity, height: 50.h,
            child: ElevatedButton(
              onPressed: enabled
                  ? () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MaintenanceScheduleReviewScreen()))
                  : null,
              style: ElevatedButton.styleFrom(
                backgroundColor: enabled ? const Color(0xFF176FEB) : AppColors.disableButtonColor,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                elevation: 0,
              ),
              child: Text('Next', style: AppTextStyleSU.semiBold18(
                  enabled ? AppColors.textWhiteColor : AppColors.disableButtonTextColor)),
            ),
          ),
        );
      },
    );
  }
}
```

- [ ] **Step 2: Run flutter analyze, fix issues**

---

### Task 4: MaintenanceScheduleReviewScreen

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_schedule_review_screen.dart`

- [ ] **Step 1: Create review & confirm screen**

Shows: CommonAppbar "Schedule" → "Review & Confirm Your Event" title → work order details (person icon + title, calendar icon + date, clock icon + time) → property image → location details → meeting with (plumber avatar + name) → "Confirm Event" CTA.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

import 'maintenance_schedule_success_sheet.dart';

class MaintenanceScheduleReviewScreen extends StatelessWidget {
  const MaintenanceScheduleReviewScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: 'Schedule'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                      children: [
                        const TextSpan(text: 'Review & Confirm Your '),
                        TextSpan(text: 'Event', style: AppTextStyleSU.semiBold24(const Color(0xFF176FEB))),
                      ],
                    ),
                  ),
                  24.verticalSpace,
                  _buildDetailRow(Icons.person_outline, 'Plumbing work order'),
                  8.verticalSpace,
                  _buildDetailRow(Icons.calendar_month_outlined, 'Thursday, May 14, 2025'),
                  8.verticalSpace,
                  _buildIconDetailRow(ImagePath.clockIcon, '10:30 AM (Local time)'),
                  24.verticalSpace,
                  ClipRRect(
                    borderRadius: BorderRadius.circular(16.r),
                    child: Image.asset('assets/images/maintenance2.png',
                        width: double.infinity, height: 248.h, fit: BoxFit.cover),
                  ),
                  24.verticalSpace,
                  Text('Location Details:', style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
                  12.verticalSpace,
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SvgPicture.asset(ImagePath.ionLocationOutline, width: 16.w, height: 20.h,
                          colorFilter: const ColorFilter.mode(AppColors.primaryText, BlendMode.srcIn)),
                      8.horizontalSpace,
                      Expanded(
                        child: Text('1241-123 Main Street,\nNiagara Falls, Ontario, Canada',
                            style: AppTextStyleSU.regular18(AppColors.primaryText, textHeight: 24 / 18)),
                      ),
                    ],
                  ),
                  24.verticalSpace,
                  Text('Meeting With:', style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
                  12.verticalSpace,
                  Row(
                    children: [
                      CircleAvatar(radius: 24.r, backgroundImage: const AssetImage('assets/images/maintenance2.png')),
                      12.horizontalSpace,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Morgan J', style: AppTextStyleSU.semiBold16(AppColors.primaryText)),
                          4.verticalSpace,
                          Text('Plumber', style: AppTextStyleSU.regular14(AppColors.subTextColor)),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
            child: SizedBox(
              width: double.infinity, height: 50.h,
              child: ElevatedButton(
                onPressed: () => showMaintenanceScheduleSuccessSheet(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF176FEB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                  elevation: 0,
                ),
                child: Text('Confirm Event', style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String text) {
    return Row(
      children: [
        Icon(icon, size: 18.w, color: AppColors.primaryText),
        8.horizontalSpace,
        Text(text, style: AppTextStyleSU.regular18(AppColors.primaryText)),
      ],
    );
  }

  Widget _buildIconDetailRow(String svgPath, String text) {
    return Row(
      children: [
        SvgPicture.asset(svgPath, width: 18.w, height: 18.h,
            colorFilter: const ColorFilter.mode(AppColors.primaryText, BlendMode.srcIn)),
        8.horizontalSpace,
        Text(text, style: AppTextStyleSU.regular18(AppColors.primaryText)),
      ],
    );
  }
}
```

- [ ] **Step 2: Run flutter analyze, fix issues**

---

### Task 5: MaintenanceScheduleSuccessSheet

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_schedule_success_sheet.dart`

- [ ] **Step 1: Create success bottom sheet**

"Woohoo!!!" title → "Work Order Scheduled Successfully" → plumber image → confirmation text with bold date → "Done" text button that pops to maintenance list.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

void showMaintenanceScheduleSuccessSheet(BuildContext context) {
  showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    isDismissible: false,
    builder: (_) => const _MaintenanceScheduleSuccessSheet(),
  );
}

class _MaintenanceScheduleSuccessSheet extends StatelessWidget {
  const _MaintenanceScheduleSuccessSheet();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20.w),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Woohoo!!!', style: AppTextStyleSU.semiBold24(AppColors.primaryText), textAlign: TextAlign.center),
          22.verticalSpace,
          Text('Work Order Scheduled Successfully',
              style: AppTextStyleSU.semiBold18(AppColors.primaryText), textAlign: TextAlign.center),
          22.verticalSpace,
          ClipRRect(
            borderRadius: BorderRadius.circular(16.r),
            child: Image.asset('assets/images/maintenance2.png', width: 120.w, height: 100.h, fit: BoxFit.cover),
          ),
          22.verticalSpace,
          Text('Confirm your service within 24 hours of your scheduled appointment.',
              style: AppTextStyleSU.semiBold16(AppColors.primaryText), textAlign: TextAlign.center),
          22.verticalSpace,
          RichText(
            textAlign: TextAlign.center,
            text: TextSpan(
              style: AppTextStyleSU.regular16(AppColors.primaryText, textHeight: 20 / 16),
              children: [
                const TextSpan(text: 'Starting '),
                TextSpan(text: 'Tuesday, May 13, 2025', style: AppTextStyleSU.semiBold16(AppColors.primaryText)),
                const TextSpan(text: ', you\'ll receive a push notification and a text reminder—based on your app settings—to make sure you\'re all set!'),
              ],
            ),
          ),
          22.verticalSpace,
          TextButton(
            onPressed: () {
              Navigator.of(context).pop();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            child: Text('Done', style: AppTextStyleSU.semiBold16(const Color(0xFF176FEB))),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Run flutter analyze, fix issues**

---

### Task 6: MaintenancePaymentScreen

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_payment_screen.dart`

- [ ] **Step 1: Create payment screen with price breakdown + payment methods**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

import 'maintenance_payment_success_screen.dart';

class MaintenancePaymentScreen extends StatefulWidget {
  const MaintenancePaymentScreen({super.key});

  @override
  State<MaintenancePaymentScreen> createState() => _MaintenancePaymentScreenState();
}

class _MaintenancePaymentScreenState extends State<MaintenancePaymentScreen> {
  final ValueNotifier<int> _selectedMethod = ValueNotifier<int>(0);

  @override
  void dispose() {
    _selectedMethod.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: 'Payment'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  24.verticalSpace,
                  _buildPriceBreakdown(),
                  32.verticalSpace,
                  Text('Payment Methods', style: AppTextStyleSU.semiBold20(AppColors.primaryText)),
                  16.verticalSpace,
                  _buildPaymentMethods(),
                ],
              ),
            ),
          ),
          Container(
            color: Colors.white,
            padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
            child: SizedBox(
              width: double.infinity, height: 50.h,
              child: ElevatedButton(
                onPressed: () => Navigator.pushReplacement(context,
                    MaterialPageRoute(builder: (_) => const MaintenancePaymentSuccessScreen())),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF176FEB),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16.r)),
                  elevation: 0,
                ),
                child: Text('Complete Payment', style: AppTextStyleSU.semiBold18(AppColors.textWhiteColor)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPriceBreakdown() {
    return Container(
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Price Breakdown', style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
          24.verticalSpace,
          _priceRow('Service Call', '\$150.00'),
          16.verticalSpace,
          _priceRow('Tax (13% HST)', '\$19.50'),
          16.verticalSpace,
          Divider(color: AppColors.fieldBorderColor),
          8.verticalSpace,
          _priceRow('Total', '\$169.50', isBold: true),
        ],
      ),
    );
  }

  Widget _priceRow(String label, String amount, {bool isBold = false}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: isBold
            ? AppTextStyleSU.semiBold18(AppColors.primaryText)
            : AppTextStyleSU.regular16(AppColors.primaryText)),
        Text(amount, style: isBold
            ? AppTextStyleSU.semiBold20(AppColors.primaryText)
            : AppTextStyleSU.regular16(AppColors.primaryText)),
      ],
    );
  }

  Widget _buildPaymentMethods() {
    return ValueListenableBuilder<int>(
      valueListenable: _selectedMethod,
      builder: (context, selected, _) {
        return Column(
          children: [
            _buildPaymentOption(
              index: 0,
              selected: selected == 0,
              child: Row(
                children: [
                  Icon(Icons.apple, size: 24.w),
                  4.horizontalSpace,
                  Text('Pay', style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
                  const Spacer(),
                  Text('Recommended', style: AppTextStyleSU.regular14(AppColors.subTextColor)),
                ],
              ),
            ),
            12.verticalSpace,
            _buildPaymentOption(
              index: 1,
              selected: selected == 1,
              child: Row(
                children: [
                  Text('stripe', style: AppTextStyleSU.semiBold18(AppColors.primaryText)),
                  const Spacer(),
                  ...['visa', 'mastercard', 'amex', 'unionpay'].map((name) => Padding(
                    padding: EdgeInsets.only(left: 4.w),
                    child: Image.asset('assets/images/payment/$name.png', width: 32.w, height: 20.h,
                        errorBuilder: (_, __, ___) => SizedBox(width: 32.w)),
                  )),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildPaymentOption({required int index, required bool selected, required Widget child}) {
    return GestureDetector(
      onTap: () => _selectedMethod.value = index,
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(12.r),
          border: selected ? Border.all(color: const Color(0xFF176FEB), width: 1.5) : null,
        ),
        child: Row(
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_off,
                size: 24.w, color: selected ? const Color(0xFF176FEB) : AppColors.activeBorderColor),
            12.horizontalSpace,
            Expanded(child: child),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run flutter analyze, fix issues**

---

### Task 7: MaintenancePaymentSuccessScreen

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_payment_success_screen.dart`

- [ ] **Step 1: Create payment success screen**

Centered green check circle + "The payment is complete" + "No further action is required from you." Auto-pops after 3 seconds.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MaintenancePaymentSuccessScreen extends StatefulWidget {
  const MaintenancePaymentSuccessScreen({super.key});

  @override
  State<MaintenancePaymentSuccessScreen> createState() => _MaintenancePaymentSuccessScreenState();
}

class _MaintenancePaymentSuccessScreenState extends State<MaintenancePaymentSuccessScreen> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) Navigator.of(context).popUntil((route) => route.isFirst);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Center(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 32.w),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 64.w, height: 64.h,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFF5EA500), width: 2.5),
                ),
                child: Icon(Icons.check, size: 36.w, color: const Color(0xFF5EA500)),
              ),
              24.verticalSpace,
              Text('The payment is complete',
                  style: AppTextStyleSU.semiBold20(const Color(0xFF5EA500)), textAlign: TextAlign.center),
              12.verticalSpace,
              Text('No further action is required from you.',
                  style: AppTextStyleSU.regular16(const Color(0xFF5EA500)), textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run flutter analyze, fix issues**

---

### Task 8: Wire Navigation from Card Tap + Final Integration

**Files:**
- Modify: `lib/app_pages/my_stays/maintenance/maintenance_current_stay_screen.dart`

- [ ] **Step 1: Add GestureDetector to request card**

Wrap `_buildRequestCard` return value in `GestureDetector` that navigates to `MaintenanceRequestStatusScreen(request: request)`.

- [ ] **Step 2: Add import**

```dart
import 'maintenance_request_status_screen.dart';
```

- [ ] **Step 3: Run flutter analyze on all new files**

```bash
flutter analyze lib/app_pages/my_stays/maintenance/
```

- [ ] **Step 4: Commit all new files**

```bash
git add lib/app_pages/my_stays/maintenance/ lib/models/maintenance_request_model.dart
git commit -m "feat: add maintenance detail views for submitted/authorized/declined flows"
```
