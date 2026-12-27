import 'package:jackdaw/src/schema/schema.dart';
import 'package:jackdaw/src/schema/schema_parts.dart';

/// The JSON Schema document for [schema] with every part used more than
/// once written once under `$defs` and referred to by `$ref`.
///
/// Schemas built from catalogs reuse the same parts many times and nest
/// them; written out in full they can outgrow the memory of the machine,
/// written this way they stay small. Equal parts are shared even when they
/// were built separately, and parts shorter than a reference stay in place.
///
/// A schema of at most [inlineUpTo] parts is written out in full instead,
/// for services that do not follow references.
Map<String, Object?> sharedSchemaJson(Schema schema, {int inlineUpTo = 0}) {
  final parts = SchemaParts.of(schema);
  if (parts.writtenOut <= inlineUpTo) return schema.toJson();
  final names = <int, String>{};
  final defs = <String, Object?>{};
  late Map<String, Object?> Function(Schema) encode;
  Map<String, Object?> define(int part, Schema node) {
    final name = names[part] = 'd${names.length}';
    defs[name] = null;
    defs[name] = node.toJsonWith(encode);
    return {r'$ref': '#/\$defs/$name'};
  }

  encode = (node) {
    final part = parts.idOf(node);
    if (!parts.shared(part)) return node.toJsonWith(encode);
    return switch (names[part]) {
      final name? => {r'$ref': '#/\$defs/$name'},
      null => define(part, node),
    };
  };
  return {...schema.toJsonWith(encode), if (defs.isNotEmpty) r'$defs': defs};
}
