import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:ui_kit/ui_kit.dart';
import 'package:ui_kit_platform_interface/ui_kit_platform_interface.dart';

import '../../widgets/demo_frame.dart';

/// Native capability matrix.
class NativeHostDemo extends StatelessWidget {
  /// Creates the demo.
  const NativeHostDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'Native host matrix',
      notes:
          'iOS = Swift/UIKit · Android = Kotlin/Material · macOS = AppKit. '
          'This screen reads the live host bridge.',
      child: FutureBuilder(
        future: Future.wait([
          UIKitNative.isAvailable(),
          UIKitNative.capabilities(),
          UIKit.inspect(),
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const UIKitActivityIndicator(semanticLabel: 'Loading');
          }
          final data = snapshot.data!;
          final available = data[0] as bool;
          final caps = data[1] as UIKitNativeCapabilities;
          final report = data[2] as UIKitCapabilityReport;

          return UIKitVStack(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              StatusChip(
                label: available
                    ? 'Host available (${caps.platform})'
                    : 'Host unavailable — adaptive Flutter fallback',
                ok: available,
              ),
              Text('Dart platform: $defaultTargetPlatform'),
              Text('OS: ${caps.osVersion} · API v${caps.apiVersion}'),
              Text('Features: ${caps.features}'),
              Text('Native components: ${caps.nativeComponents}'),
              const UIKitDivider(),
              Text(
                'Inspect nativeRenderers: ${report.nativeRenderers}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              Text(
                'Fallbacks: ${report.fallbackRenderers}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _hostGuide(),
            ],
          );
        },
      ),
    );
  }

  Widget _hostGuide() {
    return const UIKitVStack(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 6,
      children: [
        Text('Expected native implementations:', style: TextStyle(fontWeight: FontWeight.w600)),
        Text('• iOS Swift: UIAlertController, UIActivityViewController, UIVisualEffectView glass'),
        Text('• Android Kotlin: AlertDialog, BottomSheetDialog, ACTION_SEND'),
        Text('• macOS AppKit: NSAlert, NSSharingServicePicker'),
        Text('• liquidGlass flag: true only on iOS 26+ (never Flutter blur)'),
      ],
    );
  }
}

/// Force native alert + share.
class NativeAlertShareDemo extends StatelessWidget {
  /// Creates the demo.
  const NativeAlertShareDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'Native alert + share',
      child: UIKitVStack(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UIKitButton(
            label: 'Native alert (UIKitDialogStyle.native)',
            onPressed: () async {
              final available = await UIKitNative.isAvailable();
              if (!context.mounted) return;
              await UIKitDialog.show(
                context: context,
                style: UIKitDialogStyle.native,
                renderingMode: UIKitRenderingMode.native,
                title: available ? 'Native host alert' : 'Fallback alert',
                message: available
                    ? 'Presented by Swift / Kotlin / AppKit when linked.'
                    : 'Host missing — adaptive Flutter fallback (logged).',
                actions: [
                  UIKitAction(id: 'ok', title: 'OK', onPressed: () {}),
                ],
              );
            },
          ),
          UIKitButton(
            label: 'Native action sheet',
            onPressed: () {
              UIKitActionSheet.show(
                context: context,
                renderingMode: UIKitRenderingMode.native,
                title: 'Native sheet',
                actions: [
                  UIKitAction(id: 'a', title: 'Option A', onPressed: () {}),
                  UIKitAction(id: 'b', title: 'Option B', onPressed: () {}),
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
            label: 'System share sheet',
            onPressed: () async {
              final ok = await UIKitShareSheet.show(
                context: context,
                renderingMode: UIKitRenderingMode.native,
                text: 'Shared from UI_KIT test app',
              );
              if (!context.mounted) return;
              UIKitToast.show(
                context: context,
                message: ok ? 'Share presented' : 'Share failed / unavailable',
              );
            },
          ),
          UIKitButton(
            label: 'Raw UIKitNative.showAlert',
            onPressed: () async {
              final id = await UIKitNative.showAlert(
                title: 'Raw bridge',
                message: 'Direct platform interface call',
                actions: const [
                  UIKitNativeAction(id: 'cancel', title: 'Cancel', role: UIKitNativeActionRole.cancel),
                  UIKitNativeAction(id: 'ok', title: 'OK'),
                ],
              );
              if (!context.mounted) return;
              UIKitToast.show(context: context, message: 'Selected: $id');
            },
          ),
        ],
      ),
    );
  }
}
