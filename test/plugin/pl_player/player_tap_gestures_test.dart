import 'package:PiliPlus/common/widgets/gesture/player_gesture_recognizer.dart';
import 'package:PiliPlus/plugin/pl_player/models/double_tap_type.dart';
import 'package:PiliPlus/plugin/pl_player/view/player_tap_gestures.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const center = Offset(400, 200);
  const mouse = PointerDeviceKind.mouse;
  const timeout = Duration(milliseconds: 400);
  late List<Object> actions;

  Future<void> mount(
    WidgetTester tester, {
    bool touchMode = true,
    bool locked = false,
    bool live = false,
  }) async {
    actions = [];
    final taps = PlayerTapGestures(
      touchMode: touchMode,
      macTouchMode: touchMode,
      width: () => 800,
      onTouchTap: (_) => actions.add('controls'),
      onTouchDoubleTap: actions.add,
      onMouseTap: () => actions.add('play'),
      onMouseDoubleTap: () => actions.add('fullscreen'),
      onLongPress: (active) {
        if (active || actions.lastOrNull == 'speed') {
          actions.add(active ? 'speed' : 'restore');
        }
      },
      onTwoFingerDoubleTap: touchMode ? () => actions.add('danmaku') : null,
    );
    final scale = PlayerScaleGestureRecognizer()
      ..emulateTouch = touchMode
      ..onStart = ((_) => actions.add('drag'));
    addTearDown(taps.dispose);
    addTearDown(scale.dispose);
    await tester.pumpWidget(
      Listener(
        behavior: HitTestBehavior.opaque,
        onPointerCancel: (e) => taps.releasePointer(e.pointer),
        onPointerUp: (e) => taps.releasePointer(e.pointer),
        onPointerDown: (event) {
          taps.addPointer(event, live: live, locked: locked);
          if (!locked && event.buttons == kPrimaryButton)
            scale.addPointer(event);
        },
      ),
    );
  }

  Future<void> doubleTap(WidgetTester tester, Offset position) async {
    await tester.tapAt(position, kind: mouse);
    await tester.pump(const Duration(milliseconds: 80));
    await tester.tapAt(position, kind: mouse);
    await tester.pump(timeout);
  }

  testWidgets('touch mode accepts both emulated and native taps', (
    tester,
  ) async {
    await mount(tester);
    await tester.tapAt(center, kind: mouse);
    await tester.pump(timeout);
    await tester.tapAt(center);
    await tester.pump(timeout);
    expect(actions, ['controls', 'controls']);
  });

  testWidgets(
    'emulated double taps use the mobile zones without a single tap',
    (tester) async {
      await mount(tester);
      await doubleTap(tester, const Offset(100, 200));
      await doubleTap(tester, center);
      await doubleTap(tester, const Offset(700, 200));
      expect(actions, [
        DoubleTapType.left,
        DoubleTapType.center,
        DoubleTapType.right,
      ]);
    },
  );

  testWidgets(
    'desktop mouse still toggles playback and fullscreen on release',
    (tester) async {
      await mount(tester, touchMode: false);
      await tester.tapAt(center, kind: mouse);
      await tester.pump(timeout);
      await tester.tapAt(center, kind: mouse);
      await tester.pump(const Duration(milliseconds: 80));
      final second = await tester.startGesture(center, kind: mouse);
      expect(actions, ['play']);
      await second.up();
      await tester.pump(timeout);
      expect(actions, ['play', 'fullscreen']);
    },
  );

  testWidgets('locked player can reveal unlock without triggering playback', (
    tester,
  ) async {
    await mount(tester, locked: true);
    await tester.tapAt(center, kind: mouse);
    await tester.pump(timeout);
    expect(actions, ['controls']);
  });

  testWidgets('live player taps show controls without seeking', (tester) async {
    await mount(tester, live: true);
    await doubleTap(tester, const Offset(700, 200));
    expect(actions, ['controls', 'controls']);
  });

  testWidgets('finger jitter does not turn a hold into a mouse drag', (
    tester,
  ) async {
    await mount(tester);
    final gesture = await tester.startGesture(center, kind: mouse);
    await gesture.moveBy(const Offset(5, 4));
    await tester.pump(const Duration(milliseconds: 350));
    expect(actions, ['speed']);
    await gesture.cancel();
    await tester.pump(timeout);
    expect(actions, ['speed', 'restore']);
  });

  testWidgets(
    'a hold translated into a secondary button accelerates until release',
    (tester) async {
      await mount(tester);
      final gesture = await tester.startGesture(
        center,
        kind: mouse,
        buttons: kSecondaryMouseButton,
      );
      expect(actions, ['speed']);
      await gesture.up();
      await tester.pump(timeout);
      expect(actions, ['speed', 'restore']);
    },
  );

  testWidgets('live and locked players never accelerate', (tester) async {
    for (final live in [true, false]) {
      await mount(tester, live: live, locked: !live);
      final gesture = await tester.startGesture(center, kind: mouse);
      await tester.pump(timeout);
      await gesture.up();
      await tester.pump(timeout);
      expect(actions, isNot(contains('speed')));
    }
  });

  testWidgets('long press restores playback speed and drag suppresses taps', (
    tester,
  ) async {
    await mount(tester);
    final gesture = await tester.startGesture(center, kind: mouse);
    await tester.pump(const Duration(milliseconds: 600));
    expect(actions, ['speed']);
    await gesture.up();
    await tester.pump(timeout);
    await tester.dragFrom(center, const Offset(150, 0), kind: mouse);
    await tester.pump(timeout);
    expect(actions, ['speed', 'restore', 'drag']);
  });
}
