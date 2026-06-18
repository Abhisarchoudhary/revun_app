import 'package:flutter_test/flutter_test.dart';
import 'package:revun/services/chottu_link_service.dart';

void main() {
  group('ChottuLinkService.propertyIdFromUrl', () {
    test('returns id when propertyId query param present', () {
      const url = 'https://revun.com/property?propertyId=abc123';
      expect(ChottuLinkService.propertyIdFromUrl(url), 'abc123');
    });

    test('reads propertyId regardless of other params', () {
      const url = 'https://revun.chottu.link/x?foo=1&propertyId=42&bar=2';
      expect(ChottuLinkService.propertyIdFromUrl(url), '42');
    });

    test('returns null when propertyId absent', () {
      const url = 'https://revun.com/property?foo=bar';
      expect(ChottuLinkService.propertyIdFromUrl(url), isNull);
    });

    test('returns null for empty propertyId', () {
      const url = 'https://revun.com/property?propertyId=';
      expect(ChottuLinkService.propertyIdFromUrl(url), isNull);
    });

    test('reads id from canonical path-form short link', () {
      const url =
          'https://revun.chottu.link/property/c1ca5fb1-9643-4e8b-9bed-e00b339732ac';
      expect(
        ChottuLinkService.propertyIdFromUrl(url),
        'c1ca5fb1-9643-4e8b-9bed-e00b339732ac',
      );
    });

    test('query param wins over path segment when both present', () {
      const url = 'https://revun.chottu.link/property/pathId?propertyId=queryId';
      expect(ChottuLinkService.propertyIdFromUrl(url), 'queryId');
    });

    test('returns null for /property path with no id segment', () {
      const url = 'https://revun.chottu.link/property';
      expect(ChottuLinkService.propertyIdFromUrl(url), isNull);
    });
  });
}
