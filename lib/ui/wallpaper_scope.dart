import 'package:flutter/widgets.dart';
import 'package:prism_ui/prism_ui.dart';

class WallpaperScope extends InheritedWidget {
  const WallpaperScope({
    super.key,
    required this.enabled,
    required super.child,
  });

  final bool enabled;

  static bool of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WallpaperScope>()?.enabled ??
      false;

  @override
  bool updateShouldNotify(WallpaperScope oldWidget) =>
      enabled != oldWidget.enabled;
}

extension WallpaperScopeContextExt on BuildContext {
  bool get isOverWallpaper => WallpaperScope.of(this);
}

extension TransparentSurfacesExt on ColorScheme {
  ColorScheme get withTransparentSurfaces => copyWith(
    surface: surface.withValues(alpha: 0),
    surfaceBright: surfaceBright.withValues(alpha: 0),
    surfaceContainerLowest: surfaceContainerLowest.withValues(alpha: 0),
    surfaceContainerLow: surfaceContainerLow.withValues(alpha: 0),
    surfaceContainer: surfaceContainer.withValues(alpha: 0),
    surfaceContainerHigh: surfaceContainerHigh.withValues(alpha: 0),
    surfaceContainerHighest: surfaceContainerHighest.withValues(alpha: 0),
    shadow: Colors.transparent,
  );
}
