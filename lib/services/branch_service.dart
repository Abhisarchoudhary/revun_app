import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';

class BranchService {
  BranchService._();

  /// Branch link domain (matches the App Links host in AndroidManifest.xml /
  /// Info.plist). Used to build client-side long links.
  static const String _linkDomain = '18xvs.app.link';

  /// Last-resort web fallback if even a long link can't be built (e.g. missing
  /// id), so sharing never throws.
  static const String _fallbackUrl = 'https://revun.com';

  static StreamSubscription<Map<dynamic, dynamic>>? _sessionSub;

  /// Initialize the Branch SDK. Call once at app startup (main.dart).
  static Future<void> init() async {
    await FlutterBranchSdk.init(
      enableLogging: !kReleaseMode,
      branchAttributionLevel: BranchAttributionLevel.FULL,
    );
  }

  /// Build a shareable Branch link for a property. On any failure, returns
  /// [_fallbackUrl] so the caller can still share something.
  static Future<String> createPropertyLink({
    required String propertyId,
    String? title,
    String? imageUrl,
    String? price,
  }) async {
    try {
      final buo = BranchUniversalObject(
        canonicalIdentifier: 'property/$propertyId',
        title:
            (title == null || title.isEmpty)
                ? 'Check out this property on Revun'
                : title,
        imageUrl: imageUrl ?? '',
        contentDescription:
            (price == null || price.isEmpty) ? '' : '\$$price / month',
        contentMetadata:
            BranchContentMetaData()
              ..addCustomMetadata('propertyId', propertyId),
      );
      final lp = BranchLinkProperties(channel: 'app', feature: 'share');
      final response = await FlutterBranchSdk.getShortUrl(
        buo: buo,
        linkProperties: lp,
      );
      if (response.success && response.result != null) {
        return response.result.toString();
      }
      // Short-link mint is a paid Branch API; on plan-gated 403 (or any other
      // failure) fall back to a client-side long link that still deep-links.
      debugPrint(
        'Branch getShortUrl failed: ${response.errorCode} '
        '${response.errorMessage}; using long link',
      );
      return _buildLongLink(
        propertyId: propertyId,
        title: title,
        imageUrl: imageUrl,
        price: price,
      );
    } catch (e, st) {
      debugPrint('Branch createPropertyLink error: $e\n$st');
      return _buildLongLink(
        propertyId: propertyId,
        title: title,
        imageUrl: imageUrl,
        price: price,
      );
    }
  }

  /// Builds a Branch *long link* entirely client-side (no server mint, so it
  /// isn't subject to the link-creation API plan gate). It deep-links exactly
  /// like a short link: Branch surfaces the `propertyId` query param in
  /// `listSession`, which [listenDeepLinks] already reads. The `$`-prefixed
  /// keys are Branch link-control / Open-Graph params.
  static String _buildLongLink({
    required String propertyId,
    String? title,
    String? imageUrl,
    String? price,
  }) {
    if (propertyId.isEmpty) return _fallbackUrl;
    final params = <String, String>{
      'propertyId': propertyId,
      r'$canonical_identifier': 'property/$propertyId',
      r'$deeplink_path': 'property/$propertyId',
      'channel': 'app',
      'feature': 'share',
    };
    if (title != null && title.isNotEmpty) params[r'$og_title'] = title;
    if (imageUrl != null && imageUrl.isNotEmpty) {
      params[r'$og_image_url'] = imageUrl;
    }
    if (price != null && price.isNotEmpty) {
      params[r'$og_description'] = '\$$price / month';
    }
    return Uri.https(_linkDomain, '/', params).toString();
  }

  /// Subscribe to the Branch session stream. When a clicked Branch link
  /// carries a `propertyId`, route to the property details page.
  static void listenDeepLinks() {
    _sessionSub ??= FlutterBranchSdk.listSession().listen((data) {
      if (data['+clicked_branch_link'] == true) {
        final id = propertyIdFromBranchData(data);
        if (id != null) {
          _navigateToProperty(id);
        }
      }
    }, onError: (error) => debugPrint('Branch session error: $error'));
  }

  /// Extracts the `propertyId` custom param from a Branch session data map.
  /// Returns null when absent. Pure — safe to unit test.
  static String? propertyIdFromBranchData(Map<dynamic, dynamic> data) {
    final value = data['propertyId'];
    if (value == null) return null;
    final id = value.toString();
    return id.isEmpty ? null : id;
  }

  /// Navigate to property details, waiting for the global navigator to mount
  /// (cold start runs splash/auth before the navigator is usable).
  static Future<void> _navigateToProperty(String propertyId) async {
    const maxAttempts = 20; // ~10s at 500ms
    for (var i = 0; i < maxAttempts; i++) {
      if (NavigationService.navigatorKey.currentState != null) {
        // If a property page is already on top, replace it so a freshly
        // tapped link switches properties instead of stacking duplicates.
        if (NavigationService.currentRouteName ==
            AppRoutes.propertyDetailsView) {
          NavigationService.navigateToReplacement(
            AppRoutes.propertyDetailsView,
            argument: {'id': propertyId},
          );
        } else {
          NavigationService.navigateTo(
            AppRoutes.propertyDetailsView,
            arguments: {'id': propertyId},
          );
        }
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    debugPrint(
      'Branch deep link dropped: navigator not ready for property $propertyId',
    );
  }
}
