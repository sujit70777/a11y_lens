/// a11y_lens — live accessibility auditing for Flutter apps.
///
/// This is the Phase 1 surface: the core Element-tree walker and the
/// data model rules and reports are built on. No UI yet.
library;

export 'src/core/element_tree_walker.dart';
export 'src/models/a11y_element_info.dart';
export 'src/models/a11y_severity.dart';
export 'src/models/a11y_violation.dart';
export 'src/rules/a11y_rule.dart';
