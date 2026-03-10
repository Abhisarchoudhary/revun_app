import 'package:rypm_app/app_pages/chat/model/channel_response_model.dart';

class ContactModel {
  final String id;
  final String name;
  final String? avatarUrl;
  final String? email;
  final String? phoneNumber;
  final bool isFavorite;

  const ContactModel({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.email,
    this.phoneNumber,
    this.isFavorite = false,
  });

  /// Create from AgentData returned by GET /chat/my-agents
  factory ContactModel.fromAgent(AgentData agent) {
    return ContactModel(
      id: agent.id,
      name: agent.fullName.isNotEmpty ? agent.fullName : (agent.email ?? 'Agent'),
      email: agent.email,
      phoneNumber: agent.phoneNumber,
    );
  }

  ContactModel copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    String? email,
    String? phoneNumber,
    bool? isFavorite,
  }) {
    return ContactModel(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      isFavorite: isFavorite ?? this.isFavorite,
    );
  }

  /// Get the first letter of the name for grouping
  String get firstLetter => name.isNotEmpty ? name[0].toUpperCase() : '#';

  /// Get initials for avatar placeholder
  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.length >= 2 && parts[0].isNotEmpty && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    final trimmed = name.trim();
    return trimmed.isNotEmpty ? trimmed[0].toUpperCase() : '?';
  }
}
