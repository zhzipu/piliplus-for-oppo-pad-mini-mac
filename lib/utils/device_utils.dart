import 'dart:io' show exit;

import 'package:flutter/widgets.dart' show WidgetsBinding, Size;
import 'package:nativeapi/nativeapi.dart' as nativeapi show Size;

abstract final class DeviceUtils {
  static const isChromeOS = false;

  static bool get isTablet {
    return size.shortestSide >= 600;
  }

  static Size get size {
    final view = WidgetsBinding.instance.platformDispatcher.views.first;
    return view.physicalSize / view.devicePixelRatio;
  }

  static String get platformName => 'desktop';

  static void exitApp() {
    {
      exit(0);
    }
  }

  // Linux 的 workArea 不含顶栏、窗口间隙与标题栏，固定 400×720 的最小
  // 尺寸会把窗口顶出屏幕（Wayland 平铺合成器尤其明显）。其余平台维持原行为。
  static nativeapi.Size get desktopMinSize =>
      const nativeapi.Size(width: 400, height: 720);
}
