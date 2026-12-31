import 'package:PiliPlus/utils/utils.dart';

abstract final class ShareUtils {
  static Future<void> shareText(String text) async {
    Utils.copyText(text);
  }
}
