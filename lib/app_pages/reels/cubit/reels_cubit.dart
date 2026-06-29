import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:revun/api/api_service/reels_service.dart';
import 'package:revun/app_pages/reels/cubit/reels_state.dart';
import 'package:revun/app_pages/reels/reels_preload_service.dart';
import 'package:revun/models/reels/reel.dart';
import 'package:revun/utils/constants.dart';

class ReelsCubit extends Cubit<ReelsState> {
  ReelsCubit() : super(ReelsState.initial());

  static const int _pageSize = 5;

  /// Seed the feed instantly from the launch-time preload cache, skipping the
  /// initial API round-trip.
  void seedReels(List<Reel> cached) {
    emit(
      state.copyWith(
        reels: cached,
        isLoading: false,
        page: 1,
        hasMore: cached.length >= _pageSize,
      ),
    );
  }

  /// Initial load (also used for pull-to-refresh).
  Future<void> loadReels() async {
    emit(state.copyWith(isLoading: true, error: null));
    try {
      final reels = await ReelsService.getReels(page: 1, limit: _pageSize);
      emit(
        state.copyWith(
          reels: reels,
          isLoading: false,
          page: 1,
          hasMore: reels.length >= _pageSize,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isLoading: false, error: 'Failed to load reels'));
    }
  }

  /// Fetch the next page when the user nears the end of the feed.
  Future<void> loadMore() async {
    if (state.isLoadingMore || !state.hasMore || state.isLoading) return;

    emit(state.copyWith(isLoadingMore: true));
    final nextPage = state.page + 1;
    try {
      final more = await ReelsService.getReels(
        page: nextPage,
        limit: _pageSize,
      );
      emit(
        state.copyWith(
          reels: [...state.reels, ...more],
          isLoadingMore: false,
          page: nextPage,
          hasMore: more.length >= _pageSize,
        ),
      );
    } catch (_) {
      emit(state.copyWith(isLoadingMore: false));
    }
  }

  /// Optimistic like toggle backed by `POST /reels/like`. Updates the in-memory
  /// feed and the launch cache right away (so the state survives a Reels-tab
  /// rebuild), persists via the API, then reverts both on failure.
  Future<void> toggleLike(int index, bool liked) async {
    if (index < 0 || index >= state.reels.length) return;
    final reel = state.reels[index];
    final reelId = reel.id;
    final current = reel.likeCount ?? 0;
    final updated = reel.copyWith(
      likeCount: liked ? current + 1 : (current > 0 ? current - 1 : 0),
      isLiked: liked,
    );
    _replaceReel(index, updated);
    if (reelId == null || reelId.isEmpty) return;

    // Keep the launch cache in sync so a tab rebuild re-seeds the like state,
    // and the backend now persists it for the next app start.
    ReelsPreloadService.instance.setLiked(reelId, liked, updated.likeCount);

    final ok = await ReelsService.likeReel(reelId, liked);
    if (ok) return;

    // Revert UI + cache if the request failed.
    final at = state.reels.indexWhere((r) => r.id == reelId);
    if (at != -1) _replaceReel(at, reel);
    ReelsPreloadService.instance.setLiked(reelId, reel.isLiked, reel.likeCount);
  }

  void _replaceReel(int index, Reel reel) {
    if (index < 0 || index >= state.reels.length) return;
    final list = List<Reel>.from(state.reels);
    list[index] = reel;
    emit(state.copyWith(reels: list));
  }

  /// Seed the reserved-property set instantly from the launch cache so the
  /// Reserve CTA hides on already-reserved reels without a round-trip.
  void seedReserved() {
    emit(
      state.copyWith(
        reservedPropertyIds: {
          ...ReelsPreloadService.instance.reservedPropertyIds,
        },
      ),
    );
  }

  /// Refresh the authoritative reserved-property ids (My Stays) on a Reels-tab
  /// open so a reservation made elsewhere this session hides the Reserve CTA
  /// without an app restart. Also re-syncs the launch cache.
  Future<void> refreshReserved() async {
    if (token == null) return;
    await ReelsPreloadService.instance.refreshReserved();
    emit(
      state.copyWith(
        reservedPropertyIds: {
          ...ReelsPreloadService.instance.reservedPropertyIds,
        },
      ),
    );
  }

  /// Optimistically hide the Reserve CTA right after a reel Reserve tap (the
  /// reserve POST fires immediately in PropertyActionHelper), syncing the live
  /// feed + launch cache so it stays hidden across a tab rebuild. A later
  /// [refreshReserved] reconciles the edge cases (guest / incomplete profile).
  void markReserved(String? propertyId) {
    if (propertyId == null || propertyId.isEmpty) return;
    ReelsPreloadService.instance.markReserved(propertyId);
    emit(
      state.copyWith(
        reservedPropertyIds: {...state.reservedPropertyIds, propertyId},
      ),
    );
  }

  /// Pull fresh first-page reels and fold their latest property state (e.g. a
  /// tour scheduled since launch) into the live feed + launch cache by id —
  /// without touching reel order, ids, or video controllers — so the Schedule
  /// CTA updates without an app restart.
  Future<void> refreshScheduledState() async {
    List<Reel> fresh;
    try {
      fresh = await ReelsService.getReels(page: 1, limit: _pageSize);
    } catch (_) {
      return;
    }
    if (fresh.isEmpty) return;
    final byId = <String, ReelProperty?>{
      for (final r in fresh)
        if (r.id != null) r.id!: r.property,
    };
    if (byId.isEmpty) return;

    final updated = [
      for (final r in state.reels)
        (r.id != null && byId.containsKey(r.id))
            ? r.copyWith(property: byId[r.id])
            : r,
    ];
    emit(state.copyWith(reels: updated));
    ReelsPreloadService.instance.mergeProperties(byId);
  }
}
