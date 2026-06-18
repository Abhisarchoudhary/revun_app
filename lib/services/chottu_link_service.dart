import 'dart:async';

import 'package:chottu_link/chottu_link.dart';
import 'package:chottu_link/dynamic_link/cl_dynamic_link_behaviour.dart';
import 'package:chottu_link/dynamic_link/cl_dynamic_link_parameters.dart';
import 'package:chottu_link/model/chottu_link_error.dart';
import 'package:flutter/foundation.dart';
import 'package:revun/routes/app_pages.dart';
import 'package:revun/utils/navigation.dart';

/// Deep linking via Chottu Link (https://docs.chottulink.com). Replaces the
/// previous Branch.io integration — same public API so callers are unchanged.
class ChottuLinkService {
  ChottuLinkService._();

  /// Mobile SDK API key (Chottu dashboard → API Keys).
  static const String _apiKey = 'c_app_FcZLIHEiE6wQNkeOpbHbMHHzBQuHUFQ6';

  /// Link domain (matches the App Links host in AndroidManifest.xml /
  /// associated-domains entitlement).
  static const String _domain = 'revun.chottu.link';

  /// Destination a property link resolves to. Carries `propertyId` so the app
  /// can route after opening (and the web can show a preview / fallback).
  static const String _webBase = 'https://revun.com/property';

  /// Last-resort URL so sharing never throws when a link can't be built.
  static const String _fallbackUrl = 'https://revun.com';

  static StreamSubscription<String>? _linkSub;

  /// Initialize the Chottu Link SDK. Call once at app startup (main.dart).
  ///
  /// Self-guarded: the native init can hang or throw (e.g. unreachable Chottu
  /// backend, unprovisioned domain). A bounded timeout + catch guarantee this
  /// never blocks or crashes app startup — deep links simply stay disabled for
  /// the session. Must never be awaited in a path that gates `runApp`.
  static Future<void> init() async {
    try {
      await ChottuLink.init(
        apiKey: _apiKey,
      ).timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('ChottuLink.init failed — deep links disabled this session: $e');
    }
  }

  /// Build a shareable Chottu link for a property
  /// (`https://revun.chottu.link/property/<id>`). When the path is already
  /// registered (CL-2) the existing short link is reconstructed and returned.
  /// On other failures returns the web destination URL (still carries
  /// `propertyId`) so the caller always has something to share.
  static Future<String> createPropertyLink({
    required String propertyId,
    String? title,
    String? imageUrl,
    String? price,
  }) async {
    if (propertyId.isEmpty) return _fallbackUrl;

    final destination =
        Uri.parse(
          _webBase,
        ).replace(queryParameters: {'propertyId': propertyId}).toString();

    final completer = Completer<String>();
    try {
      final params = CLDynamicLinkParameters(
        link: Uri.parse(destination),
        domain: _domain,
        androidBehaviour: CLDynamicLinkBehaviour.app,
        iosBehaviour: CLDynamicLinkBehaviour.app,
        linkName: 'property-$propertyId',
        selectedPath: 'property/$propertyId',
        socialTitle:
            (title == null || title.isEmpty)
                ? 'Check out this property on Revun'
                : title,
        socialDescription:
            (price == null || price.isEmpty) ? '' : '\$$price / month',
        socialImageUrl: imageUrl ?? '',
      );
      ChottuLink.createDynamicLink(
        parameters: params,
        onSuccess: (link) {
          if (!completer.isCompleted) {
            // Empty success → the path was registered, so the canonical short
            // link is valid; prefer it over the raw web destination.
            completer.complete(
              link.isEmpty ? _shortLinkFor(propertyId) : link,
            );
          }
        },
        onError: (ChottuLinkError error) {
          debugPrint('ChottuLink createDynamicLink error: $error');
          debugPrint('${error.message}');
          debugPrint('${error.description}');
          debugPrint('${error.errorCode}');
          if (!completer.isCompleted) {
            // CL-2 "Selected Path already exist!" means this property's short
            // link is already registered — reconstruct and return it instead of
            // falling back to the raw web URL.
            completer.complete(
              _isPathAlreadyExists(error)
                  ? _shortLinkFor(propertyId)
                  : destination,
            );
          }
        },
      );
    } catch (e, st) {
      debugPrint('ChottuLink createPropertyLink error: $e\n$st');
      if (!completer.isCompleted) completer.complete(destination);
    }
    return completer.future;
  }

  /// Canonical Chottu short link for a property, e.g.
  /// `https://revun.chottu.link/property/<id>`. Matches `selectedPath`, so it
  /// resolves to the already-registered link when [createPropertyLink] reports
  /// the path exists.
  static String _shortLinkFor(String propertyId) =>
      'https://$_domain/property/$propertyId';

  /// True when [error] is the "Selected Path already exist!" case (CL-2) — the
  /// property's link is already registered, not a real failure.
  static bool _isPathAlreadyExists(ChottuLinkError error) {
    if ((error.errorCode ?? '').toUpperCase() == 'CL-2') return true;
    final text = '${error.message ?? ''} ${error.description ?? ''}'
        .toLowerCase();
    return text.contains('already exist');
  }

  /// Subscribe to incoming Chottu links. When a link carries a `propertyId`,
  /// route to the property details page.
  static void listenDeepLinks() {
    _linkSub ??= ChottuLink.onLinkReceived.listen((link) {
      final id = propertyIdFromUrl(link);
      if (id != null) _navigateToProperty(id);
    }, onError: (error) => debugPrint('ChottuLink session error: $error'));
  }

  /// Extracts the `propertyId` query param from a resolved link URL. Returns
  /// null when absent. Pure — safe to unit test.
  static String? propertyIdFromUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    // Query form (web destination): .../property?propertyId=<id>
    final id = uri.queryParameters['propertyId'];
    if (id != null && id.isNotEmpty) return id;
    // Path form (canonical Chottu short link): .../property/<id>
    final segments = uri.pathSegments;
    final i = segments.indexOf('property');
    if (i != -1 && i + 1 < segments.length && segments[i + 1].isNotEmpty) {
      return segments[i + 1];
    }
    return null;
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
      'Chottu deep link dropped: navigator not ready for property $propertyId',
    );
  }
}
