import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:revun/app_pages/property_details/property_action_helper.dart';
import 'package:revun/app_pages/reels/cubit/reels_cubit.dart';
import 'package:revun/app_pages/reels/cubit/reels_state.dart';
import 'package:revun/app_pages/reels/reels_preload_service.dart';
import 'package:revun/app_pages/reels/widgets/reel_item.dart';
import 'package:revun/l10n/gen/app_localizations.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/theme/app_colors.dart';
import 'package:revun/utils/app_textstyle_su.dart';
import 'package:revun/utils/navigation.dart';
import 'package:share_plus/share_plus.dart';
import 'package:video_player/video_player.dart';

/// Instagram-style full-screen reels feed. Replaces the Tours tab in the
/// bottom navigation bar.
class ReelsView extends StatelessWidget {
  const ReelsView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = ReelsCubit();
        final cache = ReelsPreloadService.instance.reels;
        // Seed instantly from the launch-time preload; otherwise cold load.
        if (cache.isNotEmpty) {
          cubit.seedReels(cache);
        } else {
          cubit.loadReels();
        }
        return cubit;
      },
      child: const _ReelsBody(),
    );
  }
}

class _ReelsBody extends StatefulWidget {
  const _ReelsBody();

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

  @override
  void initState() {
    super.initState();
    // Seeded-from-cache reels are present before the first build, so the
    // length-change listener won't fire — kick off the initial sync here.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final reels = context.read<ReelsCubit>().state.reels;
      if (reels.isNotEmpty) _syncControllers(reels);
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
    // the 3rd of the first 5) so playback stays continuous.
    if (index >= reels.length - _prefetchThreshold) cubit.loadMore();
  }

  void _openProperty(String? propertyId) {
    if (propertyId == null || propertyId.isEmpty) return;
    NavigationService.navigateTo(
      AppRoutes.propertyDetailsView,
      arguments: {"id": propertyId},
    );
  }

  void _shareReel(Reel reel) {
    final url = reel.url;
    if (url == null || url.isEmpty) return;
    final address = reel.property?.address;
    final text =
        address != null && address.isNotEmpty
            ? '${AppLocalizations.of(context).reelsSharePropertyPrefix} $address\n$url'
            : url;
    SharePlus.instance.share(ShareParams(text: text));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.blackColor,
      body: BlocConsumer<ReelsCubit, ReelsState>(
        // Build controllers as soon as the feed (or new pages) arrive.
        listenWhen: (prev, curr) => prev.reels.length != curr.reels.length,
        listener: (_, state) => _syncControllers(state.reels),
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
          return PageView.builder(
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
                bottomInset: _navBarClearance.h,
                onBack: () => Navigator.of(context).maybePop(),
                onFilter: () {},
                onLike: (liked) => cubit.toggleLike(index, liked),
                onShare: () => _shareReel(reel),
                onPropertyTap: () => _openProperty(reel.property?.id),
                onReserve:
                    () => PropertyActionHelper.reserve(
                      context,
                      propertyId: reel.property?.id ?? '',
                      openingPage: AppRoutes.bottomNavigationBarView,
                    ),
                onScheduleTour:
                    () => PropertyActionHelper.scheduleTour(
                      context,
                      propertyId: reel.property?.id ?? '',
                    ),
              );
            },
          );
        },
      ),
    );
  }
}
