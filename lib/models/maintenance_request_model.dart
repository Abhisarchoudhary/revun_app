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
  final String? tenantName;
  final String? tenantProfilePhoto;
  final String? propertyAddress;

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
    this.tenantName,
    this.tenantProfilePhoto,
    this.propertyAddress,
  });

  factory MaintenanceRequest.fromJson(Map<String, dynamic> json) {
    final tenant = json['tenant'] as Map<String, dynamic>?;
    final property = json['property'] as Map<String, dynamic>?;

    String? tenantName;
    if (tenant != null) {
      final first = tenant['first_name'] as String? ?? '';
      final last = tenant['last_name'] as String? ?? '';
      tenantName = '$first $last'.trim();
      if (tenantName.isEmpty) tenantName = null;
    }

    return MaintenanceRequest(
      id: json['id'],
      title: (json['service_category'] as String?)?.isNotEmpty == true
          ? json['service_category']
          : (json['description'] as String?)?.isNotEmpty == true
              ? json['description']
              : json['title'],
      timelineStatus: _statusFromApi(json['status']),
      priority: _priorityFromApi(json['priority']),
      timeAgo: json['created_at'] != null
          ? _timeAgoFromIso(json['created_at'])
          : json['timeAgo'],
      imageUrls: _extractPhotos(json),
      description: json['description'],
      closingNotes: json['closing_notes'] ?? json['closingNotes'],
      beforePhotos: json['before_photos'] != null
          ? List<String>.from(json['before_photos'])
          : null,
      afterPhotos: json['after_photos'] != null
          ? List<String>.from(json['after_photos'])
          : null,
      tenantName: tenantName,
      tenantProfilePhoto: tenant?['profile_photo'] as String?,
      propertyAddress: property?['address'] as String?,
    );
  }

  static MaintenanceTimelineStatus? _statusFromApi(dynamic status) {
    switch ((status as String?)?.toUpperCase()) {
      case 'PENDING':
        return MaintenanceTimelineStatus.submitted;
      case 'AUTHORIZED':
        return MaintenanceTimelineStatus.authorized;
      case 'DECLINED':
      case 'REJECTED':
        return MaintenanceTimelineStatus.declined;
      case 'IN_PROGRESS':
      case 'INPROGRESS':
        return MaintenanceTimelineStatus.inProgress;
      case 'COMPLETED':
      case 'CLOSED':
        return MaintenanceTimelineStatus.completed;
      default:
        return status != null ? MaintenanceTimelineStatus.submitted : null;
    }
  }

  static MaintenancePriority? _priorityFromApi(dynamic priority) {
    switch ((priority as String?)?.toUpperCase()) {
      case 'HIGH':
        return MaintenancePriority.high;
      case 'MEDIUM':
        return MaintenancePriority.medium;
      case 'LOW':
        return MaintenancePriority.low;
      default:
        return null;
    }
  }

  static List<String>? _extractPhotos(Map<String, dynamic> json) {
    for (final key in ['photos', 'attachments', 'images', 'imageUrls', 'uploads']) {
      final val = json[key];
      if (val is List && val.isNotEmpty) {
        final urls = val
            .map((e) => e is Map ? (e['url'] ?? e['path'] ?? '') : e.toString())
            .where((s) => s.isNotEmpty)
            .cast<String>()
            .toList();
        if (urls.isNotEmpty) return urls;
      }
    }
    return null;
  }

  static String _timeAgoFromIso(String iso) {
    try {
      final dt = DateTime.parse(iso).toLocal();
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 60) return '${diff.inMinutes} min. ago';
      if (diff.inHours < 24) return '${diff.inHours} hr. ago';
      if (diff.inDays == 1) return '1 day ago';
      return '${diff.inDays} days ago';
    } catch (_) {
      return iso;
    }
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
        'tenantName': tenantName,
        'tenantProfilePhoto': tenantProfilePhoto,
        'propertyAddress': propertyAddress,
      };
}
