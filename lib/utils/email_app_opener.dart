import 'dart:io';

import 'package:android_intent_plus/android_intent.dart';
import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

const List<String> _knownEmailPackages = [
  'com.google.android.gm',
  'com.microsoft.office.outlook',
  'com.samsung.android.email.provider',
  'com.yahoo.mobile.client.android.mail',
  'ch.protonmail.android',
];

/// Opens the user's email app. On Android tries Gmail first, then other known
/// mail apps, then the generic APP_EMAIL category, then `mailto:` compose.
/// On iOS opens Mail directly via `message://`, falling back to `mailto:`.
Future<void> openEmailApp() async {
  if (Platform.isIOS) {
    if (await _tryLaunchUri(Uri.parse('message://'))) return;
    await _tryLaunchUri(Uri.parse('mailto:'), mode: LaunchMode.externalApplication);
    return;
  }

  if (Platform.isAndroid) {
    for (final pkg in _knownEmailPackages) {
      if (await _launchPackage(pkg)) return;
    }

    if (await _launchEmailCategory()) return;

    await _tryLaunchUri(Uri.parse('mailto:'), mode: LaunchMode.externalApplication);
  }
}

Future<bool> _launchPackage(String packageName) async {
  final intent = AndroidIntent(
    action: 'android.intent.action.MAIN',
    category: 'android.intent.category.LAUNCHER',
    package: packageName,
    flags: const <int>[_Flag.flagActivityNewTask],
  );
  try {
    final resolved = await intent.canResolveActivity();
    if (resolved != true) return false;
    await intent.launch();
    return true;
  } catch (e) {
    debugPrint('openEmailApp: launching $packageName failed — $e');
    return false;
  }
}

Future<bool> _launchEmailCategory() async {
  final intent = AndroidIntent(
    action: 'android.intent.action.MAIN',
    category: 'android.intent.category.APP_EMAIL',
    flags: const <int>[_Flag.flagActivityNewTask],
  );
  try {
    await intent.launch();
    return true;
  } catch (e) {
    debugPrint('openEmailApp: APP_EMAIL category failed — $e');
    return false;
  }
}

Future<bool> _tryLaunchUri(Uri uri, {LaunchMode? mode}) async {
  try {
    return await launchUrl(uri, mode: mode ?? LaunchMode.platformDefault);
  } catch (e) {
    debugPrint('openEmailApp: failed to launch $uri — $e');
    return false;
  }
}

class _Flag {
  static const flagActivityNewTask = 0x10000000;
}
