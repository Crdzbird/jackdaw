import 'dart:convert';

/// GBNF rules for the JSON primitives, keyed by rule name.
///
/// JSON is on one line with a space after each colon and comma, the way
/// models have mostly seen it. Without those spaces small models lose
/// their way: they end lists early or repeat `":"` until they run out of
/// tokens. Digit runs and exponents are bounded so a model cannot loop
/// inside one token class.
const Map<String, String> gbnfPrimitives = {
  'string':
      r'string ::= "\"" char* "\""'
      '\n'
      r'char ::= [^"\\\x7F\x00-\x1F] | "\\" (["\\/bfnrt] | "u" [0-9a-fA-F]{4})',
  'integer': 'integer ::= "-"? ("0" | [1-9] [0-9]{0,15})',
  'number':
      'number ::= "-"? ("0" | [1-9] [0-9]{0,15}) ("." [0-9]{1,15})? '
      '([eE] [-+]? [0-9]{1,3})?',
  'boolean': 'boolean ::= "true" | "false"',
  'value':
      'value ::= jobject | jarray | string | number | "true" | "false" | '
      '"null"\n'
      'jobject ::= "{" (string $gbnfColon value '
      '($gbnfComma string $gbnfColon value)*)? "}"\n'
      'jarray ::= "[" (value ($gbnfComma value)*)? "]"',
};

/// What is between a key and its value.
const String gbnfColon = '": "';

/// What is between two members or elements.
const String gbnfComma = '", "';

/// [text] as a GBNF string literal that matches it exactly.
String gbnfText(String text) {
  final escaped = text
      .replaceAll(r'\', r'\\')
      .replaceAll('"', r'\"')
      .replaceAll('\n', r'\n');
  return '"$escaped"';
}

/// [value] as a GBNF literal that matches its JSON string encoding.
String gbnfLiteral(String value) => gbnfText(jsonEncode(value));
