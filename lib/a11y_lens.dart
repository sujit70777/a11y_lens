/// a11y_lens — live accessibility auditing for Flutter apps.
///
/// Phase 1: the core Element-tree walker and the data model rules and
/// reports are built on. Phase 2: the first two rule implementations,
/// contrast and tap-target size. No overlay UI yet.
library;

export 'src/core/element_tree_walker.dart';
export 'src/models/a11y_element_info.dart';
export 'src/models/a11y_severity.dart';
export 'src/models/a11y_violation.dart';
export 'src/rules/a11y_rule.dart';
export 'src/rules/contrast_rule.dart';
export 'src/rules/tap_target_size_rule.dart';
export 'src/utils/color_contrast.dart';
