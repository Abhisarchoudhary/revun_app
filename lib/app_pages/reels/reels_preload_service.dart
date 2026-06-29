import 'package:revun/api/api_service/my_stays_service.dart';
import 'package:revun/api/api_service/reels_service.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:revun/utils/constants.dart';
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

  /// Property ids the current user has already reserved. Hides the reel Reserve
  /// CTA (mirrors the Property Details bottom bar). Cached here so a Reels-tab
  /// rebuild re-seeds it without an app restart.
  Set<String> reservedPropertyIds = {};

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

      // Know which properties are already reserved so the feed can hide the
      // Reserve CTA on the very first open (mirrors Property Details).
      await refreshReserved();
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

  /// Re-fetch the reserved property ids from My Stays. Best-effort: leaves the
  /// existing set untouched on failure, and no-ops for guests (no token).
  Future<void> refreshReserved() async {
    if (token == null) return;
    try {
      reservedPropertyIds = await MyStaysService.getReservedPropertyIds();
    } catch (_) {
      // Keep whatever we had; the feed just shows Reserve until it resolves.
    }
  }

  /// Optimistically record a reservation made from the feed (the reserve POST
  /// fires on tap) so the Reserve CTA hides at once and survives a tab rebuild.
  void markReserved(String propertyId) {
    if (propertyId.isEmpty) return;
    reservedPropertyIds = {...reservedPropertyIds, propertyId};
  }

  /// Fold fresh property state (e.g. a tour scheduled since launch) into the
  /// cached reels by id — preserving reel order/ids/urls so warmed video
  /// controllers stay valid — so the next tab open seeds the updated CTA state.
  void mergeProperties(Map<String, ReelProperty?> propertiesById) {
    for (var i = 0; i < reels.length; i++) {
      final id = reels[i].id;
      if (id != null && propertiesById.containsKey(id)) {
        reels[i] = reels[i].copyWith(property: propertiesById[id]);
      }
    }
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
