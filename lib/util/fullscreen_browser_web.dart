import 'dart:js_interop';

import 'package:web/web.dart' as web;

/// Requests or releases the browser Fullscreen API for the document.
Future<void> setBrowserFullscreen(bool enabled) async {
  try {
    final element = web.document.documentElement;
    if (enabled) {
      if (element != null && web.document.fullscreenElement == null) {
        await element.requestFullscreen().toDart;
      }
    } else if (web.document.fullscreenElement != null) {
      await web.document.exitFullscreen().toDart;
    }
  } catch (_) {
    // Browsers may refuse without a user gesture; the Flutter-level mode still applies.
  }
}
