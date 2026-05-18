class RequestRecipient {
  final String id;
  final String name;
  final String? avatarUrl;
  final bool isRoommate;
  final bool isFavorite;

  const RequestRecipient({
    required this.id,
    required this.name,
    this.avatarUrl,
    this.isRoommate = false,
    this.isFavorite = false,
  });
}
