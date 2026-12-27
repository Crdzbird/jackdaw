import 'package:jackdaw/src/ui/agent/ui_check_messages.dart';
import 'package:jackdaw/src/ui/eval/ui_eval_exception.dart';
import 'package:jackdaw/src/ui/eval/ui_evaluator.dart';
import 'package:jackdaw/src/ui/eval/ui_scope.dart';
import 'package:jackdaw/src/ui/eval/ui_truth.dart';
import 'package:jackdaw/src/ui/surface/json_pointer.dart';
import 'package:jackdaw/src/ui/surface/ui_component.dart';
import 'package:jackdaw/src/ui/surface/ui_surface.dart';

/// One component in its place on a surface: how its props are read there
/// and which components are below it.
///
/// A renderer mixes this into the node it draws from, so every renderer
/// reads bindings, expands templates and stops at cycles the same way.
mixin UiPlaced {
  /// The surface the component is on.
  UiSurface get surface;

  /// The component.
  UiComponent get component;

  /// Where its bindings are read: the root, or a list item of a template.
  UiScope get scope;

  /// Evaluates bindings, checks and function calls.
  UiEvaluator get evaluator;

  /// The ids of the components above this one, root first.
  List<String> get ancestors;

  /// The value of [prop], or `null` when it is unset or cannot be read.
  Object? value(String prop) => read(component.props[prop]);

  /// [value], with its bindings and calls read in [scope], or `null` when
  /// it cannot be read.
  Object? read(Object? value) {
    try {
      return evaluator.evaluate(value, scope);
    } on UiEvalException {
      return null;
    }
  }

  /// [prop] as a number, or `null`.
  double? number(String prop) => switch (value(prop)) {
    final num n => n.toDouble(),
    final String s => double.tryParse(s),
    _ => null,
  };

  /// Whether [prop] is true.
  bool truth(String prop) => uiTruth(value(prop));

  /// The data model pointer [prop] is bound to, or `null` for a literal.
  String? pointer(String prop) => switch (component.props[prop]) {
    {'@path': final String path} => resolveJsonPointer(path, scope.path),
    _ => null,
  };

  /// The messages of the component's failing checks.
  List<String> get checkMessages =>
      uiCheckMessages(component, evaluator, scope);

  /// The component [id] as a child of this one, or `null` when there is
  /// none, it would contain itself or it is too deep.
  UiComponent? childOf(Object? id) =>
      ancestors.contains(id) || ancestors.length > 32
      ? null
      : surface.components[id];

  /// The children listed in [prop], each with the scope it reads in; a
  /// template gives one for each item of its list.
  List<(UiComponent, UiScope)> childrenOf(String prop) =>
      switch (component.props[prop]) {
        final List<Object?> ids => [
          for (final id in ids)
            if (childOf(id) case final child?) (child, scope),
        ],
        {'componentId': final String id, 'path': final String path} => [
          if ((childOf(id), scope.read(path)) case (
            final child?,
            final List<Object?> items,
          ))
            for (var i = 0; i < items.length; i++) (child, scope.item(path, i)),
        ],
        _ => const [],
      };
}
