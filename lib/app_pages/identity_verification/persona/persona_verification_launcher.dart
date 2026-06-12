import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:persona_flutter/persona_flutter.dart';

/// Outcome of a Persona inquiry as reported by the native SDK.
enum PersonaResult {
  /// Inquiry finished and the SDK reported a completed/approved status.
  completed,

  /// Inquiry finished but the status was not a success (e.g. declined,
  /// needs review).
  failed,

  /// User backed out of the Persona flow before finishing.
  canceled,

  /// The SDK reported an error while running the inquiry.
  error,
}

/// Thin wrapper around [PersonaInquiry] that launches an existing inquiry
/// (created by our backend) using its [inquiryId] + [sessionToken], and
/// resolves a single [PersonaResult] once the flow reaches a terminal event.
///
/// All stream subscriptions are cancelled as soon as the first terminal event
/// arrives, so this is safe to call repeatedly.
class PersonaVerificationLauncher {
  Future<PersonaResult> launch({
    required String inquiryId,
    String? sessionToken,
  }) async {
    final completer = Completer<PersonaResult>();

    StreamSubscription<InquiryComplete>? completeSub;
    StreamSubscription<InquiryCanceled>? canceledSub;
    StreamSubscription<InquiryError>? errorSub;

    void finish(PersonaResult result) {
      if (completer.isCompleted) return;
      completer.complete(result);
      completeSub?.cancel();
      canceledSub?.cancel();
      errorSub?.cancel();
    }

    completeSub = PersonaInquiry.onComplete.listen((event) {
      final status = event.status.toLowerCase();
      final isSuccess = status == 'completed' || status == 'approved';
      finish(isSuccess ? PersonaResult.completed : PersonaResult.failed);
    });

    canceledSub = PersonaInquiry.onCanceled.listen((_) {
      finish(PersonaResult.canceled);
    });

    errorSub = PersonaInquiry.onError.listen((event) {
      debugPrint('Persona inquiry error: ${event.error}');
      finish(PersonaResult.error);
    });

    try {
      await PersonaInquiry.init(
        configuration: InquiryIdConfiguration(
          inquiryId: inquiryId,
          sessionToken: sessionToken,
        ),
      );
      await PersonaInquiry.start();
    } catch (e) {
      debugPrint('Failed to start Persona inquiry: $e');
      finish(PersonaResult.error);
    }

    return completer.future;
  }
}
