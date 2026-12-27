import 'dart:convert';

import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_anthropic/src/anthropic_request_encoder.dart';
import 'package:test/test.dart';

void main() {
  test('a UI tool and a UI reply are sent with shared schema parts', () {
    final tool = uiTool(UiSurfaces(basicCatalog)).spec;
    final body = encodeMessagesRequest(
      'claude-opus-5-5',
      ModelRequest(
        messages: [Message.user('A form')],
        tools: [tool],
        responseSchema: tool.input,
      ),
      defaultMaxTokens: 1000,
    );
    final text = jsonEncode(body);
    expect(text, contains(r'"$defs"'));
    expect(text.length, lessThan(100000));
  });
}
