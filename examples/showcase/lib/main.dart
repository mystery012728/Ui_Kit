import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

void main() {
  runApp(const ShowcaseApp());
}

/// UI_KIT showcase entry.
class ShowcaseApp extends StatefulWidget {
  /// Creates the showcase app.
  const ShowcaseApp({super.key});

  @override
  State<ShowcaseApp> createState() => _ShowcaseAppState();
}

class _ShowcaseAppState extends State<ShowcaseApp> {
  UIKitRenderingMode _mode = UIKitRenderingMode.automatic;

  @override
  Widget build(BuildContext context) {
    return UIKitApp(
      title: 'UI_KIT Showcase',
      config: UIKitConfig(
        renderingMode: _mode,
        appearance: UIKitAppearance.system,
        enableAnimations: true,
        enableHaptics: true,
        respectAccessibilitySettings: true,
      ),
      home: ShowcaseHomePage(
        mode: _mode,
        onModeChanged: (mode) => setState(() => _mode = mode),
      ),
    );
  }
}

/// Gallery home for UI_KIT components.
class ShowcaseHomePage extends StatefulWidget {
  /// Creates the home page.
  const ShowcaseHomePage({
    super.key,
    required this.mode,
    required this.onModeChanged,
  });

  /// Active rendering mode.
  final UIKitRenderingMode mode;

  /// Mode change callback.
  final ValueChanged<UIKitRenderingMode> onModeChanged;

  @override
  State<ShowcaseHomePage> createState() => _ShowcaseHomePageState();
}

class _ShowcaseHomePageState extends State<ShowcaseHomePage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _notifications = true;
  bool _acceptedTerms = false;
  double _volume = 0.4;
  final double _progress = 0.65;
  String? _plan = 'pro';
  String? _segment = 'day';
  double _stepper = 1;
  RangeValues _range = const RangeValues(0.2, 0.7);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return UIKitScaffold(
      navigationBar: UIKitNavigationBar(
        title: const Text('UI_KIT Showcase'),
        actions: [
          UIKitIconButton(
            icon: Icons.share,
            tooltip: 'Share',
            onPressed: () {
              UIKitShareSheet.show(
                context: context,
                text: 'UI_KIT — One API. Native by design.',
                subject: 'UI_KIT',
              );
            },
          ),
        ],
      ),
      floatingActionButton: UIKitFloatingActionButton(
        onPressed: () {},
        semanticLabel: 'Compose',
        child: const Icon(Icons.add),
      ),
      body: UIKitScrollView(
        padding: const EdgeInsets.all(24),
        child: UIKitVStack(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 24,
          children: [
            const Text(
              'One API. Native by design. Unlimited creative freedom.',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            UIKitSegmentedControl<UIKitRenderingMode>(
              selected: widget.mode,
              segments: const {
                UIKitRenderingMode.native: Text('Native'),
                UIKitRenderingMode.automatic: Text('Auto'),
                UIKitRenderingMode.custom: Text('Custom'),
              },
              onSelectionChanged: (mode) {
                if (mode != null) widget.onModeChanged(mode);
              },
            ),
            FutureBuilder(
              future: UIKit.inspect(),
              builder: (context, snapshot) {
                if (!snapshot.hasData) {
                  return const UIKitActivityIndicator(semanticLabel: 'Loading');
                }
                final report = snapshot.data!;
                return Text(
                  'Platform: ${report.platform} · OS: ${report.osVersion}\n'
                  'Native: ${report.nativeRenderers.join(', ')}\n'
                  'liquidGlass: ${report.capabilities['liquidGlass'] == true}',
                );
              },
            ),
            _section(
              context,
              title: 'Native presentation',
              child: UIKitVStack(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  UIKitButton(
                    label: 'Native/auto alert',
                    onPressed: () {
                      UIKitDialog.show(
                        context: context,
                        title: 'Delete account?',
                        message: 'This uses the native host when available.',
                        actions: [
                          UIKitAction(
                            id: 'cancel',
                            title: 'Cancel',
                            role: UIKitActionRole.cancel,
                            onPressed: () {},
                          ),
                          UIKitAction(
                            id: 'delete',
                            title: 'Delete',
                            role: UIKitActionRole.destructive,
                            onPressed: () {},
                          ),
                        ],
                      );
                    },
                  ),
                  UIKitButton(
                    label: 'Action sheet',
                    onPressed: () {
                      UIKitActionSheet.show(
                        context: context,
                        title: 'Share',
                        actions: [
                          UIKitAction(id: 'copy', title: 'Copy link', onPressed: () {}),
                          UIKitAction(
                            id: 'delete',
                            title: 'Delete',
                            role: UIKitActionRole.destructive,
                            onPressed: () {},
                          ),
                        ],
                        cancelAction: UIKitAction(
                          id: 'cancel',
                          title: 'Cancel',
                          role: UIKitActionRole.cancel,
                          onPressed: () {},
                        ),
                      );
                    },
                  ),
                  UIKitButton(
                    label: 'Toast + Snackbar',
                    onPressed: () {
                      UIKitToast.show(context: context, message: 'Saved');
                      UIKitSnackbar.show(
                        context: context,
                        message: 'Draft updated',
                        actionLabel: 'Undo',
                        onAction: () {},
                      );
                    },
                  ),
                ],
              ),
            ),
            _section(
              context,
              title: 'Controls & input',
              child: UIKitVStack(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 16,
                children: [
                  UIKitSearchField(
                    placeholder: 'Search components',
                    onChanged: (_) {},
                  ),
                  UIKitTextField(
                    controller: _emailController,
                    placeholder: 'Email',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  UIKitSecureField(
                    controller: _passwordController,
                    placeholder: 'Password',
                  ),
                  UIKitHStack(
                    spacing: 12,
                    children: [
                      UIKitSwitch(
                        value: _notifications,
                        onChanged: (v) => setState(() => _notifications = v),
                      ),
                      const Text('Notifications'),
                    ],
                  ),
                  UIKitHStack(
                    spacing: 12,
                    children: [
                      UIKitCheckbox(
                        value: _acceptedTerms,
                        onChanged: (v) =>
                            setState(() => _acceptedTerms = v ?? false),
                      ),
                      const Text('Accept terms'),
                    ],
                  ),
                  UIKitRadioGroup<String>(
                    groupValue: _plan,
                    onChanged: (v) => setState(() => _plan = v),
                    child: const UIKitHStack(
                      spacing: 8,
                      children: [
                        UIKitRadio<String>(value: 'free'),
                        Text('Free'),
                        UIKitRadio<String>(value: 'pro'),
                        Text('Pro'),
                      ],
                    ),
                  ),
                  UIKitSegmentedControl<String>(
                    selected: _segment,
                    segments: const {
                      'day': Text('Day'),
                      'night': Text('Night'),
                    },
                    onSelectionChanged: (v) => setState(() => _segment = v),
                  ),
                  UIKitSlider(
                    value: _volume,
                    onChanged: (v) => setState(() => _volume = v),
                  ),
                  UIKitRangeSlider(
                    values: _range,
                    onChanged: (v) => setState(() => _range = v),
                  ),
                  UIKitStepper(
                    value: _stepper,
                    onChanged: (v) => setState(() => _stepper = v),
                  ),
                  UIKitProgress(value: _progress),
                  const UIKitHStack(
                    spacing: 12,
                    children: [
                      UIKitActivityIndicator(),
                      UIKitBadge(label: '12'),
                      UIKitChip(label: 'Featured'),
                      UIKitAvatar(initials: 'UK'),
                    ],
                  ),
                ],
              ),
            ),
            _section(
              context,
              title: 'Effects (honest glass)',
              child: UIKitGlass(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Flutter blur unless native system material is available.\n'
                  'UIKitGlass.isSystemLiquidGlass=${UIKitGlass.isSystemLiquidGlass}',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _section(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    return UIKitSurface(
      renderingMode: UIKitRenderingMode.custom,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(24),
      ),
      child: UIKitVStack(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          child,
        ],
      ),
    );
  }
}
