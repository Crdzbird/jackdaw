import 'dart:convert';

import 'package:jackdaw/jackdaw.dart';
import 'package:test/test.dart';

void main() {
  test('one space follows each colon and comma', () {
    expect(
      jsonText({
        'a "b"': [1, 2.5, true, null],
        'c': <String, Object?>{},
        'd': {'e': 'x, y: z', 'f': <Object?>[]},
      }),
      r'{"a \"b\"": [1, 2.5, true, null], "c": {}, '
      '"d": {"e": "x, y: z", "f": []}}',
    );
  });

  test('it reads back as the same value', () {
    const value = {
      'list': [
        {'n': -1},
        'line\nbreak',
      ],
    };
    expect(jsonDecode(jsonText(value)), value);
  });
}
