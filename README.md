# a11y_lens

Live accessibility auditing for Flutter: inspects the running widget tree and
flags accessibility violations in real time, with an on-screen debug
overlay — runtime inspection rather than static lint rules.

## Status

Early development, phase 2 of the build: contrast and tap-target-size rules
on top of the Element-tree walker. No public overlay yet.

Currently available:

- `ElementTreeWalker` — walks the live `Element` tree below a `BuildContext`
  and captures each descendant's widget type, global render bounds, and any
  explicit `Semantics` it carries, as a flat list of `A11yElementInfo`.
- `A11yRule` — the interface accessibility checks implement against that
  snapshot, so custom/team rules plug in the same way built-in ones do.
- `ContrastRule` — flags `Text` widgets whose resolved color has
  insufficient WCAG AA/AAA contrast against the nearest solid ancestor
  background (`ColoredBox`, `Container`, `DecoratedBox`, `Material`,
  `Scaffold`). `ColorContrast` exposes the underlying luminance/contrast-ratio
  math standalone.
- `TapTargetSizeRule` — flags interactive widgets (`GestureDetector`,
  `IconButton`, `ElevatedButton`, ...) smaller than 48x48dp. Minimum size and
  the interactive widget set are both overridable, for teams enforcing their
  own design-system tokens.
- `A11yViolation` / `A11ySeverity` — the result types those checks produce.

## Getting started

```dart
import 'package:a11y_lens/a11y_lens.dart';

const walker = ElementTreeWalker();
final elements = walker.walk(context);

final violations = [
  ...const ContrastRule().check(elements),
  ...const TapTargetSizeRule().check(elements),
];
```

Run from a post-frame callback (`WidgetsBinding.instance.addPostFrameCallback`)
so layout has completed and bounds are valid.

See `example/` for a minimal usage demo.
