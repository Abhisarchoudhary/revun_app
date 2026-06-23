import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/your_tour/widgets/new_tour_list_widget.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/models/tour_and_task/tour_and_task.dart';
import 'package:revun/theme/app_colors.dart';

class EventHistoryScreen extends StatelessWidget {
  const EventHistoryScreen({super.key});

  // Static data for now — swap for the tour/event API when wired.
  static final List<Tour> _events = [
    Tour(
      id: 'evt-1',
      status: 'completed',
      date: DateTime(2025, 5, 15, 22, 30),
      property: Property(address: 'Virtual Tour'),
    ),
    Tour(
      id: 'evt-2',
      status: 'completed',
      date: DateTime(2025, 5, 15, 22, 30),
      property: Property(address: '1241-123 Main Street Niagara falls, ON.'),
    ),
    Tour(
      id: 'evt-3',
      status: 'completed',
      date: DateTime(2025, 5, 14, 18, 0),
      property: Property(address: 'Portland St. Mississauga, ON'),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: CommonAppbar(
        title: 'Events',
        actions: [
          Padding(
            padding: EdgeInsets.only(right: 16.w),
            child: Icon(Icons.more_vert, color: AppColors.primaryText),
          ),
        ],
      ),
      body: ListView.separated(
        padding: EdgeInsets.only(top: 12.h, bottom: 16.h),
        itemCount: _events.length,
        itemBuilder: (context, index) =>
            NewTourListWidget(tour: _events[index]),
        separatorBuilder: (context, index) => 24.verticalSpace,
      ),
    );
  }
}
