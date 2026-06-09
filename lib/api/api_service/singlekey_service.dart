import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/screening/screening_report.dart';
import 'package:revun/models/screening/screening_response.dart';

class SingleKeyService {
  /// Starts a SingleKey screening (e.g. BACKGROUND_CHECK) and returns the
  /// screening details, including the [tenantFormUrl] to open in a WebView.
  static Future<ScreeningResponse?> startScreening({
    String screeningType = 'BACKGROUND_CHECK',
  }) async {
    final data = await BaseService().post(
      ApiUrl.screeningStartUrl,
      data: {'screening_type': screeningType},
      isShowMessage: false,
    );
    if (data != null) {
      return ScreeningResponse.fromJson(data);
    }
    return null;
  }

  /// Lists the tenant's screenings (used to poll for completion). Defaults to
  /// the most recent COMPLETE BACKGROUND_CHECK screenings.
  static Future<ScreeningListResponse?> getScreenings({
    String type = 'BACKGROUND_CHECK',

    int page = 1,
    int limit = 10,
    String sortOrder = 'desc',
  }) async {
    final data = await BaseService().get(
      ApiUrl.screeningsListUrl,
      queryParameters: {
        'page': page,
        'limit': limit,
        'sort_order': sortOrder,
        'type': type,
      },
    );
    print("Screenings list data: $data");
    if (data != null) {
      return ScreeningListResponse.fromJson(data);
    }
    return null;
  }

  /// Fetches a fresh report URL for a completed screening, including the PDF
  /// ([reportUrl]) and full HTML report ([htmlReportUrl]).
  static Future<ScreeningReportResponse?> getReportUrl(
    String screeningId,
  ) async {
    final data = await BaseService().get(
      ApiUrl.screeningReportUrl(screeningId),
    );
    if (data != null) {
      return ScreeningReportResponse.fromJson(data);
    }
    return null;
  }
}
