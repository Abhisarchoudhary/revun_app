import 'package:revun/models/reels/reel.dart';

class ReelsState {
  final List<Reel> reels;
  final bool isLoading;
  final bool isLoadingMore;
  final bool hasMore;
  final int page;
  final String? error;

  /// Property ids the user has already reserved — hides the Reserve CTA on the
  /// matching reels (mirrors the Property Details bottom bar).
  final Set<String> reservedPropertyIds;

  const ReelsState({
    this.reels = const [],
    this.isLoading = false,
    this.isLoadingMore = false,
    this.hasMore = true,
    this.page = 1,
    this.error,
    this.reservedPropertyIds = const {},
  });

  factory ReelsState.initial() => const ReelsState();

  ReelsState copyWith({
    List<Reel>? reels,
    bool? isLoading,
    bool? isLoadingMore,
    bool? hasMore,
    int? page,
    String? error,
    Set<String>? reservedPropertyIds,
  }) {
    return ReelsState(
      reels: reels ?? this.reels,
      isLoading: isLoading ?? this.isLoading,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
      error: error,
      reservedPropertyIds: reservedPropertyIds ?? this.reservedPropertyIds,
    );
  }
}
