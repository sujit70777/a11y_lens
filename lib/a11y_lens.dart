/// flutter_a11y_lens — live accessibility auditing for Flutter apps.
///
/// Phase 1: the core Element-tree walker and the data model rules and
/// reports are built on. Phase 2: the first two rule implementations,
/// contrast and tap-target size. Phase 3: [A11yLensOverlay], the debug
/// overlay that runs them live and draws violation outlines. Phase 4: the
/// semantics-tree walker plus semantic-label and focus-order rules.
/// Phase 5: [A11yReport] for CI — see `package:flutter_a11y_lens/testing.dart` for
/// the `flutter test` harness built on it.
library;

export 'src/core/element_tree_walker.dart';
export 'src/core/semantics_tree_walker.dart';
export 'src/models/a11y_element_info.dart';
export 'src/models/a11y_semantics_node_info.dart';
export 'src/models/a11y_severity.dart';
export 'src/models/a11y_violation.dart';
export 'src/overlay/a11y_lens_overlay.dart';
export 'src/report/a11y_report.dart';
export 'src/rules/a11y_rule.dart';
export 'src/rules/a11y_semantics_rule.dart';
export 'src/rules/contrast_rule.dart';
export 'src/rules/focus_order_rule.dart';
export 'src/rules/semantic_label_rule.dart';
export 'src/rules/tap_target_size_rule.dart';
export 'src/utils/color_contrast.dart';
