import 'package:material_ui/material_ui.dart';

import '../../app/ui_kit_scope.dart';
import '../../config/ui_kit_rendering_mode.dart';
import '../../engine/ui_kit_engine.dart';

/// Whether the ambient [Theme] targets Cupertino platforms.
bool uiKitIsCupertino(BuildContext context) {
  final platform = Theme.of(context).platform;
  return platform == TargetPlatform.iOS || platform == TargetPlatform.macOS;
}

/// Resolves effective rendering mode for a component.
UIKitRenderingMode uiKitResolveMode(
  BuildContext context,
  UIKitRenderingMode? override,
) {
  final mode = override ?? UIKitScope.of(context).renderingMode;
  UIKitEngine.resolveRenderer(mode: mode, nativeAvailable: false);
  return mode;
}

/// Whether [mode] should use the custom Flutter path.
bool uiKitUseCustom(UIKitRenderingMode mode) =>
    mode == UIKitRenderingMode.custom;
