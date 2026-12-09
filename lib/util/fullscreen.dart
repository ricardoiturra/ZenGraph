import 'package:flutter/services.dart';

import 'fullscreen_browser.dart';

/// Immersive writing mode.
///
/// On Android it hides the status and navigation bars (sticky immersive), and on
/// the web it also requests the browser's Fullscreen API. Call it with `false`
/// before leaving the editor so the system chrome comes back.
Future<void> applyFullscreen(bool enabled) async {
  await SystemChrome.setEnabledSystemUIMode(
    enabled ? SystemUiMode.immersiveSticky : SystemUiMode.edgeToEdge,
  );
  await setBrowserFullscreen(enabled);
}
