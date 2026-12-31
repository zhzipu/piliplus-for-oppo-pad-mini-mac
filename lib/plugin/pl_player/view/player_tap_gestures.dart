import 'package:PiliPlus/common/widgets/gesture/immediate_tap_gesture_recognizer.dart';
import 'package:PiliPlus/common/widgets/gesture/two_finger_double_tap_gesture_recognizer.dart';
import 'package:PiliPlus/plugin/pl_player/models/double_tap_type.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';

/// Some macOS touch drivers report a finger as the primary mouse button.
class PlayerTapGestures {
  PlayerTapGestures({
    required this.touchMode,
    required ValueGetter<double> width,
    required GestureTapUpCallback onTouchTap,
    required ValueChanged<DoubleTapType> onTouchDoubleTap,
    required VoidCallback onMouseTap,
    required VoidCallback onMouseDoubleTap,
    required this.onLongPress,
    this.macTouchMode = false,
    GestureTapDownCallback? onDanmakuDown,
    GestureTapCancelCallback? onDanmakuCancel,
    VoidCallback? onTwoFingerDoubleTap,
  }) {
    bool isMouse(PointerDeviceKind? kind) =>
        !touchMode && kind == PointerDeviceKind.mouse;

    _tap = ImmediateTapGestureRecognizer(
      onTapDown: onDanmakuDown,
      onTapCancel: onDanmakuCancel,
      onTapUp: (details) {
        if (isMouse(details.kind)) {
          onMouseTap();
        } else {
          onTouchTap(details);
        }
      },
    );

    void handleDoubleTap(TapDownDetails details) {
      if (isMouse(details.kind)) {
        onMouseDoubleTap();
        return;
      }
      final x = details.localPosition.dx;
      final quarter = width() / 4;
      onTouchDoubleTap(
        x < quarter
            ? .left
            : x < 3 * quarter
            ? .center
            : .right,
      );
    }

    // Native desktop fullscreen must wait for the mouse button to be released.
    _doubleTap = DoubleTapGestureRecognizer()
      ..onDoubleTapDown = touchMode ? handleDoubleTap : null
      ..onDoubleTapUp = touchMode ? null : handleDoubleTap;
    _longPress =
        LongPressGestureRecognizer(
            duration: macTouchMode || onDanmakuDown != null
                ? const Duration(milliseconds: 300)
                : null,
          )
          ..onLongPressStart = ((_) => _startHold(_longPress.primaryPointer))
          ..onLongPressEnd = ((_) => _endHold());
    if (onTwoFingerDoubleTap != null) {
      _twoFinger = TwoFingerDoubleTapGestureRecognizer(
        onTwoFingerDoubleTap: onTwoFingerDoubleTap,
      );
    }
  }

  final bool touchMode;
  final bool macTouchMode;
  final ValueChanged<bool> onLongPress;
  int? _heldPointer;

  void _startHold(int? pointer) {
    if (pointer == null || _heldPointer != null) return;
    _heldPointer = pointer;
    onLongPress(true);
  }

  void _endHold() {
    if (_heldPointer == null) return;
    _heldPointer = null;
    onLongPress(false);
  }

  void releasePointer(int pointer) {
    if (pointer == _heldPointer) _endHold();
  }

  late final ImmediateTapGestureRecognizer _tap;
  late final DoubleTapGestureRecognizer _doubleTap;
  late final LongPressGestureRecognizer _longPress;
  TwoFingerDoubleTapGestureRecognizer? _twoFinger;

  void addPointer(
    PointerDownEvent event, {
    required bool live,
    required bool locked,
  }) {
    // Some touch drivers translate a sustained press into a right-button
    // down/up sequence after their own long-press timeout.
    if (macTouchMode && event.buttons == kSecondaryMouseButton) {
      if (!live && !locked) _startHold(event.pointer);
      return;
    }
    // A locked touch player still needs a tap to reveal the unlock button.
    if (touchMode || (!locked && !live)) _tap.addPointer(event);
    if (locked) return;
    if (!touchMode || !live) _doubleTap.addPointer(event);
    if (!live) _longPress.addPointer(event);
    _twoFinger?.addPointer(event);
  }

  void dispose() {
    _endHold();
    _tap.dispose();
    _doubleTap.dispose();
    _longPress.dispose();
    _twoFinger?.dispose();
  }
}
