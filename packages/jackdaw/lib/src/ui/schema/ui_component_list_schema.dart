import 'package:jackdaw/src/schema/schema.dart';

/// The schema of the list of components a message carries: [items], at most
/// [max] of them, and [first] in the first place when it is given.
Schema uiComponentListSchema(Schema items, int max, {Schema? first}) =>
    Schema.array(
      items: items,
      prefixItems: [?first],
      minItems: 1,
      maxItems: max,
      description: 'The components; one of them has the id root.',
    );
