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

  group('ChottuLinkService.reelIdFromUrl', () {
    test('reads id from canonical reel path-form short link', () {
      const url =
          'https://revun.chottu.link/reel/3a1f789f-a6f8-4f4f-bafb-c5eb116fdb19';
      expect(
        ChottuLinkService.reelIdFromUrl(url),
        '3a1f789f-a6f8-4f4f-bafb-c5eb116fdb19',
      );
    });

    test('reads reelId query param', () {
      const url = 'https://revun.com/reel?reelId=r123&propertyId=p456';
      expect(ChottuLinkService.reelIdFromUrl(url), 'r123');
    });

    test('returns null when no reel id present', () {
      const url = 'https://revun.chottu.link/property/abc';
      expect(ChottuLinkService.reelIdFromUrl(url), isNull);
    });

    test('reel link still carries propertyId for fallback', () {
      const url = 'https://revun.chottu.link/reel/r1?propertyId=p9';
      expect(ChottuLinkService.reelIdFromUrl(url), 'r1');
      expect(ChottuLinkService.propertyIdFromUrl(url), 'p9');
    });
  });

  group('ChottuLinkService.profileIdFromUrl', () {
    test('reads id from canonical profile path-form short link', () {
      const url =
          'https://revun.chottu.link/profile/a753cce0-6029-43d9-ab6c-b3b1b6c9c90c';
      expect(
        ChottuLinkService.profileIdFromUrl(url),
        'a753cce0-6029-43d9-ab6c-b3b1b6c9c90c',
      );
    });

    test('reads profileId / userId query param', () {
      expect(
        ChottuLinkService.profileIdFromUrl('https://revun.com/profile?profileId=u1'),
        'u1',
      );
      expect(
        ChottuLinkService.profileIdFromUrl('https://revun.com/x?userId=u2'),
        'u2',
      );
    });

    test('returns null when no profile id present', () {
      const url = 'https://revun.chottu.link/reel/r1';
      expect(ChottuLinkService.profileIdFromUrl(url), isNull);
    });
  });
}
