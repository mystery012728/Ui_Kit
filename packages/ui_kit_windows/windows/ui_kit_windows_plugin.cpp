#include "ui_kit_windows_plugin.h"

#include <flutter/method_channel.h>
#include <flutter/plugin_registrar_windows.h>
#include <flutter/standard_method_codec.h>

#include <memory>
#include <string>

namespace ui_kit_windows {

namespace {

constexpr auto kChannel = "com.uikit.native";

}  // namespace

// static
void UiKitWindowsPlugin::RegisterWithRegistrar(
    flutter::PluginRegistrarWindows *registrar) {
  auto channel =
      std::make_unique<flutter::MethodChannel<flutter::EncodableValue>>(
          registrar->messenger(), kChannel,
          &flutter::StandardMethodCodec::GetInstance());

  auto plugin = std::make_unique<UiKitWindowsPlugin>();

  channel->SetMethodCallHandler(
      [plugin_pointer = plugin.get()](const auto &call, auto result) {
        plugin_pointer->HandleMethodCall(call, std::move(result));
      });

  registrar->AddPlugin(std::move(plugin));
}

UiKitWindowsPlugin::UiKitWindowsPlugin() {}

UiKitWindowsPlugin::~UiKitWindowsPlugin() {}

void UiKitWindowsPlugin::HandleMethodCall(
    const flutter::MethodCall<flutter::EncodableValue> &method_call,
    std::unique_ptr<flutter::MethodResult<flutter::EncodableValue>> result) {
  if (method_call.method_name().compare("isAvailable") == 0) {
    // Windows native presentation host is not fully implemented yet.
    result->Success(flutter::EncodableValue(false));
  } else if (method_call.method_name().compare("getCapabilities") == 0) {
    flutter::EncodableMap features = {
        {flutter::EncodableValue("alert"), flutter::EncodableValue(false)},
        {flutter::EncodableValue("actionSheet"), flutter::EncodableValue(false)},
        {flutter::EncodableValue("share"), flutter::EncodableValue(false)},
        {flutter::EncodableValue("liquidGlass"), flutter::EncodableValue(false)},
    };
    flutter::EncodableMap caps = {
        {flutter::EncodableValue("platform"), flutter::EncodableValue("windows")},
        {flutter::EncodableValue("osVersion"), flutter::EncodableValue("unknown")},
        {flutter::EncodableValue("apiVersion"), flutter::EncodableValue(1)},
        {flutter::EncodableValue("features"), flutter::EncodableValue(features)},
        {flutter::EncodableValue("nativeComponents"),
         flutter::EncodableValue(flutter::EncodableList{})},
    };
    result->Success(flutter::EncodableValue(caps));
  } else if (method_call.method_name().compare("getPlatformVersion") == 0) {
    result->Success(flutter::EncodableValue("Windows"));
  } else {
    result->NotImplemented();
  }
}

}  // namespace ui_kit_windows
