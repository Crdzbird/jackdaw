import 'package:flutter/widgets.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_flutter/src/ui/ui_bound.dart';
import 'package:jackdaw_flutter/src/ui/ui_surface_controller.dart';
import 'package:jackdaw_flutter/src/ui/ui_widget_builder.dart';

/// One component being drawn: its props evaluated in its scope, its
/// children, and the ways it writes data and triggers actions.
final class UiNode with UiPlaced {
  /// Creates the node of [component] on [surface] in [scope].
  const factory({
    required UiSurfaceController controller,
    required UiSurface surface,
    required UiComponent component,
    required UiScope scope,
    required Map<String, UiWidgetBuilder> builders,
    List<String> ancestors,
  }) = UiNode._;

  const new _({
    required this.controller,
    required this.surface,
    required this.component,
    required this.scope,
    required this.builders,
    this.ancestors = const [],
  });

  /// The controller the surface belongs to.
  final UiSurfaceController controller;

  @override
  final UiSurface surface;

  @override
  final UiComponent component;

  @override
  final UiScope scope;

  /// The builders of the components, by name.
  final Map<String, UiWidgetBuilder> builders;

  @override
  final List<String> ancestors;

  @override
  UiEvaluator get evaluator => controller.evaluator;

  /// Runs this component's action, after a press.
  void trigger() => controller.trigger(surface.id, component, scope);

  /// The node of the child [id], in [scope] or this node's scope, or
  /// `null` when there is none or it would contain itself.
  UiNode? node(String? id, {UiScope? scope}) => switch (childOf(id)) {
    final child? => _below(child, scope ?? this.scope),
    null => null,
  };

  /// The nodes of the children listed in [prop], expanding a template
  /// over its list.
  List<UiNode> nodes(String prop) => [
    for (final (child, scope) in childrenOf(prop)) _below(child, scope),
  ];

  UiNode _below(UiComponent child, UiScope scope) => UiNode(
    controller: controller,
    surface: surface,
    component: child,
    scope: scope,
    builders: builders,
    ancestors: [...ancestors, component.id],
  );

  /// The widget of the child named by [prop].
  Widget child(String prop) =>
      node(
        component.props[prop] is String
            ? component.props[prop]! as String
            : null,
      )?.build() ??
      const SizedBox.shrink();

  /// The widget of this node, with its accessibility attributes. It
  /// redraws by itself when data it reads is written, and takes the full
  /// width of its column when [stretch] is set.
  Widget build({bool stretch = false}) => UiBound(
    key: ValueKey('${scope.path}#${component.id}'),
    node: this,
    stretch: stretch,
  );
}
