import 'package:fl_clash/ui/background_image.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('background cover decoding buckets the display size', () {
    final size = BackgroundImage.decodeSize(
      source: const Size(4000, 3000),
      window: const Size(1000, 500),
    );

    expect(size.width, 1024);
    expect(size.height, 768);
  });

  test('background cover decoding caps the pixel budget', () {
    final size = BackgroundImage.decodeSize(
      source: const Size(10000, 100),
      window: const Size(1000, 1000),
      maxPixels: 100000,
    );

    expect(size.width * size.height, lessThanOrEqualTo(100000));
  });

  test('cover image compares by its path, window and budget', () {
    const a = CoverImage(path: 'a.png', window: Size(100, 100));
    const b = CoverImage(path: 'a.png', window: Size(100, 100));
    const c = CoverImage(path: 'b.png', window: Size(100, 100));

    expect(a, equals(b));
    expect(a.hashCode, equals(b.hashCode));
    expect(a, isNot(equals(c)));
  });

  test('cover image keys to itself', () async {
    const key = CoverImage(path: 'a.png', window: Size(100, 100));

    expect(await key.obtainKey(ImageConfiguration.empty), same(key));
  });

  testWidgets('the widget paints a clamped cover and survives a missing file', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: BackgroundImage(path: '/no/such/background.png', opacity: 0.5),
      ),
    );

    final opacity = tester.widget<Opacity>(find.byType(Opacity));
    expect(opacity.opacity, 0.5);
    expect(tester.takeException(), isNull);
  });
}
