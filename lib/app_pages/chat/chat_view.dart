import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/app_pages/chat/cubit/chat/chat_cubit.dart';
import 'package:rypm_app/app_pages/chat/cubit/chat/chat_state.dart';
import 'package:rypm_app/app_pages/chat/widgets/chat/channel_list_page.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';

class ChatView extends StatelessWidget {
  const ChatView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChatCubit()..initializeChat(),
      child: const ChatViewBody(),
    );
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
                          context.read<ChatCubit>().initializeChat();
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
              child: const ChannelListPage(),
            );
        }
      },
    );
  }
}
