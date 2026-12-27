import 'dart:convert';

import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_ollama/src/ollama_request_encoder.dart';
import 'package:test/test.dart';

void main() {
  test('a UI tool and a UI reply are sent with shared schema parts', () {
    final tool = uiTool(UiSurfaces(basicCatalog)).spec;
    final body = encodeChatRequest(
      'qwen3',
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

  test('small tool schemas are written out in full', () {
    const point = ObjectSchema(properties: {'x': Schema.number()});
    const line = ObjectSchema(properties: {'from': point, 'to': point});
    final body = encodeChatRequest(
      'qwen3',
      ModelRequest(
        messages: [Message.user('Draw')],
        tools: const [ToolSpec(name: 'draw', description: '', input: line)],
      ),
    );
    expect(jsonEncode(body), contains(jsonEncode(line.toJson())));
  });
}
