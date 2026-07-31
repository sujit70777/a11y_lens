// For more information about Flutter integration tests, please see
// https://flutter.dev/to/integration-testing

import 'package:a11y_lens/a11y_lens.dart';
import 'package:a11y_lens_example/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets(
    'walks the example app tree and finds its deliberate violations',
    (tester) async {
      await tester.pumpWidget(const MyApp());

      const walker = ElementTreeWalker();
      final context = tester.element(find.byType(MyApp));
      final elements = walker.walk(context);
      expect(elements, isNotEmpty);

      final violations = [
        ...const ContrastRule().check(elements),
        ...const TapTargetSizeRule().check(elements),
      ];
      expect(
        violations.map((v) => v.ruleId),
        containsAll(<String>['contrast', 'tap-target-size']),
      );
    },
  );
}
