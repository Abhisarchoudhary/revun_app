import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/create_dispute/cubit/create_dispute_cubit.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/create_dispute/cubit/create_dispute_state.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/lodgeDispute_detail_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/logged_case_details.dart';
import 'package:revun/common_widget/app_common_button.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/dispute/dispute_case_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class DisputeCaseScreen extends StatefulWidget {
  const DisputeCaseScreen({super.key});

  @override
  State<DisputeCaseScreen> createState() => _DisputeCaseScreenState();
}

class _DisputeCaseScreenState extends State<DisputeCaseScreen> {
  bool _isDescriptionExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CreateDisputeCubit>().fetchDisputeCases();
    });
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider.value(
      value: context.read<CreateDisputeCubit>(),
      child: Scaffold(
        appBar: CommonAppbar(
          title: AppLocalizations.of(context).disputeIntroAppBarTitle,
        ),
        body: BlocConsumer<CreateDisputeCubit, CreateDisputeState>(
          listener: (context, state) {
            if (state.cases.isEmpty) {
              _isDescriptionExpanded = true;
            }
            if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.errorMessage!),
                  backgroundColor: Colors.red,
                ),
              );
              context.read<CreateDisputeCubit>().clearError();
            }
          },
          builder: (context, state) {
            return RefreshIndicator(
              onRefresh:
                  () => context.read<CreateDisputeCubit>().fetchDisputeCases(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Padding(
                  padding: const EdgeInsets.only(
                    left: 16.0,
                    right: 16,
                    top: 30.0,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: TextSpan(
                          style: AppTextStyleSU.semiBold24(
                            AppColors.primaryColor,
                          ).copyWith(height: 1.2),
                          children: [
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).disputeIntroHeadingHighlight,
                              style: AppTextStyleSU.semiBold24(
                                AppColors.blueSegment,
                              ),
                            ),
                            TextSpan(
                              text:
                                  AppLocalizations.of(
                                    context,
                                  ).disputeIntroHeadingRest,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      Center(
                        child: Container(
                          height: 150.h,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            image: DecorationImage(
                              image: AssetImage(ImagePath.disputeIcon),
                            ),
                            color: Colors.grey.shade50,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                      const SizedBox(height: 30),
                      Text(
                        AppLocalizations.of(context).disputeIntroTagline,
                        style: AppTextStyleSU.semiBold18(
                          AppColors.subTextColor2,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          AnimatedCrossFade(
                            firstChild: Text(
                              AppLocalizations.of(
                                context,
                              ).disputeIntroDescriptionIntro,
                              style: AppTextStyleSU.regular16(
                                AppColors.subTextColor2,
                                textHeight: 1.4,
                              ),
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                            ),
                            secondChild: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).disputeIntroDescriptionIntro,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.subTextColor2,
                                    textHeight: 1.4,
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  ).disputeIntroDescriptionDetail,
                                  style: AppTextStyleSU.regular16(
                                    AppColors.subTextColor2,
                                    textHeight: 1.4,
                                  ),
                                ),
                              ],
                            ),
                            crossFadeState:
                                _isDescriptionExpanded
                                    ? CrossFadeState.showSecond
                                    : CrossFadeState.showFirst,
                            duration: const Duration(milliseconds: 200),
                          ),
                          20.verticalSpace,
                          if (state.cases.isNotEmpty)
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _isDescriptionExpanded =
                                          !_isDescriptionExpanded;
                                    });
                                  },
                                  child: Text(
                                    _isDescriptionExpanded
                                        ? AppLocalizations.of(
                                          context,
                                        ).disputeIntroReadLess
                                        : AppLocalizations.of(
                                          context,
                                        ).disputeIntroReadMore,
                                    textAlign: TextAlign.center,
                                    style: AppTextStyleSU.medium16(
                                      AppColors.primaryColor,
                                      isUnderline: true,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      _buildCasesList(context, state),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
        bottomNavigationBar: Padding(
          padding: EdgeInsets.fromLTRB(16, 12, 16, 30),
          child: AppCommonButton(
            width: double.infinity,
            height: 50.h,
            text: AppLocalizations.of(context).disputeIntroLodgeCase,
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LodgeDisputeDetailsScreen(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildCasesList(BuildContext context, CreateDisputeState state) {
    // if (state.isLoadingCases && state.cases.isEmpty) {
    //   return const Center(
    //     child: Padding(
    //       padding: EdgeInsets.all(24.0),
    //       child: CircularProgressIndicator(),
    //     ),
    //   );
    // }
    if (state.cases.isEmpty) {
      return const SizedBox.shrink();
      // return Container(
      //   padding: const EdgeInsets.all(24),
      //   decoration: BoxDecoration(
      //     color: Colors.grey.shade100,
      //     borderRadius: BorderRadius.circular(12),
      //   ),
      //   child: Text(
      //     'No dispute cases yet. Tap "Lodge a case" to create one.',
      //     style: AppTextStyleSU.regular16(AppColors.subTextColor2),
      //   ),
      // );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context).disputeIntroYourCases,
          style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
        ),
        const SizedBox(height: 12),
        ListView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: state.cases.length + (state.hasMoreCases ? 1 : 0),
          itemBuilder: (context, index) {
            if (index == state.cases.length) {
              if (state.isLoadingMoreCases) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                );
              }
              _loadMoreIfNeeded(context);
              return const SizedBox.shrink();
            }
            final item = state.cases[index];
            return _CaseCard(
              item: item,
              onTap: () {
                if (item.id != null) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => LoggedCaseDetailsScreen(caseId: item.id!),
                    ),
                  );
                }
              },
            );
          },
        ),
      ],
    );
  }

  void _loadMoreIfNeeded(BuildContext context) {
    final cubit = context.read<CreateDisputeCubit>();
    final state = cubit.state;
    if (state.hasMoreCases && !state.isLoadingMoreCases) {
      cubit.loadMoreDisputeCases();
    }
  }
}

class _CaseCard extends StatelessWidget {
  final DisputeCaseListItem item;
  final VoidCallback onTap;

  const _CaseCard({required this.item, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.backButtonBorderColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Text(
                    item.coreIssue ??
                        AppLocalizations.of(context).disputeIntroDefaultCaseTitle,
                    style: AppTextStyleSU.regular18(AppColors.primaryColor),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.verifyColor.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: AppColors.verifyColor),
                  ),
                  child: Text(
                    item.statusDisplay,
                    style: AppTextStyleSU.regular14(AppColors.primaryColor),
                  ),
                ),
              ],
            ),
            16.verticalSpace,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${item.incidents?.length ?? 0} incidents recorded',
                  style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                ),
                Text(
                  _formatDate(item.createdAt),
                  style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                ),
              ],
            ),
            if (item.caseNumber != null) ...[
              16.verticalSpace,
              Text(
                item.caseNumber!,
                style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    try {
      final d = DateTime.parse(iso);
      final now = DateTime.now();
      final diff = now.difference(d);
      if (diff.inDays == 0) return 'Today';
      if (diff.inDays == 1) return 'Yesterday';
      if (diff.inDays < 7) return '${diff.inDays} days ago';
      return '${d.day}/${d.month}/${d.year}';
    } catch (_) {
      return iso;
    }
  }
}
