import '../models/a11y_semantics_node_info.dart';
import '../models/a11y_severity.dart';
import '../models/a11y_violation.dart';
import 'a11y_semantics_rule.dart';

/// Flags sibling groups of interactive semantics nodes whose traversal
/// order — the order a screen reader or switch-access user would move
/// through them — doesn't match their visual reading order (top-to-bottom,
/// then left-to-right).
///
/// `SemanticsNode` children are already given to us in effective traversal
/// order (build order, unless the app set an explicit sort key), so this
/// compares that order directly against a geometry-sorted copy rather than
/// trying to re-derive traversal order itself.
///
/// This is a heuristic, not a WCAG-exact check: "same row" is decided by
/// whether two nodes' vertical centers are close relative to their height,
/// which can misjudge unusually-shaped or overlapping layouts. It also only
/// compares direct siblings — a large layout intentionally split into
/// multiple traversal groups (e.g. via `Semantics(sortKey: ...)`) is
/// evaluated group by group, which is usually what you want, but can miss
/// a genuine cross-group ordering problem.
class FocusOrderRule extends A11ySemanticsRule {
  const FocusOrderRule();

  @override
  String get id => 'focus-order';

  @override
  String get description =>
      'Focus order among sibling widgets should follow their visual '
      'top-to-bottom, left-to-right layout.';

  @override
  List<A11yViolation> check(List<A11ySemanticsNodeInfo> nodes) {
    final violations = <A11yViolation>[];

    for (final node in nodes) {
      final siblings = node.childrenInTraversalOrder
          .where((child) => child.isInteractive && !child.isHidden)
          .toList(growable: false);
      if (siblings.length < 2) continue;

      final readingOrder = [...siblings]..sort(_byReadingOrder);
      if (_sameOrder(siblings, readingOrder)) continue;

      violations.add(
        A11yViolation(
          ruleId: id,
          severity: A11ySeverity.warning,
          bounds: node.rect,
          message:
              'Focus order among ${siblings.length} sibling widgets does '
              'not match their visual layout — a screen reader or switch '
              'control would move through them out of visual order.',
          suggestedFix:
              'Reorder the widgets in the build method to match the visual '
              'layout, or set an explicit Semantics(sortKey: ...) to '
              'control traversal order directly.',
        ),
      );
    }

    return violations;
  }

  static int _byReadingOrder(A11ySemanticsNodeInfo a, A11ySemanticsNodeInfo b) {
    final sameRow =
        (a.rect.center.dy - b.rect.center.dy).abs() <
        (a.rect.height < b.rect.height ? a.rect.height : b.rect.height) / 2;
    if (sameRow) return a.rect.left.compareTo(b.rect.left);
    return a.rect.top.compareTo(b.rect.top);
  }

  static bool _sameOrder(
    List<A11ySemanticsNodeInfo> a,
    List<A11ySemanticsNodeInfo> b,
  ) {
    for (var i = 0; i < a.length; i++) {
      if (a[i].id != b[i].id) return false;
    }
    return true;
  }
}
