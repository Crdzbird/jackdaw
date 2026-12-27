import 'dart:io';

import 'package:jackdaw/io.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_core_bench/src/bench_tools.dart';
import 'package:jackdaw_core_bench/src/measure.dart';
import 'package:jackdaw_core_bench/src/scripted_model.dart';

/// Times the agent loop itself: streaming, tools and the journal.
Future<void> agentCases() async {
  final question = Message.user('go');
  await measure('agent_stream_1000_deltas', () async {
    await Agent(model: ScriptedModel(deltas: 1000))
        .run([question])
        .drain<void>();
  });
  await measure('agent_8_tool_steps', () async {
    await Agent(
      model: ScriptedModel(steps: 7),
      tools: [echoTool],
    ).run([question]).drain<void>();
  });
  final folder = await Directory.systemTemp.createTemp('jackdaw_bench');
  var session = 0;
  await measure('journal_3_steps_of_4_calls', rounds: 40, () async {
    await Agent(
      model: ScriptedModel(steps: 3, calls: 4),
      tools: [echoTool],
      store: FileSessionStore(folder),
    ).send('s${session++}', question).drain<void>();
  });
  final trace = JsonlTracer(File('${folder.path}/trace.jsonl'));
  await measure('trace_100_spans_to_file', rounds: 20, () async {
    for (var i = 0; i < 100; i++) {
      trace.startSpan('span', attributes: {'i': i}).end();
    }
  });
  await folder.delete(recursive: true);
}
