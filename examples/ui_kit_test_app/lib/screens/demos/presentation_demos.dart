import 'package:flutter/material.dart';
import 'package:mystery_ui_kit/ui_kit.dart';

import '../../widgets/demo_frame.dart';

/// Dialog demo.
class DialogDemo extends StatelessWidget {
  /// Creates the demo.
  const DialogDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitDialog',
      notes:
          'Automatic/native prefer the Swift/Kotlin/AppKit host when available.',
      child: UIKitVStack(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UIKitButton(
            label: 'Show dialog (mode-aware)',
            onPressed: () {
              UIKitDialog.show(
                context: context,
                title: 'Delete account?',
                message: 'This action cannot be undone.',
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
                    onPressed: () {
                      UIKitToast.show(context: context, message: 'Deleted');
                    },
                  ),
                ],
              );
            },
          ),
          UIKitButton(
            label: 'Force native style',
            onPressed: () {
              UIKitDialog.show(
                context: context,
                style: UIKitDialogStyle.native,
                title: 'Native alert',
                message: 'Uses host if registered.',
                actions: [
                  UIKitAction(id: 'ok', title: 'OK', onPressed: () {}),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

/// Alert demo.
class AlertDemo extends StatelessWidget {
  /// Creates the demo.
  const AlertDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitAlert',
      child: UIKitButton(
        label: 'Show alert',
        onPressed: () {
          UIKitAlert.show(
            context: context,
            title: 'Saved',
            message: 'Your changes were stored.',
            cancelLabel: 'Dismiss',
            confirmLabel: 'OK',
          );
        },
      ),
    );
  }
}

/// Action sheet demo.
class ActionSheetDemo extends StatelessWidget {
  /// Creates the demo.
  const ActionSheetDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitActionSheet',
      child: UIKitButton(
        label: 'Show action sheet',
        onPressed: () {
          UIKitActionSheet.show(
            context: context,
            title: 'Share photo',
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
    );
  }
}

/// Sheet demo.
class SheetDemo extends StatelessWidget {
  /// Creates the demo.
  const SheetDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitSheet',
      child: UIKitButton(
        label: 'Open sheet with custom child',
        onPressed: () {
          UIKitSheet.show(
            context: context,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: UIKitVStack(
                spacing: 12,
                children: [
                  Text(
                    'Arbitrary Flutter content',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const FlutterLogo(size: 64),
                  UIKitButton(
                    label: 'Close',
                    onPressed: () => Navigator.of(context).maybePop(),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

/// Toast / snackbar demo.
class ToastSnackbarDemo extends StatelessWidget {
  /// Creates the demo.
  const ToastSnackbarDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'Toast / Snackbar',
      child: UIKitVStack(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UIKitButton(
            label: 'Show toast',
            onPressed: () {
              UIKitToast.show(context: context, message: 'Saved locally');
            },
          ),
          UIKitButton(
            label: 'Show snackbar',
            onPressed: () {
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
    );
  }
}

/// Menu / popover demo.
class MenuPopoverDemo extends StatelessWidget {
  /// Creates the demo.
  const MenuPopoverDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'Menu / Popover',
      child: UIKitVStack(
        spacing: 16,
        children: [
          UIKitMenu.text(
            label: 'Open menu',
            sfSymbol: 'ellipsis.circle',
            items: [
              UIKitMenuItem(
                title: 'Copy',
                sfSymbol: 'doc.on.doc',
                icon: Icons.copy,
                onPressed: () {},
              ),
              UIKitMenuItem(
                title: 'Share',
                sfSymbol: 'square.and.arrow.up',
                icon: Icons.share,
                onPressed: () {},
              ),
              const UIKitMenuDivider(),
              UIKitMenuItem(
                title: 'Delete',
                sfSymbol: 'trash',
                icon: Icons.delete,
                role: UIKitActionRole.destructive,
                onPressed: () {},
              ),
              UIKitMenuItem(
                title: 'Info',
                sfSymbol: 'info.circle',
                icon: Icons.info_outline,
                onPressed: () {},
              ),
            ],
          ),
          UIKitMenu.icon(
            icon: Icons.more_horiz,
            sfSymbol: 'ellipsis',
            items: [
              UIKitMenuItem(
                title: 'Edit',
                sfSymbol: 'pencil',
                icon: Icons.edit,
                onPressed: () {},
              ),
              UIKitMenuItem(
                title: 'Delete',
                sfSymbol: 'trash',
                icon: Icons.delete,
                role: UIKitActionRole.destructive,
                onPressed: () {},
              ),
            ],
          ),
          UIKitContextMenu(
            actions: [
              UIKitMenuItem(
                title: 'Copy',
                icon: Icons.copy,
                onPressed: () {},
              ),
              UIKitMenuItem(
                title: 'Share',
                icon: Icons.share,
                onPressed: () {},
              ),
              UIKitMenuItem(
                title: 'Delete',
                icon: Icons.delete,
                role: UIKitActionRole.destructive,
                onPressed: () {},
              ),
            ],
            child: const Padding(
              padding: EdgeInsets.all(12),
              child: Text('Long-press me'),
            ),
          ),
          const UIKitPopover(
            message: 'Long-press / hover for tip',
            child: Icon(Icons.info_outline, size: 28),
          ),
        ],
      ),
    );
  }
}

/// Share sheet demo.
class ShareDemo extends StatelessWidget {
  /// Creates the demo.
  const ShareDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'UIKitShareSheet',
      notes: 'UIActivityViewController / Android Intent / NSSharingServicePicker.',
      child: UIKitButton(
        label: 'Share text',
        onPressed: () async {
          final ok = await UIKitShareSheet.show(
            context: context,
            text: 'UI_KIT — One API. Native by design.',
            subject: 'UI_KIT',
          );
          if (!context.mounted) return;
          UIKitToast.show(
            context: context,
            message: ok ? 'Native share presented' : 'Share unavailable / custom mode',
          );
        },
      ),
    );
  }
}

/// Custom popup with arbitrary Flutter children.
class CustomPopupDemo extends StatelessWidget {
  /// Creates the demo.
  const CustomPopupDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return DemoFrame(
      title: 'Custom popup & dialog',
      notes: 'Custom mode never replaces branding with Material/Cupertino chrome.',
      child: UIKitVStack(
        spacing: 12,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UIKitButton(
            label: 'Custom dialog (gradient child)',
            onPressed: () {
              UIKitDialog.show(
                context: context,
                style: UIKitDialogStyle.custom,
                renderingMode: UIKitRenderingMode.custom,
                title: 'Brand dialog',
                customChild: Container(
                  width: 320,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFE11D48), Color(0xFFBE123C)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: UIKitVStack(
                    spacing: 16,
                    children: [
                      const Text(
                        'Exact custom design',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const Text(
                        'Arbitrary Flutter children — not platform chrome.',
                        style: TextStyle(color: Colors.white70),
                      ),
                      UIKitButton(
                        label: 'Close',
                        renderingMode: UIKitRenderingMode.custom,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: const Color(0xFFE11D48),
                        ),
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          UIKitButton(
            label: 'Custom sheet with form',
            onPressed: () {
              UIKitSheet.show(
                context: context,
                renderingMode: UIKitRenderingMode.custom,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: UIKitVStack(
                    spacing: 12,
                    children: [
                      Text(
                        'Subscribe',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const UIKitTextField(placeholder: 'Email'),
                      UIKitButton(
                        label: 'Join waitlist',
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
