import 'dart:io';

import 'package:dropdown_button2/dropdown_button2.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:image_picker/image_picker.dart';
import 'package:revun/app_pages/roomates/screens/profile_camera.dart';
import 'package:revun/app_pages/settings/help_and_feedback/raise_ticket/cubit/support_ticket_cubit.dart';
import 'package:revun/app_pages/settings/help_and_feedback/raise_ticket/cubit/support_ticket_state.dart';
import 'package:revun/common_widget/app_common_button_container.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/keyboard_toolbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

enum _AttachmentType { image, video, audio }

class _TicketAttachment {
  final String path;
  final _AttachmentType type;

  _TicketAttachment({required this.path, required this.type});
}

class RaiseTicketScreen extends StatefulWidget {
  const RaiseTicketScreen({super.key});

  @override
  State<RaiseTicketScreen> createState() => _RaiseTicketScreenState();
}

class _RaiseTicketScreenState extends State<RaiseTicketScreen> {
  String? _selectedIssue;
  final ImagePicker _picker = ImagePicker();
  final List<_TicketAttachment> _attachments = [];
  final TextEditingController _descriptionController = TextEditingController();
  final FocusNode _descriptionFocusNode = FocusNode();
  bool _isKeyboardVisible = false;

  static const List<String> _issueTypes = [
    "App technical glitches or login errors",
    "I couldn't find what I was looking for",
    "ID verification or account access",
    "Payment, rent, or payout discrepancies",
    "Unresolved maintenance or vendor issues",
    'Lease agreement or document inquiries',
    'Report harassment or safety concerns',
    'Service quality or staff conduct complaint',
  ];

  @override
  void initState() {
    super.initState();
    _descriptionFocusNode.addListener(_onFocusChanged);
  }

  void _onFocusChanged() {
    final hasFocus = _descriptionFocusNode.hasFocus;
    if (hasFocus != _isKeyboardVisible) {
      setState(() => _isKeyboardVisible = hasFocus);
    }
  }

  @override
  void dispose() {
    _descriptionFocusNode.removeListener(_onFocusChanged);
    _descriptionFocusNode.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final imagePath = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (context) => ProfilePictureCameraView()),
    );
    // if (imagePath != null) _validateAndAddFile(XFile(imagePath), 0);

    // final List<XFile> images = await _picker.pickMu  ltiImage(imageQuality: 85);
    // if (images.isNotEmpty && mounted) {
    setState(() {
      // for (final x in images) {
      if (imagePath != null && imagePath.isNotEmpty) {
        _attachments.add(
          _TicketAttachment(path: imagePath, type: _AttachmentType.image),
        );
      }
      // }
    });
    // }
  }

  Future<void> _pickVideo() async {
    final XFile? video = await _picker.pickVideo(source: ImageSource.gallery);
    if (video != null && video.path.isNotEmpty && mounted) {
      setState(() {
        _attachments.add(
          _TicketAttachment(path: video.path, type: _AttachmentType.video),
        );
      });
    }
  }

  Future<void> _pickAudio() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.audio,
      allowMultiple: true,
    );
    if (result != null && result.files.isNotEmpty && mounted) {
      setState(() {
        for (final f in result.files) {
          if (f.path != null && f.path!.isNotEmpty) {
            _attachments.add(
              _TicketAttachment(path: f.path!, type: _AttachmentType.audio),
            );
          }
        }
      });
    }
  }

  void _showAttachmentOptions() {
    showModalBottomSheet<void>(
      context: context,
      builder:
          (context) => SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ListTile(
                    leading: const Icon(Icons.photo_library),
                    title: Text(AppLocalizations.of(context).raiseTicketPhotos),
                    onTap: () {
                      Navigator.pop(context);
                      _pickImages();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.videocam),
                    title: Text(AppLocalizations.of(context).raiseTicketVideo),
                    onTap: () {
                      Navigator.pop(context);
                      _pickVideo();
                    },
                  ),
                  ListTile(
                    leading: const Icon(Icons.audiotrack),
                    title: Text(AppLocalizations.of(context).raiseTicketAudio),
                    onTap: () {
                      Navigator.pop(context);
                      _pickAudio();
                    },
                  ),
                ],
              ),
            ),
          ),
    );
  }

  void _removeAttachment(int index) {
    setState(() => _attachments.removeAt(index));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).raiseTicketRaiseATicket,
      ),
      body: Stack(
        children: [
          Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context).raiseTicketRaiseATicket,
                    style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                  ),
                  SizedBox(height: 12.sp),
                  Text(
                    AppLocalizations.of(context).raiseTicketResolveSubtitle,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.5, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 32),

                  // Issue Type
                  _buildLabel(
                    AppLocalizations.of(context).raiseTicketIssueType,
                    isRequired: true,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 0),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.backButtonBorderColor,
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonFormField2<String>(
                      isExpanded: true,
                      style: AppTextStyleSU.regular18(AppColors.primaryText),
                      decoration: InputDecoration(
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 16,
                        ),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        errorBorder: InputBorder.none,
                        focusedErrorBorder: InputBorder.none,
                      ),
                      hint: Text(
                        AppLocalizations.of(context).raiseTicketSelectHint,
                        style: AppTextStyleSU.regular18(
                          AppColors.buttonDisabledColor,
                        ),
                      ),
                      value: _selectedIssue,
                      items: [
                        DropdownMenuItem(
                          value: 'All',
                          child: Row(
                            children: [
                              Icon(
                                _selectedIssue == 'All'
                                    ? Icons.check_box
                                    : Icons.check_box_outline_blank,
                                color: AppColors.primaryColor,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                AppLocalizations.of(context).raiseTicketAll,
                                style: AppTextStyleSU.regular18(
                                  AppColors.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        ..._issueTypes.map(
                          (e) => DropdownMenuItem(
                            value: e,
                            child: Text(
                              e,
                              style: AppTextStyleSU.regular18(
                                AppColors.primaryColor,
                              ),
                            ),
                          ),
                        ),
                      ],
                      selectedItemBuilder: (context) {
                        final allItems = ['All', ..._issueTypes];
                        return allItems
                            .map(
                              (item) => Align(
                                alignment: Alignment.centerLeft,
                                child: Text(
                                  item,
                                  style: AppTextStyleSU.regular18(
                                    AppColors.primaryColor,
                                  ),
                                ),
                              ),
                            )
                            .toList();
                      },
                      validator: (value) {
                        if (value == null) {
                          return AppLocalizations.of(
                            context,
                          ).raiseTicketSelectFeatureError;
                        }
                        return null;
                      },
                      onChanged: (val) => setState(() => _selectedIssue = val),
                      buttonStyleData: const ButtonStyleData(
                        padding: EdgeInsets.only(right: 8),
                      ),
                      iconStyleData: const IconStyleData(
                        icon: Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.subTextColor2,
                        ),
                        iconSize: 24,
                      ),
                      dropdownStyleData: DropdownStyleData(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(0),
                            topRight: Radius.circular(0),
                            bottomLeft: Radius.circular(4),
                            bottomRight: Radius.circular(4),
                          ),
                          color: Colors.white,
                        ),
                        elevation: 2,
                        // Add vertical gap between field and menu
                        offset: const Offset(0, -10),
                      ),
                      menuItemStyleData: const MenuItemStyleData(
                        padding: EdgeInsets.symmetric(horizontal: 16),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Description
                  _buildLabel(
                    AppLocalizations.of(context).raiseTicketDescription,
                    isRequired: true,
                  ),
                  const SizedBox(height: 8),
                  Stack(
                    alignment: Alignment.bottomRight,
                    children: [
                      TextField(
                        controller: _descriptionController,
                        focusNode: _descriptionFocusNode,
                        maxLines: 4,

                        style: AppTextStyleSU.regular18(AppColors.primaryColor),
                        decoration: InputDecoration(
                          contentPadding: const EdgeInsets.all(16),
                          hintText:
                              AppLocalizations.of(
                                context,
                              ).raiseTicketDescriptionHint,
                          hintStyle: AppTextStyleSU.regular18(
                            AppColors.buttonDisabledColor,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.backButtonBorderColor,
                            ),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: BorderSide(
                              color: AppColors.backButtonBorderColor,
                            ),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(8),
                            borderSide: const BorderSide(
                              color: AppColors.primaryColor,
                            ),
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
                            Icons
                                .filter_list, // Use your specific logo/icon here
                            size: 20,
                            color: AppColors.subTextColor2,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Add attachments (images, video, audio)
                  Text(
                    AppLocalizations.of(context).raiseTicketAddImage,
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ).copyWith(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 12),
                  if (_attachments.isNotEmpty)
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: [
                        ...List.generate(_attachments.length, (index) {
                          final a = _attachments[index];
                          return Stack(
                            clipBehavior: Clip.none,
                            children: [
                              _buildAttachmentThumbnail(a),
                              Positioned(
                                top: -6,
                                right: -6,
                                child: GestureDetector(
                                  onTap: () => _removeAttachment(index),
                                  child: Container(
                                    padding: const EdgeInsets.all(4),
                                    decoration: const BoxDecoration(
                                      color: AppColors.primaryColor,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      Icons.close,
                                      size: 14.sp,
                                      color: Colors.white,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          );
                        }),
                        GestureDetector(
                          onTap: _pickImages,
                          child: Container(
                            width: 80,
                            height: 80,
                            decoration: BoxDecoration(
                              color: const Color(0xFFF9FAFB),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.backButtonBorderColor,
                              ),
                            ),
                            child: const Icon(
                              Icons.add_photo_alternate_outlined,
                              color: AppColors.subTextColor2,
                            ),
                          ),
                        ),
                      ],
                    )
                  else
                    GestureDetector(
                      onTap: _pickImages,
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
                                    ).raiseTicketEvidence,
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
                                ).raiseTicketUploadEvidence,
                                style: AppTextStyleSU.semiBold18(
                                  AppColors.primaryColor,
                                ),
                              ),
                              8.verticalSpace,
                              Text(
                                AppLocalizations.of(
                                  context,
                                ).raiseTicketMediaTypesOnly,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),

          // Submit Button
          BlocConsumer<SupportTicketCubit, SupportTicketState>(
            listener: (context, state) {
              if (state.errorMessage != null &&
                  state.errorMessage!.isNotEmpty) {
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
                context.read<SupportTicketCubit>().clearError();
              }
            },
            builder: (context, state) {
              return Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: AppCommonButtonContainer(
                  text: AppLocalizations.of(context).raiseTicketSubmitTicket,
                  isLoading: state.isSubmitting,
                  onPressed: () async {
                    final issue = _selectedIssue;
                    final desc = _descriptionController.text.trim();
                    if (issue == null || issue.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(
                              context,
                            ).raiseTicketSelectIssueTypeError,
                          ),
                        ),
                      );
                      return;
                    }
                    if (desc.isEmpty) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            AppLocalizations.of(
                              context,
                            ).raiseTicketEnterDescriptionError,
                          ),
                        ),
                      );
                      return;
                    }
                    final filePaths =
                        _attachments.isEmpty
                            ? null
                            : _attachments.map((a) => a.path).toList();
                    final ticket = await context
                        .read<SupportTicketCubit>()
                        .createTicket(
                          issueTypes: [issue],
                          description: desc,
                          filePaths: filePaths,
                        );
                    if (context.mounted && ticket != null) {
                      Navigator.pop(context);
                    }
                  },
                  height: 50.h,
                  isDisabled: state.isSubmitting,
                  borderRadius: BorderRadius.circular(16.r),
                ),
              );
            },
          ),
        ],
          ),
          if (_isKeyboardVisible)
            Positioned(
              left: 0,
              right: 0,
              bottom: MediaQuery.of(context).viewInsets.bottom,
              child: KeyboardToolbar(focusNodes: [_descriptionFocusNode]),
            ),
        ],
      ),
    );
  }

  Widget _buildAttachmentThumbnail(_TicketAttachment a) {
    const double size = 80;
    switch (a.type) {
      case _AttachmentType.image:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            image: DecorationImage(
              image: FileImage(File(a.path)),
              fit: BoxFit.cover,
            ),
          ),
        );
      case _AttachmentType.video:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.backButtonBorderColor.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.backButtonBorderColor),
          ),
          child: const Icon(
            Icons.videocam,
            size: 32,
            color: AppColors.subTextColor2,
          ),
        );
      case _AttachmentType.audio:
        return Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.backButtonBorderColor.withValues(alpha: 0.3),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.backButtonBorderColor),
          ),
          child: const Icon(
            Icons.audiotrack,
            size: 32,
            color: AppColors.subTextColor2,
          ),
        );
    }
  }

  Widget _buildLabel(String text, {bool isRequired = false}) {
    return RichText(
      text: TextSpan(
        text: text,
        style: AppTextStyleSU.regular16(
          AppColors.subTextColor2,
        ).copyWith(fontWeight: FontWeight.w500),
        children: [
          if (isRequired)
            const TextSpan(text: '*', style: TextStyle(color: Colors.red)),
        ],
      ),
    );
  }
}
