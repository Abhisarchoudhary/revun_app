import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/reels/reel.dart';

class ReelsService {
  /// Fetch the reels feed.
  /// `GET /api/v2/reels?page=<page>&limit=<limit>&sort_order=<order>`
  static Future<List<Reel>> getReels({
    int page = 1,
    int limit = 10,
    String sortOrder = 'desc',
  }) async {
    final response = await BaseService().get(
      ApiUrl.reelsUrl,
      queryParameters: {
        'page': page,
        'limit': limit,
        'sort_order': sortOrder,
      },
    );

    final data = response?['data'];
    if (data is List) {
      return data
          .whereType<Map<String, dynamic>>()
          .map(Reel.fromJson)
          .toList();
    }
    return [];
  }

  /// Like / unlike a reel.
  /// `POST /api/v2/reels/like` with `{ "reel_id": <id>, "is_liked": <bool> }`.
  /// `is_liked: true` likes (count +1), `false` unlikes (count -1).
  /// Returns true when the request succeeds.
  static Future<bool> likeReel(String reelId, bool isLiked) async {
    if (reelId.isEmpty) return false;
    final response = await BaseService().post(
      ApiUrl.reelsLikeUrl,
      data: {'reel_id': reelId, 'is_liked': isLiked},
      isShowMessage: false,
    );
    return response != null;
  }

  /// Fetch a single reel by id (deep link / wishlist single-reel open).
  /// `GET /api/v2/reels/<id>` → `data` is one reel object. Returns null when
  /// the reel can't be fetched/parsed so callers can fall back gracefully.
  static Future<Reel?> getReelById(String id) async {
    if (id.isEmpty) return null;
    final response = await BaseService().get('${ApiUrl.reelsUrl}/$id');
    final data = response?['data'];
    if (data is Map<String, dynamic>) return Reel.fromJson(data);
    return null;
  }
}
