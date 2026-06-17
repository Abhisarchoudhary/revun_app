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
}
