class ContactModel {
  final String id;
  final String name;
  final String? avatarUrl;
  final bool isFavorite;

  const ContactModel({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.isFavorite = false,
  });

  ContactModel copyWith({
    String? id,
    String? name,
    String? avatarUrl,
    bool? isFavorite,
  }) {
    return ContactModel(
      id: id ?? this.id,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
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
