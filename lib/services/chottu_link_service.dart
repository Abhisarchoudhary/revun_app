import 'dart:async';

import 'package:chottu_link/chottu_link.dart';
import 'package:chottu_link/dynamic_link/cl_dynamic_link_behaviour.dart';
import 'package:chottu_link/dynamic_link/cl_dynamic_link_parameters.dart';
import 'package:chottu_link/model/chottu_link_error.dart';
import 'package:flutter/material.dart';
import 'package:revun/api/api_service/reels_service.dart';
import 'package:revun/app_pages/my_stays/view/tenant_profile_view.dart';
import 'package:revun/app_pages/reels/reels_view.dart';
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

  /// Web base for link destinations. The caller's `path` (e.g. `property/<id>`
  /// or `reel/<id>`) is appended; opening it on the web shows a preview /
  /// fallback, and the app routes from the path + query.
  static const String _webBase = 'https://revun.com';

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

  /// Build a shareable Chottu link for any [path] (e.g. `property/<id>` or
  /// `reel/<id>`). Generic — the caller decides the path and any extra
  /// [queryParams] carried on the web destination (so the app can route after
  /// open). Resolves to `https://revun.chottu.link/<path>`.
  ///
  /// When the path is already registered (CL-2) the existing short link is
  /// reconstructed and returned. On other failures the web destination URL is
  /// returned so the caller always has something to share.
  static Future<String> generateLink({
    required String path,
    Map<String, String>? queryParams,
    String? socialTitle,
    String? socialDescription,
    String? socialImageUrl,
  }) async {
    // Normalize: strip leading/trailing slashes so `/property/1/` → `property/1`.
    final cleanPath = path.replaceAll(RegExp(r'^/+|/+$'), '');
    if (cleanPath.isEmpty) return _fallbackUrl;

    final hasQuery = queryParams != null && queryParams.isNotEmpty;
    final destination = Uri.parse('$_webBase/$cleanPath')
        .replace(queryParameters: hasQuery ? queryParams : null)
        .toString();

    final completer = Completer<String>();
    try {
      final params = CLDynamicLinkParameters(
        link: Uri.parse(destination),
        domain: _domain,
        androidBehaviour: CLDynamicLinkBehaviour.app,
        iosBehaviour: CLDynamicLinkBehaviour.app,
        linkName: cleanPath.replaceAll('/', '-'),
        selectedPath: cleanPath,
        socialTitle: (socialTitle == null || socialTitle.isEmpty)
            ? 'Check this out on Revun'
            : socialTitle,
        socialDescription: socialDescription ?? '',
        socialImageUrl: socialImageUrl ?? '',
      );
      ChottuLink.createDynamicLink(
        parameters: params,
        onSuccess: (link) {
          if (!completer.isCompleted) {
            // Empty success → the path was registered, so the canonical short
            // link is valid; prefer it over the raw web destination.
            completer.complete(
              link.isEmpty ? _shortLinkFor(cleanPath) : link,
            );
          }
        },
        onError: (ChottuLinkError error) {
          if (!completer.isCompleted) {
            if (_isPathAlreadyExists(error)) {
              // Expected on re-share: the path is already registered, so its
              // canonical short link works — reuse it (not a real failure).
              completer.complete(_shortLinkFor(cleanPath));
            } else {
              debugPrint(
                'ChottuLink generateLink error [${error.errorCode}]: '
                '${error.message}',
              );
              completer.complete(destination);
            }
          }
        },
      );
    } catch (e, st) {
      debugPrint('ChottuLink generateLink error: $e\n$st');
      if (!completer.isCompleted) completer.complete(destination);
    }
    // Never hang: if neither callback fires (native SDK issue), fall back to the
    // web destination so callers (share/copy) always get a link and reset.
    return completer.future.timeout(
      const Duration(seconds: 10),
      onTimeout: () {
        debugPrint('ChottuLink generateLink timed out for $cleanPath');
        return destination;
      },
    );
  }

  /// Canonical Chottu short link for a [path], e.g.
  /// `https://revun.chottu.link/property/<id>`. Matches `selectedPath`, so it
  /// resolves to the already-registered link when [generateLink] reports the
  /// path exists.
  static String _shortLinkFor(String path) => 'https://$_domain/$path';

  /// Public, synchronous canonical short link for a [path] — same value
  /// [generateLink] returns on success/CL-2, without the network round-trip.
  /// Use when a link is needed immediately (e.g. rendering a QR code); call
  /// [generateLink] in the background to register it with Chottu.
  static String shortLink(String path) =>
      _shortLinkFor(path.replaceAll(RegExp(r'^/+|/+$'), ''));

  /// True when [error] is the "Selected Path already exist!" case (CL-2) — the
  /// property's link is already registered, not a real failure.
  static bool _isPathAlreadyExists(ChottuLinkError error) {
    if ((error.errorCode ?? '').toUpperCase() == 'CL-2') return true;
    final text = '${error.message ?? ''} ${error.description ?? ''}'
        .toLowerCase();
    return text.contains('already exist');
  }

  /// Subscribe to incoming Chottu links. A `profile/<id>` link opens that
  /// user's profile; a `reel/<id>` link opens the reel (falling back to the
  /// property carried alongside); a `property/<id>` link opens property details.
  static void listenDeepLinks() {
    _linkSub ??= ChottuLink.onLinkReceived.listen((link) {
      final profileId = profileIdFromUrl(link);
      if (profileId != null) {
        _navigateToProfile(profileId, name: profileNameFromUrl(link));
        return;
      }
      final reelId = reelIdFromUrl(link);
      if (reelId != null) {
        _navigateToReel(reelId, propertyId: propertyIdFromUrl(link));
        return;
      }
      final propertyId = propertyIdFromUrl(link);
      if (propertyId != null) _navigateToProperty(propertyId);
    }, onError: (error) => debugPrint('ChottuLink session error: $error'));
  }

  /// Extracts a profile/user id from a resolved link URL — query `profileId`
  /// / `userId` or path `.../profile/<id>`. Returns null when absent. Pure —
  /// safe to unit test.
  static String? profileIdFromUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final id =
        uri.queryParameters['profileId'] ?? uri.queryParameters['userId'];
    if (id != null && id.isNotEmpty) return id;
    return _idAfterSegment(uri, 'profile');
  }

  /// Display name carried on a profile link (`?name=`), if any.
  static String? profileNameFromUrl(String url) {
    final name = Uri.tryParse(url)?.queryParameters['name'];
    return (name == null || name.isEmpty) ? null : name;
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
    return _idAfterSegment(uri, 'property');
  }

  /// Extracts a reel id from a resolved link URL — query `reelId` or path
  /// `.../reel/<id>`. Returns null when absent. Pure — safe to unit test.
  static String? reelIdFromUrl(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return null;
    final id = uri.queryParameters['reelId'];
    if (id != null && id.isNotEmpty) return id;
    return _idAfterSegment(uri, 'reel');
  }

  /// Returns the path segment immediately after [segment] (e.g. the id in
  /// `.../reel/<id>`), or null when absent.
  static String? _idAfterSegment(Uri uri, String segment) {
    final segments = uri.pathSegments;
    final i = segments.indexOf(segment);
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

  /// Open a tour reel from a deep link: wait for the navigator, fetch the full
  /// reel by id, then push the reel player. Falls back to property details when
  /// the reel can't be fetched but a [propertyId] rode along.
  static Future<void> _navigateToReel(
    String reelId, {
    String? propertyId,
  }) async {
    final navigator = await _waitForNavigator();
    if (navigator == null) {
      debugPrint('Chottu deep link dropped: navigator not ready for reel $reelId');
      return;
    }
    final reel = await ReelsService.getReelById(reelId);
    if (reel != null) {
      navigator.push(
        MaterialPageRoute(builder: (_) => ReelsView(initialReels: [reel])),
      );
      return;
    }
    if (propertyId != null && propertyId.isNotEmpty) {
      _navigateToProperty(propertyId);
    } else {
      debugPrint('Chottu deep link dropped: reel $reelId not found');
    }
  }

  /// Open a tenant's profile from a deep link: wait for the navigator, then push
  /// the tenant profile screen. [name] (carried on the link) is shown as the
  /// header; falls back to a generic label.
  static Future<void> _navigateToProfile(String userId, {String? name}) async {
    final navigator = await _waitForNavigator();
    if (navigator == null) {
      debugPrint(
        'Chottu deep link dropped: navigator not ready for profile $userId',
      );
      return;
    }
    navigator.push(
      MaterialPageRoute(
        builder: (_) => TenantProfileScreen(
          profileName: (name != null && name.isNotEmpty) ? name : 'Profile',
        ),
      ),
    );
  }

  /// Waits (up to ~10s) for the global navigator to mount — cold start runs
  /// splash/auth before it is usable. Returns null if it never appears.
  static Future<NavigatorState?> _waitForNavigator() async {
    const maxAttempts = 20; // ~10s at 500ms
    for (var i = 0; i < maxAttempts; i++) {
      final nav = NavigationService.navigatorKey.currentState;
      if (nav != null) return nav;
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    return null;
  }
}
