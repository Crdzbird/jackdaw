import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_openai/jackdaw_openai.dart';
import 'package:libs_bench_kit/libs_bench_kit.dart';

/// Times jackdaw.
Future<void> main(List<String> args) => runLibrary(
  args,
  LibraryCases(
    stream: (url) => _ask(Agent(model: _model(url))),
    tools: (url, used) => _ask(
      Agent(model: _model(url), tools: [_echo(used)], maxSteps: toolRounds + 1),
    ),
  ),
);

OpenAiModel _model(Uri url) => OpenAiModel(
  model: 'bench',
  apiKey: const Secret('none'),
  baseUrl: Uri.parse('$url/'),
);

Future<String> Function() _ask(Agent agent) => () async {
  final text = StringBuffer();
  await for (final event in agent.run([Message.user('go')])) {
    if (event is AgentTextDelta) text.write(event.text);
  }
  return '$text';
};

Tool<String> _echo(void Function() used) => Tool<String>(
  name: toolName,
  description: toolDescription,
  input: const ObjectSchema(
    properties: {'text': Schema.string()},
    required: ['text'],
  ),
  decode: (json) => json['text']! as String,
  run: (text) {
    used();
    return {'text': text};
  },
);
