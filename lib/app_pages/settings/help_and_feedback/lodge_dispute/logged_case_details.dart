import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/create_dispute/cubit/create_dispute_cubit.dart';
import 'package:revun/app_pages/settings/help_and_feedback/lodge_dispute/create_dispute/cubit/create_dispute_state.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/dispute/dispute_case_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';
import 'package:revun/utils/svg_icon.dart';

/// Screen that shows a single dispute case by ID (from API).
class LoggedCaseDetailsScreen extends StatefulWidget {
  final String caseId;

  const LoggedCaseDetailsScreen({super.key, required this.caseId});

  @override
  State<LoggedCaseDetailsScreen> createState() =>
      _LoggedCaseDetailsScreenState();
}

class _LoggedCaseDetailsScreenState extends State<LoggedCaseDetailsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CreateDisputeCubit>().fetchCaseById(widget.caseId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).loggedCaseAppBarTitle),
      body: BlocBuilder<CreateDisputeCubit, CreateDisputeState>(
        builder: (context, state) {
          if (state.isLoadingCaseDetail && state.caseDetail == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.errorMessage != null && state.caseDetail == null) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      state.errorMessage!,
                      textAlign: TextAlign.center,
                      style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed:
                          () => context
                              .read<CreateDisputeCubit>()
                              .fetchCaseById(widget.caseId),
                      child: Text(AppLocalizations.of(context).retry),
                    ),
                  ],
                ),
              ),
            );
          }
          final detail = state.caseDetail;
          if (detail == null) return const SizedBox.shrink();
          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                RichText(
                  text: TextSpan(
                    style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(
                          context,
                        ).loggedCaseHeaderPrefix,
                      ),
                      TextSpan(
                        text: AppLocalizations.of(
                          context,
                        ).loggedCaseHeaderHighlight,
                        style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                      ),
                      TextSpan(
                        text: AppLocalizations.of(
                          context,
                        ).loggedCaseHeaderSuffix,
                      ),
                    ],
                  ),
                ),
                24.verticalSpace,
                _buildCaseIdRow(detail.caseNumber ?? widget.caseId),
                12.verticalSpace,
                _buildStatusBadge(detail.statusDisplay),
                30.verticalSpace,
                Text(
                  AppLocalizations.of(context).loggedCaseTimeline,
                  style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
                ),
                12.verticalSpace,
                ExpandableTimeline(timeline: detail.timeline),
                30.verticalSpace,
                _buildInspectorSection(detail.assignedUser),
                30.verticalSpace,
                Text(
                  AppLocalizations.of(context).loggedCaseIncidents,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                16.verticalSpace,
                Row(
                  children: [
                    // Thumbnails
                    if (detail.evidence != null &&
                        detail.evidence!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            detail.evidence!.map((e) {
                              return ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  e.fileUrl ?? '',
                                  width: 64.w,
                                  height: 64.h,
                                  fit: BoxFit.cover,
                                  errorBuilder:
                                      (_, __, ___) =>
                                          const Icon(Icons.broken_image),
                                ),
                              );
                            }).toList(),
                      ),
                    ],
                  ],
                ),
                16.verticalSpace,
                ...(detail.incidents ?? []).asMap().entries.map((e) {
                  final inc = e.value;
                  final dateStr = _formatTimeline(inc.timeline);
                  return _buildIncidentCard(
                    e.key + 1,
                    inc.description ?? '',
                    dateStr,
                    inc.evidence,
                  );
                }),
                const SizedBox(height: 40),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildCaseIdRow(String caseNumber) {
    return Row(
      children: [
        Text(
          AppLocalizations.of(context).loggedCaseDisputeCaseIdLabel,
          style: AppTextStyleSU.regular16(AppColors.subTextColor2),
        ),
        Expanded(
          child: Text(
            caseNumber,
            style: AppTextStyleSU.semiBold16(AppColors.subTextColor2),
          ),
        ),
        IconButton(
          icon: const Icon(
            Icons.copy,
            size: 18,
            color: AppColors.subTextColor2,
          ),
          onPressed: () {
            Clipboard.setData(ClipboardData(text: caseNumber));
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(AppLocalizations.of(context).loggedCaseCopiedId),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildStatusBadge(String status) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      decoration: BoxDecoration(
        color: AppColors.warningColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.warningColor),
      ),
      child: RichText(
        text: TextSpan(
          children: [
            TextSpan(
              text: AppLocalizations.of(context).loggedCaseStatusLabel,
              style: AppTextStyleSU.semiBold16(
                AppColors.subTextColor2,
              ).copyWith(fontSize: 14),
            ),
            TextSpan(
              text: status,
              style: AppTextStyleSU.regular16(AppColors.subTextColor2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInspectorSection(Map<String, dynamic>? assignedUser) {
    final name = assignedUser?['name'] ?? assignedUser?['first_name'] ?? '—';
    final photo =
        assignedUser?['profile_photo_url'] ?? assignedUser?['avatar_url'];
    return assignedUser != null
        ? Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppLocalizations.of(context).loggedCaseMeetInspector,
              style: AppTextStyleSU.semiBold20(AppColors.primaryColor),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                CircleAvatar(
                  radius: 30,
                  backgroundImage:
                      photo != null ? NetworkImage(photo.toString()) : null,
                  backgroundColor: Colors.grey,
                ),
                const SizedBox(width: 16),
                Text(
                  name.toString(),
                  style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
                ),
              ],
            ),
            const SizedBox(height: 12),
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor2,
                ).copyWith(height: 1.5),
                children: [
                  TextSpan(
                    text:
                        '$name is your Case Manager and he will reach out to you within ',
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).loggedCase48Hours,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.subTextColor2,
                    ).copyWith(fontSize: 14),
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(context).loggedCaseInspectorSuffix,
                  ),
                ],
              ),
            ),
          ],
        )
        : RichText(
          text: TextSpan(
            style: AppTextStyleSU.regular16(
              AppColors.subTextColor2,
            ).copyWith(height: 1.4),
            children: [
              TextSpan(
                text:
                    AppLocalizations.of(context).loggedCaseManagerAssignedPrefix,
              ),
              TextSpan(
                text: AppLocalizations.of(context).loggedCase48Hours,
                style: AppTextStyleSU.semiBold16(
                  AppColors.subTextColor2,
                ).copyWith(fontSize: 14),
              ),
              TextSpan(
                text: AppLocalizations.of(context).loggedCaseInspectorSuffix,
              ),
            ],
          ),
        );
  }

  Widget _buildIncidentCard(
    int index,
    String desc,
    String date,
    List<DisputeIncidentEvidence>? evidence,
  ) {
    return Container(
      width: double.infinity,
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
          RichText(
            text: TextSpan(
              style: AppTextStyleSU.regular16(
                AppColors.blueSegment,
              ).copyWith(fontSize: 14),
              children: [
                TextSpan(text: 'Incident $index'),
                const TextSpan(text: '*', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
          8.verticalSpace,
          Text(
            desc,
            style: AppTextStyleSU.regular18(
              AppColors.primaryColor,
            ).copyWith(fontStyle: FontStyle.italic).copyWith(height: 1.4),
          ),
          8.verticalSpace,
          Text(date, style: AppTextStyleSU.regular12(AppColors.subTextColor2)),
        ],
      ),
    );
  }

  String _formatTimeline(String? iso) {
    if (iso == null || iso.isEmpty) return '—';
    try {
      final d = DateTime.parse(iso).toLocal();
      return '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')} ${d.hour >= 12 ? 'PM' : 'AM'}, ${d.day.toString().padLeft(2, '0')} ${_month(d.month)} ${d.year}';
    } catch (_) {
      return iso;
    }
  }

  String _month(int m) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[m - 1];
  }
}

class DisputeDetailScreen extends StatefulWidget {
  const DisputeDetailScreen({super.key});

  @override
  State<DisputeDetailScreen> createState() => _DisputeDetailScreenState();
}

class _DisputeDetailScreenState extends State<DisputeDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: AppLocalizations.of(context).loggedCaseAppBarTitle),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
                children: [
                  TextSpan(
                    text: AppLocalizations.of(context).loggedCaseHeaderPrefix,
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(context).loggedCaseHeaderHighlight,
                    style: AppTextStyleSU.semiBold24(AppColors.blueSegment),
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).loggedCaseHeaderSuffix,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Case ID Row
            Row(
              children: [
                Text(
                  AppLocalizations.of(context).loggedCaseDisputeCaseIdLabel,
                  style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                ),
                Expanded(
                  child: Text(
                    'DPC-REVUN-2025-4789',
                    style: AppTextStyleSU.semiBold16(AppColors.primaryColor),
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.copy,
                    size: 18,
                    color: AppColors.subTextColor2,
                  ),
                  onPressed: () {
                    Clipboard.setData(
                      const ClipboardData(text: 'DPC-REVUN-2025-4789'),
                    );
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          AppLocalizations.of(context).loggedCaseCopiedId,
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),

            // Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.warningColor,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: AppColors.warningColor),
              ),
              child: RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: AppLocalizations.of(context).loggedCaseStatusLabel,
                      style: AppTextStyleSU.semiBold16(
                        AppColors.subTextColor2,
                      ).copyWith(fontSize: 14),
                    ),
                    TextSpan(
                      text:
                          AppLocalizations.of(context).loggedCaseStatusSubmitted,
                      style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // --- TIMELINE SECTION ---
            Text(
              AppLocalizations.of(context).loggedCaseTimeline,
              style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            const ExpandableTimeline(),

            const SizedBox(height: 30),

            // --- INSPECTOR SECTION ---
            Text(
              AppLocalizations.of(context).loggedCaseMeetInspector,
              style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                const CircleAvatar(
                  radius: 30,
                  backgroundImage: NetworkImage(
                    'https://i.pravatar.cc/150?u=mark',
                  ), // Placeholder
                  backgroundColor: Colors.grey,
                ),
                const SizedBox(width: 16),
                Text(
                  'Mark A',
                  style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
                ),
              ],
            ),
            const SizedBox(height: 12),
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.regular14(
                  AppColors.subTextColor2,
                ).copyWith(height: 1.5),
                children: [
                  const TextSpan(
                    text:
                        'Mark A is your Case Manager and he will reach out to you within ',
                  ),
                  TextSpan(
                    text: AppLocalizations.of(context).loggedCase48Hours,
                    style: AppTextStyleSU.semiBold16(
                      AppColors.subTextColor2,
                    ).copyWith(fontSize: 14),
                  ),
                  TextSpan(
                    text:
                        AppLocalizations.of(context).loggedCaseInspectorSuffix,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- INCIDENTS SECTION ---
            Text(
              AppLocalizations.of(context).loggedCaseIncidents,
              style: AppTextStyleSU.semiBold18(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),

            // Evidence Thumbnail
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Container(
                width: 60,
                height: 60,
                color: Colors.grey.shade200,
                child: Image.network(
                  'https://via.placeholder.com/60', // Placeholder for ID card image
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => const Icon(Icons.image),
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Incident List
            _buildIncidentCard(
              1,
              "The service was going to arrive by this time, but he didn't",
              "12:30 PM, 06 Oct 2025",
            ),
            _buildIncidentCard(
              2,
              "After calling for 5+ times, the owner receives the call and denies the maintenance with arrogance!",
              "01:30 PM, 06 Oct 2025",
            ),

            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }

  Widget _buildIncidentCard(int index, String desc, String date) {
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
          RichText(
            text: TextSpan(
              style: AppTextStyleSU.semiBold16(
                AppColors.blueSegment,
              ).copyWith(fontSize: 14),
              children: [
                TextSpan(text: 'Incident $index'),
                const TextSpan(text: '*', style: TextStyle(color: Colors.red)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            desc,
            style: AppTextStyleSU.semiBold16(
              AppColors.primaryColor,
            ).copyWith(fontStyle: FontStyle.italic),
          ),
          const SizedBox(height: 8),
          Text(date, style: AppTextStyleSU.regular14(AppColors.subTextColor2)),
        ],
      ),
    );
  }
}

// --- MODELS ---
class TimelineEvent {
  final String title;
  final String time;
  final String date;
  final bool isActive;
  final String icon;

  TimelineEvent(this.title, this.time, this.date, this.isActive, this.icon);
}

// ==========================================
// WIDGET: Expandable Timeline (Image Headline)
// ==========================================
class ExpandableTimeline extends StatefulWidget {
  final List<DisputeCaseTimelineEvent>? timeline;
  const ExpandableTimeline({super.key, this.timeline});

  @override
  State<ExpandableTimeline> createState() => _ExpandableTimelineState();
}

class _ExpandableTimelineState extends State<ExpandableTimeline> {
  bool _isExpanded = false;

  List<TimelineEvent> get _allEvents {
    // If API timeline is available, map it to TimelineEvent list
    final apiTimeline = widget.timeline;
    if (apiTimeline != null && apiTimeline.isNotEmpty) {
      final events =
          apiTimeline.asMap().entries.map((entry) {
            final idx = entry.key;
            final t = entry.value;
            return TimelineEvent(
              t.label ?? '—',
              _formatTime(t.timestamp),
              _formatDate(t.timestamp),
              idx == 0, // first event as active
              ImagePath.calendarIcon,
            );
          }).toList();

      // Append remaining static stages so they appear when "Show more" is used
      final l10n = AppLocalizations.of(context);
      events.addAll([
        TimelineEvent(
          l10n.loggedCaseStageFactReview,
          l10n.loggedCaseTbd,
          l10n.loggedCaseTbd,
          false,
          ImagePath.locationIcon,
        ),
        TimelineEvent(
          l10n.loggedCaseStageMediation,
          l10n.loggedCaseTbd,
          l10n.loggedCaseTbd,
          false,
          ImagePath.techIcon,
        ),
        TimelineEvent(
          l10n.loggedCaseStageResolved,
          l10n.loggedCaseTbd,
          l10n.loggedCaseTbd,
          false,
          ImagePath.techIcon,
        ),
      ]);

      return events;
    }

    // Fallback to static timeline when no API data
    final l10n = AppLocalizations.of(context);
    return [
      TimelineEvent(
        l10n.loggedCaseStageCaseSubmitted,
        '9:55 AM',
        '10/02/24',
        true,
        ImagePath.calendarIcon,
      ),
      TimelineEvent(
        l10n.loggedCaseStageFactReview,
        l10n.loggedCaseTbd,
        l10n.loggedCaseTbd,
        false,
        ImagePath.locationIcon,
      ),
      TimelineEvent(
        l10n.loggedCaseStageMediation,
        l10n.loggedCaseTbd,
        l10n.loggedCaseTbd,
        false,
        ImagePath.techIcon,
      ),
      TimelineEvent(
        l10n.loggedCaseStageResolved,
        l10n.loggedCaseTbd,
        l10n.loggedCaseTbd,
        false,
        ImagePath.techIcon,
      ),
    ];
  }

  String _formatTime(String? iso) {
    if (iso == null || iso.isEmpty) return 'TBD';
    try {
      final d = DateTime.parse(iso);
      final hour12 = d.hour == 0 ? 12 : (d.hour > 12 ? d.hour - 12 : d.hour);
      final period = d.hour >= 12 ? 'PM' : 'AM';
      final minute = d.minute.toString().padLeft(2, '0');
      return '$hour12:$minute $period';
    } catch (_) {
      return 'TBD';
    }
  }

  String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return 'TBD';
    try {
      final d = DateTime.parse(iso);
      final day = d.day.toString().padLeft(2, '0');
      final month = d.month.toString().padLeft(2, '0');
      final year = (d.year % 100).toString().padLeft(2, '0');
      return '$day/$month/$year';
    } catch (_) {
      return 'TBD';
    }
  }

  @override
  Widget build(BuildContext context) {
    // If collapsed, show only the first item (Active)
    final eventsToShow = _isExpanded ? _allEvents : [_allEvents.first];

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.backButtonBorderColor),
      ),
      child: Column(
        children: [
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: eventsToShow.length,
            itemBuilder: (context, index) {
              final event = eventsToShow[index];
              final isLast = index == eventsToShow.length - 1;

              return IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Timeline Indicator Column
                    Column(
                      children: [
                        Container(
                          width: 36,
                          height: 36,
                          decoration: BoxDecoration(
                            color:
                                event.isActive
                                    ? AppColors.blueSegment
                                    : Colors.grey.shade100,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: SvgIcon(
                              assetPath: event.icon,
                              width: 18,
                              height: 18,
                              color:
                                  event.isActive
                                      ? Colors.white
                                      : AppColors.subTextColor2,
                            ),
                          ),
                        ),
                        if (!isLast || (index < _allEvents.length - 1))
                          Expanded(
                            child: Container(
                              width: 4,
                              color: AppColors.selectedBGColor,
                              margin: const EdgeInsets.symmetric(vertical: 0),
                            ),
                          ),
                      ],
                    ),
                    12.horizontalSpace,

                    // Content Column
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 0.0, bottom: 24.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              event.title,
                              style: AppTextStyleSU.semiBold16(
                                AppColors.primaryColor,
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.access_time,
                                      size: 15.sp,
                                      color: AppColors.subTextColor2,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      event.time,
                                      style: AppTextStyleSU.regular14(
                                        AppColors.subTextColor2,
                                      ),
                                    ),
                                  ],
                                ),
                                8.verticalSpace,
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today,
                                      size: 14,
                                      color: AppColors.subTextColor2,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      event.date,
                                      style: AppTextStyleSU.regular14(
                                        AppColors.subTextColor2,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),

          // Toggle Button
          GestureDetector(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            child: Text(
              _isExpanded
                  ? AppLocalizations.of(context).loggedCaseShowLess
                  : AppLocalizations.of(context).loggedCaseShowMore,
              style: AppTextStyleSU.semiBold16(AppColors.subTextColor2),
            ),
          ),
        ],
      ),
    );
  }
}
