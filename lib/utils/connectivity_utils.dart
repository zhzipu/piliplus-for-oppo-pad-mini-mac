

abstract final class ConnectivityUtils {
  static Future<bool> get isWiFi async {
    try {
      return false;
    } catch (_) {
      return true;
    }
  }
}
