import 'dart:convert';

/// [value] as JSON on one line with a space after each colon and comma,
/// the way local models are made to write it.
///
/// An answer that goes back to the model in the same form is recognized
/// from the turn before, so the model does not have to read it again.
String jsonText(Object? value) => switch (value) {
  final Map<Object?, Object?> map => [
    '{',
    [
      for (final MapEntry(:key, :value) in map.entries)
        '${jsonEncode('$key')}: ${jsonText(value)}',
    ].join(', '),
    '}',
  ].join(),
  final List<Object?> list => '[${list.map(jsonText).join(', ')}]',
  _ => jsonEncode(value),
};
