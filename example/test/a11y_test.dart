import 'package:flutter_a11y_lens/testing.dart';
import 'package:a11y_lens_example/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // This app deliberately contains violations (see main.dart) to
  // demonstrate the overlay and the rules — so this test demonstrates the
  // CI harness *catching* them, rather than a clean pass. A real app's
  // equivalent test would just be:
  //
  //   testWidgets('home screen has no accessibility violations', (tester) async {
  //     await tester.pumpWidget(const MyApp());
  //     await expectNoA11yViolations(tester);
  //   });
  testWidgets(
    "flags this app's deliberate violations, headless, no device needed",
    (tester) async {
      await tester.pumpWidget(const MyApp());

      await expectLater(
        () => expectNoA11yViolations(tester),
        throwsA(
          isA<TestFailure>().having(
            (e) => e.message,
            'message',
            allOf(contains('contrast'), contains('tap-target-size')),
          ),
        ),
      );
    },
  );
}
