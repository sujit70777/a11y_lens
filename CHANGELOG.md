## 0.0.1

* Phase 1: internal `ElementTreeWalker` for capturing live widget tree
  snapshots (widget type, global bounds, explicit `Semantics`), plus the
  `A11yRule` / `A11yViolation` / `A11ySeverity` data model checks will build
  on.
* Phase 2: `ContrastRule` (WCAG AA/AAA text contrast, with an ancestor
  background lookup) and `TapTargetSizeRule` (48x48dp minimum, configurable
  size and widget set), backed by the pure-math `ColorContrast` utility. No
  public overlay yet.
