// dart format width=200

import 'package:PiliPlus/common/widgets/player_bar.dart';
import 'package:PiliPlus/plugin/pl_player/models/bottom_control_type.dart';
import 'package:PiliPlus/plugin/pl_player/widgets/common_btn.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('player buttons resize when switching touch mode', (tester) async {
    var taps = 0;
    final button = ComBtn(
      height: 30,
      icon: const SizedBox.shrink(),
      onTap: () => taps++,
    );
    Future<void> pump(bool enabled) => tester.pumpWidget(
      Center(
        child: PlayerTouchTargets(enabled: enabled, child: button),
      ),
    );

    final target = find.byType(ComBtn);
    await pump(false);
    expect(tester.getSize(target), const Size(34, 30));
    await pump(true);
    expect(tester.getSize(target), const Size.square(44));
    await tester.tapAt(tester.getCenter(target) + const Offset(20, 20));
    expect(taps, 1);
    await pump(false);
    expect(tester.getSize(target), const Size(34, 30));
  });

  testWidgets('player bar', (tester) async {
    const fitWidth = 50.0;
    final fitKey = GlobalKey();

    final subtitleKey = GlobalKey();

    const extraWidth = 70.0;
    const extraHeight = 50.0;
    final extraKey = GlobalKey();

    const screenVWidth = 300.0;
    const screenHWidth = 600.0;

    Future<void> pumpWidget({
      required double width,
      required bool isFullScreen,
    }) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: Center(
              child: SizedBox(
                width: width,
                child: PlayerBar(
                  left: PlayerBarRow(isFullScreen: isFullScreen, children: const []),
                  right: PlayerBarRow(
                    isFullScreen: isFullScreen,
                    children: [
                      LayoutId(
                        id: BottomControlType.fit,
                        child: SizedBox(key: fitKey, width: fitWidth, height: kPlayerItemSize),
                      ),
                      LayoutId(
                        id: BottomControlType.subtitle,
                        child: SizedBox.square(key: subtitleKey, dimension: kPlayerItemSize),
                      ),
                      SizedBox(key: extraKey, width: extraWidth, height: extraHeight),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    }

    final fit = find.byKey(fitKey);
    final subtitle = find.byKey(subtitleKey);
    final extra = find.byKey(extraKey);

    await pumpWidget(width: screenVWidth, isFullScreen: false);
    expect(tester.getSize(fit), Size.zero);
    expect(tester.getSize(subtitle), const Size(kPlayerItemMediumSize, kPlayerItemSize));
    expect(tester.getSize(extra), const Size(extraWidth, extraHeight));

    await pumpWidget(width: screenVWidth, isFullScreen: true);
    expect(tester.getSize(fit), const Size(fitWidth, kPlayerItemSize));
    expect(tester.getSize(subtitle), const Size(kPlayerItemMediumSize, kPlayerItemSize));
    expect(tester.getSize(extra), const Size(extraWidth, extraHeight));

    await pumpWidget(width: screenHWidth, isFullScreen: false);
    expect(tester.getSize(fit), const Size(fitWidth, kPlayerItemSize));
    expect(tester.getSize(subtitle), const Size.square(kPlayerItemSize));
    expect(tester.getSize(extra), const Size(extraWidth, extraHeight));

    await pumpWidget(width: screenHWidth, isFullScreen: true);
    expect(tester.getSize(fit), const Size(fitWidth, kPlayerItemSize));
    expect(tester.getSize(subtitle), const Size.square(kPlayerItemSize));
    expect(tester.getSize(extra), const Size(extraWidth, extraHeight));
  });
}
