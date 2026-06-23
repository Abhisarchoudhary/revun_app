import 'package:revun/api/api_url.dart';
import 'package:revun/api/base_service.dart';
import 'package:revun/models/my_investments/investment_summary.dart';

class MyInvestmentsService {
  /// Fetch the owner's investment summary (property counts, occupancy %,
  /// leads analytics) for the My Investments dashboard.
  /// `GET /api/v2/my-investment/summary?owner_id=<id>[&property_type=<type>]`
  ///
  /// [propertyType] is an optional filter (e.g. `Residential`); omit it to get
  /// the full portfolio.
  static Future<InvestmentSummary?> getSummary({
    required String ownerId,
    String? propertyType,
  }) async {
    final response = await BaseService().get(
      ApiUrl.investmentSummaryUrl,
      queryParameters: {
        'owner_id': ownerId,
        if (propertyType != null && propertyType.isNotEmpty)
          'property_type': propertyType,
      },
    );

    final data = response?['data'];
    if (data is Map<String, dynamic>) {
      final summary = data['summary'];
      if (summary is Map<String, dynamic>) {
        return InvestmentSummary.fromJson(summary);
      }
    }
    return null;
  }
}
