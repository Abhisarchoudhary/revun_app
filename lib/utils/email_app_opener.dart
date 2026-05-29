import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens the user's email app via platform default handler.
Future<void> openEmailApp() async {
  if (Platform.isIOS) {
    if (await _tryLaunchUri(Uri.parse('message://'))) return;
    await _tryLaunchUri(
      Uri.parse('mailto:'),
      mode: LaunchMode.externalApplication,
    );
    return;
  }

  await _tryLaunchUri(
    Uri.parse('mailto:'),
    mode: LaunchMode.externalApplication,
  );
}

Future<bool> _tryLaunchUri(Uri uri, {LaunchMode? mode}) async {
  try {
    return await launchUrl(uri, mode: mode ?? LaunchMode.platformDefault);
  } catch (e) {
    debugPrint('openEmailApp: failed to launch $uri — $e');
    return false;
  }
}
