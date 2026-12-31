import 'package:PiliPlus/common/widgets/back_detector.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  var pops = 0;
  var taps = 0;
  var pans = 0;
  var enabled = true;
  const left = Offset(8, 200);
  const right = Offset(790, 200);
  const inward = Offset(96, 0);
  Future<void> mount(WidgetTester tester) async {
    pops = taps = pans = 0;
    enabled = true;
    await tester.pumpWidget(
      MaterialApp(
        home: BackDetector(
          canSwipeBack: () => enabled,
          onBack: () => pops++,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => taps++,
            onHorizontalDragStart: (_) => pans++,
          ),
        ),
      ),
    );
  }

  testWidgets('either edge wins over a page drag and commits on release', (
    tester,
  ) async {
    await mount(tester);
    final gesture = await tester.startGesture(
      left,
      kind: PointerDeviceKind.mouse,
    );
    await gesture.moveBy(inward);
    await tester.pump();
    expect(find.byType(CircleAvatar), findsOneWidget);
    expect(pops, 0);
    await gesture.up();
    await tester.pump();
    expect(find.byType(CircleAvatar), findsNothing);
    await tester.dragFrom(right, -inward);
    expect(pops, 2);
    expect(pans, 0);
  });

  testWidgets(
    'edge taps, central swipes, and disabled mode keep normal actions',
    (tester) async {
      await mount(tester);
      await tester.tapAt(left);
      await tester.dragFrom(const Offset(230, 200), inward);
      enabled = false;
      await tester.dragFrom(left, inward);
      expect(pops, 0);
      expect(taps, 1);
      expect(pans, 2);
    },
  );

  testWidgets('short, vertical, reversed and cancelled swipes do not pop', (
    tester,
  ) async {
    await mount(tester);
    await tester.dragFrom(left, const Offset(45, 0));
    await tester.dragFrom(right, const Offset(-10, 190));
    final reversed = await tester.startGesture(left);
    await reversed.moveBy(inward);
    await reversed.moveBy(-inward);
    await reversed.up();
    final cancelled = await tester.startGesture(right);
    await cancelled.moveBy(-inward);
    await cancelled.cancel();
    await tester.pump();
    expect(pops, 0);
    expect(find.byType(CircleAvatar), findsNothing);
  });
}
