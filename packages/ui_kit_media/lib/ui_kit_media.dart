/// Optional media / photo / camera integration for UI_KIT.
///
/// Requires platform entitlements (Photos, Camera). Native pickers land via
/// the host bridge; this package exposes the Dart API surface.
library;

import 'package:flutter/foundation.dart';
import 'package:mystery_ui_kit/mystery_ui_kit.dart';

/// Media picking facade (permission + OS picker required on device).
class UIKitMedia {
  UIKitMedia._();

  /// Whether a native host is available for system pickers.
  static Future<bool> isSupported() => UIKitNativePlatform.instance.isAvailable();

  /// Placeholder: returns false until PhotosUI / Android Photo Picker wiring
  /// is completed in the platform packages.
  static Future<List<String>> pickImages({int maxItems = 1}) async {
    debugPrint(
      'UIKitMedia.pickImages: native PhotosUI / Photo Picker not wired yet.',
    );
    return const <String>[];
  }
}
