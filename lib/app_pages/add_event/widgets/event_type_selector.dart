part of '../add_event_view.dart';

class EventTypeSelector extends StatelessWidget {
  const EventTypeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8.r),
          border: Border.all(color: AppColors.searchFieldBGColor, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _EventTypeTab(eventType: EventType.videoChat),
            _EventTypeTab(eventType: EventType.phoneCall),
            _EventTypeTab(eventType: EventType.inPerson),
          ],
        ),
      ),
    );
  }
}

class _EventTypeTab extends StatelessWidget {
  final EventType eventType;
  const _EventTypeTab({required this.eventType});
  @override
  Widget build(BuildContext context) {
    final isSelected =
        context.watch<AddEventCubit>().state.selectedEventType == eventType;
    return InkWell(
      onTap: () {
        context.read<AddEventCubit>().selectEventType(eventType);
      },
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 7.h),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primaryColor : AppColors.textWhiteColor,
          borderRadius: BorderRadius.circular(8.r),
        ),
        child: Row(
          children: [
            SvgIcon(
              assetPath: eventType.assetPath,
              height: 16.h,
              width: 16.w,
              color:
                  isSelected ? AppColors.textWhiteColor : AppColors.primaryText,
            ),
            4.horizontalSpace,
            Text(
              eventType.displayName,
              style: AppTextStyleSU.regular12(
                isSelected ? AppColors.textWhiteColor : AppColors.primaryText,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
