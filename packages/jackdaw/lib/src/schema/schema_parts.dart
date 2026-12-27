import 'dart:convert';

import 'package:jackdaw/src/schema/schema.dart';

/// The distinct parts of a schema, where parts that write the same JSON
/// Schema count as one.
final class SchemaParts {
  /// Finds the parts of [schema], each looked at once however often it is
  /// used.
  factory of(Schema schema) {
    final parts = SchemaParts._();
    parts._count(parts.idOf(schema));
    return parts;
  }

  new _();

  static const int _most = 1 << 30;
  static const int _reference = 40;

  final Map<Schema, int> _ids = Map.identity();
  final Map<String, int> _known = {};
  final List<List<int>> _children = [];
  final List<bool> _long = [];
  final List<int> _uses = [];

  /// How many parts the schema has when every use is written out.
  late final int writtenOut;

  /// The number of the part that [node] writes.
  int idOf(Schema node) => _ids[node] ??= _add(node);

  /// Whether [part] is used more than once and longer than a reference.
  bool shared(int part) => _long[part] && _uses[part] > 1;

  int _add(Schema node) {
    final children = <int>[];
    final json = jsonEncode(
      node.toJsonWith((child) {
        final id = idOf(child);
        children.add(id);
        return {'part': id};
      }),
    );
    return _known.putIfAbsent(json, () {
      _children.add(children);
      _long.add(children.isNotEmpty || json.length > _reference);
      _uses.add(0);
      return _children.length - 1;
    });
  }

  void _count(int root) {
    final totals = <int>[];
    for (final children in _children) {
      var total = 1;
      for (final child in children) {
        _uses[child]++;
        total += totals[child];
      }
      totals.add(total > _most ? _most : total);
    }
    writtenOut = totals[root];
  }
}
