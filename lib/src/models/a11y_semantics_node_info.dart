import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// A snapshot of one [SemanticsNode] captured while walking the live
/// accessibility tree — the merged tree the engine hands to screen readers
/// and switch access, as opposed to the raw [Element] tree
/// [A11yElementInfo] snapshots.
///
/// This is what makes it possible to catch widgets that set semantics via a
/// custom [RenderObject] (e.g. `IconButton`, `InkWell`) rather than an
/// explicit [Semantics] widget: those never populate
/// `A11yElementInfo.semanticsProperties`, but they always show up here,
/// because this is the actual tree assistive technology receives.
@immutable
class A11ySemanticsNodeInfo {
  const A11ySemanticsNodeInfo({
    required this.id,
    required this.label,
    required this.value,
    required this.tooltip,
    required this.rect,
    required this.actions,
    required this.isHidden,
    required this.isTextField,
    required this.depth,
    required this.childrenInTraversalOrder,
  });

  /// The [SemanticsNode.id] this snapshot was captured from. Stable for the
  /// node's lifetime, useful for matching a node across successive walks.
  final int id;

  final String label;
  final String value;
  final String tooltip;

  /// Global screen bounds, in the same logical-pixel coordinate space as
  /// [A11yElementInfo.bounds].
  final Rect rect;

  final Set<SemanticsAction> actions;
  final bool isHidden;
  final bool isTextField;

  /// Depth below the semantics tree root, root's direct children at depth 0.
  final int depth;

  /// This node's children, in the order assistive technology would actually
  /// traverse them — already accounting for any explicit sort key the app
  /// set, not just build order.
  final List<A11ySemanticsNodeInfo> childrenInTraversalOrder;

  /// Whether this node exposes a primary interactive affordance (tap or
  /// long-press) — the bar built-in rules use for "is this actually
  /// something a user operates," matching Flutter's own accessibility test
  /// guidelines (`LabeledTapTargetGuideline`).
  bool get isInteractive =>
      actions.contains(SemanticsAction.tap) ||
      actions.contains(SemanticsAction.longPress);

  @override
  String toString() => 'A11ySemanticsNodeInfo(#$id, "$label", $rect)';
}
