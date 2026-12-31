import 'package:PiliPlus/common/constants.dart';

List<int>? _version(String text) {
  final m = RegExp(r'^v?(\d+)\.(\d+)\.(\d+)(?:\+(\d+))?$').firstMatch(text);
  if (m == null) return null;
  final parts = <int>[];
  for (var i = 1; i <= 4; i++) {
    final n = int.tryParse(m[i] ?? '0');
    if (n == null) return null;
    parts.add(n);
  }
  return parts;
}

bool _newer(List<int> a, List<int> b) {
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return a[i] > b[i];
  }
  return false;
}

Map<String, String>? nextMacRelease(
  Object? response,
  String version,
  int build,
) {
  if (response is! List) throw const FormatException('Invalid releases');
  var best = _version('$version+$build')!;
  Map<String, String>? result;
  for (final item in response.whereType<Map>()) {
    if (item['draft'] == true || item['prerelease'] == true) continue;
    final tag = item['tag_name'].toString();
    final v = _version(tag);
    if (v == null || !_newer(v, best)) continue;
    final assets = item['assets'];
    if (assets is! List) continue;
    for (final file in assets.whereType<Map>()) {
      final url = file['browser_download_url'].toString();
      if (!url.startsWith(
            '${Constants.sourceCodeUrl}/releases/download/${Uri.encodeComponent(tag)}/',
          ) &&
          !url.startsWith(
            '${Constants.sourceCodeUrl}/releases/download/$tag/',
          )) {
        continue;
      }
      final name = url.split('/').last.toLowerCase();
      if (!name.endsWith('.dmg') ||
          name.contains('x86') ||
          name.contains('intel')) {
        continue;
      }
      best = v;
      result = {
        'tag_name': tag,
        'body': item['body']?.toString() ?? '',
        'url': url,
      };
      break;
    }
  }
  return result;
}
