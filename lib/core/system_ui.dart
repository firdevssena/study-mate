import 'dart:io' show Platform;

import 'package:flutter/services.dart';

/// The app's usual system UI. On iPhone the home indicator (the bar along
/// the bottom) fades away while the worlds are on screen; Android keeps
/// its edge-to-edge navigation.
void applyDefaultSystemUi() {
  if (Platform.isIOS) {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.manual, overlays: const [SystemUiOverlay.top]);
  } else {
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  }
}
