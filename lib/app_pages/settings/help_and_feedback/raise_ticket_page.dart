import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:image_picker/image_picker.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class RaiseTicketScreen extends StatefulWidget {
  const RaiseTicketScreen({super.key});

  @override
  State<RaiseTicketScreen> createState() => _RaiseTicketScreenState();
}

class _RaiseTicketScreenState extends State<RaiseTicketScreen> {
  String? _selectedIssue;
  final ImagePicker _picker = ImagePicker();
  XFile? _selectedImage;

  Future<void> _pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() => _selectedImage = image);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            size: 20,
            color: AppColors.primaryColor,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Raise a ticket',
          style: AppTextStyleSU.regular18(AppColors.primaryColor),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Raise a ticket',
                    style: AppTextStyleSU.bold24(AppColors.primaryColor),
                  ),
                   SizedBox(height: 12.sp),
                  Text(
                    'We give our best to resolve any issues you have on our app.',
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ).copyWith(height: 1.5, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(height: 32),

                  // Issue Type
                  _buildLabel('Issue type', isRequired: true),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    decoration: BoxDecoration(
                      border: Border.all(
                        color: AppColors.primaryColor.withOpacity(0.2),
                      ),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: _selectedIssue,
                        hint: Text(
                          '--Select--',
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                        ),
                        isExpanded: true,
                        icon: const Icon(
                          Icons.keyboard_arrow_down,
                          color: AppColors.primaryColor,
                        ),
                        items:
                            [
                                  'ID verification or account access',
                                  'Payments',
                                  'Technical Issue',
                                ]
                                .map(
                                  (e) => DropdownMenuItem(
                                    value: e,
                                    child: Text(
                                      e,
                                      style: AppTextStyleSU.regular16(
                                        AppColors.primaryColor,
                                      ),
                                    ),
                                  ),
                                )
                                .toList(),
                        onChanged:
                            (val) => setState(() => _selectedIssue = val),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Description
                  _buildLabel('Description', isRequired: true),
                  const SizedBox(height: 8),
                  TextField(
                    maxLines: 4,
                    style: AppTextStyleSU.regular16(AppColors.primaryColor),
                    decoration: InputDecoration(
                      hintText: 'Add more details about the issue',
                      hintStyle: AppTextStyleSU.regular16(
                        AppColors.primaryColor.withOpacity(0.5),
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
                          color: AppColors.primaryColor.withOpacity(0.1),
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

                  const SizedBox(height: 24),

                  // Add Image
                  Text(
                    'Add image',
                    style: AppTextStyleSU.regular16(
                      AppColors.subTextColor2,
                    ).copyWith(fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      if (_selectedImage != null)
                        Container(
                          width: 80,
                          height: 80,
                          margin: const EdgeInsets.only(right: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            image: DecorationImage(
                              image: FileImage(File(_selectedImage!.path)),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),

                      GestureDetector(
                        onTap: _pickImage,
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
                  ),
                ],
              ),
            ),
          ),

          // Submit Button
            Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 24),
                child: AppCommonButtonContainer(
                  text: "Submit ticket",
                  onPressed: () {
                    
                  },
                  height: 50.h,
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
        ],
      ),
    );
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
