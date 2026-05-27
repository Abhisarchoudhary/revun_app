import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:revun/api/api_service/auth_services.dart';
import 'package:revun/app_pages/signup_with_resume/resume_parsed_data_store.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/common_widget/show_app_message.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:url_launcher/url_launcher.dart';

///Created by Lovepreet Singh on 14/04/26

enum _ResumeState { idle, uploaded, analyzing, analyzed }

class SignupWithResume extends StatefulWidget {
  const SignupWithResume({super.key});

  @override
  State<SignupWithResume> createState() => _SignupWithResumeState();
}

class _SignupWithResumeState extends State<SignupWithResume> {
  final ValueNotifier<_ResumeState> _state = ValueNotifier(_ResumeState.idle);
  final ValueNotifier<double> _progress = ValueNotifier(0.0);
  final ValueNotifier<bool> _termsAccepted = ValueNotifier(false);
  final ValueNotifier<bool> _isUploading = ValueNotifier(false);

  String _fileName = '';

  @override
  void dispose() {
    _state.dispose();
    _progress.dispose();
    _termsAccepted.dispose();
    _isUploading.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['pdf', 'docx', 'doc'],
    );

    if (result == null || result.files.isEmpty) return;

    final picked = result.files.first;
    final path = picked.path;
    if (path == null) {
      ShowAppMessage.showToast(
        'Could not read the selected file.',
        type: ToastType.error,
      );
      return;
    }

    _isUploading.value = true;
    try {
      final response = await AuthServices.uploadJobseekerResume(File(path));
      if (response != null &&
          (response['status'] == true || response['success'] == true)) {
        final data = response['data'];
        if (data is Map<String, dynamic>) {
          ResumeParsedDataStore.resumeId = data['id']?.toString();
          final parsed = data['parsed_data'];
          if (parsed is Map<String, dynamic>) {
            ResumeParsedDataStore.data = ResumeParsedData.fromJson(parsed);
          }
        }
        _fileName = picked.name;
        _state.value = _ResumeState.uploaded;
      }
    } finally {
      _isUploading.value = false;
    }
  }

  Future<void> _openExternalDrive({
    required String appUri,
    required String webUri,
  }) async {
    final appUrl = Uri.parse(appUri);
    if (await canLaunchUrl(appUrl)) {
      await launchUrl(appUrl, mode: LaunchMode.externalApplication);
      return;
    }
    await launchUrl(
      Uri.parse(webUri),
      mode: LaunchMode.externalApplication,
    );
  }

  Future<void> _showChooseFileSheet() async {
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.r)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(20.w, 12.h, 20.w, 24.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40.w,
                    height: 4.h,
                    decoration: BoxDecoration(
                      color: AppColors.disableButtonColor,
                      borderRadius: BorderRadius.circular(4.r),
                    ),
                  ),
                ),
                24.verticalSpace,
                Text(
                  'Choose a file',
                  style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
                ),
                20.verticalSpace,
                Row(
                  children: [
                    _buildFileSourceOption(
                      assetPath: 'assets/svg_icons/one_drive.svg',
                      label: 'One Drive',
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _openExternalDrive(
                          appUri: 'ms-onedrive://',
                          webUri: 'https://onedrive.live.com/',
                        );
                      },
                    ),
                    24.horizontalSpace,
                    _buildFileSourceOption(
                      assetPath: 'assets/svg_icons/google_drive.svg',
                      label: 'Google Drive',
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _openExternalDrive(
                          appUri: 'googledrive://',
                          webUri: 'https://drive.google.com/',
                        );
                      },
                    ),
                    24.horizontalSpace,
                    _buildFileSourceOption(
                      assetPath: 'assets/svg_icons/my_files.svg',
                      label: 'My Files',
                      onTap: () {
                        Navigator.of(sheetContext).pop();
                        _pickFile();
                      },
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

  Widget _buildFileSourceOption({
    required String assetPath,
    required String label,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(assetPath, width: 50.w, height: 50.w),
          8.verticalSpace,
          Text(
            label,
            style: AppTextStyleSU.regular14(AppColors.primaryColor),
          ),
        ],
      ),
    );
  }

  void _removeFile() {
    if (_state.value == _ResumeState.idle) return;
    _fileName = '';
    _state.value = _ResumeState.idle;
    _progress.value = 0.0;
    _termsAccepted.value = false;
    ResumeParsedDataStore.clear();
  }

  Future<void> _analyzeResume() async {
    _state.value = _ResumeState.analyzing;

    final resumeId = ResumeParsedDataStore.resumeId;
    final analysisFuture = resumeId != null && resumeId.isNotEmpty
        ? AuthServices.getJobseekerResume(resumeId)
        : Future<Map<String, dynamic>?>.value(null);

    for (int i = 0; i <= 100; i += 5) {
      await Future.delayed(const Duration(milliseconds: 100));
      if (_state.value != _ResumeState.analyzing) return;
      _progress.value = i / 100;
    }

    final analysisResponse = await analysisFuture;
    if (!mounted) return;
    if (_state.value != _ResumeState.analyzing) return;

    if (analysisResponse != null) {
      final data = analysisResponse['data'];
      if (data is Map<String, dynamic>) {
        ResumeParsedDataStore.resumeId =
            (data['id'] ?? ResumeParsedDataStore.resumeId)?.toString();
        final parsed = data['parsed_data'];
        if (parsed is Map<String, dynamic>) {
          ResumeParsedDataStore.data = ResumeParsedData.fromJson(parsed);
        }
      }
    }

    _progress.value = 0.875;
    _state.value = _ResumeState.analyzed;
  }

  void _onContinue() {
    final currentState = _state.value;

    if (currentState == _ResumeState.uploaded) {
      _analyzeResume();
      return;
    }

    if (currentState == _ResumeState.analyzed) {
      if (!_termsAccepted.value) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Agree to our Terms and conditions to proceed',
              style: AppTextStyleSU.regular14(Colors.white),
            ),
            backgroundColor: AppColors.primaryColor.withValues(alpha: 0.3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16.r),
            ),
            padding: const EdgeInsets.all(20),
            margin: EdgeInsets.symmetric(horizontal: 16.w, vertical: 140.h),
          ),
        );
        return;
      }
      final parsedEmail = ResumeParsedDataStore.data?.email ?? '';
      Navigator.of(context).pushNamed(
        AppRoutes.resumeEmailVerification,
        arguments: {'email': parsedEmail},
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(title: ""),
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          20.verticalSpace,
                          _buildTitle(),
                          32.verticalSpace,
                          _buildProgressSection(),
                          32.verticalSpace,
                          _buildCardSection(),
                        ],
                      ),
                    ),
                  ),
                ),
                _buildBottomCTA(),
              ],
            ),
            ValueListenableBuilder<bool>(
              valueListenable: _isUploading,
              builder: (_, uploading, __) {
                if (!uploading) return const SizedBox.shrink();
                return Container(
                  color: Colors.black.withValues(alpha: 0.2),
                  alignment: Alignment.center,
                  child: const CircularProgressIndicator(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            children: [
              TextSpan(
                text: 'Sign up with ',
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              TextSpan(
                text: 'Resume',
                style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
              ),
            ],
          ),
        ),
        16.verticalSpace,
        Text(
          'We will parse your resume and will create your profile automatically.',
          style: AppTextStyleSU.regular16(
            AppColors.secondaryText,
            textHeight: 1.4,
          ),
        ),
      ],
    );
  }

  Widget _buildProgressSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Estimated completion time: ',
              style: AppTextStyleSU.regular14(AppColors.secondaryText),
            ),
            Text(
              '2\u20134 minutes',
              style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
            ),
          ],
        ),
        24.verticalSpace,
        ValueListenableBuilder<double>(
          valueListenable: _progress,
          builder: (_, progress, __) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(6.r),
                  child: LinearProgressIndicator(
                    value: progress,
                    minHeight: 4.h,
                    backgroundColor: AppColors.disableButtonColor,
                    valueColor: AlwaysStoppedAnimation<Color>(
                      AppColors.primaryColor,
                    ),
                  ),
                ),
                16.verticalSpace,
                Text(
                  '${(progress * 100).toStringAsFixed(progress == 0 ? 0 : 1)}% complete',
                  style: AppTextStyleSU.regular16(AppColors.secondaryText),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildCardSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(left: 4.w, bottom: 16.h),
          child: Text(
            'Auto-fill from your resume',
            style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
          ),
        ),
        ValueListenableBuilder<_ResumeState>(
          valueListenable: _state,
          builder: (_, state, __) {
            switch (state) {
              case _ResumeState.idle:
                return _buildUploadCard();
              case _ResumeState.uploaded:
                return _buildUploadedCard();
              case _ResumeState.analyzing:
                return _buildAnalyzingCard();
              case _ResumeState.analyzed:
                return _buildAnalyzedCard();
            }
          },
        ),
        Padding(
          padding: EdgeInsets.fromLTRB(4.w, 16.h, 4.w, 24.h),
          child: RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular14(AppColors.secondaryText),
              children: [
                const TextSpan(text: 'Auto-fill can save you '),
                TextSpan(
                  text: 'over 50% ',
                  style: AppTextStyleSU.semiBold14(AppColors.secondaryText),
                ),
                const TextSpan(text: 'of the time.'),
              ],
            ),
          ),
        ),
        // Action icons (re-upload + trash) - only in idle/uploaded states
        ValueListenableBuilder<_ResumeState>(
          valueListenable: _state,
          builder: (_, state, __) {
            if (state == _ResumeState.idle || state == _ResumeState.uploaded) {
              return Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      GestureDetector(
                        onTap: () {
                          if (_state.value == _ResumeState.idle) return;
                          _pickFile();
                        },
                        child: SizedBox(
                          width: 40.w,
                          height: 40.w,
                          child: SvgPicture.string(
                            '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M12.7142 14.8537L8.22027 19.2825C7.25991 20.2263 7.25991 21.763 8.22027 22.7069L12.7265 27.1356C13.6869 28.0795 15.2506 28.0795 16.2109 27.1356L20.7172 22.719C21.6775 21.7751 21.6775 20.2384 20.7172 19.2946L16.1986 14.8416C15.2259 13.8978 13.6746 13.8978 12.7142 14.8537ZM10.8305 20.1295L13.6007 17.4069C14.0809 16.935 14.8566 16.935 15.3491 17.4069L18.107 20.1174C18.5872 20.5893 18.5872 21.3516 18.107 21.8235L15.3367 24.5461C14.8566 25.0181 14.0809 25.0181 13.5884 24.5461L10.8305 21.8477C10.3503 21.3758 10.3503 20.6014 10.8305 20.1295ZM29.2496 13.4137C27.0949 11.2841 24.2508 10.2192 21.419 10.2192V9.2149C21.419 8.13796 20.0893 7.59344 19.3136 8.35577L17.0728 10.5701C16.5926 11.0421 16.5926 11.8044 17.0728 12.2763L19.3259 14.4907C20.0893 15.253 21.419 14.7206 21.419 13.6437V12.6393C23.9061 12.6393 26.3808 13.68 28.1292 15.7975C30.6532 18.8468 30.6532 23.3845 28.1292 26.4338C26.3808 28.5393 23.9061 29.5799 21.419 29.5799C20.4586 29.5799 19.5106 29.4226 18.5995 29.108C18.1562 28.9628 17.6761 29.0959 17.3436 29.4226C16.728 30.0276 16.925 31.1046 17.7623 31.3829C18.9442 31.7943 20.1754 32 21.419 32C24.2508 32 27.0949 30.9352 29.2496 28.8055C33.5835 24.5582 33.5835 17.661 29.2496 13.4137Z" fill="#9AA2B0"/>
</svg>
''',
                            color:
                                state == _ResumeState.idle
                                    ? AppColors.disableButtonColor
                                    : AppColors.primaryColor,
                          ),
                        ),
                      ),
                      32.horizontalSpace,
                      GestureDetector(
                        onTap: _removeFile,
                        child: SizedBox(
                          width: 40.w,
                          height: 40.w,
                          child: SvgPicture.string(
                            '''<svg width="40" height="40" viewBox="0 0 40 40" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M16.5 9.5H23.5M9.5 13H30.5M28.1667 13L27.3485 25.2725C27.2257 27.1138 27.1644 28.0344 26.7667 28.7325C26.4166 29.3471 25.8884 29.8412 25.2519 30.1496C24.529 30.5 23.6063 30.5 21.7609 30.5H18.2391C16.3937 30.5 15.471 30.5 14.7481 30.1496C14.1115 29.8412 13.5834 29.3471 13.2333 28.7325C12.8356 28.0344 12.7743 27.1138 12.6515 25.2725L11.8333 13M17.6667 18.25V24.0833M22.3333 18.25V24.0833" stroke="#9AA2B0" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
                            color:
                                state == _ResumeState.idle
                                    ? AppColors.disableButtonColor
                                    : AppColors.primaryColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  16.verticalSpace,
                  // Sign up manually button
                  GestureDetector(
                    onTap: () {
                      Navigator.pushNamed(
                        context,
                        AppRoutes.manualEmailSignup,
                      );
                    },
                    child: Container(
                      width: double.infinity,
                      height: 50.h,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16.r),
                        border: Border.all(
                          color: AppColors.newPrimaryColor,
                          width: 1.5,
                        ),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        'Sign up manually',
                        style: AppTextStyleSU.semiBold18(
                          AppColors.newPrimaryColor,
                        ),
                      ),
                    ),
                  ),
                  16.verticalSpace,
                ],
              );
            }
            return const SizedBox.shrink();
          },
        ),
      ],
    );
  }

  Widget _buildUploadCard() {
    return GestureDetector(
      onTap: _showChooseFileSheet,
      child: Container(
        width: double.infinity,
        height: 204.h,
        decoration: BoxDecoration(
          color: const Color(0xFFF9FAFB),
          borderRadius: BorderRadius.circular(16.r),
          border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            SvgPicture.string(
              '''<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M19.8062 32.0013H35.0443M19.8062 38.0965H41.1395M19.8062 44.1918H28.949M50.2824 47.2394V25.9061L35.0443 10.668H19.8062C18.1896 10.668 16.6393 11.3101 15.4962 12.4532C14.3531 13.5963 13.7109 15.1466 13.7109 16.7632V47.2394C13.7109 48.856 14.3531 50.4063 15.4962 51.5494C16.6393 52.6925 18.1896 53.3346 19.8062 53.3346H44.1871C45.8037 53.3346 47.354 52.6925 48.4971 51.5494C49.6402 50.4063 50.2824 48.856 50.2824 47.2394Z" stroke="#001D3D" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>
<path d="M35.0469 10.668V19.8108C35.0469 21.4274 35.6891 22.9777 36.8321 24.1208C37.9752 25.2639 39.5256 25.9061 41.1421 25.9061H50.285" stroke="#001D3D" stroke-width="3.2" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
              height: 64.h,
              width: 64.w,
            ),
            17.verticalSpace,
            Text(
              'Upload your resume',
              style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
            ),
            8.verticalSpace,
            Text(
              'PDF, DOCX, DOC',
              style: AppTextStyleSU.regular16(AppColors.primaryColor),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildUploadedCard() {
    return Container(
      width: double.infinity,
      height: 204.h,
      decoration: BoxDecoration(
        color: const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: AppColors.fieldBorderColor, width: 1.5),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          SvgPicture.string(
            '''<svg width="64" height="64" viewBox="0 0 64 64" fill="none" xmlns="http://www.w3.org/2000/svg">
<path d="M31.5456 48.6654C40.7503 48.6654 48.2122 41.2034 48.2122 31.9987C48.2122 22.794 40.7503 15.332 31.5456 15.332C22.3408 15.332 14.8789 22.794 14.8789 31.9987C14.8789 41.2034 22.3408 48.6654 31.5456 48.6654Z" fill="#F9FAFB"/>
<path d="M24.0456 31.9987L29.0456 36.9987L39.0456 26.9987M48.2122 31.9987C48.2122 41.2034 40.7503 48.6654 31.5456 48.6654C22.3408 48.6654 14.8789 41.2034 14.8789 31.9987C14.8789 22.794 22.3408 15.332 31.5456 15.332C40.7503 15.332 48.2122 22.794 48.2122 31.9987Z" stroke="#5EA500" stroke-width="3" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
''',
          ),
          17.verticalSpace,
          Text(
            'Resume Uploaded',
            style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
          ),
          8.verticalSpace,
          Text(
            _fileName,
            style: AppTextStyleSU.regular16(AppColors.primaryColor),
          ),
        ],
      ),
    );
  }

  Widget _buildAnalyzingCard() {
    return Container(
      width: double.infinity,
      height: 300.h,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF0F4FF),
            Color(0xFFFFF8E1),
            Color(0xFFE8F5E9),
            Color(0xFFFCE4EC),
          ],
        ),
      ),
      padding: EdgeInsets.all(24.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEAF1FF).withValues(alpha: 0.2),
                  borderRadius: BorderRadius.circular(100),
                  border: Border.all(
                    width: 2,
                    color: const Color(0xFFFFFFFF).withValues(alpha: 0.4),
                  ),
                ),
                child: SvgPicture.string(
                  '''<svg width="36" height="36" viewBox="0 0 36 36" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="36" height="36" rx="18" fill="#EBF1FF" fill-opacity="0.2"/>
<path d="M17.1078 8.65342C17.3836 7.7822 18.6164 7.78219 18.8922 8.65341L20.6315 14.1489C20.8154 14.7297 21.2703 15.1846 21.8511 15.3685L27.3466 17.1078C28.2178 17.3836 28.2178 18.6164 27.3466 18.8922L21.8511 20.6315C21.2703 20.8154 20.8154 21.2703 20.6315 21.8511L18.8922 27.3466C18.6164 28.2178 17.3836 28.2178 17.1078 27.3466L15.3685 21.8511C15.1846 21.2703 14.7297 20.8154 14.1489 20.6315L8.65342 18.8922C7.7822 18.6164 7.78219 17.3836 8.65341 17.1078L14.1489 15.3685C14.7297 15.1846 15.1846 14.7297 15.3685 14.1489L17.1078 8.65342Z" fill="#001D3D"/>
<circle cx="26" cy="26" r="2" fill="#001D3D"/>
</svg>
''',
                ),
              ),
              8.horizontalSpace,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Analyzing your resume',
                      style: AppTextStyleSU.regular24(AppColors.primaryColor),
                    ),
                    Text(
                      _fileName,
                      style: AppTextStyleSU.regular16(AppColors.primaryColor),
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

  Widget _buildAnalyzedCard() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 24.w, vertical: 32.h),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.r),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFF0F4FF),
            Color(0xFFFFF8E1),
            Color(0xFFE8F5E9),
            Color(0xFFFCE4EC),
          ],
        ),
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: const Color(0xFFEAF1FF).withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(100),
              border: Border.all(
                width: 2,
                color: const Color(0xFFFFFFFF).withValues(alpha: 0.4),
              ),
            ),
            child: SvgPicture.string(
              '''<svg width="36" height="36" viewBox="0 0 36 36" fill="none" xmlns="http://www.w3.org/2000/svg">
<rect width="36" height="36" rx="18" fill="#EBF1FF" fill-opacity="0.2"/>
<path d="M17.1078 8.65342C17.3836 7.7822 18.6164 7.78219 18.8922 8.65341L20.6315 14.1489C20.8154 14.7297 21.2703 15.1846 21.8511 15.3685L27.3466 17.1078C28.2178 17.3836 28.2178 18.6164 27.3466 18.8922L21.8511 20.6315C21.2703 20.8154 20.8154 21.2703 20.6315 21.8511L18.8922 27.3466C18.6164 28.2178 17.3836 28.2178 17.1078 27.3466L15.3685 21.8511C15.1846 21.2703 14.7297 20.8154 14.1489 20.6315L8.65342 18.8922C7.7822 18.6164 7.78219 17.3836 8.65341 17.1078L14.1489 15.3685C14.7297 15.1846 15.1846 14.7297 15.3685 14.1489L17.1078 8.65342Z" fill="#001D3D"/>
<circle cx="26" cy="26" r="2" fill="#001D3D"/>
</svg>
''',
            ),
          ),
          8.horizontalSpace,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Resume Analyzed!',
                  style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                ),
                Text(
                  _fileName,
                  style: AppTextStyleSU.regular16(AppColors.primaryColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomCTA() {
    return ValueListenableBuilder<_ResumeState>(
      valueListenable: _state,
      builder: (_, state, __) {
        return Container(
          padding: EdgeInsets.fromLTRB(16.w, 12.h, 16.w, 42.h),
          color: Colors.white,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // T&C checkbox - only for analyzing/analyzed states
              if (state == _ResumeState.analyzing ||
                  state == _ResumeState.analyzed)
                _buildTermsCheckbox(),
              // Continue button
              _buildContinueButton(state),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTermsCheckbox() {
    return ValueListenableBuilder<bool>(
      valueListenable: _termsAccepted,
      builder: (_, accepted, __) {
        return Padding(
          padding: EdgeInsets.only(bottom: 12.h),
          child: GestureDetector(
            onTap: () => _termsAccepted.value = !_termsAccepted.value,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 24.w,
                  height: 24.w,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(3.r),
                    border:
                        accepted
                            ? null
                            : Border.all(
                              color: AppColors.primaryColor,
                              width: 1.5,
                            ),
                    color: accepted ? AppColors.newPrimaryColor : null,
                  ),
                  child:
                      accepted
                          ? Icon(Icons.check, color: Colors.white, size: 16.sp)
                          : null,
                ),
                8.horizontalSpace,
                Expanded(
                  child: RichText(
                    text: TextSpan(
                      style: AppTextStyleSU.regular14(AppColors.primaryColor),
                      children: [
                        const TextSpan(text: 'By selecting '),
                        TextSpan(
                          text: 'Agree and continue',
                          style: AppTextStyleSU.semiBold14(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                        const TextSpan(text: ', I agree to Revun\'s '),
                        TextSpan(
                          text: 'terms of services',
                          style: AppTextStyleSU.semiBold14(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                        const TextSpan(text: ' and '),
                        TextSpan(
                          text: 'privacy policy',
                          style: AppTextStyleSU.semiBold14(
                            AppColors.newPrimaryColor,
                          ),
                        ),
                      ],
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

  Widget _buildContinueButton(_ResumeState state) {
    return ValueListenableBuilder<bool>(
      valueListenable: _termsAccepted,
      builder: (_, accepted, __) {
        final bool enabled =
            state == _ResumeState.uploaded ||
            (state == _ResumeState.analyzed && accepted);

        return GestureDetector(
          onTap: enabled ? _onContinue : () => _onContinue(),
          child: Container(
            width: double.infinity,
            height: 50.h,
            decoration: BoxDecoration(
              color:
                  enabled
                      ? AppColors.newPrimaryColor
                      : AppColors.disableButtonColor,
              borderRadius: BorderRadius.circular(16.r),
            ),
            alignment: Alignment.center,
            child: Text(
              'Continue',
              style: AppTextStyleSU.semiBold18(
                enabled ? Colors.white : AppColors.disableButtonTextColor,
              ),
            ),
          ),
        );
      },
    );
  }
}
