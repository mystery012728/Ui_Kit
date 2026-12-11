
import 'ui_kit_windows_platform_interface.dart';

class UiKitWindows {
  Future<String?> getPlatformVersion() {
    return UiKitWindowsPlatform.instance.getPlatformVersion();
  }
}
