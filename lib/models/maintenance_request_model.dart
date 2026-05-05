enum MaintenanceTimelineStatus {
  submitted,
  authorized,
  declined,
  inProgress,
  completed;

  String get label {
    switch (this) {
      case MaintenanceTimelineStatus.submitted:
        return 'Submitted';
      case MaintenanceTimelineStatus.authorized:
        return 'Authorized';
      case MaintenanceTimelineStatus.declined:
        return 'Declined';
      case MaintenanceTimelineStatus.inProgress:
        return 'In Progress';
      case MaintenanceTimelineStatus.completed:
        return 'Completed';
    }
  }

  /// Step index in the 4-step timeline display.
  /// Declined occupies the same position as Authorized (index 1).
  int get stepIndex {
    switch (this) {
      case MaintenanceTimelineStatus.submitted:
        return 0;
      case MaintenanceTimelineStatus.authorized:
      case MaintenanceTimelineStatus.declined:
        return 1;
      case MaintenanceTimelineStatus.inProgress:
        return 2;
      case MaintenanceTimelineStatus.completed:
        return 3;
    }
  }

  /// The 4 display steps shown in timeline for this status.
  /// When declined, step 1 shows "Declined" instead of "Authorized".
  static List<MaintenanceTimelineStatus> displaySteps(
      MaintenanceTimelineStatus current) {
    return [
      submitted,
      current == declined ? declined : authorized,
      inProgress,
      completed,
    ];
  }
}

enum MaintenancePriority {
  low,
  medium,
  high;

  String get label {
    switch (this) {
      case MaintenancePriority.low:
        return 'Low Priority';
      case MaintenancePriority.medium:
        return 'Medium Priority';
      case MaintenancePriority.high:
        return 'High Priority';
    }
  }
}

class MaintenanceRequest {
  final String? id;
  final String? title;
  final MaintenanceTimelineStatus? timelineStatus;
  final MaintenancePriority? priority;
  final String? timeAgo;
  final List<String>? imageUrls;
  final String? description;
  final String? closingNotes;
  final List<String>? beforePhotos;
  final List<String>? afterPhotos;

  MaintenanceRequest({
    this.id,
    this.title,
    this.timelineStatus,
    this.priority,
    this.timeAgo,
    this.imageUrls,
    this.description,
    this.closingNotes,
    this.beforePhotos,
    this.afterPhotos,
  });

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    return MaintenanceRequest(
      id: json['id'],
      title: json['title'],
      timelineStatus: json['timelineStatus'] != null
          ? MaintenanceTimelineStatus.values.firstWhere(
              (e) => e.name == json['timelineStatus'],
              orElse: () => MaintenanceTimelineStatus.submitted,
            )
          : null,
      priority: json['priority'] != null
          ? MaintenancePriority.values.firstWhere(
              (e) => e.name == json['priority'],
              orElse: () => MaintenancePriority.low,
            )
          : null,
      timeAgo: json['timeAgo'],
      imageUrls: json['imageUrls'] != null
          ? List<String>.from(json['imageUrls'])
          : null,
      description: json['description'],
      closingNotes: json['closingNotes'],
      beforePhotos: json['beforePhotos'] != null
          ? List<String>.from(json['beforePhotos'])
          : null,
      afterPhotos: json['afterPhotos'] != null
          ? List<String>.from(json['afterPhotos'])
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'timelineStatus': timelineStatus?.name,
        'priority': priority?.name,
        'timeAgo': timeAgo,
        'imageUrls': imageUrls,
        'description': description,
        'closingNotes': closingNotes,
        'beforePhotos': beforePhotos,
        'afterPhotos': afterPhotos,
      };
}
