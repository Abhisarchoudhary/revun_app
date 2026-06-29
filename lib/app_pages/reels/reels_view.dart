import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/chat/widgets/contacts/contact_list_screen.dart';
import 'package:revun/app_pages/property_details/property_action_helper.dart';
import 'package:revun/app_pages/reels/cubit/reels_cubit.dart';
import 'package:revun/app_pages/reels/cubit/reels_state.dart';
import 'package:revun/app_pages/reels/reels_preferences_view.dart';
import 'package:revun/app_pages/reels/reels_preload_service.dart';
import 'package:revun/app_pages/reels/widgets/reel_item.dart';
import 'package:revun/app_pages/reels/widgets/reel_toast.dart';
import 'package:revun/app_pages/profile_view/profile_screen.dart';
import 'package:revun/app_pages/wishlist/cubit/wishlist_cubit.dart';
import 'package:revun/app_pages/wishlist/widgets/wishlist_bottom_sheet.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_enums.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';
import 'package:video_player/video_player.dart';

/// Instagram-style full-screen reels feed. Replaces the Tours tab in the
/// bottom navigation bar.
class ReelsView extends StatelessWidget {
  /// When provided, the feed shows exactly these reels (e.g. a single reel
  /// opened from the wishlist) with pagination disabled. Otherwise it loads the
  /// full paginated feed.
  final List<Reel>? initialReels;

  /// Invoked when back is pressed while the feed is shown as a bottom-nav tab
  /// (the tab has no route to pop, so the host swaps to the Home tab instead).
  /// Null for a standalone reel, where back falls back to a normal route pop.
  final VoidCallback? onBack;

  const ReelsView({super.key, this.initialReels, this.onBack});

  @override
  Widget build(BuildContext context) {
    final single = initialReels != null && initialReels!.isNotEmpty;
    return BlocProvider(
      create: (_) {
        final cubit = ReelsCubit();
        if (single) {
          cubit.seedReels(initialReels!);
        } else {
          final cache = ReelsPreloadService.instance.reels;
          // Seed instantly from the launch-time preload; otherwise cold load.
          if (cache.isNotEmpty) {
            cubit.seedReels(cache);
          } else {
            cubit.loadReels();
          }
          // Fold any tour scheduled since launch into the cached first page so
          // the Schedule CTA reflects it without an app restart.
          cubit.refreshScheduledState();
        }
        // Hide the Reserve CTA on already-reserved properties: seed instantly
        // from the launch cache, then refresh the authoritative ids on this
        // tab open (reels remounts each open) so a reservation made elsewhere
        // this session is reflected without an app restart.
        cubit.seedReserved();
        cubit.refreshReserved();
        return cubit;
      },
      child: _ReelsBody(enablePagination: !single, onBack: onBack),
    );
  }
}

class _ReelsBody extends StatefulWidget {
  final bool enablePagination;
  final VoidCallback? onBack;

  const _ReelsBody({this.enablePagination = true, this.onBack});

  @override
  State<_ReelsBody> createState() => _ReelsBodyState();
}

class _ReelsBodyState extends State<_ReelsBody> {
  final PageController _pageController = PageController();

  /// Active + preloaded controllers, keyed by reel index.
  final Map<int, VideoPlayerController> _controllers = {};

  /// Indices whose controller is borrowed from [ReelsPreloadService] — the feed
  /// must not dispose these, only return them.
  final Set<int> _borrowed = {};

  int _currentIndex = 0;

  /// How many reels ahead/behind the active one to keep buffered so playback
  /// starts from frame 0 the instant the user swipes.
  static const int _preloadRadius = 1;

  /// Distance from the end of the loaded list at which to fetch the next page.
  /// With a 5-reel first batch this fires on the 3rd reel.
  static const int _prefetchThreshold = 3;

  /// Space the CTA buttons need so they sit above the bottom navigation bar.
  static const double _navBarClearance = 90;

  /// Ids of reels saved this session — drives the bookmark fill and lets Undo
  /// restore a just-removed save. (The feed API doesn't return a liked flag.)
  final Set<String> _savedReelIds = {};

  /// Reel ids whose backend bookmark state has already been seeded into
  /// [_savedReelIds]. Guards against re-seeding (which would resurrect a reel
  /// the user just unsaved) when the same reel reappears in a later page.
  final Set<String> _seededBookmarkIds = {};

  @override
  void initState() {
    super.initState();
    // Seeded-from-cache reels are present before the first build, so the
    // length-change listener won't fire — kick off the initial sync here.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reels = context.read<ReelsCubit>().state.reels;
      if (reels.isNotEmpty) {
        _syncControllers(reels);
        // Seed bookmark state here too — the listener skips the initial state.
        setState(() => _seedSavedReels(reels));
      }
    });
  }

  @override
  void dispose() {
    // Dispose only feed-owned controllers; return borrowed ones to the service.
    _controllers.forEach((index, controller) {
      if (!_borrowed.contains(index)) controller.dispose();
    });
    _controllers.clear();
    _borrowed.clear();
    ReelsPreloadService.instance.release();
    _pageController.dispose();
    super.dispose();
  }

  /// Keep controllers for [_currentIndex] ± [_preloadRadius] alive, dispose the
  /// rest, and play only the active reel (neighbours stay buffered at frame 0).
  void _syncControllers(List<Reel> reels) {
    final keep = <int>{};
    for (
      var i = _currentIndex - _preloadRadius;
      i <= _currentIndex + _preloadRadius;
      i++
    ) {
      if (i >= 0 && i < reels.length) keep.add(i);
    }

    // Drop controllers that fell outside the window. Borrowed ones are
    // returned to the service (paused + rewound); owned ones are disposed.
    final stale = _controllers.keys.where((k) => !keep.contains(k)).toList();
    for (final k in stale) {
      final controller = _controllers.remove(k);
      if (_borrowed.remove(k)) {
        if (controller != null && controller.value.isInitialized) {
          controller.pause();
          controller.seekTo(Duration.zero);
        }
      } else {
        controller?.dispose();
      }
    }

    // Bring controllers entering the window online — borrow a launch-warmed one
    // when available, otherwise create + initialise.
    for (final i in keep) {
      if (_controllers.containsKey(i)) continue;
      final warm = ReelsPreloadService.instance.take(i);
      if (warm != null) {
        _controllers[i] = warm;
        _borrowed.add(i);
        continue;
      }
      final url = reels[i].url;
      if (url == null || url.isEmpty) continue;
      _controllers[i] = _createController(i, url);
    }

    _applyPlayback();
  }

  VideoPlayerController _createController(int index, String url) {
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    controller
        .initialize()
        .then((_) {
          if (!mounted || _controllers[index] != controller) return;
          controller.setLooping(true);
          controller.setVolume(1);
          _applyPlayback();
          setState(() {}); // swap thumbnail → video once ready
        })
        .catchError((_) {});
    return controller;
  }

  /// Play the active controller, pause + rewind the buffered neighbours.
  void _applyPlayback() {
    _controllers.forEach((index, controller) {
      if (!controller.value.isInitialized) return;
      if (index == _currentIndex) {
        controller.play();
      } else {
        controller.pause();
        controller.seekTo(Duration.zero);
      }
    });
  }

  void _onPageChanged(int index, ReelsCubit cubit, List<Reel> reels) {
    _currentIndex = index;
    _syncControllers(reels);
    setState(() {});
    // Prefetch the next batch once the user is 3 reels from the end (e.g. on
    // the 3rd of the first 5) so playback stays continuous. Skipped in
    // single-reel mode (e.g. opened from the wishlist).
    if (widget.enablePagination &&
        index >= reels.length - _prefetchThreshold) {
      cubit.loadMore();
    }
  }

  void _openProperty(String? propertyId) {
    if (propertyId == null || propertyId.isEmpty) return;
    NavigationService.navigateTo(
      AppRoutes.propertyDetailsView,
      arguments: {"id": propertyId},
    );
  }

  /// Open the profile of the agent assigned to this reel's scheduled tour.
  void _openAgent(Reel reel) {
    final agent = reel.property?.tourScheduled?.agent;
    final agentId = agent?.id;
    if (agentId == null || agentId.isEmpty) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ProfileScreen(userName: agent?.name, userId: agentId),
      ),
    );
  }

  /// Bookmark tap: like the reel, then open the wishlist picker in REEL mode
  /// (same flow as the property heart in Property Details).
  /// Bookmark is a toggle. Not saved → like it + open the wishlist picker.
  /// Already saved → remove the like and offer Undo via a bottom toast.
  Future<void> _onSaveTap(Reel reel) async {
    final reelId = reel.id;
    if (reelId == null || reelId.isEmpty) return;
    if (_savedReelIds.contains(reelId)) {
      _unsaveReel(reel);
    } else {
      await _saveReel(reel);
    }
  }

  Future<void> _saveReel(Reel reel) async {
    final reelId = reel.id;
    if (reelId == null || reelId.isEmpty) return;
    setState(() => _savedReelIds.add(reelId));
    // Keep the launch cache in sync so a tab rebuild re-seeds the saved state.
    ReelsPreloadService.instance.setBookmarked(reelId, true);
    await context.read<WishListCubit>().addToLikedApiCall(
      reelId,
      type: WishlistType.REEL,
    );
    if (!mounted) return;
    _openReelWishlistSheet(reel);
  }

  /// Wishlist picker for a saved reel — lets the user file it into a wishlist.
  void _openReelWishlistSheet(Reel reel) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      builder:
          (_) => WishlistBottomSheet(
            propertyId: reel.id ?? '',
            type: WishlistType.REEL,
            linkedPropertyId: reel.property?.id,
          ),
    );
  }

  /// Unsave: remove from liked, then show a "Tour removed" toast with Undo.
  Future<void> _unsaveReel(Reel reel) async {
    final reelId = reel.id!;
    setState(() => _savedReelIds.remove(reelId));
    ReelsPreloadService.instance.setBookmarked(reelId, false);
    await context.read<WishListCubit>().removeLikedApiCall(
      [reelId],
      type: WishlistType.REEL,
    );
    if (!mounted) return;
    showReelToast(
      context,
      message: AppLocalizations.of(context).reelsTourRemoved,
      actionLabel: AppLocalizations.of(context).reelsUndo,
      onAction: () => _resaveReel(reel),
    );
  }

  /// Undo of an unsave: re-like via the API and confirm with a toast.
  Future<void> _resaveReel(Reel reel) async {
    final reelId = reel.id!;
    setState(() => _savedReelIds.add(reelId));
    ReelsPreloadService.instance.setBookmarked(reelId, true);
    await context.read<WishListCubit>().addToLikedApiCall(
      reelId,
      type: WishlistType.REEL,
    );
    if (!mounted) return;
    // Reopen the wishlist picker (toast floats over it, per Figma 2055-16832)
    // so the user can move the re-saved reel into a wishlist.
    _openReelWishlistSheet(reel);
    showReelToast(
      context,
      message: AppLocalizations.of(context).reelsTourSavedAgain,
    );
  }

  /// Share tap: open the contact picker in share-reel mode. The picker lets
  /// the user tick contacts (Save & Next sends the reel to each chat) or share
  /// externally via the bottom apps panel.
  void _openShareContacts(Reel reel) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => ContactListScreen(shareReel: reel)),
    );
  }

  /// Seed bookmark state from the backend `isBookmarked` flag the first time
  /// each reel is seen. Seeded once per id so a reel the user unsaved is not
  /// re-added when a later page repeats it.
  void _seedSavedReels(List<Reel> reels) {
    for (final reel in reels) {
      final id = reel.id;
      if (id == null || id.isEmpty || !_seededBookmarkIds.add(id)) continue;
      if (reel.isBookmarked) _savedReelIds.add(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final scaffold = _buildScaffold(context);
    // As a bottom-nav tab there is no route to pop, so back (arrow OR system)
    // returns to Home instead of tearing down the whole nav. Standalone reels
    // have no onBack and fall through to a normal pop.
    if (widget.onBack == null) return scaffold;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        widget.onBack!();
      },
      child: scaffold,
    );
  }

  Widget _buildScaffold(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: BlocConsumer<ReelsCubit, ReelsState>(
        // Build controllers as soon as the feed (or new pages) arrive.
        listenWhen: (prev, curr) => prev.reels.length != curr.reels.length,
        listener: (_, state) {
          _syncControllers(state.reels);
          _seedSavedReels(state.reels);
        },
        builder: (context, state) {
          if (state.isLoading && state.reels.isEmpty) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.textWhiteColor),
            );
          }

          if (state.reels.isEmpty) {
            return Center(
              child: Text(
                state.error ??
                    AppLocalizations.of(context).reelsNoReelsAvailable,
                style: AppTextStyleSU.regular16(AppColors.textWhiteColor),
              ),
            );
          }

          final cubit = context.read<ReelsCubit>();
          return Stack(
            children: [
              PageView.builder(
            controller: _pageController,
            scrollDirection: Axis.vertical,
            itemCount: state.reels.length,
            onPageChanged: (index) => _onPageChanged(index, cubit, state.reels),
            itemBuilder: (context, index) {
              final reel = state.reels[index];
              return ReelItem(
                key: ValueKey(reel.id ?? index),
                reel: reel,
                controller: _controllers[index],
                isActive: index == _currentIndex,
                // Clear the bottom nav bar only in the feed; a standalone reel
                // (opened from chat / wishlist) has no nav bar, so anchor the
                // bottom UI to the screen edge.
                bottomInset: widget.enablePagination ? _navBarClearance.h : 0,
                isSaved: _savedReelIds.contains(reel.id),
                isReserved: state.reservedPropertyIds.contains(
                  reel.property?.id,
                ),
                onLike: (liked) => cubit.toggleLike(index, liked),
                onShare: () => _openShareContacts(reel),
                onSave: () => _onSaveTap(reel),
                onPropertyTap: () => _openProperty(reel.property?.id),
                onAgentTap: () => _openAgent(reel),
                onReserve: () {
                  PropertyActionHelper.reserve(
                    context,
                    propertyId: reel.property?.id ?? '',
                    openingPage: AppRoutes.bottomNavigationBarView,
                  );
                  // Reserve POST fires on tap → optimistically hide Reserve and
                  // sync the cache so it stays hidden on a tab rebuild.
                  cubit.markReserved(reel.property?.id);
                },
                onScheduleTour:
                    () => PropertyActionHelper.scheduleTour(
                      context,
                      propertyId: reel.property?.id ?? '',
                    ),
              );
            },
          ),
              _buildReelsTopBar(),
            ],
          );
        },
      ),
    );
  }

  /// Screen-level top bar (back + filter). Belongs to the screen, not to an
  /// individual reel. Filter opens the Manage Preferences page.
  Widget _buildReelsTopBar() {
    return Align(
      alignment: Alignment.topCenter,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              InkResponse(
                onTap: () =>
                    widget.onBack != null
                        ? widget.onBack!()
                        : Navigator.of(context).maybePop(),
                radius: 24.r,
                child: Icon(
                  Icons.arrow_back_ios_new,
                  color: AppColors.textWhiteColor,
                  size: 18.sp,
                ),
              ),
              InkResponse(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ReelsPreferencesView(),
                    ),
                  );
                },
                radius: 24.r,
                child: Icon(
                  Icons.tune,
                  color: AppColors.textWhiteColor,
                  size: 22.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
