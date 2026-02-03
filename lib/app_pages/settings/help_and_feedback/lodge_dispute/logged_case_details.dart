import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rypm_app/common_widget/common_appbar.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:rypm_app/utils/app_textstyle_su.dart';

class DisputeDetailScreen extends StatefulWidget {
  const DisputeDetailScreen({super.key});

  @override
  State<DisputeDetailScreen> createState() => _DisputeDetailScreenState();
}

class _DisputeDetailScreenState extends State<DisputeDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(title: "Dispute case"),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            RichText(
              text: TextSpan(
                style: AppTextStyleSU.bold24(AppColors.primaryColor),
                children: [
                  const TextSpan(text: 'Lodge legal '),
                  TextSpan(
                    text: 'dispute',
                    style: AppTextStyleSU.bold24(AppColors.blueSegment),
                  ),
                  const TextSpan(text: ' case'),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Case ID Row
            Row(
              children: [
                Text(
                  'Dispute Case ID: ',
                  style: AppTextStyleSU.regular16(AppColors.subTextColor2),
                ),
                Expanded(
                  child: Text(
                    'DPC-RYPM-2025-4789',
                    style: AppTextStyleSU.bold16(AppColors.primaryColor),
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
                      const ClipboardData(text: 'DPC-RYPM-2025-4789'),
                    );
                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(const SnackBar(content: Text('Copied ID')));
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
                      text: 'Status: ',
                      style: AppTextStyleSU.bold16(
                        AppColors.subTextColor2,
                      ).copyWith(fontSize: 14),
                    ),
                    TextSpan(
                      text: 'Case submitted',
                      style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 30),

            // --- TIMELINE SECTION ---
            Text(
              'Timeline',
              style: AppTextStyleSU.bold18(AppColors.primaryColor),
            ),
            const SizedBox(height: 12),
            const ExpandableTimeline(),

            const SizedBox(height: 30),

            // --- INSPECTOR SECTION ---
            Text(
              'Meet the inspector',
              style: AppTextStyleSU.bold18(AppColors.primaryColor),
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
                  style: AppTextStyleSU.bold18(AppColors.primaryColor),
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
                    text: '48 hours',
                    style: AppTextStyleSU.bold16(
                      AppColors.subTextColor2,
                    ).copyWith(fontSize: 14),
                  ),
                  const TextSpan(
                    text:
                        ' via the in-app chats. Please monitor your notifications for updates and official requests for information.',
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            // --- INCIDENTS SECTION ---
            Text(
              'Incidents',
              style: AppTextStyleSU.bold18(AppColors.primaryColor),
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
              style: AppTextStyleSU.bold16(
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
            style: AppTextStyleSU.bold16(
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
  final IconData icon;

  TimelineEvent(this.title, this.time, this.date, this.isActive, this.icon);
}

// ==========================================
// WIDGET: Expandable Timeline (Image Headline)
// ==========================================
class ExpandableTimeline extends StatefulWidget {
  const ExpandableTimeline({super.key});

  @override
  State<ExpandableTimeline> createState() => _ExpandableTimelineState();
}

class _ExpandableTimelineState extends State<ExpandableTimeline> {
  bool _isExpanded = false;

  final List<TimelineEvent> _allEvents = [
    TimelineEvent(
      'Case Submitted',
      '9:55 AM',
      '10/02/24',
      true,
      Icons.assignment_turned_in,
    ),
    TimelineEvent(
      'Fact Review',
      'TBD',
      'TBD',
      false,
      Icons.location_on_outlined,
    ),
    TimelineEvent('Mediation', 'TBD', 'TBD', false, Icons.handyman_outlined),
    TimelineEvent('Resolved', 'TBD', 'TBD', false, Icons.check_circle_outline),
  ];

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
                          child: Icon(
                            event.icon,
                            size: 18,
                            color:
                                event.isActive
                                    ? Colors.white
                                    : AppColors.subTextColor2,
                          ),
                        ),
                        if (!isLast ||
                            (_isExpanded && index < _allEvents.length - 1))
                          Expanded(
                            child: Container(
                              width: 2,
                              color: Colors.grey.shade200,
                              margin: const EdgeInsets.symmetric(vertical: 4),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(width: 12),

                    // Content Column
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 8.0, bottom: 24.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              event.title,
                              style: AppTextStyleSU.bold16(
                                AppColors.primaryColor,
                              ),
                            ),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.access_time,
                                      size: 12,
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
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.calendar_today,
                                      size: 12,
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
              _isExpanded ? 'Show less' : 'Show more',
              style: AppTextStyleSU.bold16(
                AppColors.subTextColor2,
              ).copyWith(fontSize: 14),
            ),
          ),
        ],
      ),
    );
  }
}
