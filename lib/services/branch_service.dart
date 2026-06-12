class BranchService {
  BranchService._();

  /// Extracts the `propertyId` custom param from a Branch session data map.
  /// Returns null when absent. Pure — safe to unit test.
  static String? propertyIdFromBranchData(Map<dynamic, dynamic> data) {
    final value = data['propertyId'];
    if (value == null) return null;
    final id = value.toString();
    return id.isEmpty ? null : id;
  }
}
