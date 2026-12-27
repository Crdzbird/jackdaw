import 'package:dartantic_ai/dartantic_ai.dart';
import 'package:libs_bench_kit/libs_bench_kit.dart';

/// Times Dartantic.
Future<void> main(List<String> args) => runLibrary(
  args,
  LibraryCases(
    stream: (url) => _ask(url, const []),
    tools: (url, used) => _ask(url, [
      Tool<Map<String, dynamic>>(
        name: toolName,
        description: toolDescription,
        inputSchema: Schema.fromMap(toolSchema),
        onCall: (input) {
          used();
          return {'text': input['text']};
        },
      ),
    ]),
  ),
);

Future<String> Function() _ask(Uri url, List<Tool> tools) {
  final agent = Agent.forProvider(
    OpenAIProvider(apiKey: 'none', baseUrl: url),
    chatModelName: 'bench',
    tools: tools,
  );
  return () async {
    final text = StringBuffer();
    await agent.sendStream('go').forEach((chunk) => text.write(chunk.output));
    return '$text';
  };
}
