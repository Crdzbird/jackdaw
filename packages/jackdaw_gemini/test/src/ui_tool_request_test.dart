import 'dart:convert';

import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_gemini/src/gemini_request_encoder.dart';
import 'package:test/test.dart';

void main() {
  test('a UI tool and a UI reply are sent with shared schema parts', () {
    final tool = uiTool(UiSurfaces(basicCatalog)).spec;
    final body = encodeGenerateRequest(
      ModelRequest(
        messages: [Message.user('A form')],
        tools: [tool],
        responseSchema: tool.input,
      ),
    );
    final text = jsonEncode(body);
    expect(text, contains(r'"$defs"'));
    expect(text.length, lessThan(100000));
  });
}
