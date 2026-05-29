import 'dart:developer';
import 'dart:io' show Platform;

// StreamWebRTC framework crashes on iOS simulator during codec enumeration
// (NSDictionary nil-value crash inside RTCVideoCodecInfo on x86_64 Rosetta sim
// after macOS 26 / Xcode CLT update). Use this guard to skip StreamVideo init
// and any code path that touches the WebRTC PeerConnectionFactory on sim.
//
// iOS sandbox hides SIMULATOR_* env vars from Flutter's Platform.environment,
// so we detect by executable path: simulator apps run from
// /Users/.../Library/Developer/CoreSimulator/Devices/.../Runner.app/Runner.
// Physical iOS devices have paths like /private/var/containers/Bundle/...
bool get isIosSimulator {
  if (!Platform.isIOS) return false;
  final exe = Platform.resolvedExecutable;
  final sim = exe.contains('/CoreSimulator/') ||
      exe.contains('/Developer/CoreSimulator/');
  // One-time log so we can confirm detection ran.
  _logOnce(exe, sim);
  return sim;
}

bool _logged = false;
void _logOnce(String exe, bool sim) {
  if (_logged) return;
  _logged = true;
  log('[platform_helper] resolvedExecutable=$exe isIosSimulator=$sim');
}
