import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import '../../widgets/demo_frame.dart';

/// Button demo.
class ButtonDemo extends StatelessWidget {
  /// Creates the demo.
  const ButtonDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitButton',
      notes: 'Automatic uses Cupertino on iOS/macOS and Material elsewhere.',
      child: UIKitVStack(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UIKitButton(label: 'Primary', onPressed: () {}),
          UIKitButton(
            label: 'Destructive',
            isDestructive: true,
            onPressed: () {},
          ),
          const UIKitButton(label: 'Disabled', onPressed: null),
          UIKitButton(
            label: 'Custom style',
            renderingMode: UIKitRenderingMode.custom,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE11D48),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
            onPressed: () {},
          ),
        ],
      ),
    );
  }
}

/// Icon button demo.
class IconButtonDemo extends StatelessWidget {
  /// Creates the demo.
  const IconButtonDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitIconButton',
      child: UIKitHStack(
        spacing: 12,
        children: [
          UIKitIconButton(
            icon: Icons.favorite,
            semanticLabel: 'Favorite',
            onPressed: () {},
          ),
          UIKitIconButton(
            icon: Icons.share,
            semanticLabel: 'Share',
            onPressed: () {},
          ),
          const UIKitIconButton(
            icon: Icons.block,
            semanticLabel: 'Disabled',
            onPressed: null,
          ),
        ],
      ),
    );
  }
}

/// Switch demo.
class SwitchDemo extends StatefulWidget {
  /// Creates the demo.
  const SwitchDemo({super.key});

  @override
  State<SwitchDemo> createState() => _SwitchDemoState();
}

class _SwitchDemoState extends State<SwitchDemo> {
  bool value = true;

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitSwitch',
      child: UIKitHStack(
        spacing: 12,
        children: [
          UIKitSwitch(
            value: value,
            semanticLabel: 'Notifications',
            onChanged: (v) => setState(() => value = v),
          ),
          Text(value ? 'On' : 'Off'),
        ],
      ),
    );
  }
}

/// Checkbox demo.
class CheckboxDemo extends StatefulWidget {
  /// Creates the demo.
  const CheckboxDemo({super.key});

  @override
  State<CheckboxDemo> createState() => _CheckboxDemoState();
}

class _CheckboxDemoState extends State<CheckboxDemo> {
  bool? value = false;

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitCheckbox',
      child: UIKitVStack(
        spacing: 12,
        children: [
          UIKitHStack(
            spacing: 12,
            children: [
              UIKitCheckbox(
                value: value == true,
                onChanged: (v) => setState(() => value = v),
              ),
              const Text('Accept terms'),
            ],
          ),
          UIKitHStack(
            spacing: 12,
            children: [
              UIKitCheckbox(
                value: value,
                tristate: true,
                onChanged: (v) => setState(() => value = v),
              ),
              Text('Tristate: $value'),
            ],
          ),
        ],
      ),
    );
  }
}

/// Radio demo.
class RadioDemo extends StatefulWidget {
  /// Creates the demo.
  const RadioDemo({super.key});

  @override
  State<RadioDemo> createState() => _RadioDemoState();
}

class _RadioDemoState extends State<RadioDemo> {
  String? plan = 'pro';

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitRadio',
      child: UIKitRadioGroup<String>(
        groupValue: plan,
        onChanged: (v) => setState(() => plan = v),
        child: UIKitVStack(
          spacing: 8,
          children: [
            UIKitHStack(
              spacing: 8,
              children: const [
                UIKitRadio<String>(value: 'free'),
                Text('Free'),
              ],
            ),
            UIKitHStack(
              spacing: 8,
              children: const [
                UIKitRadio<String>(value: 'pro'),
                Text('Pro'),
              ],
            ),
            Text('Selected: $plan'),
          ],
        ),
      ),
    );
  }
}

/// Slider demo.
class SliderDemo extends StatefulWidget {
  /// Creates the demo.
  const SliderDemo({super.key});

  @override
  State<SliderDemo> createState() => _SliderDemoState();
}

class _SliderDemoState extends State<SliderDemo> {
  double value = 0.4;

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitSlider',
      child: UIKitVStack(
        spacing: 8,
        children: [
          Text('Value: ${(value * 100).round()}%'),
          UIKitSlider(
            value: value,
            onChanged: (v) => setState(() => value = v),
          ),
          UIKitSlider(
            value: value,
            renderingMode: UIKitRenderingMode.custom,
            style: UIKitSliderStyle(
              activeColor: Theme.of(context).colorScheme.tertiary,
              thumbColor: Theme.of(context).colorScheme.tertiary,
            ),
            onChanged: (v) => setState(() => value = v),
          ),
        ],
      ),
    );
  }
}

/// Range slider demo.
class RangeSliderDemo extends StatefulWidget {
  /// Creates the demo.
  const RangeSliderDemo({super.key});

  @override
  State<RangeSliderDemo> createState() => _RangeSliderDemoState();
}

class _RangeSliderDemoState extends State<RangeSliderDemo> {
  RangeValues values = const RangeValues(0.2, 0.8);

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitRangeSlider',
      child: UIKitVStack(
        spacing: 8,
        children: [
          Text(
            '${values.start.toStringAsFixed(2)} – ${values.end.toStringAsFixed(2)}',
          ),
          UIKitRangeSlider(
            values: values,
            onChanged: (v) => setState(() => values = v),
          ),
        ],
      ),
    );
  }
}

/// Stepper demo.
class StepperDemo extends StatefulWidget {
  /// Creates the demo.
  const StepperDemo({super.key});

  @override
  State<StepperDemo> createState() => _StepperDemoState();
}

class _StepperDemoState extends State<StepperDemo> {
  double value = 1;

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitStepper',
      child: UIKitStepper(
        value: value,
        min: 0,
        max: 10,
        onChanged: (v) => setState(() => value = v),
      ),
    );
  }
}

/// Segmented control demo.
class SegmentedDemo extends StatefulWidget {
  /// Creates the demo.
  const SegmentedDemo({super.key});

  @override
  State<SegmentedDemo> createState() => _SegmentedDemoState();
}

class _SegmentedDemoState extends State<SegmentedDemo> {
  String? selected = 'day';

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitSegmentedControl',
      child: UIKitSegmentedControl<String>(
        selected: selected,
        segments: const {
          'day': Text('Day'),
          'night': Text('Night'),
          'auto': Text('Auto'),
        },
        onSelectionChanged: (v) => setState(() => selected = v),
      ),
    );
  }
}

/// Progress demo.
class ProgressDemo extends StatefulWidget {
  /// Creates the demo.
  const ProgressDemo({super.key});

  @override
  State<ProgressDemo> createState() => _ProgressDemoState();
}

class _ProgressDemoState extends State<ProgressDemo> {
  double value = 0.35;

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitProgress',
      child: UIKitVStack(
        spacing: 12,
        children: [
          UIKitProgress(value: value),
          UIKitButton(
            label: 'Advance',
            onPressed: () {
              setState(() => value = (value + 0.15).clamp(0.0, 1.0));
            },
          ),
        ],
      ),
    );
  }
}

/// Activity indicator demo.
class ActivityDemo extends StatelessWidget {
  /// Creates the demo.
  const ActivityDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return const DemoFrame(
      title: 'UIKitActivityIndicator',
      child: UIKitHStack(
        spacing: 24,
        children: [
          UIKitActivityIndicator(semanticLabel: 'Loading'),
          UIKitActivityIndicator(animating: false),
          UIKitActivityIndicator(radius: 16, color: Color(0xFFE11D48)),
        ],
      ),
    );
  }
}

/// Badge / chip demo.
class BadgeChipDemo extends StatefulWidget {
  /// Creates the demo.
  const BadgeChipDemo({super.key});

  @override
  State<BadgeChipDemo> createState() => _BadgeChipDemoState();
}

class _BadgeChipDemoState extends State<BadgeChipDemo> {
  bool selected = true;

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitBadge / UIKitChip',
      child: UIKitHStack(
        spacing: 12,
        children: [
          const UIKitBadge(label: '9+'),
          UIKitChip(
            label: 'Featured',
            selected: selected,
            onSelected: (v) => setState(() => selected = v),
          ),
          UIKitChip(label: 'Removable', onDeleted: () {}),
        ],
      ),
    );
  }
}

/// FAB demo.
class FabDemo extends StatelessWidget {
  /// Creates the demo.
  const FabDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitFloatingActionButton',
      notes: 'Material FAB — not forced onto custom iOS designs.',
      child: Align(
        alignment: Alignment.centerLeft,
        child: UIKitFloatingActionButton(
          onPressed: () {
            UIKitToast.show(context: context, message: 'FAB pressed');
          },
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
