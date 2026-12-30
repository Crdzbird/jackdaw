import 'package:jackdaw/src/schema/schema.dart';
import 'package:jackdaw/src/ui/catalog/ui_catalog.dart';
import 'package:jackdaw/src/ui/catalog/ui_component_definition.dart';
import 'package:jackdaw/src/ui/schema/ui_tree_children.dart';
import 'package:jackdaw/src/ui/schema/ui_value_schemas.dart';

/// Props small models misunderstand: they take the weight for a font
/// weight and the steps of a slider for the size of one step.
const Set<String> uiMisreadProps = {'weight', 'steps'};

/// The schema of a component of [catalog] that holds its children inside
/// it, at most [depth] levels deep, with [accessibility] attributes.
///
/// Without [accessibility] it is the part a local model may write: none
/// of [uiMisreadProps], no list templates and shorter lists, which small models
/// otherwise misuse or repeat until they run out of tokens.
UnionSchema uiTreeComponents(
  UiCatalog catalog,
  UiValueSchemas values, {
  required int depth,
  required int callDepth,
  ObjectSchema? accessibility,
}) {
  final local = accessibility == null;
  final leaves = <String, ObjectSchema>{};
  final levels = <int, UnionSchema>{};
  ObjectSchema variant(UiComponentDefinition c, ObjectSchema props) =>
      ObjectSchema(
        properties: {
          for (final MapEntry(:key, :value) in props.properties.entries)
            if (!local || !uiMisreadProps.contains(key)) key: value,
          '@accessibility': ?accessibility,
        },
        required: props.required,
        description: c.description,
      );
  UnionSchema level(int d) => levels[d] ??= UnionSchema(
    discriminator: 'component',
    variants: {
      for (final c in catalog.components)
        if (!uiNests(c))
          c.name: leaves[c.name] ??= variant(
            c,
            values.resolve(c.props, callDepth) as ObjectSchema,
          ),
      for (final c in catalog.components)
        if (uiNests(c) && d > 0)
          c.name: variant(
            c,
            uiHolding(c.props, level(d - 1), values, callDepth, local: local),
          ),
    },
    description: 'A component; containers hold their children inside.',
  );
  return level(depth);
}
