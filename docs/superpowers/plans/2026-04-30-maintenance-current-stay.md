# Maintenance Flow for Current Stay — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the complete maintenance request flow for tenant current stay — from dashboard through request creation (description + photo upload) to submitted request detail view.

**Architecture:** 8 screens in a linear flow. `MaintenanceScreenCurrentStay` is the dashboard (empty/list state). "Create Request" navigates to a multi-step flow: Issue Details → Upload Photos → Submit → Request Detail with bottom sheet. Uses `image_picker` (already in pubspec) for camera/gallery. No API integration yet — all UI-only with hardcoded data.

**Tech Stack:** Flutter, flutter_screenutil, flutter_svg, image_picker (already installed), existing CommonAppbar/AppCommonButton widgets.

**Figma Screens Mapped:**
| # | Figma Node | Screen | File |
|---|-----------|--------|------|
| 1 | 215429 | Dashboard (empty state) | `maintenance_current_stay_screen.dart` |
| 2 | 216053 | Issue Details (empty) | `maintenance_issue_details_screen.dart` |
| 3 | 216098 | Issue Details (filled) | same as above (state) |
| 4 | 215625 | Upload Photos (empty) | `maintenance_upload_photos_screen.dart` |
| 5 | 215705 | Camera | native `image_picker` |
| 6 | 215736 | Gallery picker | native `image_picker` |
| 7 | 215812 | Gallery multi-select | native `image_picker` |
| 8 | 215652 | Photos added (with thumbnails) | same as screen 4 (state) |
| 9 | 216143 | Request detail (analyzing) | `maintenance_request_detail_screen.dart` |
| 10 | 216241 | Request submitted bottom sheet | `maintenance_request_submitted_sheet.dart` |
| 11 | 216496 | Request detail (scope of work) | same as screen 9 (state/scroll) |

---

## File Structure

```
lib/app_pages/my_stays/maintenance/
├── maintenance_current_stay_screen.dart    — Dashboard with stats + empty state
├── maintenance_issue_details_screen.dart   — Description input step
├── maintenance_upload_photos_screen.dart   — Photo upload + grid display
├── maintenance_request_detail_screen.dart  — Submitted request detail view
└── maintenance_request_submitted_sheet.dart — Bottom sheet after submission
```

Also modify:
- `lib/app_pages/my_stays/current_stay_view.dart` — import + use `MaintenanceCurrentStayScreen`

---

### Task 1: Create Maintenance Dashboard Screen

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_current_stay_screen.dart`
- Modify: `lib/app_pages/my_stays/current_stay_view.dart:251`

**Figma:** 215429 — Empty state dashboard

- [ ] **Step 1: Create the dashboard file**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/my_stays/maintenance/maintenance_issue_details_screen.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MaintenanceCurrentStayScreen extends StatelessWidget {
  const MaintenanceCurrentStayScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Maintenance"),
      body: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          children: [
            24.verticalSpace,
            _requestStats(),
            24.verticalSpace,
            _emptyState(context),
          ],
        ),
      ),
    );
  }

  Widget _requestStats() {
    return Row(
      children: [
        // Circular progress with request count
        SizedBox(
          width: 160.w,
          height: 160.w,
          child: Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 160.w,
                height: 160.w,
                child: CircularProgressIndicator(
                  value: 0.0,
                  strokeWidth: 6,
                  backgroundColor: AppColors.fieldBorderColor,
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    AppColors.primaryColor,
                  ),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "0",
                    style: AppTextStyleSU.semiBold28(AppColors.primaryText),
                  ),
                  Text(
                    "Requests",
                    style: AppTextStyleSU.regular18(AppColors.subTextColor),
                  ),
                ],
              ),
            ],
          ),
        ),
        const Spacer(),
        SizedBox(
          width: 169.w,
          child: Column(
            children: [
              _statusChip("Completed", 0, const Color(0xFF0C3A7B)),
              12.verticalSpace,
              _statusChip("Pending", 0, AppColors.activeBorderColor),
              12.verticalSpace,
              _statusChip("Canceled", 0, AppColors.errorColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _statusChip(String label, int count, Color color) {
    return Container(
      padding: EdgeInsets.fromLTRB(12.w, 4.h, 4.w, 4.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8.r),
        boxShadow: [
          BoxShadow(
            color: AppColors.primaryText.withValues(alpha: 0.16),
            blurRadius: 1,
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: AppTextStyleSU.regular18(AppColors.subTextColor),
          ),
          Container(
            width: 40.w,
            height: 32.h,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Text(
              "$count",
              style: AppTextStyleSU.semiBold18(Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState(BuildContext context) {
    return Column(
      children: [
        // Service illustration — use existing asset or placeholder
        Image.asset(
          "assets/images/maintenance_empty.png",
          height: 226.h,
          width: 207.w,
          fit: BoxFit.contain,
          errorBuilder: (_, __, ___) => SizedBox(height: 226.h),
        ),
        24.verticalSpace,
        Text(
          "No Requests Yet",
          style: AppTextStyleSU.semiBold18(AppColors.primaryText),
          textAlign: TextAlign.center,
        ),
        24.verticalSpace,
        Text(
          "Maintenance made easy. Track your repairs and service history all in one place.\nStart your first request.",
          style: AppTextStyleSU.regular16(
            AppColors.subTextColor,
            textHeight: 24 / 16,
          ),
          textAlign: TextAlign.center,
        ),
        24.verticalSpace,
        SizedBox(
          width: double.infinity,
          height: 42.h,
          child: ElevatedButton(
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const MaintenanceIssueDetailsScreen(),
                ),
              );
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.blueSegment,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.r),
              ),
            ),
            child: Text(
              "Create Request",
              style: AppTextStyleSU.semiBold16(Colors.white),
            ),
          ),
        ),
        20.verticalSpace,
      ],
    );
  }
}
```

Check if `semiBold28` exists — if not, use `semiBold24` or the closest available. Grep `app_textstyle_su.dart` for `semiBold28`.

- [ ] **Step 2: Download empty state illustration**

Download the 24/7 service illustration from Figma asset URL and save to `assets/images/maintenance_empty.png`. If download fails, the `errorBuilder` handles it gracefully.

- [ ] **Step 3: Wire up in current_stay_view.dart**

In `lib/app_pages/my_stays/current_stay_view.dart`:

Add import at top:
```dart
import 'package:rypm_app/app_pages/my_stays/maintenance/maintenance_current_stay_screen.dart';
```

Replace line 251 `MaintenanceScreenCurrentStay()` with:
```dart
const MaintenanceCurrentStayScreen(),
```

- [ ] **Step 4: Verify build compiles**

Run: `flutter analyze lib/app_pages/my_stays/maintenance/maintenance_current_stay_screen.dart`

- [ ] **Step 5: Commit**

```bash
git add lib/app_pages/my_stays/maintenance/maintenance_current_stay_screen.dart lib/app_pages/my_stays/current_stay_view.dart assets/images/maintenance_empty.png
git commit -m "feat: add maintenance dashboard screen for current stay"
```

---

### Task 2: Create Issue Details Screen

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_issue_details_screen.dart`

**Figma:** 216053 (empty) + 216098 (filled)

- [ ] **Step 1: Create issue details screen**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/my_stays/maintenance/maintenance_upload_photos_screen.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class MaintenanceIssueDetailsScreen extends StatefulWidget {
  const MaintenanceIssueDetailsScreen({super.key});

  @override
  State<MaintenanceIssueDetailsScreen> createState() =>
      _MaintenanceIssueDetailsScreenState();
}

class _MaintenanceIssueDetailsScreenState
    extends State<MaintenanceIssueDetailsScreen> {
  final TextEditingController _descriptionController = TextEditingController();
  final ValueNotifier<int> _charCount = ValueNotifier<int>(0);

  @override
  void initState() {
    super.initState();
    _descriptionController.addListener(() {
      _charCount.value = _descriptionController.text.length;
    });
  }

  @override
  void dispose() {
    _descriptionController.dispose();
    _charCount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "New Request"),
      bottomNavigationBar: ValueListenableBuilder<int>(
        valueListenable: _charCount,
        builder: (context, count, _) {
          return Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 42),
            child: AppCommonButton(
              text: "Next",
              isDisabled: count == 0,
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MaintenanceUploadPhotosScreen(
                      description: _descriptionController.text,
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            12.verticalSpace,
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: RichText(
                text: TextSpan(
                  text: "Issue ",
                  style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                  children: [
                    TextSpan(
                      text: "Details",
                      style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                    ),
                  ],
                ),
              ),
            ),
            24.verticalSpace,
            // Hero image
            Image.asset(
              ImagePath.insuranceImage, // Reuse existing image or add new
              height: 200.h,
              width: double.infinity,
              fit: BoxFit.cover,
            ),
            // Description section with backdrop blur
            Container(
              width: double.infinity,
              padding: EdgeInsets.fromLTRB(16.w, 32.h, 16.w, 24.h),
              color: Colors.white.withValues(alpha: 0.8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Description",
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                  12.verticalSpace,
                  Text(
                    "Please submit one issue per request so we can send the right technician.",
                    style: AppTextStyleSU.semiBold16(
                      const Color(0xFF6E7787),
                      textHeight: 22 / 16,
                    ),
                  ),
                  16.verticalSpace,
                  Text(
                    "Describe what's going on. We'll take care of the rest.",
                    style: AppTextStyleSU.regular14(const Color(0xFF6E7787)),
                  ),
                  4.verticalSpace,
                  TextField(
                    controller: _descriptionController,
                    maxLines: 5,
                    maxLength: 500,
                    buildCounter: (context,
                            {required currentLength,
                            required isFocused,
                            required maxLength}) =>
                        null,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryText,
                      textHeight: 22 / 16,
                    ),
                    decoration: InputDecoration(
                      hintText:
                          " • Heat or AC not working\n • Electrical or appliance issue\n • Repair, damage, or cleaning needed",
                      hintStyle: AppTextStyleSU.regular16(
                        const Color(0xFF9AA2B0),
                        textHeight: 22 / 16,
                      ),
                      contentPadding: EdgeInsets.all(16.w),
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
                          color: AppColors.blueSegment,
                          width: 1.5,
                        ),
                      ),
                      constraints: BoxConstraints(minHeight: 120.h),
                    ),
                  ),
                  4.verticalSpace,
                  ValueListenableBuilder<int>(
                    valueListenable: _charCount,
                    builder: (context, count, _) {
                      return Text(
                        "$count/500 characters",
                        style: AppTextStyleSU.regular14(
                          const Color(0xFF6E7787),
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
    );
  }
}
```

- [ ] **Step 2: Verify build compiles**

Run: `flutter analyze lib/app_pages/my_stays/maintenance/maintenance_issue_details_screen.dart`

- [ ] **Step 3: Commit**

```bash
git add lib/app_pages/my_stays/maintenance/maintenance_issue_details_screen.dart
git commit -m "feat: add maintenance issue details screen with description input"
```

---

### Task 3: Create Upload Photos Screen

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_upload_photos_screen.dart`

**Figma:** 215625 (empty) + 215652 (photos added)

Uses `image_picker` (already in pubspec) for camera + gallery. Screens 5/6/7 (camera, gallery picker, multi-select) are native OS UI via image_picker.

- [ ] **Step 1: Create upload photos screen**

```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rypm_app/app_pages/my_stays/maintenance/maintenance_request_detail_screen.dart';
import 'package:rypm_app/common_widget/app_common_button.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MaintenanceUploadPhotosScreen extends StatefulWidget {
  final String description;

  const MaintenanceUploadPhotosScreen({
    super.key,
    required this.description,
  });

  @override
  State<MaintenanceUploadPhotosScreen> createState() =>
      _MaintenanceUploadPhotosScreenState();
}

class _MaintenanceUploadPhotosScreenState
    extends State<MaintenanceUploadPhotosScreen> {
  final List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  Future<void> _pickFromGallery() async {
    final List<XFile> images = await _picker.pickMultiImage();
    if (images.isNotEmpty) {
      setState(() {
        _selectedImages.addAll(images.map((x) => File(x.path)));
      });
    }
  }

  Future<void> _pickFromCamera() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() {
        _selectedImages.add(File(image.path));
      });
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  void _showPickerOptions() {
    showModalBottomSheet(
      context: context,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: EdgeInsets.all(16.w),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: Text(
                  "Take Photo",
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromCamera();
                },
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: Text(
                  "Choose from Gallery",
                  style: AppTextStyleSU.regular16(AppColors.primaryText),
                ),
                onTap: () {
                  Navigator.pop(context);
                  _pickFromGallery();
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: "Add Photos",
        actions: [
          if (_selectedImages.isNotEmpty)
            GestureDetector(
              onTap: _showPickerOptions,
              child: Padding(
                padding: EdgeInsets.only(right: 12.w),
                child: Icon(Icons.add, size: 24.w, color: AppColors.primaryText),
              ),
            ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsets.fromLTRB(16, 12, 16, 42),
        child: AppCommonButton(
          text: "Submit",
          isDisabled: _selectedImages.isEmpty,
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => MaintenanceRequestDetailScreen(
                  description: widget.description,
                  images: _selectedImages,
                ),
              ),
            );
          },
        ),
      ),
      body: Padding(
        padding: EdgeInsets.symmetric(horizontal: 16.w),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            24.verticalSpace,
            RichText(
              text: TextSpan(
                text: "Upload ",
                style: AppTextStyleSU.semiBold24(AppColors.primaryText),
                children: [
                  TextSpan(
                    text: "Photos & Videos",
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                  ),
                ],
              ),
            ),
            8.verticalSpace,
            Text(
              "Helps us assess the issue and provide an instant quote.",
              style: AppTextStyleSU.regular14(AppColors.activeBorderColor),
            ),
            24.verticalSpace,
            Expanded(
              child: _selectedImages.isEmpty
                  ? _emptyUploadArea()
                  : _photoGrid(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _emptyUploadArea() {
    return GestureDetector(
      onTap: _showPickerOptions,
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor),
          color: AppColors.backButtonBGColor,
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              height: 64.h,
              width: 64.w,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF3D6195).withValues(alpha: 0.5),
                border: Border.all(color: Colors.white, width: 1.5),
              ),
              child: Icon(
                Icons.cloud_upload_outlined,
                color: Colors.white,
                size: 32.w,
              ),
            ),
            24.verticalSpace,
            Text(
              "Upload your photos & videos\nin .jpg or .png",
              style: AppTextStyleSU.semiBold16(AppColors.primaryText),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _photoGrid() {
    return GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 15.w,
        mainAxisSpacing: 16.h,
        childAspectRatio: 1,
      ),
      itemCount: _selectedImages.length,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(16.r),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(
                _selectedImages[index],
                fit: BoxFit.cover,
              ),
              // Play icon for videos (check extension)
              if (_selectedImages[index].path.endsWith('.mp4') ||
                  _selectedImages[index].path.endsWith('.mov'))
                Center(
                  child: Icon(
                    Icons.play_circle_outline,
                    color: Colors.white,
                    size: 24.w,
                  ),
                ),
              // Delete button
              Positioned(
                top: 12.h,
                right: 12.w,
                child: GestureDetector(
                  onTap: () => _removeImage(index),
                  child: Container(
                    padding: EdgeInsets.all(6.w),
                    decoration: BoxDecoration(
                      color: AppColors.primaryText.withValues(alpha: 0.3),
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    child: Icon(
                      Icons.delete_outline,
                      color: Colors.white,
                      size: 20.w,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
```

- [ ] **Step 2: Verify build compiles**

Run: `flutter analyze lib/app_pages/my_stays/maintenance/maintenance_upload_photos_screen.dart`

- [ ] **Step 3: Commit**

```bash
git add lib/app_pages/my_stays/maintenance/maintenance_upload_photos_screen.dart
git commit -m "feat: add maintenance upload photos screen with camera/gallery picker"
```

---

### Task 4: Create Request Detail Screen

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_request_detail_screen.dart`

**Figma:** 216143 (analyzing + reported issue) + 216496 (scope of work detail)

- [ ] **Step 1: Create request detail screen**

```dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rypm_app/app_pages/my_stays/maintenance/maintenance_request_submitted_sheet.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MaintenanceRequestDetailScreen extends StatefulWidget {
  final String description;
  final List<File> images;

  const MaintenanceRequestDetailScreen({
    super.key,
    required this.description,
    required this.images,
  });

  @override
  State<MaintenanceRequestDetailScreen> createState() =>
      _MaintenanceRequestDetailScreenState();
}

class _MaintenanceRequestDetailScreenState
    extends State<MaintenanceRequestDetailScreen> {
  bool _isExpanded = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _showSubmittedSheet();
    });
  }

  void _showSubmittedSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (_) => const MaintenanceRequestSubmittedSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Maintenance Request"),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Status stepper
            _statusStepper(),
            32.verticalSpace,
            // Status banner
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Container(
                    height: 40.w,
                    width: 40.w,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: const Color(0xFFE7B506).withValues(alpha: 0.1),
                    ),
                    child: Center(
                      child: Icon(
                        Icons.access_time,
                        color: const Color(0xFFE7B506),
                        size: 24.w,
                      ),
                    ),
                  ),
                  12.horizontalSpace,
                  Text(
                    "Submitted – Awaiting Approval",
                    style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            // Category + priority
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      "Plumbing",
                      style: AppTextStyleSU.semiBold20(
                        const Color(0xFF727B8C),
                        textHeight: 24 / 20,
                      ),
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 8.w,
                      vertical: 6.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.errorColor.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(100.r),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.warning_amber_rounded,
                          size: 16.w,
                          color: AppColors.errorColor,
                        ),
                        4.horizontalSpace,
                        Text(
                          "High Priority",
                          style: AppTextStyleSU.semiBold14(
                            AppColors.errorColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            Divider(color: AppColors.fieldBorderColor, height: 1),
            24.verticalSpace,
            // Scope of Work
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16.w),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Scope of Work",
                    style: AppTextStyleSU.semiBold20(AppColors.primaryText),
                  ),
                  16.verticalSpace,
                  Text(
                    "Description",
                    style: AppTextStyleSU.regular18(AppColors.primaryText),
                  ),
                  4.verticalSpace,
                  Text(
                    widget.description,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor,
                      textHeight: 20 / 16,
                    ),
                  ),
                  16.verticalSpace,
                  // Estimated time + Cost cards
                  Row(
                    children: [
                      Expanded(child: _infoCard("Estimated time", "1.5 - 2", "hours", Icons.access_time)),
                      12.horizontalSpace,
                      Expanded(child: _infoCard("Cost", "\$150.00", "+ HST", Icons.attach_money)),
                    ],
                  ),
                  8.verticalSpace,
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16.w, color: AppColors.subTextColor),
                      8.horizontalSpace,
                      Expanded(
                        child: Text(
                          "Price based on similar jobs in your area",
                          style: AppTextStyleSU.regular14(AppColors.subTextColor),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            24.verticalSpace,
            // Reported Issue card
            _reportedIssueCard(),
            24.verticalSpace,
          ],
        ),
      ),
    );
  }

  Widget _statusStepper() {
    final steps = [
      _StepData("Submitted", Icons.description_outlined, true),
      _StepData("Authorized", Icons.thumb_up_outlined, false),
      _StepData("In Progress", Icons.build_outlined, false),
      _StepData("Completed", Icons.check_circle_outline, false),
    ];

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
      child: Stack(
        children: [
          Positioned(
            top: 18.h,
            left: 46.w,
            right: 46.w,
            child: Container(
              height: 4.h,
              color: AppColors.backButtonBGColor,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: steps.map((step) {
              return SizedBox(
                width: 67.w,
                child: Column(
                  children: [
                    Container(
                      height: 36.h,
                      width: 36.w,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: step.isActive
                            ? const Color(0xFF005CE6)
                            : AppColors.backButtonBGColor,
                      ),
                      child: Icon(
                        step.icon,
                        size: 20.w,
                        color: step.isActive
                            ? Colors.white
                            : AppColors.activeBorderColor,
                      ),
                    ),
                    4.verticalSpace,
                    Text(
                      step.label,
                      style: AppTextStyleSU.regular12(
                        step.isActive
                            ? const Color(0xFF005CE6)
                            : AppColors.activeBorderColor,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _infoCard(String label, String value, String unit, IconData icon) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        border: Border.all(color: AppColors.fieldBorderColor),
      ),
      child: Row(
        children: [
          Icon(icon, size: 20.w, color: AppColors.primaryText),
          8.horizontalSpace,
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: AppTextStyleSU.regular14(AppColors.subTextColor),
              ),
              8.verticalSpace,
              Text(
                value,
                style: AppTextStyleSU.regular18(AppColors.primaryText),
              ),
              Text(
                unit,
                style: AppTextStyleSU.regular14(const Color(0xFF727B8C)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _reportedIssueCard() {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 16.w),
      padding: EdgeInsets.all(16.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Reported Issue",
                style: AppTextStyleSU.semiBold20(AppColors.primaryText),
              ),
              GestureDetector(
                onTap: () => setState(() => _isExpanded = !_isExpanded),
                child: Icon(
                  _isExpanded
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  size: 20.w,
                ),
              ),
            ],
          ),
          if (_isExpanded) ...[
            16.verticalSpace,
            // Requester info
            Row(
              children: [
                CircleAvatar(
                  radius: 32.r,
                  backgroundColor: AppColors.backButtonBGColor,
                  child: Icon(
                    Icons.person,
                    size: 32.w,
                    color: AppColors.subTextColor,
                  ),
                ),
                16.horizontalSpace,
                Expanded(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "John D",
                            style: AppTextStyleSU.semiBold20(
                              AppColors.primaryText,
                            ),
                          ),
                          4.verticalSpace,
                          Text(
                            "Tenant",
                            style: AppTextStyleSU.regular14(
                              AppColors.subTextColor,
                            ),
                          ),
                        ],
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            "Created",
                            style: AppTextStyleSU.regular14(
                              AppColors.subTextColor,
                            ),
                          ),
                          4.verticalSpace,
                          Row(
                            children: [
                              Icon(
                                Icons.access_time,
                                size: 16.w,
                                color: AppColors.subTextColor,
                              ),
                              4.horizontalSpace,
                              Text(
                                "1 hr. ago",
                                style: AppTextStyleSU.regular14(
                                  AppColors.subTextColor,
                                ),
                              ),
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
        ],
      ),
    );
  }
}

class _StepData {
  final String label;
  final IconData icon;
  final bool isActive;
  _StepData(this.label, this.icon, this.isActive);
}
```

- [ ] **Step 2: Check `regular12` exists**

Grep `app_textstyle_su.dart` for `regular12`. If missing, use `regular14` with smaller size or add method.

- [ ] **Step 3: Verify build compiles**

Run: `flutter analyze lib/app_pages/my_stays/maintenance/maintenance_request_detail_screen.dart`

- [ ] **Step 4: Commit**

```bash
git add lib/app_pages/my_stays/maintenance/maintenance_request_detail_screen.dart
git commit -m "feat: add maintenance request detail screen with stepper and scope of work"
```

---

### Task 5: Create Request Submitted Bottom Sheet

**Files:**
- Create: `lib/app_pages/my_stays/maintenance/maintenance_request_submitted_sheet.dart`

**Figma:** 216241 — Bottom sheet with two action buttons

- [ ] **Step 1: Create bottom sheet widget**

```dart
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/common_widget/app_common_outline_button.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class MaintenanceRequestSubmittedSheet extends StatelessWidget {
  const MaintenanceRequestSubmittedSheet({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Drag handle
          Center(
            child: Container(
              margin: EdgeInsets.only(top: 12.h),
              width: 70.w,
              height: 3.h,
              decoration: BoxDecoration(
                color: const Color(0xFFD1D5DC),
                borderRadius: BorderRadius.circular(10.r),
              ),
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Request Submitted",
                  style: AppTextStyleSU.semiBold24(
                    AppColors.primaryText,
                    textHeight: 32 / 24,
                  ),
                ),
                16.verticalSpace,
                Text(
                  "Your maintenance request has been successfully submitted and is now awaiting the owner's approval before a technician is scheduled.\n\nIf you prefer not to wait, you can choose to schedule a technician immediately at your own expense. In that case, you will be responsible for the service charges.",
                  style: AppTextStyleSU.regular16(
                    AppColors.subTextColor,
                    textHeight: 20 / 16,
                  ),
                ),
                16.verticalSpace,
                Text(
                  "What would you like to do next?",
                  style: AppTextStyleSU.semiBold16(
                    AppColors.subTextColor,
                    textHeight: 20 / 16,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: EdgeInsets.fromLTRB(20.w, 32.h, 20.w, 42.h),
            child: Column(
              children: [
                // Wait for Owner Approval button
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: AppColors.primaryText,
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: Text(
                      "Wait for Owner Approval",
                      style: AppTextStyleSU.semiBold18(AppColors.primaryText),
                    ),
                  ),
                ),
                16.verticalSpace,
                // Schedule & Pay Now button
                SizedBox(
                  width: double.infinity,
                  height: 50.h,
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      side: BorderSide(
                        color: const Color(0xFF005CE6),
                        width: 1.5,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16.r),
                      ),
                    ),
                    child: Text(
                      "Schedule & Pay Now",
                      style: AppTextStyleSU.semiBold18(
                        const Color(0xFF005CE6),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
```

- [ ] **Step 2: Verify build compiles**

Run: `flutter analyze lib/app_pages/my_stays/maintenance/maintenance_request_submitted_sheet.dart`

- [ ] **Step 3: Commit**

```bash
git add lib/app_pages/my_stays/maintenance/maintenance_request_submitted_sheet.dart
git commit -m "feat: add maintenance request submitted bottom sheet"
```

---

### Task 6: Final Integration & Polish

**Files:**
- Modify: `lib/app_pages/my_stays/current_stay_view.dart`

- [ ] **Step 1: Verify full flow navigation works**

Navigate: Current Stay → Maintenance → Create Request → Issue Details → Upload Photos → Submit → Request Detail (with bottom sheet)

Check each screen renders without errors.

- [ ] **Step 2: Run full analyze**

Run: `flutter analyze lib/app_pages/my_stays/maintenance/`

Fix any warnings or linting issues.

- [ ] **Step 3: Final commit**

```bash
git add -A lib/app_pages/my_stays/maintenance/
git commit -m "feat: complete maintenance flow for current stay - dashboard, issue details, photo upload, request detail"
```
