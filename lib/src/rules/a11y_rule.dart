import '../models/a11y_element_info.dart';
import '../models/a11y_violation.dart';

/// A single accessibility check that can be run against a captured widget
/// tree snapshot.
///
/// Built-in checks (contrast, tap target size, semantic labels, ...)
/// implement this, and teams can register their own by implementing it too
/// — this is the extension point referenced in the design-system-awareness
/// goal (custom tap-size / contrast minimums).
abstract class A11yRule {
  const A11yRule();

  /// Stable identifier used in [A11yViolation.ruleId] and reports.
  String get id;

  /// Short human-readable description of what this rule checks.
  String get description;

  /// Inspects [elements] — a snapshot of the tree captured by the
  /// [ElementTreeWalker] — and returns any violations found.
  List<A11yViolation> check(List<A11yElementInfo> elements);
}
