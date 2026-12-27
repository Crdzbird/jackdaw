import 'dart:io';

import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_test/jackdaw_test.dart';

/// The tool under test.
final add = Tool<Map<String, Object?>>(
  name: 'add',
  description: 'Adds two integers.',
  input: const ObjectSchema(
    properties: {'a': Schema.integer(), 'b': Schema.integer()},
    required: ['a', 'b'],
  ),
  decode: (json) => json,
  run: (args) => {'sum': (args['a']! as int) + (args['b']! as int)},
);

/// Runs an agent against prepared turns, without a network or a key, and
/// looks at what the model was sent.
Future<void> main() async {
  final model = ScriptedModel([
    toolCallTurn([
      const ToolCallPart(id: '1', name: 'add', arguments: {'a': 2, 'b': 3}),
    ]),
    textTurn(['The sum ', 'is 5.']),
  ]);
  final agent = Agent(model: model, tools: [add]);
  final done = await agent.complete([Message.user('What is 2 + 3?')]);
  stdout
    ..writeln(done.text)
    ..writeln('requests: ${model.requests.length}');
}
