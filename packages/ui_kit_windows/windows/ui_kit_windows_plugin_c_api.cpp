#include "include/ui_kit_windows/ui_kit_windows_plugin_c_api.h"

#include <flutter/plugin_registrar_windows.h>

#include "ui_kit_windows_plugin.h"

void UiKitWindowsPluginCApiRegisterWithRegistrar(
    FlutterDesktopPluginRegistrarRef registrar) {
  ui_kit_windows::UiKitWindowsPlugin::RegisterWithRegistrar(
      flutter::PluginRegistrarManager::GetInstance()
          ->GetRegistrar<flutter::PluginRegistrarWindows>(registrar));
}
