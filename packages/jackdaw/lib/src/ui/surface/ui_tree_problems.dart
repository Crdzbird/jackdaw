import 'package:jackdaw/src/ui/surface/json_pointer.dart';
import 'package:jackdaw/src/ui/surface/ui_child_refs.dart';
import 'package:jackdaw/src/ui/surface/ui_component.dart';
import 'package:jackdaw/src/ui/surface/ui_placement_problems.dart';
import 'package:jackdaw/src/ui/surface/ui_problem.dart';
import 'package:jackdaw/src/ui/surface/ui_problem_code.dart';
import 'package:jackdaw/src/ui/surface/ui_surface.dart';

/// Problems with the component tree of [surface]: no root, references to
/// missing components, cycles, nesting deeper than [maxDepth], placements
/// the catalog does not allow, and, as warnings, components the root never
/// reaches.
List<UiProblem> uiTreeProblems(UiSurface surface, {int maxDepth = 32}) {
  final walk = _TreeWalk(surface, maxDepth);
  final root = surface.root;
  if (root != null) return (walk..visit(root, 'Surface')).finish();
  if (surface.components.isEmpty) return const [];
  return (walk..report(
        UiProblemCode.validationFailed,
        '/components',
        'No component has the id root.',
      ))
      .problems;
}

/// One pass over a tree, from the root down.
final class _TreeWalk {
  new(this.surface, this.maxDepth);

  final UiSurface surface;
  final int maxDepth;
  final List<UiProblem> problems = [];
  final Set<String> _reached = {};
  final List<String> _above = [];

  void report(UiProblemCode code, String path, String message) =>
      problems.add(UiProblem(code, message, surfaceId: surface.id, path: path));

  void visit(UiComponent node, String parent) {
    String at() => _pointer(node.id);
    if (_above.contains(node.id)) {
      final message = 'The component ${node.id} contains itself.';
      return report(UiProblemCode.integrityError, at(), message);
    }
    final definition = surface.catalog.component(node.type);
    uiPlacementProblems(surface, node, definition, parent, at, report);
    if (!_reached.add(node.id)) return;
    if (_above.length >= maxDepth) {
      final message = 'Components are nested more than $maxDepth deep.';
      return report(UiProblemCode.validationFailed, at(), message);
    }
    if (definition == null) return;
    _above.add(node.id);
    for (final (path, id) in uiChildRefs(definition.props, node.props)) {
      switch (surface.components[id]) {
        case final child?:
          visit(child, node.type);
        case null:
          final message = 'There is no component with the id $id.';
          report(UiProblemCode.validationFailed, '${at()}$path', message);
      }
    }
    _above.removeLast();
  }

  /// Every problem found, with a warning for each component not visited.
  List<UiProblem> finish() => [
    ...problems,
    for (final id in surface.components.keys)
      if (!_reached.contains(id))
        UiProblem(
          UiProblemCode.validationFailed,
          'The component $id is not reachable from root, so it is not shown.',
          surfaceId: surface.id,
          path: _pointer(id),
          warning: true,
        ),
  ];

  static String _pointer(String id) => jsonPointer(['components', id]);
}
