import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../models/a11y_semantics_node_info.dart';

/// Walks the live [SemanticsNode] tree and captures a flat, depth-first
/// snapshot of it as [A11ySemanticsNodeInfo].
///
/// Unlike [ElementTreeWalker], which reads the [Element]/`Widget`
/// configuration tree, this reads the tree the engine actually compiles for
/// assistive technology — the same data a screen reader would announce.
/// That's necessary for rules (`SemanticLabelRule`, `FocusOrderRule`) to
/// catch widgets that contribute semantics via a custom [RenderObject]
/// rather than an explicit [Semantics] widget.
///
/// The engine only computes this tree while something is listening for it.
/// Callers must hold an active [SemanticsHandle] — e.g. via
/// [SemanticsBinding.ensureSemantics] — for the duration [walk] is called;
/// [A11yLensOverlay] manages this automatically. Without one, [walk] returns
/// an empty list rather than throwing.
class SemanticsTreeWalker {
  const SemanticsTreeWalker();

  /// Returns a flattened, depth-first snapshot of the semantics subtree
  /// below [context] — mirroring [ElementTreeWalker.walk]'s scoping, so a
  /// [BuildContext] passed to one behaves the same way passed to the other
  /// (e.g. via [A11yReport.generate]'s or `expectNoA11yViolations`'s
  /// `finder`).
  ///
  /// A [SemanticsNode] only exists for render objects that are semantics
  /// boundaries, not every [Element] — so this walks down the render tree
  /// from [context] until it finds one (there can be several, e.g. siblings
  /// that each start their own boundary), and reads each one's own
  /// [SemanticsNode] subtree from there.
  List<A11ySemanticsNodeInfo> walk(BuildContext context) {
    final renderObject = context.findRenderObject();
    if (renderObject == null) return const [];

    final owner = View.pipelineOwnerOf(context).semanticsOwner;
    if (owner == null) return const [];

    // View.of throws if context sits above the app's View (e.g. the true
    // root element callers reach for when they want "the whole app") —
    // View.pipelineOwnerOf above already falls back gracefully for that
    // same case, so mirror it here instead of crashing.
    final devicePixelRatio =
        View.maybeOf(context)?.devicePixelRatio ??
        RendererBinding
            .instance
            .platformDispatcher
            .views
            .first
            .devicePixelRatio;

    final roots = <SemanticsNode>[];
    void findRoots(RenderObject current) {
      final semantics = current.debugSemantics;
      if (semantics != null) {
        roots.add(semantics);
        return;
      }
      current.visitChildren(findRoots);
    }

    findRoots(renderObject);

    final flat = <A11ySemanticsNodeInfo>[];
    void flatten(A11ySemanticsNodeInfo info) {
      flat.add(info);
      info.childrenInTraversalOrder.forEach(flatten);
    }

    for (final root in roots) {
      flatten(_capture(root, 0, devicePixelRatio));
    }
    return flat;
  }

  A11ySemanticsNodeInfo _capture(
    SemanticsNode node,
    int depth,
    double devicePixelRatio,
  ) {
    final data = node.getSemanticsData();
    final actions = <SemanticsAction>{
      for (final action in SemanticsAction.values)
        if (data.hasAction(action)) action,
    };

    final children = <A11ySemanticsNodeInfo>[];
    node.visitChildren((child) {
      children.add(_capture(child, depth + 1, devicePixelRatio));
      return true;
    });

    return A11ySemanticsNodeInfo(
      id: node.id,
      label: data.label,
      value: data.value,
      tooltip: data.tooltip,
      rect: _globalRect(node, devicePixelRatio),
      actions: actions,
      isHidden: data.flagsCollection.isHidden,
      isTextField: data.flagsCollection.isTextField,
      depth: depth,
      childrenInTraversalOrder: children,
    );
  }

  /// Composes [node]'s rect up through its ancestors' transforms to get
  /// screen bounds, then converts from the physical pixels the semantics
  /// tree works in to the logical pixels the rest of this package uses.
  /// Mirrors the approach in `flutter_test`'s own accessibility guideline
  /// checks (`MinimumTapTargetGuideline._traverse`).
  Rect _globalRect(SemanticsNode node, double devicePixelRatio) {
    var rect = node.rect;
    SemanticsNode? current = node;
    while (current != null) {
      final transform = current.transform;
      if (transform != null) {
        rect = MatrixUtils.transformRect(transform, rect);
      }
      current = current.parent;
    }
    return Rect.fromLTWH(
      rect.left / devicePixelRatio,
      rect.top / devicePixelRatio,
      rect.width / devicePixelRatio,
      rect.height / devicePixelRatio,
    );
  }
}
