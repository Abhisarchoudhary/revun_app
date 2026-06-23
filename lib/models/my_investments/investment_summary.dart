/// Owner investment summary returned by `GET /my-investment/summary`.
///
/// Maps the `data.summary` block of the response. Property-type counts arrive
/// as a free-form `properties_by_type` map (e.g. `{ "Condo": 3, "House": 1 }`),
/// so [condosCount] / [housesCount] / [apartmentsCount] bucket it by key.
class InvestmentSummary {
  final int totalProperties;
  final int totalTours;
  final int totalTasks;
  final int totalOffers;
  final double occupancyPercentage;
  final Map<String, int> propertiesByType;
  final Map<String, int> propertiesByStatus;
  final LeadsAnalytics leadsAnalytics;

  const InvestmentSummary({
    this.totalProperties = 0,
    this.totalTours = 0,
    this.totalTasks = 0,
    this.totalOffers = 0,
    this.occupancyPercentage = 0,
    this.propertiesByType = const {},
    this.propertiesByStatus = const {},
    this.leadsAnalytics = const LeadsAnalytics(),
  });

  factory InvestmentSummary.fromJson(Map<String, dynamic> json) {
    return InvestmentSummary(
      totalProperties: _toInt(json['total_properties']),
      totalTours: _toInt(json['total_tours']),
      totalTasks: _toInt(json['total_tasks']),
      totalOffers: _toInt(json['total_offers']),
      occupancyPercentage: _toDouble(json['occupancy_percentage']),
      propertiesByType: _toCountMap(json['properties_by_type']),
      propertiesByStatus: _toCountMap(json['properties_by_status']),
      leadsAnalytics:
          json['leads_analytics'] is Map<String, dynamic>
              ? LeadsAnalytics.fromJson(
                json['leads_analytics'] as Map<String, dynamic>,
              )
              : const LeadsAnalytics(),
    );
  }

  /// Condo-type property count from [propertiesByType] (case-insensitive key).
  int get condosCount => _countFor('condo');

  /// House-type property count from [propertiesByType] (case-insensitive key).
  int get housesCount => _countFor('house');

  /// Apartment-type property count from [propertiesByType] (case-insensitive).
  int get apartmentsCount => _countFor('apart');

  int _countFor(String needle) {
    var total = 0;
    propertiesByType.forEach((key, value) {
      if (key.toLowerCase().contains(needle)) total += value;
    });
    return total;
  }

  static int _toInt(dynamic value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return int.tryParse('${value ?? ''}') ?? 0;
  }

  static double _toDouble(dynamic value) {
    if (value is num) return value.toDouble();
    return double.tryParse('${value ?? ''}') ?? 0.0;
  }

  static Map<String, int> _toCountMap(dynamic value) {
    if (value is Map) {
      return value.map((key, v) => MapEntry('$key', _toInt(v)));
    }
    return const {};
  }
}

class LeadsAnalytics {
  final int totalLeads;
  final int leasesSigned;
  final double conversionRate;

  const LeadsAnalytics({
    this.totalLeads = 0,
    this.leasesSigned = 0,
    this.conversionRate = 0,
  });

  factory LeadsAnalytics.fromJson(Map<String, dynamic> json) {
    return LeadsAnalytics(
      totalLeads: InvestmentSummary._toInt(json['total_leads']),
      leasesSigned: InvestmentSummary._toInt(json['leases_signed']),
      conversionRate: InvestmentSummary._toDouble(json['conversion_rate']),
    );
  }
}
