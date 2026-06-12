import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import 'package:revun/app_pages/settings/help_and_feedback/raise_ticket/cubit/support_ticket_cubit.dart';
import 'package:revun/app_pages/settings/help_and_feedback/raise_ticket/cubit/support_ticket_state.dart';
import 'package:revun/app_pages/settings/help_and_feedback/raise_ticket/raise_ticket_detail_page.dart';
import 'package:revun/app_pages/settings/help_and_feedback/raise_ticket/raise_ticket_page.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/settings/support_ticket_model.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/image_path.dart';

class SupportRequestsScreen extends StatefulWidget {
  const SupportRequestsScreen({super.key});

  @override
  State<SupportRequestsScreen> createState() => _SupportRequestsScreenState();
}

class _SupportRequestsScreenState extends State<SupportRequestsScreen> {
  bool _hasFetched = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetched) {
      _hasFetched = true;
      context.read<SupportTicketCubit>().fetchTickets();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).raiseTicketSupportRequests,
      ),
      body: BlocConsumer<SupportTicketCubit, SupportTicketState>(
        listener: (context, state) {
          if (state.errorMessage != null && state.errorMessage!.isNotEmpty) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.errorMessage!)));
            context.read<SupportTicketCubit>().clearError();
          }
        },
        builder: (context, state) {
          if (state.isLoading && state.tickets.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 30),
            children: [
              // Raise Ticket Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: OutlinedButton(
                  onPressed: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RaiseTicketScreen(),
                      ),
                    );
                    if (context.mounted) {
                      context.read<SupportTicketCubit>().fetchTickets();
                    }
                  },
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(
                      color: AppColors.primaryColor,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: Text(
                    AppLocalizations.of(context).raiseTicketRaiseATicket,
                    style: AppTextStyleSU.regular16(
                      AppColors.primaryColor,
                    ).copyWith(fontWeight: FontWeight.w600),
                  ),
                ),
              ),

              26.verticalSpace,

              Text(
                AppLocalizations.of(context).raiseTicketYourTickets,
                style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
              ),
              16.verticalSpace,
              Text(
                AppLocalizations.of(context).raiseTicketYourTicketsSubtitle,
                style: AppTextStyleSU.regular16(AppColors.subTextColor),
              ),

              24.verticalSpace,

              if (state.tickets.isEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 100),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        ImagePath.noTicketIcon,
                        height: 70.h,
                        width: 70.w,
                      ),
                      16.verticalSpace,
                      Text(
                        AppLocalizations.of(context).raiseTicketNoIssues,
                        textAlign: TextAlign.center,
                        style: AppTextStyleSU.regular16(AppColors.subTextColor),
                      ),
                    ],
                  ),
                )
              else
                ...state.tickets.map(
                  (ticket) => _buildTicketCard(context, ticket: ticket),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildTicketCard(
    BuildContext context, {
    required SupportTicket ticket,
  }) {
    final title =
        ticket.description ?? AppLocalizations.of(context).raiseTicketNoDescription;
    final truncatedTitle =
        title.length > 45 ? '${title.substring(0, 45)}...' : title;
    final comments = ticket.replyCount ?? 0;
    final status = ticket.statusDisplay;
    final category = ticket.categoryDisplay;

    Color badgeText = AppColors.subTextColor;
    Widget? icon;

    if (status == 'Open') {
      badgeText = AppColors.backgroundGrey;
    } else if (status == 'Resolved') {
      icon = Icon(Icons.check, size: 16.sp, color: AppColors.subTextColor2);
    }

    return GestureDetector(
      onTap: () {
        if (ticket.id == null) return;
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TicketDetailScreen(ticketId: ticket.id!),
          ),
        ).whenComplete(() {
          if (context.mounted) {
            context.read<SupportTicketCubit>().fetchTickets();
          }
        });
      },
      child: Container(
        margin: EdgeInsets.only(bottom: 16),
        padding: EdgeInsets.all(16.sp),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.backButtonBorderColor),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 260.w,
              child: Text(
                truncatedTitle,
                maxLines: 1,
                style: AppTextStyleSU.regular18(AppColors.primaryColor),
              ),
            ),
            16.verticalSpace,

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                  decoration: BoxDecoration(
                    border: Border.all(color: AppColors.backButtonBorderColor),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      SvgPicture.asset(
                        ImagePath.settingChatIcon,
                        height: 15.h,
                        width: 15.w,
                        color: AppColors.subTextColor2,
                      ),

                      8.horizontalSpace,
                      Text(
                        '$comments',
                        style: AppTextStyleSU.regular14(
                          AppColors.subTextColor2,
                        ),
                      ),
                    ],
                  ),
                ),

                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6.h),
                  decoration: BoxDecoration(
                    color:
                        status == 'Open'
                            ? AppColors.verifyColor.withValues(alpha: 0.1)
                            : AppColors.buttonDisabledColor.withValues(
                              alpha: 0.1,
                            ),
                    borderRadius: BorderRadius.circular(5),

                    border: Border.all(
                      width: 1,
                      color:
                          status == 'Open'
                              ? AppColors.verifyColor
                              : AppColors.buttonDisabledColor,
                    ),
                  ),
                  child: Row(
                    children: [
                      Text(
                        status,
                        style: AppTextStyleSU.regular14(badgeText).copyWith(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color:
                              status == 'Open'
                                  ? AppColors.primaryColor
                                  : AppColors.subTextColor2,
                        ),
                      ),
                      if (icon != null) ...[const SizedBox(width: 4), icon],
                    ],
                  ),
                ),
              ],
            ),
            16.verticalSpace,
            Text(
              category,
              style: AppTextStyleSU.semiBold16(AppColors.blueSegment),
            ),
          ],
        ),
      ),
    );
  }
}
