import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_cubit.dart';
import 'package:rypm_app/app_pages/documents/cubit/documents_state.dart';
import 'package:rypm_app/app_pages/documents/pages/government/government_id_view.dart';
import 'package:rypm_app/app_pages/personal_information/cubit/personal_information_cubit.dart';
import 'package:rypm_app/common_widget/app_common_button_container.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/common_widget/step_indicator.dart';
import 'package:rypm_app/routes/app_pages.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';
import 'package:rypm_app/utils/image_path.dart';
import 'package:rypm_app/utils/navigation.dart';
import 'package:rypm_app/utils/svg_icon.dart';

import '../../../../common_widget/app_loader.dart';
import '../../documents_view.dart';

class DocumentsNewPageView extends StatefulWidget {
  const DocumentsNewPageView({super.key});

  @override
  State<DocumentsNewPageView> createState() => _DocumentsNewPageViewState();
}

class _DocumentsNewPageViewState extends State<DocumentsNewPageView> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initializeDocuments();
  }

  Future<void> _initializeDocuments() async {
    context.read<DocumentsCubit>().init();
    await context.read<DocumentsCubit>().loadDocumentsFromAPI(context);

    setState(() {
      _isLoading = false;
    });
  }

  // ✅ Add this method to open the dialog
  void _openDocumentUploadDialog(GovernmentDocumentType documentType) {
    showDialog(
      context: context,
      barrierColor: Colors.black.withOpacity(0.5),
      builder: (context) {
        return CanadianIdUploadDialog(
          documentType: documentType,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: CommonAppbar(title: "Documents"),
        body: Center(child: AppLoader()),
      );
    }

    return Scaffold(
      appBar: CommonAppbar(
        title: "Government ID's",
      ),
      body: BlocBuilder<DocumentsCubit, DocumentsState>(
        builder: (context, state) {
          int canadianIdCount = _getCanadianIdCount(state);
          int secondaryIdCount = _getSecondaryIdCount(state);

          return Column(
            children: [
              Expanded(
                child: ListView(
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 16.h,
                  ),
                  children: [
                    // Canadian ID Row
                    DocRow2(
                      totalSteps: 1,
                      currentStep: canadianIdCount == 2 ? 1 : 0,
                      status: canadianIdCount == 2
                          ? DocumentStatus.verified
                          : DocumentStatus.required,
                      title: "Canadian ID",
                      onTileTap: () {
                        // ✅ Open dialog instead of navigating
                        _openDocumentUploadDialog(
                          GovernmentDocumentType.canadianId,
                        );
                      },
                      onIconTap: () {
                        // Open info dialog if needed
                        context.read<DocumentsCubit>().openIDInfo(
                          context,
                          documentType: GovernmentDocumentType.canadianId,
                        );
                      },
                      info: true,
                    ),
                    16.verticalSpace,

                    // Secondary ID Row
                    DocRow2(
                      totalSteps: 1,
                      currentStep: secondaryIdCount == 2 ? 1 : 0,
                      status: secondaryIdCount == 2
                          ? DocumentStatus.verified
                          : DocumentStatus.required,
                      title: "Secondary ID",
                      onTileTap: () {
                        // ✅ Open dialog instead of navigating
                        _openDocumentUploadDialog(
                          GovernmentDocumentType.secondaryId,
                        );
                      },
                      info: true,
                      onIconTap: () {
                        // Open info dialog if needed
                        context.read<DocumentsCubit>().openIDInfo(
                          context,
                          documentType: GovernmentDocumentType.secondaryId,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  int _getCanadianIdCount(DocumentsState state) {
    int count = 0;
    if (state.governmentIds?.canadianIdFront != null) count++;
    if (state.governmentIds?.canadianIdBack != null) count++;
    return count;
  }

  int _getSecondaryIdCount(DocumentsState state) {
    int count = 0;
    if (state.governmentIds?.secondaryIdFront != null) count++;
    if (state.governmentIds?.secondaryIdBack != null) count++;
    return count;
  }
}
