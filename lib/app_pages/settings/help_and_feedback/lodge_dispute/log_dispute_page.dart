import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/app_pages/roomates/screens/profile_camera.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/case_confirmation.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class IncidentModel {
  DateTime? date;
  final TextEditingController timeController; // e.g. "10:30 AM"
  String description;
  final TextEditingController controller;
  final List<XFile> evidenceFiles;
  final FocusNode timeFocusNode;
  final FocusNode descriptionFocusNode;

  IncidentModel({this.date, String timeHint = '', this.description = ''})
    : timeController = TextEditingController(text: timeHint),
      controller = TextEditingController(),
      timeFocusNode = FocusNode(),
      descriptionFocusNode = FocusNode(),
      evidenceFiles = [];
}

class DisputeTimelineScreen extends StatefulWidget {
  final String coreIssue;
  final String propertyId;
  final String disputedAgainstId;

  const DisputeTimelineScreen({
    super.key,
    required this.coreIssue,
    required this.propertyId,
    required this.disputedAgainstId,
  });

  @override
  State<DisputeTimelineScreen> createState() => _DisputeTimelineScreenState();
}

class _DisputeTimelineScreenState extends State<DisputeTimelineScreen> {
  // State Variables
  final List<IncidentModel> _incidents = [];
  final ImagePicker _picker = ImagePicker();
  bool _isKeyboardVisible = false;

  @override
  void initState() {
    super.initState();
    // Start with one empty incident
    _addIncident();
  }

  @override
  void dispose() {
    for (var incident in _incidents) {
      incident.timeFocusNode.removeListener(_updateKeyboardVisibility);
      incident.descriptionFocusNode.removeListener(_updateKeyboardVisibility);
      incident.timeFocusNode.dispose();
      incident.descriptionFocusNode.dispose();
      incident.controller.dispose();
      incident.timeController.dispose();
    }
    super.dispose();
  }

  void _updateKeyboardVisibility() {
    bool hasFocus = false;
    for (final inc in _incidents) {
      if (inc.timeFocusNode.hasFocus || inc.descriptionFocusNode.hasFocus) {
        hasFocus = true;
        break;
      }
    }
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  List<FocusNode> _allFocusNodes() {
    final nodes = <FocusNode>[];
    for (final inc in _incidents) {
      nodes.add(inc.timeFocusNode);
      nodes.add(inc.descriptionFocusNode);
    }
    return nodes;
  }

  // --- LOGIC HELPERS ---

  void _addIncident() {
    setState(() {
      final inc = IncidentModel();
      inc.timeFocusNode.addListener(_updateKeyboardVisibility);
      inc.descriptionFocusNode.addListener(_updateKeyboardVisibility);
      _incidents.add(inc);
    });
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
    final imagePath = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (context) => ProfilePictureCameraView()),
    );
    if (imagePath != null) _validateAndAddFile(XFile(imagePath), 0);

    // Show modal to choose Photo or Video (Simulating generic file picker)
    // showModalBottomSheet(
    //   context: context,
    //   builder:
    //       (ctx) => SafeArea(
    //         child: Wrap(
    //           children: [
    //             ListTile(
    //               leading: const Icon(Icons.photo),
    //               title: const Text('Photo'),
    //               onTap: () async {
    //                 Navigator.pop(ctx);
    //                 final XFile? image = await _picker.pickImage(
    //                   source: ImageSource.gallery,
    //                 );
    //                 if (image != null) _validateAndAddFile(image);
    //               },
    //             ),
    //             ListTile(
    //               leading: const Icon(Icons.videocam),
    //               title: const Text('Video'),
    //               onTap: () async {
    //                 Navigator.pop(ctx);
    //                 final XFile? video = await _picker.pickVideo(
    //                   source: ImageSource.gallery,
    //                 );
    //                 if (video != null) _validateAndAddFile(video);
    //               },
    //             ),
    //           ],
    //         ),
    //       ),
    // );
  }

  Future<void> _validateAndAddFile(XFile file, int incidentIndex) async {
    const int maxSizeBytes = 10 * 1024 * 1024;
    final int fileSize = await file.length();
    if (fileSize > maxSizeBytes) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              AppLocalizations.of(context).logDisputeFileTooLarge,
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
      return;
    }
    if (incidentIndex >= 0 && incidentIndex < _incidents.length) {
      setState(() {
        _incidents[incidentIndex].evidenceFiles.add(file);
      });
    }
  }

  void _removeEvidence(int incidentIndex, int fileIndex) {
    setState(() {
      _incidents[incidentIndex].evidenceFiles.removeAt(fileIndex);
    });
  }

  bool get _isFormValid {
    bool incidentsValid = _incidents.every((i) {
      final timeOk = _parseTime(i.timeController.text) != null;
      final dateOk = i.date != null;
      final descText = i.controller.text.trim();
      final descOk = descText.isNotEmpty && descText.length >= 10;
      return timeOk && dateOk && descOk;
    });
    final hasEvidence = _incidents.any((i) => i.evidenceFiles.isNotEmpty);
    return incidentsValid && hasEvidence;
  }

  void _showValidationError() {
    String? message;

    for (int idx = 0; idx < _incidents.length; idx++) {
      final inc = _incidents[idx];
      final label = 'Incident ${idx + 1}';

      if (_parseTime(inc.timeController.text) == null) {
        message = 'Please enter a valid time like 10:30 PM for $label.';
        break;
      }

      if (inc.date == null) {
        message = 'Please select a date for $label.';
        break;
      }

      final descText = inc.controller.text.trim();
      if (descText.isEmpty || descText.length < 10) {
        message = 'Description for $label must be at least 10 characters.';
        break;
      }
    }

    final hasEvidence = _incidents.any((i) => i.evidenceFiles.isNotEmpty);
    if (message == null && !hasEvidence) {
      message = AppLocalizations.of(context).logDisputeUploadEvidenceRequired;
    }

    if (message != null && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message), backgroundColor: Colors.red),
      );
    }
  }

  void _onContinuePressed() {
    if (_isFormValid) {
      _navigateToConfirmation();
    } else {
      _showValidationError();
    }
  }

  /// Parse "10:30 AM" or "2:45 PM" to hour/minute; return null if invalid.
  TimeOfDay? _parseTime(String text) {
    final t = text.trim().toUpperCase();
    if (t.isEmpty) return null;
    // Must match pattern like "10:30 AM" or "2:45PM"
    final pattern = RegExp(r'^\d{1,2}:\d{2}\s*(AM|PM)$', caseSensitive: false);
    if (!pattern.hasMatch(t)) return null;
    final isPm = t.contains('PM') && !t.contains('AM');
    final isAm = t.contains('AM');
    final numbers = t.replaceAll(RegExp(r'[^0-9:]'), '').split(':');
    if (numbers.isEmpty) return null;
    int hour = int.tryParse(numbers[0].trim()) ?? 0;
    int minute =
        numbers.length > 1 ? (int.tryParse(numbers[1].trim()) ?? 0) : 0;
    if (isPm && hour < 12) hour += 12;
    if (isAm && hour == 12) hour = 0;
    if (hour > 23 || minute > 59) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  /// Build ISO timeline from incident date + time text.
  String? _toTimelineIso(IncidentModel inc) {
    if (inc.date == null) return null;
    final time = _parseTime(inc.timeController.text);
    if (time == null) return null;
    final d = DateTime(
      inc.date!.year,
      inc.date!.month,
      inc.date!.day,
      time.hour,
      time.minute,
    );
    return d.toUtc().toIso8601String();
  }

  // --- UI WIDGETS ---

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(title: AppLocalizations.of(context).logDisputeAppBarTitle),
      body: Stack(
        children: [
          Column(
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
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).logDisputeHeaderPrefix,
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).logDisputeHeaderHighlight,
                          style: AppTextStyleSU.semiBold24(
                            AppColors.blueSegment,
                          ),
                        ),
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).logDisputeHeaderSuffix,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),

                  // 2. Incident Timeline Label
                  RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).logDisputeIncidentTimelineLabel,
                        ),
                        const TextSpan(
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
                      AppLocalizations.of(context).logDisputeAddIncident,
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
                      children: [
                        TextSpan(
                          text: AppLocalizations.of(
                            context,
                          ).logDisputeAttachEvidenceLabel,
                        ),
                        const TextSpan(
                          text: '*',
                          style: TextStyle(color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  if (_incidents.first.evidenceFiles.isEmpty)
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
                                    AppLocalizations.of(
                                      context,
                                    ).logDisputeEvidenceTitle,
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
                                AppLocalizations.of(
                                  context,
                                ).logDisputeUploadCaptureEvidence,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).logDisputeEvidenceFileTypes,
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
                        ...List.generate(_incidents[0].evidenceFiles.length, (
                          index,
                        ) {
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
                                        File(
                                          _incidents[0]
                                              .evidenceFiles[index]
                                              .path,
                                        ),
                                      ),
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                Positioned(
                                  top: -6,
                                  right: -6,
                                  child: GestureDetector(
                                    onTap: () => _removeEvidence(0, index),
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
              text: AppLocalizations.of(context).continueButton,
              isDisabled: !_isFormValid,
              onPressed: _onContinuePressed,
              height: 50.h,
              borderRadius: BorderRadius.circular(16.r),
            ),
          ),
        ],
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: _allFocusNodes()),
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
              // Time TextField (e.g. 10:30 AM)
              SizedBox(
                width: 120.w,
                child: TextField(
                  controller: incident.timeController,
                  focusNode: incident.timeFocusNode,
                  textInputAction: TextInputAction.next,
                  onSubmitted: (_) {
                    FocusScope.of(
                      context,
                    ).requestFocus(incident.descriptionFocusNode);
                  },
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: AppLocalizations.of(context).logDisputeTimeHint,
                    hintStyle: AppTextStyleSU.regular18(
                      AppColors.subTextColor2,
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 14,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.backButtonBorderColor,
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: const BorderSide(
                        color: AppColors.backButtonBorderColor,
                      ),
                    ),
                  ),
                  style: AppTextStyleSU.regular16(AppColors.primaryColor),
                  textAlign: TextAlign.center,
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
                              ? AppLocalizations.of(context).logDisputeDatePlaceholder
                              : "${incident.date!.day}/${incident.date!.month}/${incident.date!.year}",
                          style: AppTextStyleSU.regular18(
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
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.backButtonBorderColor),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: TextField(
                  controller: incident.controller,
                  focusNode: incident.descriptionFocusNode,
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
                    hintText: AppLocalizations.of(context).logDisputeDescribeIncidentHint,
                    hintStyle: AppTextStyleSU.regular18(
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
          // const SizedBox(height: 12),
          // Text(
          //   'Attach evidence (photo, video or audio)',
          //   style: AppTextStyleSU.regular14(AppColors.subTextColor2),
          // ),
          // const SizedBox(height: 8),
          // Wrap(
          //   spacing: 8,
          //   runSpacing: 8,
          //   children: [
          //     ...List.generate(incident.evidenceFiles.length, (fi) {
          //       final file = incident.evidenceFiles[fi];
          //       final path = file.path;
          //       final isImage = path.toLowerCase().endsWith('.jpg') ||
          //           path.toLowerCase().endsWith('.jpeg') ||
          //           path.toLowerCase().endsWith('.png') ||
          //           path.toLowerCase().endsWith('.gif') ||
          //           path.toLowerCase().endsWith('.webp');
          //       return Stack(
          //         clipBehavior: Clip.none,
          //         children: [
          //           Container(
          //             width: 56,
          //             height: 56,
          //             decoration: BoxDecoration(
          //               borderRadius: BorderRadius.circular(8),
          //               color: Colors.grey.shade200,
          //               image: isImage
          //                   ? DecorationImage(
          //                       image: FileImage(File(path)),
          //                       fit: BoxFit.cover,
          //                     )
          //                   : null,
          //             ),
          //             child: isImage
          //                 ? null
          //                 : const Icon(Icons.attach_file, color: AppColors.subTextColor2),
          //           ),
          //           Positioned(
          //             top: -4,
          //             right: -4,
          //             child: GestureDetector(
          //               onTap: () => _removeEvidence(index, fi),
          //               child: const Icon(Icons.cancel, color: Colors.red, size: 20),
          //             ),
          //           ),
          //         ],
          //       );
          //     }),
          //     GestureDetector(
          //       onTap: () => _pickEvidence(),
          //       child: Container(
          //         width: 56,
          //         height: 56,
          //         decoration: BoxDecoration(
          //           color: Colors.white,
          //           borderRadius: BorderRadius.circular(8),
          //           border: Border.all(color: AppColors.backButtonBorderColor),
          //         ),
          //         child: const Icon(Icons.add, color: AppColors.subTextColor2),
          //       ),
          //     ),
          //   ],
          // ),
        ],
      ),
    );
  }

  void _navigateToConfirmation() {
    final incidentsPayload = <Map<String, String>>[];
    for (final inc in _incidents) {
      final iso = _toTimelineIso(inc);
      if (iso == null) continue;
      incidentsPayload.add({
        'timeline': iso,
        'description': inc.controller.text.trim(),
      });
    }
    final filePaths = <String>[];
    final fileIncidentIndices = <int>[];
    for (int i = 0; i < _incidents.length; i++) {
      for (final f in _incidents[i].evidenceFiles) {
        filePaths.add(f.path);
        fileIncidentIndices.add(i);
      }
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => SubmitDisputeScreen(
              coreIssue: widget.coreIssue,
              propertyId: widget.propertyId,
              disputedAgainstId: widget.disputedAgainstId,
              incidents: incidentsPayload,
              filePaths: filePaths,
              fileIncidentIndices: fileIncidentIndices,
            ),
      ),
    );
  }
}
