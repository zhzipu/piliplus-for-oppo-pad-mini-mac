import 'package:flutter/gestures.dart'
    show
        ScaleGestureRecognizer,
        RecognizerCallback,
        GestureRecognizer,
        PointerEvent,
        PointerDownEvent,
        PointerMoveEvent,
        PointerDeviceKind,
        kTouchSlop;

mixin PlayerGestureMixin on GestureRecognizer {
  bool isPosAllowed = true;

  @override
  T? invokeCallback<T>(
    String name,
    RecognizerCallback<T> callback, {
    String Function()? debugReport,
  }) {
    if (!isPosAllowed) return null;
    return super.invokeCallback(name, callback, debugReport: debugReport);
  }
}

class PlayerScaleGestureRecognizer extends ScaleGestureRecognizer
    with PlayerGestureMixin {
  PlayerScaleGestureRecognizer({
    super.debugOwner,
    super.supportedDevices,
    super.allowedButtonsFilter,
    super.dragStartBehavior,
    super.trackpadScrollCausesScale,
    super.trackpadScrollToScaleFactor,
  });

  // The mouse pan threshold is just two pixels. A touch driver can report
  // more drift than that while the finger is resting on the display.
  bool emulateTouch = false;
  PointerDownEvent? _mouseDown;

  @override
  void handleEvent(PointerEvent event) {
    if (event is PointerDownEvent) {
      _mouseDown = emulateTouch && event.kind == PointerDeviceKind.mouse
          ? event
          : null;
    } else if (_mouseDown case final down? when event.pointer == down.pointer) {
      if (event is PointerMoveEvent &&
          (event.position - down.position).distanceSquared <
              kTouchSlop * kTouchSlop) {
        return;
      }
      _mouseDown = null;
    }
    super.handleEvent(event);
  }
}
