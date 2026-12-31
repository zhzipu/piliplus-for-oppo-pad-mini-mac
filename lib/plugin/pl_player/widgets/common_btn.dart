import 'package:material_ui/material_ui.dart';

class PlayerTouchTargets extends InheritedWidget {
  const PlayerTouchTargets({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  static bool of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<PlayerTouchTargets>()
          ?.enabled ??
      false;

  @override
  bool updateShouldNotify(PlayerTouchTargets oldWidget) =>
      enabled != oldWidget.enabled;
}

class ComBtn extends StatelessWidget {
  final Widget icon;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final VoidCallback? onSecondaryTap;
  final double width;
  final double height;
  final String? tooltip;

  const ComBtn({
    super.key,
    required this.icon,
    this.onTap,
    this.onLongPress,
    this.onSecondaryTap,
    this.width = 34,
    this.height = 34,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final touch = PlayerTouchTargets.of(context);
    final child = SizedBox(
      width: touch && width < 44 ? 44 : width,
      height: touch && height < 44 ? 44 : height,
      child: GestureDetector(
        onTap: onTap,
        onLongPress: onLongPress,
        onSecondaryTap: onSecondaryTap,
        behavior: HitTestBehavior.opaque,
        child: icon,
      ),
    );
    if (tooltip != null) {
      return Tooltip(message: tooltip, child: child);
    }
    return child;
  }
}
