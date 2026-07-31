import '../models/a11y_semantics_node_info.dart';
import '../models/a11y_severity.dart';
import '../models/a11y_violation.dart';
import 'a11y_semantics_rule.dart';

/// Flags semantics nodes that are interactive (expose a tap or long-press
/// action) but carry no label, value, or tooltip for assistive technology
/// to announce.
///
/// Reads the actual [SemanticsNode] tree rather than the `Element` tree, so
/// it catches widgets that set semantics via a custom `RenderObject` (e.g.
/// `IconButton`, `InkWell`) as well as ones using an explicit `Semantics`
/// widget — either way, this is what a screen reader would actually
/// encounter. Text fields are skipped, since they're conventionally
/// described by their value/hint rather than a label. Mirrors the filtering
/// in Flutter's own `flutter_test` `LabeledTapTargetGuideline`.
class SemanticLabelRule extends A11ySemanticsRule {
  const SemanticLabelRule();

  @override
  String get id => 'semantic-label';

  @override
  String get description =>
      'Interactive widgets must have a semantic label for assistive '
      'technology to announce.';

  @override
  List<A11yViolation> check(List<A11ySemanticsNodeInfo> nodes) {
    final violations = <A11yViolation>[];

    for (final node in nodes) {
      if (node.isHidden || node.isTextField || !node.isInteractive) continue;
      if (node.label.isNotEmpty ||
          node.value.isNotEmpty ||
          node.tooltip.isNotEmpty) {
        continue;
      }

      violations.add(
        A11yViolation(
          ruleId: id,
          severity: A11ySeverity.error,
          bounds: node.rect,
          message:
              'Interactive element has no label, value, or tooltip for a '
              'screen reader to announce.',
          suggestedFix:
              'Add Semantics(label: \'...\', child: ...) around the widget, '
              'or a semanticLabel/label parameter if the widget already '
              'accepts one.',
        ),
      );
    }

    return violations;
  }
}
