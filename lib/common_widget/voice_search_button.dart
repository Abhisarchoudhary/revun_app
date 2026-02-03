import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:rypm_app/theme/app_colors.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;

class VoiceSearchButton extends StatefulWidget {
  final Color iconColor;
  final double iconSize;

  const VoiceSearchButton({
    super.key,
    this.iconColor = AppColors.primaryColor,
    this.iconSize = 20.0,
  });

  @override
  State<VoiceSearchButton> createState() => _VoiceSearchButtonState();
}

class _VoiceSearchButtonState extends State<VoiceSearchButton> {
  late stt.SpeechToText _speech;

  @override
  void initState() {
    super.initState();
    _speech = stt.SpeechToText();
  }

  Future<void> _toggleListening() async {
    final cubit = context.read<VoiceSearchCubit>();
    final isListening = cubit.state.isListening;

    if (!isListening) {
      bool available = await _speech.initialize(
        onStatus: (status) {
          if (status == 'done' || status == 'notListening') {
            cubit.setListening(false);
          }
        },
        onError: (error) {
          cubit.setListening(false);
          debugPrint("Speech error: $error");
        },
      );
      if (available) {
        cubit.setListening(true);
        _speech.listen(
          onResult: (result) {
            cubit.setRecognizedText(result.recognizedWords);
          },
        );
      }
    } else {
      cubit.setListening(false);
      _speech.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<VoiceSearchCubit, VoiceSearchState>(
      listener: (context, state) {
        if (!state.isListening) {
          _speech.stop();
        }
      },
      builder: (context, state) {
        return InkResponse(
          onTap: _toggleListening,
          child: SizedBox(
            height: 20,
            width: 20,
            child: Center(
              child: Icon(
                state.isListening ? Icons.mic_off : Icons.mic,
                color: widget.iconColor,
                size: widget.iconSize,
              ),
            ),
          ),
          // tooltip: state.isListening ? "Stop Listening" : "Start Voice Search",
        );
      },
    );
  }
}

class VoiceSearchState {
  final String recognizedText;
  final bool isListening;

  VoiceSearchState({this.recognizedText = '', this.isListening = false});

  VoiceSearchState copyWith({String? recognizedText, bool? isListening}) {
    return VoiceSearchState(
      recognizedText: recognizedText ?? this.recognizedText,
      isListening: isListening ?? this.isListening,
    );
  }
}

class VoiceSearchCubit extends Cubit<VoiceSearchState> {
  VoiceSearchCubit() : super(VoiceSearchState());

  void setListening(bool isListening) {
    emit(state.copyWith(isListening: isListening));
  }

  void setRecognizedText(String text) {
    emit(state.copyWith(recognizedText: text));
  }

  void reset() {
    emit(VoiceSearchState());
  }
}
