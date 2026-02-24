import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:rypm_app/app_pages/auth/login_view.dart';
import 'package:rypm_app/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:rypm_app/app_pages/chat/cubit/chat/chat_state.dart';
import 'package:rypm_app/app_pages/chat/widgets/chat/channel_list_page.dart';
import 'package:rypm_app/app_pages/your_tour/your_tour_view.dart';
import 'package:rypm_app/common_widget/feature_onboarding_overlay.dart';
import 'package:rypm_app/config/preferences_manager.dart';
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
                description: 'You need to be logged in to access chat.',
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
                        child: const Text('Retry'),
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
                bottomPadding: 126.h,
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
        title: 'Chats In One Place',
        description:
            'Message agents, owners, tenants, or groups, right where the conversation belongs.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/1.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Clear Conversations',
        description:
            'See messages, voice notes, and transcripts, all in one place.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/2.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Connect & Talk',
        description:
            'Start chats, create groups, or schedule calls with the right people.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/3.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Incoming Call',
        description:
            'Answer to start the conversation now, or decline and send a message instead.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/4.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'On a Call',
        description:
            'You’re connected. Use the controls below to manage the call.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/5.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Meet Together, All at Once',
        description:
            'Join group calls with owners, tenants, or roommates to connect before making decisions.',
        content: ClipRRect(
          borderRadius: BorderRadius.circular(20.r),
          child: Image.asset('assets/tutorial/chat/6.png', fit: BoxFit.contain),
        ),
      ),
      OnboardingPageData(
        title: 'Everything, Saved for Later',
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
