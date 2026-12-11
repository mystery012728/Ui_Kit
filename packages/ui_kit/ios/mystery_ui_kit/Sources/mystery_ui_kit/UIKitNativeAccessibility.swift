import SwiftUI

/// Honors Reduce Motion / Reduce Transparency for native Liquid Glass.
enum UIKitNativeAccessibility {
  static func interactive(_ requested: Bool, respect: Bool, reduceMotion: Bool) -> Bool {
    respect ? (requested && !reduceMotion) : requested
  }

  static func solidFallback(respect: Bool, reduceTransparency: Bool) -> Bool {
    respect && reduceTransparency
  }
}
