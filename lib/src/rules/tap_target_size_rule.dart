import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../models/a11y_element_info.dart';
import '../models/a11y_severity.dart';
import '../models/a11y_violation.dart';
import 'a11y_rule.dart';

/// Flags interactive widgets whose tap target is smaller than [minimumSize]
/// in either dimension.
///
/// Defaults to 48x48dp, the Material/WCAG 2.5.5 minimum. Which widget types
/// count as "interactive" and what the minimum is are both overridable —
/// the hook for teams enforcing their own design-system tap-size token
/// instead of (or on top of) the platform default.
class TapTargetSizeRule extends A11yRule {
  const TapTargetSizeRule({
    this.minimumSize = 48.0,
    this.interactiveTypes = defaultInteractiveTypes,
  });

  final double minimumSize;
  final Set<Type> interactiveTypes;

  /// Common interactive widgets from both Material and Cupertino.
  static const Set<Type> defaultInteractiveTypes = {
    GestureDetector,
    InkWell,
    InkResponse,
    IconButton,
    ElevatedButton,
    TextButton,
    OutlinedButton,
    FloatingActionButton,
    Checkbox,
    Radio,
    Switch,
    CupertinoButton,
  };

  @override
  String get id => 'tap-target-size';

  @override
  String get description =>
      'Interactive widgets must have a tap target of at least '
      '${minimumSize.toStringAsFixed(0)}x${minimumSize.toStringAsFixed(0)}.';

  @override
  List<A11yViolation> check(List<A11yElementInfo> elements) {
    final violations = <A11yViolation>[];

    for (final info in elements) {
      if (!interactiveTypes.contains(info.widgetType)) continue;

      final bounds = info.bounds;
      if (bounds == null) continue;
      if (bounds.width >= minimumSize && bounds.height >= minimumSize) {
        continue;
      }

      violations.add(
        A11yViolation(
          ruleId: id,
          severity: A11ySeverity.warning,
          widgetType: info.widgetType.toString(),
          bounds: bounds,
          message:
              '${info.widgetType} tap target is '
              '${bounds.width.toStringAsFixed(0)}x'
              '${bounds.height.toStringAsFixed(0)}, below the '
              '${minimumSize.toStringAsFixed(0)}x'
              '${minimumSize.toStringAsFixed(0)} minimum.',
          suggestedFix:
              'Wrap in a SizedBox(width: $minimumSize, height: $minimumSize) '
              'or add padding so the tappable area meets the minimum size.',
        ),
      );
    }

    return violations;
  }
}
