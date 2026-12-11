import 'package:material_ui/material_ui.dart';

import '../../config/ui_kit_rendering_mode.dart';
import '../_internal/platform_utils.dart';
import '../effects/ui_kit_liquid_glass.dart';
import 'ui_kit_slider.dart';

/// Range slider (Flutter adaptive / custom).
///
/// On iOS 26+ automatic/native, the track sits on Liquid Glass chrome.
/// **Renderer:** Flutter [RangeSlider]. Native dual-thumb → not yet.
class UIKitRangeSlider extends StatelessWidget {
  /// Creates a range slider.
  const UIKitRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.divisions,
    this.renderingMode,
    this.style,
    this.semanticLabel,
    this.useLiquidGlass,
  });

  /// Current range.
  final RangeValues values;

  /// Change callback.
  final ValueChanged<RangeValues>? onChanged;

  /// Min.
  final double min;

  /// Max.
  final double max;

  /// Divisions.
  final int? divisions;

  /// Mode override.
  final UIKitRenderingMode? renderingMode;

  /// Style tokens.
  final UIKitSliderStyle? style;

  /// A11y label.
  final String? semanticLabel;

  /// Override Liquid Glass wrapping.
  final bool? useLiquidGlass;

  @override
  Widget build(BuildContext context) {
    final mode = uiKitResolveMode(context, renderingMode);
    Widget result = RangeSlider(
      values: RangeValues(
        values.start.clamp(min, max),
        values.end.clamp(min, max),
      ),
      onChanged: onChanged,
      min: min,
      max: max,
      divisions: divisions,
      activeColor: style?.activeColor,
      inactiveColor: style?.inactiveColor,
    );

    if (semanticLabel != null) {
      result = Semantics(label: semanticLabel, child: result);
    }

    final wantGlass = useLiquidGlass ?? true;
    if (!wantGlass ||
        uiKitUseCustom(mode) ||
        Theme.of(context).platform != TargetPlatform.iOS) {
      return result;
    }

    return UIKitLiquidGlassChrome(
      role: UIKitGlassRole.slider,
      interactive: true,
      cornerRadius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      renderingMode: mode,
      child: result,
    );
  }
}
