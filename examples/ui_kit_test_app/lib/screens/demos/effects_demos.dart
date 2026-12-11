import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import '../../widgets/demo_frame.dart';

/// Effects demo.
class EffectsDemo extends StatelessWidget {
  /// Creates the demo.
  const EffectsDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'Blur / Glass / Material',
      notes:
          'On iOS 26+, automatic/native inherits real UIGlassEffect on buttons, '
          'icon buttons, FABs, sliders, range sliders, switches, segmented '
          'controls, steppers, nav bars, and the bottom tab bar. '
          'Custom mode never forces glass.',
      child: UIKitZStack(
        children: [
          Container(
            height: 320,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF2563EB), Color(0xFF7C3AED)],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: UIKitVStack(
              spacing: 12,
              children: [
                UIKitBlur(
                  child: Container(
                    padding: const EdgeInsets.all(12),
                    color: Colors.white.withValues(alpha: 0.2),
                    child: const Text(
                      'UIKitBlur (Flutter BackdropFilter)',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                UIKitGlass(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    'UIKitGlass · Dart isSystemLiquidGlass='
                    '${UIKitGlass.isSystemLiquidGlass}',
                  ),
                ),
                UIKitLiquidGlassChrome(
                  role: UIKitGlassRole.button,
                  cornerRadius: 100,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: const Text('Liquid Glass chrome'),
                ),
                FutureBuilder(
                  future: UIKitLiquidGlass.isAvailable(),
                  builder: (context, snap) {
                    return Text(
                      'Host liquidGlass available: ${snap.data == true}',
                      style: const TextStyle(color: Colors.white),
                    );
                  },
                ),
                UIKitMaterial(
                  elevation: 3,
                  padding: const EdgeInsets.all(12),
                  child: const Text('UIKitMaterial surface'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
