import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../app/ui_kit_scope.dart';
import '../config/ui_kit_rendering_mode.dart';

/// How the embedded [UiKitView] should claim touches.
enum UIKitNativeGesture {
  /// Decorative / non-interactive (e.g. spinner chrome).
  none,

  /// Tap only — scroll/drag can pass through to Flutter.
  tap,

  /// Claim every touch (sliders, tab bars, text fields).
  eager,
}

/// Shared lifecycle for widgets that embed a native iOS [UiKitView] over a
/// per-view [MethodChannel] (`"<viewType>/<id>"`).
///
/// Mirrors the liquid_glass_native platform-view pattern: channel cleanup on
/// dispose, optional intrinsic-size handshake, and params-diffing `updateConfig`.
mixin UIKitPlatformViewMixin<T extends StatefulWidget> on State<T> {
  MethodChannel? _channel;
  Size? _size;
  Map<String, dynamic>? _lastParams;

  /// Live channel, or `null` before creation / after dispose.
  @protected
  MethodChannel? get channel => _channel;

  /// Last native intrinsic size, if measured.
  @protected
  Size? get measuredSize => _size;

  /// Registration id, e.g. [UIKitNativeViewTypes.button].
  @protected
  String get nativeViewType;

  /// Full creation / update params map.
  @protected
  Map<String, dynamic> buildNativeParams();

  /// Native → Dart events (`onPressed`, `onChanged`, …).
  @protected
  Future<dynamic> handleNativeCall(MethodCall call) async => null;

  /// When true, asks native for intrinsic size and fades in.
  @protected
  bool get measuresSize => false;

  /// Wire channel after the platform view is created.
  @protected
  Future<void> onNativeViewCreated(int id) async {
    final ch = MethodChannel('$nativeViewType/$id');
    ch.setMethodCallHandler(handleNativeCall);
    _channel = ch;
    _lastParams = buildNativeParams();
    if (measuresSize) {
      await _applySize(
        _guarded(ch.invokeMapMethod<String, dynamic>('getIntrinsicSize')),
      );
    }
  }

  /// Push [buildNativeParams] when they differ. Call from `didUpdateWidget`.
  ///
  /// [force] re-sends even when unchanged, e.g. to revert a native control
  /// whose new value the parent did not accept.
  @protected
  void syncNativeConfig({bool force = false}) {
    final next = buildNativeParams();
    if (!force && mapEquals(next, _lastParams)) return;
    _lastParams = next;
    final ch = _channel;
    if (ch == null) return;
    final res = _guarded(
      ch.invokeMapMethod<String, dynamic>('updateConfig', next),
    );
    if (measuresSize) _applySize(res);
  }

  /// Re-pushes the widget's value after the next frame, so a native control
  /// that changed itself snaps back when the parent ignores `onChanged`.
  @protected
  void reconcileNativeValue() {
    final binding = WidgetsBinding.instance;
    binding.addPostFrameCallback((_) {
      if (mounted) syncNativeConfig(force: true);
    });
    binding.ensureVisualUpdate();
  }

  /// Invokes [method] on the live channel; hosts that don't implement it
  /// resolve to `null` instead of throwing.
  @protected
  Future<R?> invokeNative<R>(String method, [Object? arguments]) {
    final ch = _channel;
    if (ch == null) return Future<R?>.value();
    return _guarded(ch.invokeMethod<R>(method, arguments));
  }

  Future<R?> _guarded<R>(Future<R?> call) async {
    try {
      return await call;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  Future<void> _applySize(Future<Map<String, dynamic>?> call) async {
    final res = await call;
    if (res == null || !mounted) return;
    if (res['width'] is! num || res['height'] is! num) return;
    final next = Size(
      (res['width'] as num).toDouble(),
      (res['height'] as num).toDouble(),
    );
    if (_size == next) return;
    setState(() => _size = next);
  }

  @override
  void dispose() {
    _channel?.setMethodCallHandler(null);
    _channel = null;
    super.dispose();
  }

  /// Builds the iOS [UiKitView] (call only when [uiKitIsNativeGlassPlatform]).
  @protected
  Widget nativeGlassView({
    double? width,
    double? height,
    Size estimatedSize = const Size(120, 44),
    UIKitNativeGesture gesture = UIKitNativeGesture.tap,
  }) {
    final size = Size(
      width ?? _size?.width ?? estimatedSize.width,
      height ?? _size?.height ?? estimatedSize.height,
    );

    final view = SizedBox(
      width: size.width,
      height: size.height,
      child: UiKitView(
        viewType: nativeViewType,
        creationParams: buildNativeParams(),
        creationParamsCodec: const StandardMessageCodec(),
        onPlatformViewCreated: onNativeViewCreated,
        gestureRecognizers: _recognizers(gesture),
      ),
    );

    if (!measuresSize) return view;
    return AnimatedOpacity(
      opacity: _size == null ? 0.0 : 1.0,
      duration: const Duration(milliseconds: 120),
      curve: Curves.easeOut,
      child: view,
    );
  }

  Set<Factory<OneSequenceGestureRecognizer>> _recognizers(
    UIKitNativeGesture g,
  ) {
    switch (g) {
      case UIKitNativeGesture.none:
        return const <Factory<OneSequenceGestureRecognizer>>{};
      case UIKitNativeGesture.tap:
        return <Factory<OneSequenceGestureRecognizer>>{
          Factory<TapGestureRecognizer>(TapGestureRecognizer.new),
        };
      case UIKitNativeGesture.eager:
        return <Factory<OneSequenceGestureRecognizer>>{
          Factory<EagerGestureRecognizer>(EagerGestureRecognizer.new),
        };
    }
  }
}

/// True on a real iOS device/simulator (not web / desktop).
bool get uiKitIsNativeGlassPlatform =>
    !kIsWeb && defaultTargetPlatform == TargetPlatform.iOS;

/// Whether this build should embed a full native glass control.
bool uiKitShouldUseNativeGlassControl(
  BuildContext context, {
  UIKitRenderingMode? renderingMode,
  bool? useLiquidGlass,
}) {
  if (!uiKitIsNativeGlassPlatform) return false;
  final config = UIKitScope.of(context);
  final mode = renderingMode ?? config.renderingMode;
  if (mode == UIKitRenderingMode.custom) return false;
  return useLiquidGlass ?? config.enableLiquidGlass;
}

/// Dims and blocks touches on a native control when [enabled] is false
/// (most native hosts have no `enabled` flag of their own).
Widget uiKitNativeEnabled({required bool enabled, required Widget child}) {
  if (enabled) return child;
  return IgnorePointer(child: Opacity(opacity: 0.4, child: child));
}

/// Encodes a nullable [Color] for native params (`null` stays `null`).
int? uiKitColorToArgbOrNull(Color? color) =>
    color == null ? null : uiKitColorToArgb(color);

/// Encodes a Flutter [Color] as a 32-bit ARGB int for native hosts.
int uiKitColorToArgb(Color color) {
  final a = (color.a * 255.0).round() & 0xff;
  final r = (color.r * 255.0).round() & 0xff;
  final g = (color.g * 255.0).round() & 0xff;
  final b = (color.b * 255.0).round() & 0xff;
  return (a << 24) | (r << 16) | (g << 8) | b;
}
