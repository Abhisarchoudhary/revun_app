import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';

class BranchService {
  BranchService._();

  /// Web fallback used when a Branch link cannot be generated, so sharing
  /// never breaks even if Branch is unreachable.
  static const String _fallbackUrl = 'https://royalyorkpropertymanagement.ca';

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
        title: (title == null || title.isEmpty)
            ? 'Check out this property on Revun'
            : title,
        imageUrl: imageUrl ?? '',
        contentDescription:
            (price == null || price.isEmpty) ? '' : '\$$price / month',
        contentMetadata: BranchContentMetaData()
          ..addCustomMetadata('propertyId', propertyId),
      );
      final lp = BranchLinkProperties(channel: 'app', feature: 'share');
      final response =
          await FlutterBranchSdk.getShortUrl(buo: buo, linkProperties: lp);
      if (response.success && response.result != null) {
        return response.result.toString();
      }
      debugPrint(
        'Branch getShortUrl failed: ${response.errorCode} ${response.errorMessage}',
      );
      return _fallbackUrl;
    } catch (e, st) {
      debugPrint('Branch createPropertyLink error: $e\n$st');
      return _fallbackUrl;
    }
  }

  /// Subscribe to the Branch session stream. When a clicked Branch link
  /// carries a `propertyId`, route to the property details page.
  static void listenDeepLinks() {
    _sessionSub ??= FlutterBranchSdk.listSession().listen(
      (data) {
        if (data['+clicked_branch_link'] == true) {
          final id = propertyIdFromBranchData(data);
          if (id != null) {
            _navigateToProperty(id);
          }
        }
      },
      onError: (error) => debugPrint('Branch session error: $error'),
    );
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
