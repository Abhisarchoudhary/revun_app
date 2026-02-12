import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rypm_app/app_pages/settings/help_and_feedback/lodge_dispute/case_confirmation.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';

class IncidentModel {
  TimeOfDay? time;
  DateTime? date;
  String description;
  final TextEditingController controller;

  IncidentModel({this.time, this.date, this.description = ''})
    : controller = TextEditingController();
}

class DisputeTimelineScreen extends StatefulWidget {
  const DisputeTimelineScreen({super.key});

  @override
  State<DisputeTimelineScreen> createState() => _DisputeTimelineScreenState();
}

class _DisputeTimelineScreenState extends State<DisputeTimelineScreen> {
  // State Variables
  final List<IncidentModel> _incidents = [];
  final List<XFile> _evidenceFiles = [];
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    // Start with one empty incident
    _addIncident();
  }

  @override
  void dispose() {
    for (var incident in _incidents) {
      incident.controller.dispose();
    }
    super.dispose();
  }

  // --- LOGIC HELPERS ---

  void _addIncident() {
    setState(() {
      _incidents.add(IncidentModel());
    });
  }

  Future<void> _selectTime(IncidentModel incident) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        incident.time = picked;
      });
    }
  }

  Future<void> _selectDate(IncidentModel incident) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: AppColors.primaryColor,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() {
        incident.date = picked;
      });
    }
  }

  Future<void> _pickEvidence() async {
    // Show modal to choose Photo or Video (Simulating generic file picker)
    showModalBottomSheet(
      context: context,
      builder:
          (ctx) => SafeArea(
            child: Wrap(
              children: [
                ListTile(
                  leading: const Icon(Icons.photo),
                  title: const Text('Photo'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final XFile? image = await _picker.pickImage(
                      source: ImageSource.gallery,
                    );
                    if (image != null) _validateAndAddFile(image);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.videocam),
                  title: const Text('Video'),
                  onTap: () async {
                    Navigator.pop(ctx);
                    final XFile? video = await _picker.pickVideo(
                      source: ImageSource.gallery,
                    );
                    if (video != null) _validateAndAddFile(video);
                  },
                ),
              ],
            ),
          ),
    );
  }

  Future<void> _validateAndAddFile(XFile file) async {
    // 10 MB Limit in Bytes (10 * 1024 * 1024)
    const int maxSizeBytes = 10 * 1024 * 1024;

    final int fileSize = await file.length();

    if (fileSize > maxSizeBytes) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('File too large. Max size is 10MB.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      setState(() {
        _evidenceFiles.add(file);
      });
    }
  }

  void _removeEvidence(int index) {
    setState(() {
      _evidenceFiles.removeAt(index);
    });
  }

  bool get _isFormValid {
    // Basic validation: At least one incident must have data, and description present
    bool incidentsValid = _incidents.every(
      (i) => i.time != null && i.date != null && i.controller.text.isNotEmpty,
    );
    // Also require at least one piece of evidence
    bool evidenceValid = _evidenceFiles.isNotEmpty;

    return incidentsValid && evidenceValid;
  }

  // --- UI WIDGETS ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: 'Dispute case'),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: 24.0, vertical: 30.h),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Header
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                      children: [
                        const TextSpan(text: 'Lodge legal '),
                        TextSpan(
                          text: 'dispute',
                          style: AppTextStyleSU.semiBold24(
                            AppColors.blueSegment,
                          ),
                        ),
                        const TextSpan(text: ' case'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // 2. Incident Timeline Label
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                      children: const [
                        TextSpan(text: 'Incident timeline (first to last)'),
                        TextSpan(
                          text: '*',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // 3. Dynamic Incident List
                  ...List.generate(_incidents.length, (index) {
                    return _buildIncidentCard(index);
                  }),

                  // 4. + Add Incident Button
                  TextButton.icon(
                    onPressed: _addIncident,
                    icon: const Icon(Icons.add, color: AppColors.blueSegment),
                    label: Text(
                      'Add incident',
                      style: AppTextStyleSU.semiBold16(AppColors.blueSegment),
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      alignment: Alignment.centerLeft,
                    ),
                  ),

                  const SizedBox(height: 24),

                  // 5. Attach Evidence Section
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                      children: const [
                        TextSpan(text: 'Attach Supporting Evidence'),
                        TextSpan(
                          text: '*',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (_evidenceFiles.isEmpty)
                    // Empty State Card
                    GestureDetector(
                      onTap: _pickEvidence,
                      child: Container(
                        width: double.infinity,
                        height: 200.h,
                        decoration: BoxDecoration(
                          color: AppColors.dividerColor,
                          border: Border.all(
                            color: AppColors.backButtonBorderColor,
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32.0,
                            vertical: 16.0,
                          ),
                          child: Column(
                            // mainAxisAlignment: MainAxisAlignment.center,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                children: [
                                  Text(
                                    'Evidence',
                                    // textAlign: TextAlign.left,
                                    style: AppTextStyleSU.semiBold18(
                                      AppColors.primaryColor,
                                    ),
                                  ),
                                ],
                              ),
                              32.verticalSpace,
                              SvgPicture.asset(
                                ImagePath.uploadImageIcon,
                                height: 40.h,
                                width: 40.w,
                                color: AppColors.primaryColor,
                              ),
                              16.verticalSpace,
                              Text(
                                'Upload or capture evidence',
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                'Photos, Videos Or Audios only',
                                style: AppTextStyleSU.regular16(
                                  AppColors.subTextColor2,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    )
                  else
                    // Filled State (Thumbnails + Add button)
                    Row(
                      children: [
                        // Thumbnails
                        ...List.generate(_evidenceFiles.length, (index) {
                          return Padding(
                            padding: const EdgeInsets.only(right: 12.0),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  width: 80,
                                  height: 80,
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(12),
                                    image: DecorationImage(
                                      image: FileImage(
                                        File(_evidenceFiles[index].path),
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: -6,
                                  right: -6,
                                  child: GestureDetector(
                                    onTap: () => _removeEvidence(index),
                                    child: Container(
                                      padding: const EdgeInsets.all(4),
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black12,
                                            blurRadius: 4,
                                          ),
                                        ],
                                      ),
                                      child: const Icon(
                                        Icons.close,
                                        size: 14,
                                        color: Colors.red,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          );
                        }),

                        // Add More Button
                        GestureDetector(
                          onTap: _pickEvidence,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.backButtonBorderColor,
                              ),
                            ),
                            child: const Icon(
                              Icons.add,
                              color: AppColors.subTextColor2,
                            ),
                          ),
                        ),
                      ],
                    ),

                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),

          // 6. Continue Button
          Padding(
            padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: AppCommonButtonContainer(
              text: "Continue",
              onPressed:
                  _isFormValid
                      ? () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const SubmitDisputeScreen(),
                          ),
                        );
                        print("Form Submitted");
                      }
                      : () {},
              height: 50.h,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIncidentCard(int index) {
    final incident = _incidents[index];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.backButtonBorderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Incident Label
          RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular16(
                AppColors.blueSegment,
              ).copyWith(fontSize: 14),
              children: [
                TextSpan(text: 'Incident ${index + 1}'),
                const TextSpan(text: '*', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Time and Date Row
          Row(
            children: [
              // Time Picker
              GestureDetector(
                onTap: () => _selectTime(incident),
                child: Container(
                  width: 120.w,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.backButtonBorderColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    incident.time?.format(context) ?? '00:00 AM',
                    style: AppTextStyleSU.regular16(
                      incident.time == null
                          ? AppColors.subTextColor2
                          : AppColors.primaryColor,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
              const SizedBox(width: 12),

              // Date Picker
              Expanded(
                child: GestureDetector(
                  onTap: () => _selectDate(incident),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.backButtonBorderColor,
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          incident.date == null
                              ? 'DD/MM/YYYY'
                              : "${incident.date!.day}/${incident.date!.month}/${incident.date!.year}",
                          style: AppTextStyleSU.regular16(
                            incident.date == null
                                ? AppColors.subTextColor2
                                : AppColors.primaryColor,
                          ),
                        ),
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: AppColors.primaryColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Description Text Field
          Stack(
            alignment: Alignment.bottomRight,
            children: [
              Container(
                padding:  EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 14,
                ),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.backButtonBorderColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: incident.controller,
                  maxLines: 4,
                  maxLength: 200, // Enforce limit
                  onChanged:
                      (_) => setState(
                        () {},
                      ), // Trigger rebuild to update validation
                  style: AppTextStyleSU.regular18(AppColors.primaryColor),

                  decoration: InputDecoration(
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    errorBorder: InputBorder.none,
                    disabledBorder: InputBorder.none,
                    hintText: 'Describe the incident',
                    hintStyle: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ),
                    border: InputBorder.none,
                    counterText:
                        '', // Hide default counter to build custom one below if needed
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(
                  2.0,
                ), // Spacing from the corner edges
                child: Transform.rotate(
                  angle:
                      -0.785, // Rotates 45 degrees to look like a resize handle
                  child: const Icon(
                    Icons.filter_list, // Use your specific logo/icon here
                    size: 20,
                    color: AppColors.subTextColor2,
                  ),
                ),
              ),
            ],
          ),

          // Character Counter
          8.verticalSpace,
          Text(
            '${incident.controller.text.length}/200 characters',
            style: AppTextStyleSU.regular14(AppColors.subTextColor2),
          ),
        ],
      ),
    );
  }
}
