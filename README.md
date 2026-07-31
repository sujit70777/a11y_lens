# a11y_lens

Live accessibility auditing for Flutter: inspects the running widget tree and
flags accessibility violations in real time, with an on-screen debug
overlay — runtime inspection rather than static lint rules.

## Status

Early development, phase 3 of the build: the debug overlay. Still no
CI/report mode or semantic-label/focus-order rules.

Currently available:

- `A11yLensOverlay` — wrap your app in it and it walks the tree after every
  frame, runs the registered rules, and draws a colored outline over every
  violation (red/amber/blue by severity). Tap an outline for a popover with
  the rule, message, and suggested fix. A no-op in release builds.
- `ElementTreeWalker` — walks the live `Element` tree below a `BuildContext`
  and captures each descendant's widget type, global render bounds, and any
  explicit `Semantics` it carries, as a flat list of `A11yElementInfo`.
- `A11yRule` — the interface accessibility checks implement against that
  snapshot, so custom/team rules plug into `A11yLensOverlay.rules` the same
  way built-in ones do.
- `ContrastRule` — flags `Text` widgets whose resolved color has
  insufficient WCAG AA/AAA contrast against the nearest solid ancestor
  background (`ColoredBox`, `Container`, `DecoratedBox`, `Material`,
  `Scaffold`). `ColorContrast` exposes the underlying luminance/contrast-ratio
  math standalone.
- `TapTargetSizeRule` — flags interactive widgets (`GestureDetector`,
  `IconButton`, `ElevatedButton`, ...) smaller than 48x48dp. Minimum size and
  the interactive widget set are both overridable, for teams enforcing their
  own design-system tokens.
- `A11yViolation` / `A11ySeverity` — the result types those checks produce
  (`A11yViolation` has value equality, so the same underlying issue compares
  equal across successive walks).

## Getting started

```dart
import 'package:a11y_lens/a11y_lens.dart';

void main() {
  runApp(A11yLensOverlay(child: const MyApp()));
}
```

That's the whole setup — no other wiring needed. To run checks programmatically
instead (e.g. for a future CI mode), use the walker and rules directly:

```dart
const walker = ElementTreeWalker();
final elements = walker.walk(context);

final violations = [
  ...const ContrastRule().check(elements),
  ...const TapTargetSizeRule().check(elements),
];
```

See `example/` for a runnable demo with deliberate violations.
