import 'package:PiliPlus/utils/mac_release.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const repo = 'https://github.com/zhzipu/piliplus-for-oppo-pad-mini-mac';
  Map<String, Object> release(
    String tag, {
    String asset = 'Mac-arm64.dmg',
    String origin = repo,
  }) => {
    'tag_name': tag,
    'assets': [
      {'browser_download_url': '$origin/releases/download/$tag/$asset'},
    ],
  };
  test('Chooses the newest stable Mac build from this repository', () {
    final result = nextMacRelease(
      [
        release('v2.2.4'),
        release('v2.10.0'),
        release('v2.3.0'),
        {...release('v3.0.0'), 'prerelease': true},
        {...release('v4.0.0'), 'draft': true},
        release('v5.0.0', asset: 'intel.dmg'),
        release('v6.0.0', asset: 'app.apk'),
        release('v7.0.0', origin: 'https://github.com/example/other'),
      ],
      '2.2.3',
      5766,
    );
    expect(result?['tag_name'], 'v2.10.0');
  });
  test('Compares build numbers and skips invalid or older releases', () {
    expect(nextMacRelease([release('v2.2.3+5767')], '2.2.3', 5766), isNotNull);
    expect(
      nextMacRelease(
        [release('v2.2.3+5766'), release('2.2.2'), release('nightly')],
        '2.2.3',
        5766,
      ),
      isNull,
    );
    expect(nextMacRelease([], '2.2.3', 5766), isNull);
  });
}
