# Give Notice Flow Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Implement the full "Give Notice" flow for tenants (N9 Standard Notice and N11 Mutual Agreement), triggered from the CurrentStayView 3-dot menu.

**Architecture:** Linear wizard flow with shared screens between N9/N11 paths. Each screen is a standalone StatefulWidget navigated via Navigator.push, passing data forward via constructor args. No cubit/state management — UI-only with dummy data. Reuses existing signature page pattern.

**Tech Stack:** Flutter, flutter_screenutil, flutter_svg, syncfusion_flutter_pdfviewer, CommonAppbar, AppCommonButton, CommonDropdown

---

## File Structure

All new files under `lib/app_pages/my_stays/give_notice/`:

| File | Responsibility |
|------|---------------|
| `move_outnote_screen.dart` | MODIFY — update colors, images, wire "Next" to flow |
| `choose_notice_type_view.dart` | CREATE — N9/N11 radio selection |
| `notice_date_view.dart` | CREATE — date picker (N9: dropdown last-day-of-month; N11: free date picker) |
| `move_out_reason_view.dart` | CREATE — reason dropdown + optional "Other" text |
| `notice_terms_view.dart` | CREATE — PDF preview (collapsed/expanded) for N9 or N11 form |
| `forward_mail_view.dart` | CREATE — new address input + Google Maps placeholder + Skip |
| `notice_submitted_dialog.dart` | CREATE — confirmation card + Done |

Existing file reused: `lib/app_pages/invite_tenant/pages/offer_sign_agreement_page.dart` (signature)

N9 PDF: `assets/legal/form_400.pdf` (reuse as N9 placeholder)
N11 PDF: `assets/legal/form_of_lease.pdf` (reuse as N11 placeholder)

---

### Task 1: Update MoveOutNoteScreen — wire navigation to flow

**Files:**
- Modify: `lib/app_pages/my_stays/give_notice/move_outnote_screen.dart`

- [ ] **Step 1: Update imports and add navigation**

Replace the "Next" button's snackbar with navigation to `ChooseNoticeTypeView`:

```dart
import 'package:rypm_app/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
```

In the `bottomNavigationBar`, change `onPressed`:
```dart
onPressed: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (context) => const ChooseNoticeTypeView(),
    ),
  );
},
```

Note: This will have a compile error until Task 2 creates `ChooseNoticeTypeView`. That's OK — commit both tasks together.

- [ ] **Step 2: Verify no analyze errors after Task 2 is done**

Run: `flutter analyze lib/app_pages/my_stays/give_notice/`

---

### Task 2: Create ChooseNoticeTypeView — N9/N11 radio selection

**Files:**
- Create: `lib/app_pages/my_stays/give_notice/choose_notice_type_view.dart`

- [ ] **Step 1: Create the file**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/notice_date_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

enum NoticeType { n9, n11 }

class ChooseNoticeTypeView extends StatefulWidget {
  const ChooseNoticeTypeView({super.key});

  @override
  State<ChooseNoticeTypeView> createState() => _ChooseNoticeTypeViewState();
}

class _ChooseNoticeTypeViewState extends State<ChooseNoticeTypeView> {
  NoticeType? _selectedType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Give Notice"),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButton(
            text: "Continue",
            isDisabled: _selectedType == null,
            onPressed: () {
              if (_selectedType != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        NoticeDateView(noticeType: _selectedType!),
                  ),
                );
              }
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Choose Notice ",
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  TextSpan(
                    text: "Type",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
            12.verticalSpace,
            Text(
              "Choose how you want to end your lease. In most cases, you must give at least 60 days' notice before moving out.",
              style: AppTextStyleSU.regular16(AppColors.subTextColor).copyWith(
                height: 22 / 16,
                letterSpacing: -0.16,
              ),
            ),
            32.verticalSpace,
            _buildOptionCard(
              type: NoticeType.n9,
              title: "Standard Notice (Form N9)",
              description:
                  "Use this if you want to move out with the normal legal notice. You must usually give at least 60 days' notice. Your move-out date will be automatically set to the earliest date allowed by law.",
            ),
            16.verticalSpace,
            _buildOptionCard(
              type: NoticeType.n11,
              title: "Mutual Agreement (Form N11)",
              description:
                  "Use this if you want to ask for a different move-out date, including an earlier date. This is only valid if your landlord agrees and signs the form too.",
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOptionCard({
    required NoticeType type,
    required String title,
    required String description,
  }) {
    final isSelected = _selectedType == type;
    return GestureDetector(
      onTap: () => setState(() => _selectedType = type),
      child: Container(
        padding: EdgeInsets.all(16.w),
        decoration: BoxDecoration(
          color: isSelected
              ? AppColors.newPrimaryColor.withValues(alpha: 0.04)
              : Colors.white,
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(
            color: isSelected
                ? AppColors.newPrimaryColor
                : AppColors.fieldBorderColor,
            width: isSelected ? 2 : 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 20.w,
              height: 20.h,
              margin: EdgeInsets.only(top: 2),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: isSelected
                      ? AppColors.newPrimaryColor
                      : AppColors.subTextColor,
                  width: isSelected ? 6 : 1.5,
                ),
                color: Colors.white,
              ),
            ),
            12.horizontalSpace,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: isSelected
                        ? AppTextStyleSU.semiBold16(AppColors.primaryText)
                        : AppTextStyleSU.regular16(AppColors.primaryText),
                  ),
                  8.verticalSpace,
                  Text(
                    description,
                    style: AppTextStyleSU.regular14(
                      AppColors.subTextColor,
                    ).copyWith(height: 20 / 14),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run analyze**

Run: `flutter analyze lib/app_pages/my_stays/give_notice/choose_notice_type_view.dart`
Expected: No errors (may have warning about NoticeDateView not existing yet — OK)

- [ ] **Step 3: Commit Tasks 1 & 2 together**

```bash
git add lib/app_pages/my_stays/give_notice/move_outnote_screen.dart lib/app_pages/my_stays/give_notice/choose_notice_type_view.dart
git commit -m "feat: add Choose Notice Type screen and wire MoveOutNote navigation"
```

---

### Task 3: Create NoticeDateView — date selection for N9 and N11

**Files:**
- Create: `lib/app_pages/my_stays/give_notice/notice_date_view.dart`

- [ ] **Step 1: Create the file**

This screen handles both N9 (dropdown of last-day-of-month for next 3 months) and N11 (free date picker). Shows a banner image, date field, and legal termination date info card.

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/move_out_reason_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class NoticeDateView extends StatefulWidget {
  final NoticeType noticeType;

  const NoticeDateView({super.key, required this.noticeType});

  @override
  State<NoticeDateView> createState() => _NoticeDateViewState();
}

class _NoticeDateViewState extends State<NoticeDateView> {
  DateTime? _selectedDate;

  List<DateTime> get _n9Dates {
    final now = DateTime.now();
    return List.generate(3, (i) {
      final month = DateTime(now.year, now.month + i + 2, 1);
      return DateTime(month.year, month.month, 0); // last day of prev month
    });
  }

  String _formatDate(DateTime date) => DateFormat('EEE, MMM dd, yyyy').format(date);
  String _formatDateLong(DateTime date) => DateFormat('EEE, MMMM dd, yyyy').format(date);

  bool get _isN9 => widget.noticeType == NoticeType.n9;

  Future<void> _pickN11Date() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 60)),
      firstDate: DateTime.now().add(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  void _showN9DatePicker() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Last day of the month for next 3 months",
                  style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                ),
                16.verticalSpace,
                ...List.generate(_n9Dates.length, (index) {
                  final date = _n9Dates[index];
                  return InkWell(
                    onTap: () {
                      setState(() => _selectedDate = date);
                      Navigator.pop(context);
                    },
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: Text(
                        _formatDate(date),
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final formLabel = _isN9 ? "Standard Notice" : "Mutual Agreement";
    final formCode = _isN9 ? "(Form N9)" : "(Form N11)";

    return Scaffold(
      appBar: CommonAppbar(title: "Give Notice"),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButton(
            text: "Continue",
            isDisabled: _selectedDate == null,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => MoveOutReasonView(
                    noticeType: widget.noticeType,
                    terminationDate: _selectedDate!,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "$formLabel ",
                      style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                    ),
                    TextSpan(
                      text: formCode,
                      style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                    ),
                  ],
                ),
              ),
            ),
            24.verticalSpace,
            Image.asset(
              ImagePath.tenantPlacement,
              height: 280.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            24.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Your termination date",
                    style: AppTextStyleSU.regular16(AppColors.subTextColor).copyWith(
                      letterSpacing: 0.32,
                    ),
                  ),
                  4.verticalSpace,
                  GestureDetector(
                    onTap: _isN9 ? _showN9DatePicker : _pickN11Date,
                    child: Container(
                      height: 50.h,
                      padding: EdgeInsets.symmetric(horizontal: 16.w),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8.r),
                        border: Border.all(
                          color: AppColors.fieldBorderColor,
                          width: 1.5,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              _selectedDate != null
                                  ? _formatDate(_selectedDate!)
                                  : "Select date",
                              style: _selectedDate != null
                                  ? AppTextStyleSU.regular18(AppColors.primaryText)
                                  : AppTextStyleSU.regular18(AppColors.subTextColor),
                            ),
                          ),
                          Icon(
                            Icons.keyboard_arrow_down,
                            color: AppColors.primaryText,
                            size: 20,
                          ),
                        ],
                      ),
                    ),
                  ),
                  24.verticalSpace,
                  if (_selectedDate != null) _buildLegalDateCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLegalDateCard() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: AppColors.errorTextColor.withValues(alpha: 0.04),
        borderRadius: BorderRadius.circular(16.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 40.w,
            height: 40.h,
            child: Center(
              child: SvgPicture.string(
                '''<svg width="24" height="24" viewBox="0 0 24 24" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M18 2V4M6 2V4M2.5 12.2432C2.5 7.88594 2.5 5.70728 3.75212 4.35364C5.00424 3 7.01949 3 11.05 3H12.95C16.9805 3 18.9958 3 20.2479 4.35364C21.5 5.70728 21.5 7.88594 21.5 12.2432V12.7568C21.5 17.1141 21.5 19.2927 20.2479 20.6464C18.9958 22 16.9805 22 12.95 22H11.05C7.01949 22 5.00424 22 3.75212 20.6464C2.5 19.2927 2.5 17.1141 2.5 12.7568V12.2432Z" stroke="#EB1C26" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M3 8H21" stroke="#EB1C26" stroke-width="1.5" stroke-linecap="round" stroke-linejoin="round"/>
</svg>''',
                width: 24.w,
                height: 24.h,
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 6.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Legal Termination Date:",
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                  8.verticalSpace,
                  Text(
                    _isN9
                        ? "Based on the minimum required notice, your earliest legal termination date is"
                        : "Based on the extended notice, your legal earliest termination date is",
                    style: AppTextStyleSU.regular16(AppColors.subTextColor).copyWith(height: 20 / 16),
                  ),
                  8.verticalSpace,
                  Text(
                    _formatDateLong(_selectedDate!),
                    style: AppTextStyleSU.regular18(AppColors.errorTextColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Run analyze**

Run: `flutter analyze lib/app_pages/my_stays/give_notice/notice_date_view.dart`

- [ ] **Step 3: Commit**

```bash
git add lib/app_pages/my_stays/give_notice/notice_date_view.dart
git commit -m "feat: add NoticeDateView with N9 dropdown and N11 date picker"
```

---

### Task 4: Create MoveOutReasonView — reason dropdown + "Other" text field

**Files:**
- Create: `lib/app_pages/my_stays/give_notice/move_out_reason_view.dart`

- [ ] **Step 1: Create the file**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/notice_terms_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MoveOutReasonView extends StatefulWidget {
  final NoticeType noticeType;
  final DateTime terminationDate;

  const MoveOutReasonView({
    super.key,
    required this.noticeType,
    required this.terminationDate,
  });

  @override
  State<MoveOutReasonView> createState() => _MoveOutReasonViewState();
}

class _MoveOutReasonViewState extends State<MoveOutReasonView> {
  static const _reasons = [
    "Job relocation",
    "Buying a home",
    "Rent too high",
    "Personal reasons",
    "Other",
  ];

  String? _selectedReason;
  final _otherController = TextEditingController();

  bool get _canContinue {
    if (_selectedReason == null) return false;
    if (_selectedReason == "Other" && _otherController.text.trim().isEmpty) {
      return false;
    }
    return true;
  }

  @override
  void dispose() {
    _otherController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Give Notice"),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButton(
            text: "Next",
            isDisabled: !_canContinue,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => NoticeTermsView(
                    noticeType: widget.noticeType,
                    terminationDate: widget.terminationDate,
                  ),
                ),
              );
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Reason For ",
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  TextSpan(
                    text: "Moving-Out",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
            32.verticalSpace,
            Text(
              "Help us improve tenant experience",
              style: AppTextStyleSU.regular16(AppColors.subTextColor).copyWith(
                letterSpacing: 0.32,
              ),
            ),
            4.verticalSpace,
            _buildDropdown(),
            if (_selectedReason == "Other") ...[
              24.verticalSpace,
              Text(
                "Write your reason to move out",
                style: AppTextStyleSU.regular16(AppColors.subTextColor).copyWith(
                  letterSpacing: 0.32,
                ),
              ),
              4.verticalSpace,
              TextField(
                controller: _otherController,
                onChanged: (_) => setState(() {}),
                maxLines: 3,
                decoration: InputDecoration(
                  hintText: "Write here",
                  hintStyle: AppTextStyleSU.regular16(AppColors.subTextColor),
                  contentPadding: EdgeInsets.all(16.w),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.fieldBorderColor,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.fieldBorderColor,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.newPrimaryColor,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown() {
    return GestureDetector(
      onTap: _showReasonPicker,
      child: Container(
        height: 50.h,
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                _selectedReason ?? "Select",
                style: _selectedReason != null
                    ? AppTextStyleSU.regular18(AppColors.primaryText)
                    : AppTextStyleSU.regular18(AppColors.subTextColor),
              ),
            ),
            Icon(
              Icons.keyboard_arrow_down,
              color: AppColors.primaryText,
              size: 20,
            ),
          ],
        ),
      ),
    );
  }

  void _showReasonPicker() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: _reasons.map((reason) {
                return InkWell(
                  onTap: () {
                    setState(() => _selectedReason = reason);
                    Navigator.pop(context);
                  },
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    child: SizedBox(
                      width: double.infinity,
                      child: Text(
                        reason,
                        style: AppTextStyleSU.regular18(AppColors.primaryText),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        );
      },
    );
  }
}
```

- [ ] **Step 2: Run analyze**

Run: `flutter analyze lib/app_pages/my_stays/give_notice/move_out_reason_view.dart`

- [ ] **Step 3: Commit**

```bash
git add lib/app_pages/my_stays/give_notice/move_out_reason_view.dart
git commit -m "feat: add MoveOutReasonView with dropdown and Other text field"
```

---

### Task 5: Create NoticeTermsView — PDF preview with collapsed/expanded + sign button

**Files:**
- Create: `lib/app_pages/my_stays/give_notice/notice_terms_view.dart`

- [ ] **Step 1: Create the file**

```dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/invite_tenant/pages/offer_sign_agreement_page.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/forward_mail_view.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:syncfusion_flutter_pdfviewer/pdfviewer.dart';

class NoticeTermsView extends StatefulWidget {
  final NoticeType noticeType;
  final DateTime terminationDate;

  const NoticeTermsView({
    super.key,
    required this.noticeType,
    required this.terminationDate,
  });

  @override
  State<NoticeTermsView> createState() => _NoticeTermsViewState();
}

class _NoticeTermsViewState extends State<NoticeTermsView> {
  final GlobalKey<SfPdfViewerState> _pdfViewerKey = GlobalKey();
  Uint8List? _pdfBytes;
  bool _isLoading = true;
  bool _isExpanded = false;

  bool get _isN9 => widget.noticeType == NoticeType.n9;

  String get _pdfPath =>
      _isN9 ? "assets/legal/form_400.pdf" : "assets/legal/form_of_lease.pdf";

  @override
  void initState() {
    super.initState();
    _loadPdf();
  }

  Future<void> _loadPdf() async {
    final bytes = await rootBundle.load(_pdfPath);
    setState(() {
      _pdfBytes = bytes.buffer.asUint8List();
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final formLabel = _isN9 ? "N9" : "N11";

    return Scaffold(
      appBar: CommonAppbar(title: "Give Notice"),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: AppCommonButton(
            text: "Click to Sign",
            backgroundColor: AppColors.newPrimaryColor,
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const OfferSignAgreementPage(),
                ),
              );
              if (mounted) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => ForwardMailView(
                      noticeType: widget.noticeType,
                      terminationDate: widget.terminationDate,
                    ),
                  ),
                );
              }
            },
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Terms & Conditions for ",
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  TextSpan(
                    text: "$formLabel Notice",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
            20.verticalSpace,
            Container(
              height: _isExpanded ? 800.h : 500.h,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16.r),
                border: Border.all(
                  color: AppColors.fieldBorderColor,
                  width: 1.5,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Stack(
                children: [
                  if (_isLoading || _pdfBytes == null)
                    Center(
                      child: CircularProgressIndicator(
                        color: AppColors.newPrimaryColor,
                      ),
                    )
                  else
                    SfPdfViewer.memory(
                      _pdfBytes!,
                      key: _pdfViewerKey,
                      canShowPageLoadingIndicator: true,
                    ),
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: GestureDetector(
                      onTap: () => setState(() => _isExpanded = !_isExpanded),
                      child: Container(
                        height: 48.h,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.only(
                            bottomLeft: Radius.circular(16.r),
                            bottomRight: Radius.circular(16.r),
                          ),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          _isExpanded ? "Show Less" : "Show more",
                          style: AppTextStyleSU.regular16(AppColors.primaryText),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run analyze**

Run: `flutter analyze lib/app_pages/my_stays/give_notice/notice_terms_view.dart`

- [ ] **Step 3: Commit**

```bash
git add lib/app_pages/my_stays/give_notice/notice_terms_view.dart
git commit -m "feat: add NoticeTermsView with PDF preview and sign navigation"
```

---

### Task 6: Create ForwardMailView — new address + map placeholder + Skip

**Files:**
- Create: `lib/app_pages/my_stays/give_notice/forward_mail_view.dart`

- [ ] **Step 1: Create the file**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/notice_submitted_dialog.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class ForwardMailView extends StatefulWidget {
  final NoticeType noticeType;
  final DateTime terminationDate;

  const ForwardMailView({
    super.key,
    required this.noticeType,
    required this.terminationDate,
  });

  @override
  State<ForwardMailView> createState() => _ForwardMailViewState();
}

class _ForwardMailViewState extends State<ForwardMailView> {
  final _addressController = TextEditingController();
  final _unitController = TextEditingController();

  bool get _hasAddress => _addressController.text.trim().isNotEmpty;

  @override
  void dispose() {
    _addressController.dispose();
    _unitController.dispose();
    super.dispose();
  }

  void _submitNotice() {
    NoticeSubmittedDialog.show(
      context,
      noticeType: widget.noticeType,
      terminationDate: widget.terminationDate,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "New Residence"),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 0),
          child: Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: _hasAddress ? null : _submitNotice,
                  child: Text(
                    "Skip",
                    style: AppTextStyleSU.semiBold18(
                      _hasAddress
                          ? AppColors.subTextColor
                          : AppColors.newPrimaryColor,
                    ),
                  ),
                ),
              ),
              16.horizontalSpace,
              Expanded(
                flex: 2,
                child: AppCommonButton(
                  text: "Continue",
                  isDisabled: !_hasAddress,
                  onPressed: _submitNotice,
                ),
              ),
            ],
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            RichText(
              text: TextSpan(
                children: [
                  TextSpan(
                    text: "Forward Your ",
                    style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  ),
                  TextSpan(
                    text: "Mail",
                    style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            Text(
              "New location",
              style: AppTextStyleSU.regular16(AppColors.subTextColor).copyWith(
                letterSpacing: 0.32,
              ),
            ),
            4.verticalSpace,
            TextField(
              controller: _addressController,
              onChanged: (_) => setState(() {}),
              style: AppTextStyleSU.regular18(AppColors.primaryText),
              decoration: InputDecoration(
                hintText: "Search address",
                hintStyle: AppTextStyleSU.regular16(AppColors.subTextColor),
                prefixIcon: Icon(Icons.location_on_outlined, color: AppColors.subTextColor),
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 16.w,
                  vertical: 14.h,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.fieldBorderColor,
                    width: 1.5,
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.fieldBorderColor,
                    width: 1.5,
                  ),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: BorderSide(
                    color: AppColors.newPrimaryColor,
                    width: 1.5,
                  ),
                ),
              ),
            ),
            if (_hasAddress) ...[
              16.verticalSpace,
              Text(
                "Apt/Unit number",
                style: AppTextStyleSU.regular16(AppColors.subTextColor).copyWith(
                  letterSpacing: 0.32,
                ),
              ),
              4.verticalSpace,
              TextField(
                controller: _unitController,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
                decoration: InputDecoration(
                  hintText: "Unit number",
                  hintStyle: AppTextStyleSU.regular16(AppColors.subTextColor),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 14.h,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.fieldBorderColor,
                      width: 1.5,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.fieldBorderColor,
                      width: 1.5,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8.r),
                    borderSide: BorderSide(
                      color: AppColors.newPrimaryColor,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ],
            24.verticalSpace,
            // Map placeholder
            Container(
              height: 300.h,
              decoration: BoxDecoration(
                color: const Color(0xFFF3F4F6),
                borderRadius: BorderRadius.circular(16.r),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.map_outlined,
                      size: 48,
                      color: AppColors.subTextColor,
                    ),
                    8.verticalSpace,
                    Text(
                      "Map will be integrated here",
                      style: AppTextStyleSU.regular14(AppColors.subTextColor),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
```

- [ ] **Step 2: Run analyze**

Run: `flutter analyze lib/app_pages/my_stays/give_notice/forward_mail_view.dart`

- [ ] **Step 3: Commit**

```bash
git add lib/app_pages/my_stays/give_notice/forward_mail_view.dart
git commit -m "feat: add ForwardMailView with address input and map placeholder"
```

---

### Task 7: Create NoticeSubmittedDialog — confirmation card

**Files:**
- Create: `lib/app_pages/my_stays/give_notice/notice_submitted_dialog.dart`

- [ ] **Step 1: Create the file**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:rypm_app/app_pages/my_stays/give_notice/choose_notice_type_view.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class NoticeSubmittedDialog {
  static void show(
    BuildContext context, {
    required NoticeType noticeType,
    required DateTime terminationDate,
  }) {
    final isN9 = noticeType == NoticeType.n9;
    final formLabel = isN9 ? "N9" : "N11";
    final dateStr = DateFormat('MMMM dd, yyyy').format(terminationDate);

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24.r),
          ),
          child: Padding(
            padding: EdgeInsets.all(24.w),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "Notice Submitted",
                  style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                ),
                24.verticalSpace,
                RichText(
                  textAlign: TextAlign.center,
                  text: TextSpan(
                    style: AppTextStyleSU.regular16(AppColors.primaryText).copyWith(
                      height: 22 / 16,
                    ),
                    children: [
                      if (isN9) ...[
                        TextSpan(
                          text: "Your Form $formLabel has been sent to the property owner with a termination date of ",
                        ),
                        TextSpan(
                          text: dateStr,
                          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                        ),
                        TextSpan(text: "."),
                      ] else ...[
                        TextSpan(
                          text: "Your Form $formLabel request for an early move-out on ",
                        ),
                        TextSpan(
                          text: dateStr,
                          style: AppTextStyleSU.semiBold16(AppColors.primaryText),
                        ),
                        TextSpan(text: ", has been submitted."),
                      ],
                    ],
                  ),
                ),
                16.verticalSpace,
                if (!isN9)
                  Text(
                    "This date is not finalized until the owner reviews and signs. You will be notified once it's confirmed.",
                    style: AppTextStyleSU.regular14(AppColors.subTextColor).copyWith(
                      height: 20 / 14,
                    ),
                    textAlign: TextAlign.center,
                  ),
                if (!isN9) 16.verticalSpace,
                Text(
                  "You can review and track all details directly in Revun.",
                  style: AppTextStyleSU.regular14(AppColors.subTextColor).copyWith(
                    height: 20 / 14,
                  ),
                  textAlign: TextAlign.center,
                ),
                24.verticalSpace,
                SizedBox(
                  width: double.infinity,
                  child: TextButton(
                    onPressed: () {
                      Navigator.of(context).popUntil(
                        (route) =>
                            route.settings.name ==
                            AppRoutes.bottomNavigationBarView,
                      );
                    },
                    child: Text(
                      "Done",
                      style: AppTextStyleSU.semiBold18(AppColors.newPrimaryColor),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
```

- [ ] **Step 2: Run analyze**

Run: `flutter analyze lib/app_pages/my_stays/give_notice/notice_submitted_dialog.dart`

- [ ] **Step 3: Commit**

```bash
git add lib/app_pages/my_stays/give_notice/notice_submitted_dialog.dart
git commit -m "feat: add NoticeSubmittedDialog with N9/N11 confirmation text"
```

---

### Task 8: Final integration — verify full flow compiles and runs

- [ ] **Step 1: Run full analyze on give_notice folder**

Run: `flutter analyze lib/app_pages/my_stays/give_notice/`
Expected: No errors

- [ ] **Step 2: Manually verify flow**

Test path: CurrentStayView → 3-dot menu → Give Notice → MoveOutNoteScreen → Next → ChooseNoticeTypeView → select N9 → Continue → NoticeDateView → pick date → Continue → MoveOutReasonView → select reason → Next → NoticeTermsView → Click to Sign → Signature → ForwardMailView → Skip → NoticeSubmittedDialog → Done

Test N11 path similarly with free date picker.

- [ ] **Step 3: Final commit**

```bash
git add -A lib/app_pages/my_stays/give_notice/
git commit -m "feat: complete Give Notice flow with N9 and N11 paths"
```
