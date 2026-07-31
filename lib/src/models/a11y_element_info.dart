import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';

/// A snapshot of one [Element] captured while walking the live widget tree.
///
/// Rules operate on a list of these rather than walking the tree themselves,
/// so a single traversal per frame can serve every registered [A11yRule].
@immutable
class A11yElementInfo {
  const A11yElementInfo({
    required this.element,
    required this.widget,
    required this.widgetType,
    required this.depth,
    this.bounds,
    this.semanticsProperties,
  });

  /// The live [Element]. Only valid for the frame it was captured in —
  /// do not retain across frames.
  final Element element;

  /// The [Widget] configuration held by [element] at capture time.
  final Widget widget;

  /// Convenience accessor for `widget.runtimeType`, used by rules that
  /// match on widget kind.
  final Type widgetType;

  /// Depth of [element] below the walk root, root children at depth 0.
  final int depth;

  /// Global screen bounds of the nearest descendant [RenderBox] (this
  /// element's own render object if it has one, otherwise the first one
  /// found walking down through its children), if it has been laid out.
  final Rect? bounds;

  /// The [SemanticsProperties] declared by this element, if [widget] is a
  /// [Semantics] widget (or subclass) carrying explicit semantics.
  final SemanticsProperties? semanticsProperties;

  @override
  String toString() =>
      'A11yElementInfo($widgetType, depth: $depth, bounds: $bounds)';
}
