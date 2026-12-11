
import 'ui_kit_linux_platform_interface.dart';

class UiKitLinux {
  Future<String?> getPlatformVersion() {
    return UiKitLinuxPlatform.instance.getPlatformVersion();
  }
}
