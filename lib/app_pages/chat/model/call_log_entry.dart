import 'package:equatable/equatable.dart';

/// Represents the status of a call in call history
enum CallLogStatus { completed, missed, rejected, ongoing }

/// Represents a participant in a call log
class CallLogParticipant extends Equatable {
  final String id;
  final String name;
  final String? image;

  const CallLogParticipant({required this.id, required this.name, this.image});

  @override
  List<Object?> get props => [id, name, image];
}

/// Represents a call log entry in the call history
class CallLogEntry extends Equatable {
  final String id;
  final String cid;
  final String type;
  final DateTime createdAt;
  final DateTime? endedAt;
  final int? duration; // in seconds
  final String callType; // "audio" or "video"
  final CallLogStatus status;
  final bool isOutgoing;
  final List<CallLogParticipant> participants;
  final CallLogParticipant? otherParticipant;

  const CallLogEntry({
    required this.id,
    required this.cid,
    required this.type,
    required this.createdAt,
    this.endedAt,
    this.duration,
    required this.callType,
    required this.status,
    required this.isOutgoing,
    required this.participants,
    this.otherParticipant,
  });

  /// Whether the call is a video call
  bool get isVideo => callType == 'video';

  /// Whether the call is an audio call
  bool get isAudio => callType == 'audio';

  /// Whether the call was missed
  bool get isMissed => status == CallLogStatus.missed;

  /// Whether the call was rejected
  bool get isRejected => status == CallLogStatus.rejected;

  /// Whether the call is ongoing
  bool get isOngoing => status == CallLogStatus.ongoing;

  /// Whether the call was completed
  bool get isCompleted => status == CallLogStatus.completed;

  /// Format the call duration as MM:SS or HH:MM:SS
  String get formattedDuration {
    if (duration == null || duration! < 0) return '--:--';

    final hours = duration! ~/ 3600;
    final minutes = (duration! % 3600) ~/ 60;
    final secs = duration! % 60;

    if (hours > 0) {
      return '${hours.toString()}:${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString()}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  List<Object?> get props => [
    id,
    cid,
    type,
    createdAt,
    endedAt,
    duration,
    callType,
    status,
    isOutgoing,
    participants,
    otherParticipant,
  ];
}
