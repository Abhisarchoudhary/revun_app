String getInitials(String name) {
  final words = name.trim().split(RegExp(r'\s+'));
  if (words.isEmpty || words.first.isEmpty) return '';
  if (words.length == 1) {
    return words.first[0].toUpperCase();
  }
  return '${words.first[0]}${words.last[0]}'.toUpperCase();
}
