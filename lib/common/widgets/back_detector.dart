import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

class BackDetector extends StatefulWidget {
  const BackDetector({
    super.key,
    required this.onBack,
    this.canSwipeBack,
    required this.child,
  });

  final Widget child;
  final VoidCallback onBack;
  final bool Function()? canSwipeBack;

  @override
  State<BackDetector> createState() => _BackDetectorState();
}

class _BackDetectorState extends State<BackDetector> {
  final _progress = ValueNotifier<({bool left, double y, double fraction})?>(
    null,
  );
  late final _gesture = _EdgeSwipe(
    onBack: () {
      if (widget.canSwipeBack?.call() == true) widget.onBack();
    },
    onProgress: (value) => _progress.value = value,
  );

  @override
  void dispose() {
    _gesture.dispose();
    _progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final child = Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (event) {
        if (event.buttons == kBackMouseButton) widget.onBack();
      },
      child: widget.child,
    );
    if (widget.canSwipeBack == null) return child;
    return Stack(
      fit: StackFit.expand,
      children: [
        child,
        // Register before the page's drag gestures without blocking edge taps.
        Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (event) {
            if (event.buttons != kPrimaryButton) return;
            final width = context.size!.width;
            final x = event.localPosition.dx;
            if (x > 24 && x < width - 24) return;
            if (widget.canSwipeBack!()) {
              _gesture.start(event, left: x < width / 2);
            }
          },
        ),
        ValueListenableBuilder(
          valueListenable: _progress,
          builder: (context, value, _) {
            if (value == null) return const SizedBox.shrink();
            final distance = 32 * value.fraction - 20;
            return Positioned(
              left: value.left ? distance : null,
              right: value.left ? null : distance,
              top: value.y - 22,
              child: IgnorePointer(
                child: CircleAvatar(
                  radius: 22,
                  backgroundColor: value.fraction >= 1
                      ? Theme.of(context).colorScheme.primary
                      : Colors.black54,
                  child: Icon(
                    value.left ? Icons.chevron_right : Icons.chevron_left,
                    color: Colors.white,
                  ),
                ),
              ),
            );
          },
        ),
      ],
    );
  }
}

class _EdgeSwipe extends OneSequenceGestureRecognizer {
  _EdgeSwipe({required this.onBack, required this.onProgress});

  final VoidCallback onBack;
  final ValueChanged<({bool left, double y, double fraction})?> onProgress;
  PointerDownEvent? _start;
  bool _left = false;
  bool _dragging = false;
  bool _won = false;
  static const _distance = 64.0;

  void start(PointerDownEvent event, {required bool left}) {
    if (_start != null) return;
    _start = event;
    _left = left;
    addPointer(event);
  }

  @override
  void handleEvent(PointerEvent event) {
    final start = _start;
    if (start == null || event.pointer != start.pointer) return;
    final delta = event.position - start.position;
    final inward = _left ? delta.dx : -delta.dx;
    if (event is PointerMoveEvent) {
      if (!_dragging) {
        if (delta.distanceSquared < 4) return;
        if (inward <= delta.dy.abs() * 1.5) {
          _finish();
          return;
        }
        _dragging = true;
        resolve(GestureDisposition.accepted);
      }
      if (_won) {
        onProgress((
          left: _left,
          y: start.localPosition.dy,
          fraction: (inward / _distance).clamp(0.0, 1.0),
        ));
      }
    } else if (event is PointerUpEvent || event is PointerCancelEvent) {
      final pop =
          event is PointerUpEvent &&
          _won &&
          _dragging &&
          inward >= _distance &&
          inward > delta.dy.abs();
      _finish();
      if (pop) onBack();
    }
  }

  void _finish() {
    final start = _start;
    if (start == null) return;
    _start = null;
    _dragging = _won = false;
    onProgress(null);
    stopTrackingPointer(start.pointer);
    resolve(GestureDisposition.rejected);
  }

  @override
  void acceptGesture(int pointer) {
    if (pointer == _start?.pointer) _won = true;
  }

  @override
  void rejectGesture(int pointer) {
    if (pointer == _start?.pointer) _finish();
  }

  @override
  void didStopTrackingLastPointer(int pointer) {}

  @override
  String get debugDescription => 'edge swipe back';
}
