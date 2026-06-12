import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/auth/login_view.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:revun/app_pages/chat/cubit/chat/chat_state.dart';
import 'package:revun/app_pages/chat/widgets/chat/channel_list_page.dart';
import 'package:revun/app_pages/your_tour/your_tour_view.dart';
import 'package:revun/common_widget/feature_onboarding_overlay.dart';
import 'package:revun/config/preferences_manager.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class ChatView extends StatelessWidget {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ChatViewBody();
  }
}

class ChatViewBody extends StatelessWidget {
  const ChatViewBody({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ChatCubit, ChatState>(
      builder: (context, state) {
        switch (state.status) {
          case ChatStatus.initial:
          case ChatStatus.loading:
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );

          case ChatStatus.error:
            // If user is not logged in show login screen
            if (state.userId == null) {
              return NeedToLoginWidget(
                description:
                    AppLocalizations.of(context).chatNeedLoginDescription,
              );
            }

            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        'Error: ${state.errorMessage}',
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          context.read<ChatCubit>().initializeChat(context);
                        },
                        child: Text(AppLocalizations.of(context).retry),
                      ),
                    ],
                  ),
                ),
              ),
            );

          case ChatStatus.connected:
            return StreamChat(
              client: state.client!,
              child: FeatureOnboardingOverlay(
                preferencesKey: PreferencesKeys.chatOnboardingSeen,
                pages: _chatOnboardingPages(),
                child: const ChannelListPage(),
              ),
            );
        }
      },
    );
  }

  List<OnboardingPageData> _chatOnboardingPages() {
    return [
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Chats',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(text: ' in One Place', style: AppTextStyleSU.semiBold24(AppColors.primaryColor)),
            ],
          ),
        ),
        description:
            'Message agents, owners, tenants, or groups, right where the conversation belongs.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Clear ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(text: 'Conversations', style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor)),
            ],
          ),
        ),
        description:
            'See messages, voice notes, and transcripts, all in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Connect',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(text: ' & Talk', style: AppTextStyleSU.semiBold24(AppColors.primaryColor)),
            ],
          ),
        ),
        description:
            'Start chats, create groups, or schedule calls with the right people.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Incoming',
            style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor),
            children: [
              TextSpan(text: ' Call', style: AppTextStyleSU.semiBold24(AppColors.primaryColor)),
            ],
          ),
        ),
        description:
            'Answer to start the conversation now, or decline and send a message instead.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'On a ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(text: 'Call', style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor)),
            ],
          ),
        ),
        description:
            "You're connected. Use the controls below to manage the call.",
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Meet Together, All at ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(text: 'Once', style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor)),
            ],
          ),
        ),
        description:
            'Join group calls with owners, tenants, or roommates to connect before making decisions.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: RichText(
          textAlign: TextAlign.center,
          text: TextSpan(
            text: 'Everything, ',
            style: AppTextStyleSU.semiBold24(AppColors.primaryColor),
            children: [
              TextSpan(text: 'Saved', style: AppTextStyleSU.semiBold24(AppColors.newPrimaryColor)),
              TextSpan(text: ' for Later'),
            ],
          ),
        ),
        description:
            'Recordings and transcripts are always available, so you can review conversations anytime.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/7.png', fit: BoxFit.contain),
        ),
      ),
    ];
  }
}
