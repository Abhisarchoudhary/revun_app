import 'package:flutter_test/flutter_test.dart';
import 'package:revun/services/branch_service.dart';

void main() {
  group('BranchService.propertyIdFromBranchData', () {
    test('returns id when propertyId present as string', () {
      final data = {'+clicked_branch_link': true, 'propertyId': 'abc123'};
      expect(BranchService.propertyIdFromBranchData(data), 'abc123');
    });

    test('coerces non-string propertyId to string', () {
      final data = {'propertyId': 42};
      expect(BranchService.propertyIdFromBranchData(data), '42');
    });

    test('returns null when propertyId absent', () {
      final data = {'+clicked_branch_link': true};
      expect(BranchService.propertyIdFromBranchData(data), isNull);
    });

    test('returns null for empty map', () {
      expect(BranchService.propertyIdFromBranchData({}), isNull);
    });
  });
}
