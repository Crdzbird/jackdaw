import 'dart:io';

import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_native/jackdaw_native.dart';

/// Runs a model on this computer: `dart run example/main.dart model.gguf`.
///
/// `LocalModel.download` fetches a model instead, about 1.1 GB for the
/// default one.
Future<void> main(List<String> args) async {
  if (args.isEmpty) {
    stderr.writeln('usage: main.dart <model.gguf>');
    exitCode = 64;
    return;
  }
  final model = await LocalModel.open(args.first);
  final agent = Agent(model: model, instructions: 'Answer in one sentence.');
  await agent.prepare();
  final question = Message.user('What is a jackdaw?');
  await for (final event in agent.run([question])) {
    if (event case AgentTextDelta(:final text)) stdout.write(text);
  }
  final bird = await generateJson(
    model,
    [Message.user('Describe a jackdaw.')],
    const ObjectSchema(
      properties: {'name': Schema.string(), 'canFly': Schema.boolean()},
      required: ['name', 'canFly'],
    ),
  );
  stdout.writeln('\n$bird');
  model.close();
}
