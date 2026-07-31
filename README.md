# a11y_lens

Live accessibility auditing for Flutter: inspects the running widget tree and
flags accessibility violations in real time, with an on-screen debug
overlay — runtime inspection rather than static lint rules.

## Status

Early development, phase 1 of the build: the internal Element-tree walker.
No public overlay or rules yet.

Currently available:

- `ElementTreeWalker` — walks the live `Element` tree below a `BuildContext`
  and captures each descendant's widget type, global render bounds, and any
  explicit `Semantics` it carries, as a flat list of `A11yElementInfo`.
- `A11yRule` — the interface accessibility checks (contrast, tap target
  size, semantic labels, ...) will implement against that snapshot.
- `A11yViolation` / `A11ySeverity` — the result types those checks will
  produce.

## Getting started

```dart
import 'package:a11y_lens/a11y_lens.dart';

const walker = ElementTreeWalker();
final elements = walker.walk(context);
```

Run from a post-frame callback (`WidgetsBinding.instance.addPostFrameCallback`)
so layout has completed and `RenderBox` bounds are valid.

See `example/` for a minimal usage demo.
