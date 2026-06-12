import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/create_dispute/cubit/create_dispute_cubit.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/create_dispute/cubit/create_dispute_state.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/logged_case_details.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class SubmitDisputeScreen extends StatefulWidget {
  final String coreIssue;
  final String propertyId;
  final String disputedAgainstId;
  final List<Map<String, String>> incidents;
  final List<String> filePaths;
  final List<int> fileIncidentIndices;

  const SubmitDisputeScreen({
    super.key,
    required this.coreIssue,
    required this.propertyId,
    required this.disputedAgainstId,
    required this.incidents,
    required this.filePaths,
    required this.fileIncidentIndices,
  });

  @override
  State<SubmitDisputeScreen> createState() => _SubmitDisputeScreenState();
}

class _SubmitDisputeScreenState extends State<SubmitDisputeScreen> {
  bool _isDeclarationChecked = false;

  Future<void> _submitCase() async {
    if (!_isDeclarationChecked) return;
    final cubit = context.read<CreateDisputeCubit>();
    final result = await cubit.submitCase(
      coreIssue: widget.coreIssue,
      propertyId: widget.propertyId,
      disputedAgainstId: widget.disputedAgainstId,
      incidents: widget.incidents,
      declarationAccepted: _isDeclarationChecked,
      filePaths: widget.filePaths,
      fileIncidentIndices: widget.fileIncidentIndices,
    );
    if (!mounted) return;
    if (result != null && result.id != null) {
      int removed = 0;
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => LoggedCaseDetailsScreen(caseId: result.id!),
        ),
        (route) => removed++ >= 2,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CreateDisputeCubit, CreateDisputeState>(
      buildWhen: (prev, current) => prev.isSubmitting != current.isSubmitting,
      builder: (context, state) {
        final isSubmitting = state.isSubmitting;
        return Scaffold(
          appBar: CommonAppbar(
            title: AppLocalizations.of(context).lodgeDisputeCaseTitle,
          ),
          body: Column(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24.0,
                    vertical: 10.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryColor,
                          ),
                          children: [
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).lodgeDisputeHeadingPart1,
                            ),
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).lodgeDisputeHeadingHighlight,
                              style: AppTextStyleSU.bold24(
                                AppColors.blueSegment,
                              ),
                            ),
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).lodgeDisputeHeadingPart2,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Padding(
                            padding: const EdgeInsets.only(top: 4.0),
                            child: SizedBox(
                              height: 25.h,
                              width: 25.w,
                              child: Checkbox(
                                value: _isDeclarationChecked,
                                onChanged:
                                    isSubmitting
                                        ? null
                                        : (bool? value) {
                                          setState(() {
                                            _isDeclarationChecked =
                                                value ?? false;
                                          });
                                        },
                                activeColor: AppColors.primaryColor,
                                checkColor: AppColors.textWhiteColor,
                                side: const BorderSide(
                                  color: AppColors.primaryColor,
                                  width: 2,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: GestureDetector(
                              onTap:
                                  isSubmitting
                                      ? null
                                      : () {
                                        setState(() {
                                          _isDeclarationChecked =
                                              !_isDeclarationChecked;
                                        });
                                      },
                              child: Text(
                                AppLocalizations.of(
                                  context,
                                ).lodgeDisputeDeclaration,
                                style: AppTextStyleSU.regular16(
                                  AppColors.primaryColor,
                                ).copyWith(height: 1.5),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: EdgeInsets.fromLTRB(16, 12, 16, 30),
                child: AppCommonButton(
                  text:
                      isSubmitting
                          ? AppLocalizations.of(context).lodgeDisputeSubmitting
                          : AppLocalizations.of(context).lodgeDisputeSubmitCase,
                  onPressed:
                      _isDeclarationChecked && !isSubmitting
                          ? _submitCase
                          : () {},
                  isDisabled: !_isDeclarationChecked || isSubmitting,
                  height: 50.h,
                  width: double.infinity,
                  borderRadius: BorderRadius.circular(16.r),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
