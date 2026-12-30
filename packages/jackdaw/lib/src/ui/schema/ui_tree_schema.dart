import 'package:jackdaw/src/schema/schema.dart';
import 'package:jackdaw/src/ui/catalog/ui_catalog.dart';
import 'package:jackdaw/src/ui/schema/ui_tree_components.dart';
import 'package:jackdaw/src/ui/schema/ui_value_schemas.dart';

const Schema _parts = Schema.array(
  items: Schema.string(),
  minItems: 1,
  maxItems: 10,
  description: 'Every part the user asks for, in order, before the root.',
);

const Schema _data = Schema.summarized(
  Schema.map(
    values: Schema.raw({}),
    description: 'The data the components bind to.',
  ),
  summary: 'Leave it out.',
  local: ObjectSchema(properties: {}),
);

/// The schema of a screen written as a tree for [catalog]: a `surfaceId`,
/// the `parts` it plans to have, a `root` component and a `dataModel`,
/// where every container holds its children inside it, at most [depth]
/// levels deep. Components carry no ids, so a reference cannot dangle and
/// the tree cannot loop.
///
/// Local models read [guide] in place of the schema of the root. They
/// write the text of the screen in its components: given a data model,
/// small ones put the content there and leave the screen empty.
ObjectSchema uiTreeSchema(
  UiCatalog catalog,
  UiValueSchemas values, {
  required int depth,
  required int callDepth,
  required ObjectSchema accessibility,
  required String guide,
}) {
  UnionSchema root([ObjectSchema? accessibility]) => uiTreeComponents(
    catalog,
    values,
    depth: depth,
    callDepth: callDepth,
    accessibility: accessibility,
  );
  return ObjectSchema(
    properties: {
      'surfaceId': const Schema.string(description: 'A name for the screen.'),
      'parts': _parts,
      'root': Schema.summarized(
        root(accessibility),
        summary: guide,
        local: root(),
      ),
      'dataModel': _data,
    },
    required: ['surfaceId', 'root'],
    description: 'A screen as a tree of components.',
  );
}
