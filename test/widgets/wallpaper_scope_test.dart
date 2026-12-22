import 'package:fl_clash/ui/wallpaper_scope.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

void main() {
  test('the scope notifies only when its flag flips', () {
    const a = WallpaperScope(enabled: true, child: SizedBox());
    const b = WallpaperScope(enabled: true, child: SizedBox());
    const c = WallpaperScope(enabled: false, child: SizedBox());

    expect(a.updateShouldNotify(b), isFalse);
    expect(a.updateShouldNotify(c), isTrue);
  });

  testWidgets('a descendant reads the flag, and elsewhere it is false', (
    tester,
  ) async {
    var inside = false;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: WallpaperScope(
          enabled: true,
          child: Builder(
            builder: (context) {
              inside = context.isOverWallpaper;
              return const SizedBox();
            },
          ),
        ),
      ),
    );
    expect(inside, isTrue);

    var outside = true;
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Builder(
          builder: (context) {
            outside = WallpaperScope.of(context);
            return const SizedBox();
          },
        ),
      ),
    );
    expect(outside, isFalse);
  });

  test('transparent surfaces drop every container alpha', () {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF6750A4));
    final transparent = scheme.withTransparentSurfaces;

    expect(transparent.surface.a, 0);
    expect(transparent.surfaceContainer.a, 0);
    expect(transparent.surfaceContainerHighest.a, 0);
    expect(transparent.shadow, const Color(0x00000000));
  });
}
