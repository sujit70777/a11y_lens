import '../models/a11y_semantics_node_info.dart';
import '../models/a11y_violation.dart';

/// A check that runs against a [SemanticsTreeWalker] snapshot rather than an
/// [ElementTreeWalker] one — the counterpart to [A11yRule] for issues that
/// can only be caught by reading the actual accessibility tree (missing
/// labels on widgets that set semantics via a custom `RenderObject`, focus
/// order, ...).
abstract class A11ySemanticsRule {
  const A11ySemanticsRule();

  /// Stable identifier used in [A11yViolation.ruleId] and reports.
  String get id;

  /// Short human-readable description of what this rule checks.
  String get description;

  /// Inspects [nodes] — a snapshot captured by [SemanticsTreeWalker] — and
  /// returns any violations found.
  List<A11yViolation> check(List<A11ySemanticsNodeInfo> nodes);
}
