#ifndef FLUTTER_PLUGIN_UI_KIT_WINDOWS_PLUGIN_H_
#define FLUTTER_PLUGIN_UI_KIT_WINDOWS_PLUGIN_H_

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>

#include <memory>

namespace ui_kit_windows {

class UiKitWindowsPlugin : public flutter::Plugin {
 public:
  static void RegisterWithRegistrar(flutter::PluginRegistrarWindows *registrar);

  UiKitWindowsPlugin();

  virtual ~UiKitWindowsPlugin();

  // Disallow copy and assign.
  UiKitWindowsPlugin(const UiKitWindowsPlugin&) = delete;
  UiKitWindowsPlugin& operator=(const UiKitWindowsPlugin&) = delete;

  // Called when a method is called on this plugin's channel from Dart.
  void HandleMethodCall(
      const flutter::MethodCall<flutter::EncodableValue> &method_call,
      std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result);
};

}  // namespace ui_kit_windows

#endif  // FLUTTER_PLUGIN_UI_KIT_WINDOWS_PLUGIN_H_
