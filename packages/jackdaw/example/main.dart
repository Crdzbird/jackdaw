import 'dart:io';

import 'package:jackdaw/io.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_test/jackdaw_test.dart';

/// A tool the agent may only run once a person says yes.
final bookTable = Tool<Map<String, Object?>>(
  name: 'book_table',
  description: 'Books a table at a restaurant.',
  input: const ObjectSchema(
    properties: {'restaurant': Schema.string(), 'people': Schema.integer()},
    required: ['restaurant', 'people'],
  ),
  requiresApproval: true,
  decode: (json) => json,
  run: (booking) => {'booked': true, ...booking},
);

/// Runs without a key or a network: the model replays two prepared turns.
/// With a real one, such as `OpenAiModel` from jackdaw_openai or
/// `LocalModel` from jackdaw_native, everything after `model:` stays the
/// same.
Future<void> main() async {
  final folder = Directory.systemTemp.createTempSync('jackdaw_example');
  final model = ScriptedModel([
    toolCallTurn([
      const ToolCallPart(
        id: 'call-1',
        name: 'book_table',
        arguments: {'restaurant': 'Maido', 'people': 2},
      ),
    ]),
    textTurn(['Your table for two ', 'at Maido is booked.']),
  ]);
  Agent agent() =>
      Agent(model: model, tools: [bookTable], store: FileSessionStore(folder));

  const session = 'dinner';
  await show(agent().send(session, Message.user('Book Maido for two')));

  stdout.writeln('The app closes here. A new agent reads the journal.');
  await show(
    agent().decide(session, {'call-1': const ApprovalDecision.approve()}),
  );
  folder.deleteSync(recursive: true);
}

/// Prints what happens in a run of the agent.
Future<void> show(Stream<AgentEvent> events) async {
  await for (final event in events) {
    switch (event) {
      case AgentTextDelta(:final text):
        stdout.write(text);
      case AgentToolCall(:final call):
        stdout.writeln('wants to call ${call.name} with ${call.arguments}');
      case AgentApprovalRequested(:final reason):
        stdout.writeln('waits for a person: $reason');
      case AgentToolResult(:final result):
        stdout.writeln('result: ${result.output}');
      case AgentFinished(:final reason):
        stdout.writeln('\nended: ${reason.name}\n');
      case AgentReasoning():
        break;
    }
  }
}
