import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_dom/src/ui_dom_controller.dart';
import 'package:web/web.dart' as web;

/// One component being drawn: its props read in its scope, its children,
/// and the ways it writes data and triggers actions.
final class UiDomNode with UiPlaced {
  /// Creates the node of [component] on [surface] in [scope], whose
  /// children are drawn by [draw].
  const factory({
    required UiDomController controller,
    required UiSurface surface,
    required UiComponent component,
    required UiScope scope,
    required web.HTMLElement Function(UiDomNode node) draw,
    List<String> ancestors,
  }) = UiDomNode._;

  const new _({
    required this.controller,
    required this.surface,
    required this.component,
    required this.scope,
    required this.draw,
    this.ancestors = const [],
  });

  /// The controller the surface belongs to.
  final UiDomController controller;

  @override
  final UiSurface surface;

  @override
  final UiComponent component;

  @override
  final UiScope scope;

  /// Draws a node of this surface.
  final web.HTMLElement Function(UiDomNode node) draw;

  @override
  final List<String> ancestors;

  @override
  UiEvaluator get evaluator => controller.evaluator;

  /// The nodes of the children listed in [prop], expanding a template
  /// over its list.
  List<UiDomNode> nodes(String prop) => [
    for (final (child, scope) in childrenOf(prop)) _below(child, scope),
  ];

  /// The node of the child [id], or `null` when there is none or it would
  /// contain itself.
  UiDomNode? node(String? id, {UiScope? scope}) => switch (childOf(id)) {
    final child? => _below(child, scope ?? this.scope),
    null => null,
  };

  UiDomNode _below(UiComponent child, UiScope scope) => UiDomNode(
    controller: controller,
    surface: surface,
    component: child,
    scope: scope,
    draw: draw,
    ancestors: [...ancestors, component.id],
  );
}
