## 0.0.1

* Phase 1: internal `ElementTreeWalker` for capturing live widget tree
  snapshots (widget type, global bounds, explicit `Semantics`), plus the
  `A11yRule` / `A11yViolation` / `A11ySeverity` data model checks will build
  on.
* Phase 2: `ContrastRule` (WCAG AA/AAA text contrast, with an ancestor
  background lookup) and `TapTargetSizeRule` (48x48dp minimum, configurable
  size and widget set), backed by the pure-math `ColorContrast` utility. No
  public overlay yet.
* Phase 3: `A11yLensOverlay`, the debug overlay — wraps the app, re-walks
  after every frame, and draws a tap-to-inspect outline over each violation.
  No-op in release builds. `A11yViolation` gained value equality so the
  overlay's selection survives re-walks producing fresh instances of the
  same issue.
* Phase 4: `SemanticsTreeWalker`, reading the real `SemanticsNode` tree
  rather than the `Element` tree, plus `SemanticLabelRule` and
  `FocusOrderRule` built on it — catching widgets that set semantics via a
  custom `RenderObject` (not just an explicit `Semantics` widget), same as a
  screen reader would encounter them. Both are on by default in
  `A11yLensOverlay`, which now manages the `SemanticsHandle` they need.
