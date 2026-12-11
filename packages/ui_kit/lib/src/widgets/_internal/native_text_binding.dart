import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../../native/ui_kit_platform_view.dart';

/// Keeps a [TextEditingController] and a native text platform view in sync.
///
/// Native text hosts only understand `setText` (a full `updateConfig` would
/// reset the live `UITextField` and drop focus), so controller edits are
/// pushed as `setText` and native `onChanged` / `onSubmitted` are mirrored
/// back into the controller and callbacks.
mixin UIKitNativeTextBinding<T extends StatefulWidget>
    on UIKitPlatformViewMixin<T> {
  TextEditingController? _ownedController;
  TextEditingController? _boundController;
  String? _nativeText;

  /// The widget's controller, if any.
  @protected
  TextEditingController? get externalTextController;

  /// Forwarded when native text changes.
  @protected
  ValueChanged<String>? get onNativeTextChanged;

  /// Forwarded when native return / search is pressed.
  @protected
  ValueChanged<String>? get onNativeTextSubmitted;

  /// Effective controller ([externalTextController] or an owned one).
  @protected
  TextEditingController get textController =>
      externalTextController ?? (_ownedController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _bind();
  }

  /// Re-binds when the widget's controller changed. Call from
  /// `didUpdateWidget`.
  @protected
  void rebindTextController() {
    if (!identical(_boundController, textController)) _bind();
  }

  void _bind() {
    _boundController?.removeListener(_onControllerChanged);
    final controller = textController;
    controller.addListener(_onControllerChanged);
    _boundController = controller;
    _onControllerChanged();
  }

  void _onControllerChanged() {
    final text = _boundController?.text ?? '';
    if (text == _nativeText) return;
    _nativeText = text;
    invokeNative<void>('setText', text);
  }

  @override
  Future<void> onNativeViewCreated(int id) {
    _nativeText = textController.text;
    return super.onNativeViewCreated(id);
  }

  @override
  Future<dynamic> handleNativeCall(MethodCall call) async {
    final text = call.arguments;
    if (text is! String) return null;
    switch (call.method) {
      case 'onChanged':
        _nativeText = text;
        textController.value = TextEditingValue(
          text: text,
          selection: TextSelection.collapsed(offset: text.length),
        );
        onNativeTextChanged?.call(text);
      case 'onSubmitted':
        onNativeTextSubmitted?.call(text);
    }
    return null;
  }

  @override
  void dispose() {
    _boundController?.removeListener(_onControllerChanged);
    _ownedController?.dispose();
    super.dispose();
  }
}
