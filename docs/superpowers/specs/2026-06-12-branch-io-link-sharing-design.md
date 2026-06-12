# Branch.io Link Sharing + Property Deep Link — Design

Date: 2026-06-12
Status: Approved (pending spec review)
Branch: `translations`

## Goal

Integrate Branch.io so the property **share** buttons generate Branch short links, and
tapping a shared link **opens the app on the property details page**, loading that property
by id (cold start and warm start).

Non-goals (deferred): deep links for any screen other than property details, Branch on
document/file shares, server-side Branch API (secret), QR-code shares.

## Branch Account Values

- Live key: `key_live_lxsQmv1HTO8wH0FVuQgDUedgzriiDQEi` (publishable — safe to commit in native config)
- Link domain: `18xvs.app.link`
- Alternate link domain: `18xvs-alternate.app.link`
- Custom URI scheme: `revun://`
- App id (both platforms): `com.tenantapp.rypm`

Live key used in all builds (no separate test key, per decision).

## Architecture

```
Share button tap
  -> BranchService.createPropertyLink({propertyId, title, imageUrl, price})
       -> BranchUniversalObject(canonicalId 'property/<id>', custom param propertyId, OG meta)
       -> BranchLinkProperties(feature 'share', channel 'app')
       -> short URL  (fallback: existing web URL on error)
  -> SharePlus.share(short URL)

Cold/warm app open from link
  -> Branch session stream (listenDeepLinks)
       -> params contain 'propertyId'
       -> NavigationService.navigateTo(propertyDetailsView, {'id': propertyId})
            (route reads args['id'] -> PropertyDetailsView -> loadProperty(id))
```

Branch SDK init and the deep-link listener both run at app startup, alongside existing
service init in `main.dart`.

## Components

### 1. Dependency
`pubspec.yaml`: add `flutter_branch_sdk` (v8.x — pin exact latest at install). Flutter SDK
`^3.7.2` is compatible. No other new deps; `share_plus` (v11) already present.

### 2. Native config (full deep-link, live key)

**Android — `android/app/src/main/AndroidManifest.xml`**
- `<meta-data android:name="io.branch.sdk.BranchKey" android:value="key_live_lxsQmv1HTO8wH0FVuQgDUedgzriiDQEi"/>`
- `<meta-data android:name="io.branch.sdk.TestMode" android:value="false"/>`
- In the launcher `<activity>` (`android:launchMode` must allow re-entry — use `singleTask` if
  not already), add intent-filters:
  - App Links (`autoVerify="true"`) for hosts `18xvs.app.link` and `18xvs-alternate.app.link`,
    scheme `https`.
  - Custom scheme `revun` (BROWSABLE/DEFAULT) as fallback.

**iOS — `ios/Runner/Info.plist`**
- `branch_key` = `key_live_lxsQmv1HTO8wH0FVuQgDUedgzriiDQEi`
- `branch_universal_link_domains` = `[18xvs.app.link, 18xvs-alternate.app.link]`
- `CFBundleURLTypes` entry with URL scheme `revun`

**iOS — Associated Domains** (`ios/Runner/Runner.entitlements`, add to Xcode capability)
- `applinks:18xvs.app.link`
- `applinks:18xvs-alternate.app.link`

> Note: associated-domains require the App ID to have the capability enabled in the Apple
> Developer portal + matching provisioning profile. Flag this in the plan as a manual
> dashboard/portal step that cannot be done from code alone.

### 3. `BranchService` — `lib/services/branch_service.dart`

Single-responsibility service, no UI. Static methods (matches `PushNotificationService`,
`SecureStorageService` style).

- `static Future<void> init()` — `FlutterBranchSdk.init()`. Called from `main.dart` after
  Firebase/PushNotification init (~line 142).
- `static Future<String> createPropertyLink({required String propertyId, String? title, String? imageUrl, String? price})`
  - Build `BranchUniversalObject`:
    - `canonicalIdentifier: 'property/$propertyId'`
    - `title`, `imageUrl` for rich link preview
    - `contentMetadata` custom field `propertyId: propertyId` (string)
  - `BranchLinkProperties(feature: 'share', channel: 'app')`
  - `getShortUrl` -> return URL on success.
  - On any failure: log + return fallback web URL (so share never breaks). User-friendly:
    sharing still works, just without app-open.
- `static void listenDeepLinks()` — subscribe to `FlutterBranchSdk.listSession()` stream.
  - When data map has non-empty `propertyId`, route to property details.
  - **Ready guard**: at cold start the navigator may not be mounted (splash/auth flow). If
    `NavigationService.navigatorKey.currentState == null`, retry on a short delayed
    microtask/poll until mounted (bounded), then navigate. Avoids dropping the deep link.
  - Ignore Branch error entries / params without `propertyId`.

### 4. Wire share sites

**`lib/app_pages/property_details/property_details_view.dart` (~line 290)**
- Replace `SharePlus.instance.share(ShareParams(text: "http://google.com"))` with an async
  handler: read `state.propertyDetailsModel?.data` (imageUrls[0], price) + `widget.propertyId`,
  call `BranchService.createPropertyLink(...)`, then share the returned URL.
- Show brief loading affordance while generating (disable/spinner via existing toast or a
  local flag); never block silently.

**`lib/common_widget/property_list_widget.dart` (~line 155)**
- Add optional `final String? propertyId;` constructor param (backward compatible).
- Share handler: if `propertyId != null`, build Branch link with id + `widget.image`,
  `widget.address` (title), `widget.price`; else fallback link.

**4 callers pass `propertyId`** (each already maps a property model with an id):
- `lib/app_pages/properties/properties_view.dart:304`
- `lib/app_pages/my_investments/properties_listing/properties_list.dart:230`
- `lib/app_pages/wishlist/wishlist_list_page.dart:183`
- `lib/app_pages/wishlist/widgets/select_from_liked_bottomsheet.dart:123`

### 5. main.dart wiring
- `await BranchService.init();` then `BranchService.listenDeepLinks();` in startup sequence
  near existing `PushNotificationService.init()` (~line 142), inside the existing try/catch so
  a Branch failure can't crash app launch.

## Error Handling
- Link creation failure -> log + fallback web URL; share proceeds.
- Branch init failure -> caught in main.dart try/catch; app still launches, sharing degrades
  to fallback URL, deep links inert.
- Deep-link params without `propertyId` or Branch errors -> ignored (no navigation).

## Testing
- `flutter analyze` clean, no new warnings.
- Manual (real device, both platforms):
  1. Property details share -> Branch short URL appears in share sheet.
  2. List share -> Branch short URL.
  3. Tap link, app installed + closed (cold start) -> app opens property details, loads by id.
  4. Tap link, app backgrounded (warm start) -> navigates to property details.
  5. Link preview shows property title/image in messenger.

## Risks / Manual Steps (not code)
- iOS Associated Domains capability must be enabled on the App ID in Apple Developer portal +
  provisioning profile regenerated. Code config alone is insufficient.
- Android App Links `autoVerify` requires the `assetlinks.json` digital asset links — Branch
  hosts this when the dashboard Android config (package name + SHA-256 cert fingerprints) is
  filled in. Confirm dashboard has the release + debug SHA-256.
- Branch dashboard must have iOS Bundle ID + Team ID and Android package + SHA-256 set, or
  links won't open the app even with correct in-app config.
