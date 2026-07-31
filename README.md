# flutter_a11y_lens

Live accessibility auditing for Flutter: inspects the running widget tree and
flags accessibility violations in real time, with an on-screen debug
overlay — runtime inspection rather than static lint rules.

## Status

Early development, phase 5 of the build: CI/report mode.

Currently available:

- `A11yLensOverlay` — wrap your app in it and it walks the tree after every
  frame, runs the registered rules, and draws a colored outline over every
  violation (red/amber/blue by severity). Tap an outline for a popover with
  the rule, message, and suggested fix. A no-op in release builds.
- `ElementTreeWalker` — walks the live `Element` tree below a `BuildContext`
  and captures each descendant's widget type, global render bounds, and any
  explicit `Semantics` it carries, as a flat list of `A11yElementInfo`.
  `A11yRule` is the interface checks against it implement.
- `ContrastRule` — flags `Text` widgets whose resolved color has
  insufficient WCAG AA/AAA contrast against the nearest solid ancestor
  background (`ColoredBox`, `Container`, `DecoratedBox`, `Material`,
  `Scaffold`). `ColorContrast` exposes the underlying luminance/contrast-ratio
  math standalone.
- `TapTargetSizeRule` — flags interactive widgets (`GestureDetector`,
  `IconButton`, `ElevatedButton`, ...) smaller than 48x48dp. Minimum size and
  the interactive widget set are both overridable, for teams enforcing their
  own design-system tokens.
- `SemanticsTreeWalker` — walks the live `SemanticsNode` tree (the merged
  tree the engine hands to screen readers/switch access) into a flat list of
  `A11ySemanticsNodeInfo`. `A11ySemanticsRule` is the interface checks
  against it implement. Unlike the `Element`-tree walker, this catches
  widgets that set semantics via a custom `RenderObject` (`IconButton`,
  `InkWell`, ...) rather than an explicit `Semantics` widget — because it's
  reading the actual tree assistive technology receives. Needs an active
  `SemanticsHandle` to return anything; `A11yLensOverlay` manages one
  automatically.
- `SemanticLabelRule` — flags interactive nodes with no label, value, or
  tooltip for a screen reader to announce.
- `FocusOrderRule` — flags sibling groups of interactive nodes whose
  traversal order doesn't match their visual top-to-bottom, left-to-right
  layout (a heuristic, not WCAG-exact — see its doc comment for the caveats).
- `A11yViolation` / `A11ySeverity` — the result types those checks produce
  (`A11yViolation` has value equality, so the same underlying issue compares
  equal across successive walks).
- `A11yReport` — a point-in-time snapshot of every violation below a
  `BuildContext`, exportable as JSON (`toJsonString()`) or Markdown
  (`toMarkdown()`), with `newViolationsComparedTo(baseline)` to diff against
  a checked-in baseline report.
- `package:flutter_a11y_lens/testing.dart` — a `flutter test` harness:
  `expectNoA11yViolations(tester)` fails the test if any violation is found,
  headless, no device or screen reader needed. Pass `baseline:` to only fail
  on violations not already in a checked-in report — fail the PR build on
  *new* issues instead of every known one.

## Getting started

```dart
import 'package:flutter_a11y_lens/a11y_lens.dart';

void main() {
  runApp(A11yLensOverlay(child: const MyApp()));
}
```

That's the whole setup for live, in-app auditing — no other wiring needed.

For CI, add a widget test using the harness:

```dart
import 'package:flutter_a11y_lens/testing.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('home screen has no accessibility violations', (tester) async {
    await tester.pumpWidget(const MyApp());
    await expectNoA11yViolations(tester);
  });
}
```

To run checks programmatically instead — e.g. to write a report to disk —
use the walkers and rules directly, or `A11yReport.generate`:

```dart
final report = A11yReport.generate(context); // walks + runs the default rules
print(report.toMarkdown());
File('a11y-report.json').writeAsStringSync(report.toJsonString());
```

See `example/` for a runnable demo with deliberate violations, including
`example/test/a11y_test.dart` showing the harness catching them.
