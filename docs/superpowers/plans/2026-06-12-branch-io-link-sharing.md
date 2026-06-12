# Branch.io Link Sharing + Property Deep Link — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Property share buttons generate Branch short links, and tapping a shared link opens the app on the property details page, loading that property by id.

**Architecture:** Add `flutter_branch_sdk`. A `BranchService` (static methods, matching `PushNotificationService` style) initializes Branch, generates property links from a `BranchUniversalObject`, and listens to the Branch session stream to route deep links to `PropertyDetailsView` via the global `NavigationService`. Two property share sites call the link generator; native config wires App Links / Universal Links + a `revun://` URI scheme fallback.

**Tech Stack:** Flutter, `flutter_branch_sdk` ^9.3.1, `share_plus` (existing), BLoC/Cubit, named-route navigation.

**Branch values (live key, publishable — safe to commit):**
- Live key: `key_live_lxsQmv1HTO8wH0FVuQgDUedgzriiDQEi`
- Link domain: `18xvs.app.link` · alternate: `18xvs-alternate.app.link`
- URI scheme: `revun` · App id (both platforms): `com.tenantapp.rypm`

**iOS caveat:** `ios/Runner/Runner.entitlements` shows a personal dev team (push / sign-in disabled). Universal Links (associated-domains) require a **paid** Apple Developer Program + portal config. The `revun://` URI scheme works without it and is Branch's fallback. Add the entitlement anyway so it works once the paid program is configured.

---

## File Structure

- `pubspec.yaml` — add dependency.
- `lib/services/branch_service.dart` (**create**) — Branch init, link generation, deep-link routing. One responsibility: all Branch interaction.
- `test/branch_service_test.dart` (**create**) — unit test for the pure `propertyIdFromBranchData` parser (the only device-independent logic).
- `lib/main.dart` — call `BranchService.init()` + `listenDeepLinks()` in startup.
- `android/app/src/main/AndroidManifest.xml` — Branch key meta-data + intent filters.
- `ios/Runner/Info.plist` — `branch_key`, `branch_universal_link_domains`, `revun` URL scheme.
- `ios/Runner/Runner.entitlements` — associated-domains.
- `lib/app_pages/property_details/property_details_view.dart` — share handler (~line 288-299).
- `lib/common_widget/property_list_widget.dart` — add `propertyId` param + share handler (~line 153-157).
- 4 callers pass `propertyId`: `properties_view.dart:304`, `properties_list.dart:230`, `wishlist_list_page.dart:183`, `select_from_liked_bottomsheet.dart:123`.

Native config (Tasks 5–6) and SDK-calling code are **not unit-testable** (platform channels / device). They are verified by `flutter analyze` + the manual device checklist in Task 11. Only the pure parser is TDD'd (Task 2).

---

### Task 1: Add flutter_branch_sdk dependency

**Files:**
- Modify: `pubspec.yaml` (dependencies block, near `share_plus: ^11.1.0` at line 91)

- [ ] **Step 1: Add the dependency**

In `pubspec.yaml`, directly after the `share_plus: ^11.1.0` line, add:

```yaml
  flutter_branch_sdk: ^9.3.1
```

- [ ] **Step 2: Install**

Run: `flutter pub get`
Expected: resolves successfully, `flutter_branch_sdk 9.3.1` (or newer 9.x) in `pubspec.lock`. If a version conflict appears, relax to `flutter_branch_sdk: ^9.0.0` and re-run.

- [ ] **Step 3: Commit**

```bash
git add pubspec.yaml pubspec.lock
git commit -m "build: add flutter_branch_sdk dependency"
```

---

### Task 2: BranchService pure parser (TDD)

The only device-independent logic: extracting `propertyId` from a Branch session data map. Build it test-first.

**Files:**
- Create: `lib/services/branch_service.dart`
- Test: `test/branch_service_test.dart`

- [ ] **Step 1: Write the failing test**

Create `test/branch_service_test.dart`:

```dart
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
```

- [ ] **Step 2: Run test to verify it fails**

Run: `flutter test test/branch_service_test.dart`
Expected: FAIL — `branch_service.dart` / `propertyIdFromBranchData` not found (compile error).

- [ ] **Step 3: Create the service with the parser only**

Create `lib/services/branch_service.dart`:

```dart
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
```

- [ ] **Step 4: Run test to verify it passes**

Run: `flutter test test/branch_service_test.dart`
Expected: PASS (4 tests).

- [ ] **Step 5: Commit**

```bash
git add lib/services/branch_service.dart test/branch_service_test.dart
git commit -m "feat: add BranchService propertyId parser with tests"
```

---

### Task 3: BranchService init, link generation, deep-link routing

Adds the SDK-calling members. Not unit-tested (platform channels); verified by `flutter analyze`.

**Files:**
- Modify: `lib/services/branch_service.dart`

- [ ] **Step 1: Replace the file with the full service**

Overwrite `lib/services/branch_service.dart` with:

```dart
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_branch_sdk/flutter_branch_sdk.dart';
import 'package:revun/routes/app_routes.dart';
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
        NavigationService.navigateTo(
          AppRoutes.propertyDetailsView,
          arguments: {'id': propertyId},
        );
        return;
      }
      await Future<void>.delayed(const Duration(milliseconds: 500));
    }
    debugPrint(
      'Branch deep link dropped: navigator not ready for property $propertyId',
    );
  }
}
```

- [ ] **Step 2: Verify the parser test still passes**

Run: `flutter test test/branch_service_test.dart`
Expected: PASS (4 tests) — parser unchanged.

- [ ] **Step 3: Analyze**

Run: `flutter analyze lib/services/branch_service.dart`
Expected: No issues. If `BranchAttributionLevel` / `BranchLogLevel` names differ in the resolved version, check `flutter_branch_sdk`'s exported symbols and adjust (the `init` named params are stable in 9.x).

- [ ] **Step 4: Commit**

```bash
git add lib/services/branch_service.dart
git commit -m "feat: BranchService init, property link generation, deep-link routing"
```

---

### Task 4: Wire BranchService into app startup

**Files:**
- Modify: `lib/main.dart` (after `await PushNotificationService.init();`, line 142)

- [ ] **Step 1: Add the import**

Near the other `package:revun/...` imports at the top of `lib/main.dart`, add:

```dart
import 'package:revun/services/branch_service.dart';
```

- [ ] **Step 2: Initialize Branch + start the deep-link listener**

In `lib/main.dart`, immediately after this existing line (142):

```dart
      await PushNotificationService.init();
```

insert:

```dart
      // 🔗 Branch.io: init SDK + listen for property deep links.
      await BranchService.init();
      BranchService.listenDeepLinks();
```

(This stays inside the existing `runZonedGuarded` try body, so a Branch failure is caught by the zone handler and cannot crash launch.)

- [ ] **Step 3: Analyze**

Run: `flutter analyze lib/main.dart`
Expected: No new issues.

- [ ] **Step 4: Commit**

```bash
git add lib/main.dart
git commit -m "feat: initialize Branch and deep-link listener at startup"
```

---

### Task 5: Android native config

**Files:**
- Modify: `android/app/src/main/AndroidManifest.xml`

- [ ] **Step 1: Add Branch app-level meta-data**

In `AndroidManifest.xml`, inside `<application>` after the `flutterEmbedding` meta-data block (line 78-80), add:

```xml
        <!-- Branch.io -->
        <meta-data android:name="io.branch.sdk.BranchKey" android:value="key_live_lxsQmv1HTO8wH0FVuQgDUedgzriiDQEi" />
        <meta-data android:name="io.branch.sdk.TestMode" android:value="false" />
        <!-- Let Branch (not Flutter's built-in handler) process incoming deep links -->
        <meta-data android:name="flutter_deeplinking_enabled" android:value="false" />
```

- [ ] **Step 2: Add intent filters to MainActivity**

In the `.MainActivity` `<activity>` block, immediately after the existing Stream Video intent-filter (closes at line 70, before `</activity>` at line 71), add:

```xml
            <!-- Branch App Links (verified https links) -->
            <intent-filter android:autoVerify="true">
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="https" android:host="18xvs.app.link" />
                <data android:scheme="https" android:host="18xvs-alternate.app.link" />
            </intent-filter>
            <!-- Branch custom URI scheme fallback -->
            <intent-filter>
                <action android:name="android.intent.action.VIEW" />
                <category android:name="android.intent.category.DEFAULT" />
                <category android:name="android.intent.category.BROWSABLE" />
                <data android:scheme="revun" android:host="open" />
            </intent-filter>
```

Leave `android:launchMode="singleTop"` unchanged — the Branch Flutter plugin handles `onNewIntent`, and changing it risks the existing Stream Video call intent.

- [ ] **Step 3: Verify the manifest builds**

Run: `flutter build apk --debug`
Expected: BUILD SUCCESSFUL. (Manifest merge errors surface here.) If the build is slow/unavailable in this environment, at minimum confirm the XML is well-formed and re-check during Task 11.

- [ ] **Step 4: Commit**

```bash
git add android/app/src/main/AndroidManifest.xml
git commit -m "feat: Android Branch key + App Links / URI scheme intent filters"
```

---

### Task 6: iOS native config

**Files:**
- Modify: `ios/Runner/Info.plist`
- Modify: `ios/Runner/Runner.entitlements`

- [ ] **Step 1: Add Branch keys + URL scheme to Info.plist**

In `ios/Runner/Info.plist`, add the `revun` scheme to the existing `CFBundleURLTypes` array (currently lines 35-45) — insert a second `<dict>` before the array's closing `</array>` (line 45):

```xml
			<dict>
				<key>CFBundleTypeRole</key>
				<string>Editor</string>
				<key>CFBundleURLName</key>
				<string>com.tenantapp.rypm</string>
				<key>CFBundleURLSchemes</key>
				<array>
					<string>revun</string>
				</array>
			</dict>
```

Then, before the final `</dict>` of the plist (line 108), add:

```xml
	<key>branch_key</key>
	<string>key_live_lxsQmv1HTO8wH0FVuQgDUedgzriiDQEi</string>
	<key>branch_universal_link_domains</key>
	<array>
		<string>18xvs.app.link</string>
		<string>18xvs-alternate.app.link</string>
	</array>
```

- [ ] **Step 2: Add associated-domains to entitlements**

In `ios/Runner/Runner.entitlements`, replace the empty `<dict>` body (lines 4-23, between `<dict>` and `</dict>`) — keeping the existing explanatory comments — by adding before `</dict>`:

```xml
	<key>com.apple.developer.associated-domains</key>
	<array>
		<string>applinks:18xvs.app.link</string>
		<string>applinks:18xvs-alternate.app.link</string>
	</array>
```

> Universal Links only activate with a paid Apple Developer Program + the App ID's Associated Domains capability enabled in the portal (see Task 10). Until then, the `revun://` scheme (Step 1) is the working fallback.

- [ ] **Step 3: Verify plist/entitlements are well-formed**

Run: `plutil -lint ios/Runner/Info.plist && plutil -lint ios/Runner/Runner.entitlements`
Expected: both print `OK`.

- [ ] **Step 4: Commit**

```bash
git add ios/Runner/Info.plist ios/Runner/Runner.entitlements
git commit -m "feat: iOS Branch key, universal-link domains, revun scheme + associated-domains"
```

---

### Task 7: Wire property details share button

**Files:**
- Modify: `lib/app_pages/property_details/property_details_view.dart` (~line 288-299)

- [ ] **Step 1: Add the import**

Near the other `package:revun/...` imports, add:

```dart
import 'package:revun/services/branch_service.dart';
```

- [ ] **Step 2: Replace the placeholder share with a Branch link**

Replace this block (lines ~288-299):

```dart
                                    InkWell(
                                      onTap:
                                          () => SharePlus.instance.share(
                                            ShareParams(
                                              text: "http://google.com",
                                            ),
                                          ),
                                      child: SvgIcon(
                                        assetPath: ImagePath.msgIcon,
                                        height: 44,
                                      ),
                                    ),
```

with:

```dart
                                    InkWell(
                                      onTap: () async {
                                        final data =
                                            state.propertyDetailsModel?.data;
                                        final images = data?.imageUrls ?? [];
                                        final link = await BranchService
                                            .createPropertyLink(
                                          propertyId: widget.propertyId,
                                          title: data?.address,
                                          imageUrl: images.isNotEmpty
                                              ? images.first
                                              : null,
                                          price: data?.price,
                                        );
                                        await SharePlus.instance.share(
                                          ShareParams(text: link),
                                        );
                                      },
                                      child: SvgIcon(
                                        assetPath: ImagePath.msgIcon,
                                        height: 44,
                                      ),
                                    ),
```

(`state` is already in scope here — it's the `BlocBuilder`/`BlocConsumer` builder variable used elsewhere in this widget, e.g. `state.propertyDetailsModel?.data`. `imageUrls` is a `List<String>` getter on `PropertyDetailsData`; `address` and `price` are `String?` fields.)

- [ ] **Step 3: Analyze**

Run: `flutter analyze lib/app_pages/property_details/property_details_view.dart`
Expected: No new issues. If `state` isn't the in-scope name at this exact line, use the builder variable named in the enclosing `BlocBuilder`/`BlocConsumer`.

- [ ] **Step 4: Commit**

```bash
git add lib/app_pages/property_details/property_details_view.dart
git commit -m "feat: property details share uses Branch link"
```

---

### Task 8: property_list_widget — add propertyId param + Branch share

**Files:**
- Modify: `lib/common_widget/property_list_widget.dart` (fields ~17-30, constructor ~33-41, share handler ~153-157)

- [ ] **Step 1: Add the import**

Near the top imports of `property_list_widget.dart`, add:

```dart
import 'package:revun/services/branch_service.dart';
```

- [ ] **Step 2: Add the optional field**

In the widget's field declarations (after `final bool myProperty;` at line 21), add:

```dart
  final String? propertyId;
```

- [ ] **Step 3: Add the constructor param**

In the constructor (the `const PropertyListWidget({ ... })` block, ~line 33), add to the parameter list (optional, no `required`):

```dart
    this.propertyId,
```

- [ ] **Step 4: Replace the placeholder share**

Replace this block (lines ~153-157):

```dart
                onTap:
                    widget.onCompareTap ??
                    () => SharePlus.instance.share(
                      ShareParams(text: "http://google.com"),
                    ),
```

with:

```dart
                onTap:
                    widget.onCompareTap ??
                    () async {
                      final link = await BranchService.createPropertyLink(
                        propertyId: widget.propertyId ?? '',
                        title: widget.address,
                        imageUrl: widget.image,
                        price: widget.price.toStringAsFixed(0),
                      );
                      await SharePlus.instance.share(
                        ShareParams(text: link),
                      );
                    },
```

- [ ] **Step 5: Analyze**

Run: `flutter analyze lib/common_widget/property_list_widget.dart`
Expected: No new issues.

- [ ] **Step 6: Commit**

```bash
git add lib/common_widget/property_list_widget.dart
git commit -m "feat: property_list_widget accepts propertyId, shares Branch link"
```

---

### Task 9: Pass propertyId from the 4 callers

**Files:**
- Modify: `lib/app_pages/properties/properties_view.dart:304`
- Modify: `lib/app_pages/my_investments/properties_listing/properties_list.dart:230`
- Modify: `lib/app_pages/wishlist/wishlist_list_page.dart:183`
- Modify: `lib/app_pages/wishlist/widgets/select_from_liked_bottomsheet.dart:123`

Each caller already has a `property` (type `PropertiesListData`) with a nullable `id`. Add `propertyId:` to each `PropertyListWidget(...)`.

- [ ] **Step 1: properties_view.dart**

In the `PropertyListWidget(` at line 304, add as the first arg after `key:`:

```dart
                                        propertyId: property?.id,
```

- [ ] **Step 2: properties_list.dart**

In the `PropertyListWidget(` at line 230, add after `key:`:

```dart
            propertyId: property.id,
```

- [ ] **Step 3: wishlist_list_page.dart**

In the `PropertyListWidget(` at line 183, add as the first arg:

```dart
                                  propertyId: property?.id,
```

- [ ] **Step 4: select_from_liked_bottomsheet.dart**

In the `PropertyListWidget(` at line 123, add as the first arg:

```dart
                          propertyId: property.id,
```

(This sheet sets `showCheckBox: true`, which hides the share icon, so this is inert today but keeps the call sites consistent.)

- [ ] **Step 5: Analyze**

Run: `flutter analyze lib/app_pages/properties/properties_view.dart lib/app_pages/my_investments/properties_listing/properties_list.dart lib/app_pages/wishlist/wishlist_list_page.dart lib/app_pages/wishlist/widgets/select_from_liked_bottomsheet.dart`
Expected: No new issues.

- [ ] **Step 6: Commit**

```bash
git add lib/app_pages/properties/properties_view.dart lib/app_pages/my_investments/properties_listing/properties_list.dart lib/app_pages/wishlist/wishlist_list_page.dart lib/app_pages/wishlist/widgets/select_from_liked_bottomsheet.dart
git commit -m "feat: pass propertyId to PropertyListWidget for Branch share links"
```

---

### Task 10: Branch dashboard + Apple portal config (manual, no code)

These are required for tapped links to actually open the app. Cannot be done from the repo.

- [ ] **Step 1: Branch dashboard — link settings**
  - Android: set package name `com.tenantapp.rypm` + SHA-256 cert fingerprints (debug + release). This is what makes Branch host the `assetlinks.json` for App Links `autoVerify`.
  - iOS: set Bundle ID `com.tenantapp.rypm` + Apple Team ID. Confirm Universal Links + the `18xvs.app.link` domain are enabled.
  - Set the URI scheme to `revun://`.
  - Default link behavior: open app if installed, else store.

- [ ] **Step 2: Apple Developer portal (iOS Universal Links only)**
  - Requires paid Apple Developer Program.
  - Enable **Associated Domains** capability on the `com.tenantapp.rypm` App ID.
  - Regenerate the provisioning profile.
  - Without this, iOS uses the `revun://` scheme fallback only.

- [ ] **Step 3: Note** — no commit (external config).

---

### Task 11: Full verification

**Files:** none (verification only)

- [ ] **Step 1: Static analysis (whole project)**

Run: `flutter analyze`
Expected: No new warnings/errors introduced by these changes.

- [ ] **Step 2: Unit tests**

Run: `flutter test test/branch_service_test.dart`
Expected: PASS (4 tests).

- [ ] **Step 3: Manual device test — link generation**
  - Open a property → tap share. Expect a Branch short URL (`https://18xvs.app.link/...`) in the share sheet, not `http://google.com`.
  - Repeat from a property list (Properties / Wishlist).

- [ ] **Step 4: Manual device test — deep link cold start**
  - Fully close the app. Tap a shared link (messaging app / notes).
  - Expect: app launches, lands on the correct property details page, content loads by id.

- [ ] **Step 5: Manual device test — deep link warm start**
  - Background the app. Tap a shared link.
  - Expect: app foregrounds and navigates to the property details page.

- [ ] **Step 6: Link preview**
  - In a messenger, the pasted link shows the property title/image (OG tags from the `BranchUniversalObject`).

---

## Self-Review Notes

- **Spec coverage:** dependency (T1), BranchService init/link/listen (T2–T3), main.dart wiring (T4), Android config (T5), iOS config + entitlements (T6), 2 share sites (T7–T8), 4 callers (T9), manual dashboard/portal steps + risks (T10), testing (T11). All spec sections mapped.
- **Type consistency:** `propertyIdFromBranchData(Map)` defined in T2, reused unchanged in T3. `createPropertyLink({propertyId, title, imageUrl, price})` signature identical across T3/T7/T8. `propertyId` field/param name consistent across T8/T9.
- **No placeholders:** every code step shows full code; native XML is concrete; the only "TODO"-like items are the inherently-external dashboard/portal steps in T10, explicitly labeled non-code.
