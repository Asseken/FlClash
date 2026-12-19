import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:prism_ui/prism_ui.dart';

void main() {
  testWidgets('FloatingHeader skips its scrim over a transparent background', (
    tester,
  ) async {
    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: FloatingHeader(
          backgroundColor: Color(0x00000000),
          child: SizedBox(height: 64),
        ),
      ),
    );
    expect(find.byType(DecoratedBox), findsNothing);

    await tester.pumpWidget(
      const Directionality(
        textDirection: TextDirection.ltr,
        child: FloatingHeader(
          backgroundColor: Color(0xFFFFFFFF),
          child: SizedBox(height: 64),
        ),
      ),
    );
    expect(find.byType(DecoratedBox), findsOneWidget);
  });
}
