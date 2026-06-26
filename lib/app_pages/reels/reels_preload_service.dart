import 'package:revun/api/api_service/reels_service.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:video_player/video_player.dart';

/// Warms the reels feed at app launch so the Reels tab plays in a split second
/// when first opened.
///
/// It pre-fetches the first page of reels and initialises the first video
/// controller(s). [ReelsView] reads [reels] to seed its cubit without an API
/// round-trip, and [take] to borrow an already-buffered controller. The
/// service keeps ownership of warmed controllers across [ReelsView] lifecycles
/// (so re-opening the tab stays instant); the feed must NOT dispose them.
class ReelsPreloadService {
  ReelsPreloadService._();
  static final ReelsPreloadService instance = ReelsPreloadService._();

  /// How many leading videos to buffer at launch. 1 is enough for an instant
  /// first frame; the feed's own ±1 window preloads the rest on open.
  static const int warmCount = 1;

  List<Reel> reels = [];
  final Map<int, VideoPlayerController> _warm = {};
  bool _warming = false;

  bool get isWarmed => reels.isNotEmpty;

  /// Fire-and-forget from app start. Safe to call multiple times.
  Future<void> warmUp() async {
    if (_warming || reels.isNotEmpty) return;
    _warming = true;
    try {
      final fetched = await ReelsService.getReels(page: 1, limit: 5);
      if (fetched.isEmpty) return;
      reels = fetched;

      for (var i = 0; i < warmCount && i < fetched.length; i++) {
        final url = fetched[i].url;
        if (url == null || url.isEmpty) continue;
        final controller = VideoPlayerController.networkUrl(Uri.parse(url));
        _warm[i] = controller;
        try {
          await controller.initialize();
          await controller.setLooping(true);
          await controller.setVolume(1);
        } catch (_) {
          _warm.remove(i)?.dispose();
        }
      }
    } catch (_) {
      // Leave unwarmed; the feed falls back to a normal cold load.
    } finally {
      _warming = false;
    }
  }

  /// Reflect a save/unsave on the cached reel so re-seeding the feed (when the
  /// Reels tab is torn down and rebuilt) shows the latest bookmark state instead
  /// of the stale launch snapshot. No-op if the reel isn't in the cache (a later
  /// page reel is re-fetched fresh from the API on reload anyway).
  void setBookmarked(String reelId, bool bookmarked) {
    final index = reels.indexWhere((r) => r.id == reelId);
    if (index == -1) return;
    reels[index] = reels[index].copyWith(isBookmarked: bookmarked);
  }

  /// Reflect a like/unlike on the cached reel so re-seeding the feed keeps the
  /// latest like state + count instead of the stale launch snapshot. No-op if
  /// the reel isn't cached (later-page reels reload fresh from the API).
  void setLiked(String reelId, bool liked, int? likeCount) {
    final index = reels.indexWhere((r) => r.id == reelId);
    if (index == -1) return;
    reels[index] = reels[index].copyWith(isLiked: liked, likeCount: likeCount);
  }

  /// Borrow a warmed controller for [index] (service retains ownership).
  VideoPlayerController? take(int index) => _warm[index];

  bool isWarm(int index) => _warm.containsKey(index);

  /// Pause + rewind warmed controllers when the feed is torn down so the next
  /// visit starts clean.
  void release() {
    for (final controller in _warm.values) {
      if (controller.value.isInitialized) {
        controller.pause();
        controller.seekTo(Duration.zero);
      }
    }
  }
}
