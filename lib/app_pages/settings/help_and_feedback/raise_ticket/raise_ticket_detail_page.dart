import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:intl/intl.dart';
import 'package:revun/app_pages/settings/help_and_feedback/raise_ticket/cubit/support_ticket_cubit.dart';
import 'package:revun/app_pages/settings/help_and_feedback/raise_ticket/cubit/support_ticket_state.dart';
import 'package:revun/common_widget/common_appbar.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';

class TicketDetailScreen extends StatefulWidget {
  final String ticketId;

  const TicketDetailScreen({super.key, required this.ticketId});

  @override
  State<TicketDetailScreen> createState() => _TicketDetailScreenState();
}

class _TicketDetailScreenState extends State<TicketDetailScreen> {
  bool _hasFetched = false;

  /// Format createdAt to "6:29 PM, 29 Nov 2025"
  static String? formatTicketTime(String? createdAt) {
    if (createdAt == null || createdAt.isEmpty) return null;
    try {
      final dt = DateTime.tryParse(createdAt);
      if (dt != null) {
        return DateFormat('h:mm a, d MMM yyyy').format(dt);
      }
    } catch (_) {}
    return createdAt;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_hasFetched) {
      _hasFetched = true;
      context.read<SupportTicketCubit>().fetchTicketById(widget.ticketId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CommonAppbar(
        title: AppLocalizations.of(context).ticketDetailAppBarTitle,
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
          if (state.isLoadingDetail || state.selectedTicket == null) {
            return const Center(child: CircularProgressIndicator());
          }
          final ticket = state.selectedTicket;
          if (ticket == null) {
            return Center(
              child: Text(
                AppLocalizations.of(context).ticketDetailNotFound,
                style: AppTextStyleSU.regular16(AppColors.subTextColor),
              ),
            );
          }

          final title =
              ticket.description ??
              AppLocalizations.of(context).ticketDetailNoDescription;
          final shortTitle =
              title.length > 50 ? '${title.substring(0, 50)}...' : title;
          final statusLabel =
              ticket.status == 'pending' || ticket.status == 'in_progress'
                  ? AppLocalizations.of(context).ticketDetailWaitingForReply
                  : ticket.statusDisplay;

          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(
                shortTitle,
                style: AppTextStyleSU.semiBold24(
                  AppColors.primaryColor,
                ).copyWith(fontSize: 22),
              ),
              16.verticalSpace,

              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.yellowColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.yellowColor),
                ),
                child: RichText(
                  text: TextSpan(
                    style: AppTextStyleSU.regular14(AppColors.subTextColor2),
                    children: [
                      TextSpan(
                        text: AppLocalizations.of(context).ticketDetailStatusLabel,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      TextSpan(text: statusLabel),
                    ],
                  ),
                ),
              ),
              16.verticalSpace,

              if (ticket.canCancel || ticket.canResolve)
                Row(
                  children: [
                    if (ticket.canCancel)
                      Expanded(
                        child: OutlinedButton(
                          onPressed:
                              state.isSubmitting
                                  ? null
                                  : () async {
                                    final ok = await context
                                        .read<SupportTicketCubit>()
                                        .cancelTicket(widget.ticketId);
                                    if (context.mounted && ok) {
                                      Navigator.pop(context, true);
                                    }
                                  },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(
                              color: AppColors.primaryColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(context).ticketDetailCancelTicket,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryColor,
                            ).copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    if (ticket.canCancel && ticket.canResolve)
                      const SizedBox(width: 12),
                    if (ticket.canResolve)
                      Expanded(
                        child: OutlinedButton(
                          onPressed:
                              state.isSubmitting
                                  ? null
                                  : () async {
                                    final ok = await context
                                        .read<SupportTicketCubit>()
                                        .resolveTicket(widget.ticketId);
                                    if (context.mounted && ok) {
                                      Navigator.pop(context, true);
                                    }
                                  },
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            side: const BorderSide(
                              color: AppColors.primaryColor,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            AppLocalizations.of(
                              context,
                            ).ticketDetailMarkAsResolved,
                            style: AppTextStyleSU.regular16(
                              AppColors.primaryColor,
                            ).copyWith(
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

              16.verticalSpace,

              Container(
                padding: EdgeInsets.all(16.sp),
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.backButtonBorderColor),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          AppLocalizations.of(context).ticketDetailYou,
                          style: AppTextStyleSU.semiBold14(
                            AppColors.primaryColor,
                          ),
                        ),
                        Text(
                          '${ticket.replyCount ?? 0}',
                          style: AppTextStyleSU.regular16(
                            AppColors.subTextColor2,
                          ),
                        ),
                      ],
                    ),
                    16.verticalSpace,
                    Text(
                      ticket.categoryDisplay,
                      style: AppTextStyleSU.semiBold16(
                        AppColors.blueSegment,
                      ).copyWith(fontWeight: FontWeight.w600),
                    ),
                    16.verticalSpace,
                    Text(
                      ticket.description ?? '',
                      style: AppTextStyleSU.regular18(
                        AppColors.primaryColor,
                      ).copyWith(height: 1.4, fontStyle: FontStyle.italic),
                    ),
                    16.verticalSpace,
                    if (formatTicketTime(ticket.createdAt) != null)
                      Text(
                        formatTicketTime(ticket.createdAt)!,
                        style: AppTextStyleSU.regular14(
                          AppColors.subTextColor2,
                        ).copyWith(fontSize: 12),
                      ),
                    if (ticket.imageUrls.isNotEmpty) ...[
                      16.verticalSpace,
                      Text(
                        AppLocalizations.of(context).ticketDetailAttachments,
                        style: AppTextStyleSU.semiBold14(
                          AppColors.subTextColor2,
                        ),
                      ),
                      16.verticalSpace,
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            ticket.imageUrls
                                .map((url) => _buildImageThumbnail(url))
                                .toList(),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildImageThumbnail(String url) {
    const double size = 60;
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder:
            (_, __, ___) => Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                color: AppColors.backButtonBorderColor.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.broken_image,
                color: AppColors.subTextColor2,
              ),
            ),
      ),
    );
  }
}
