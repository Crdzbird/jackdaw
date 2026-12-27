import 'dart:io';

import 'package:genkit/genkit.dart';
import 'package:genkit_openai/genkit_openai.dart';
import 'package:http/http.dart' as http;
import 'package:libs_bench_kit/libs_bench_kit.dart';
import 'package:schemantic/schemantic.dart';

/// Times Genkit, with one HTTP client for every call when `SHARED_CLIENT`
/// is set and with its own way otherwise.
Future<void> main(List<String> args) => runLibrary(
  args,
  LibraryCases(
    stream: (url) => _ask(_genkit(url), const []),
    tools: (url, used) {
      final ai = _genkit(url);
      final echo = ai.defineTool(
        name: toolName,
        description: toolDescription,
        inputSchema: SchemanticType.from(
          jsonSchema: toolSchema,
          parse: (json) => (json as Map).cast<String, Object?>(),
        ),
        outputSchema: .map(.string(), .dynamicSchema()),
        fn: (input, _) async {
          used();
          return .response({'text': input['text']});
        },
      );
      return _ask(ai, [echo]);
    },
  ),
);

Genkit _genkit(Uri url) => Genkit(
  plugins: [
    openAI(
      apiKey: 'none',
      baseUrl: '$url',
      httpClient: Platform.environment.containsKey('SHARED_CLIENT')
          ? http.Client()
          : null,
    ),
  ],
  promptDir: null,
  isDevEnv: false,
);

Future<String> Function() _ask(Genkit ai, List<Tool<dynamic, dynamic>> tools) =>
    () async {
      final text = StringBuffer();
      await for (final chunk in ai.generateStream<dynamic, dynamic>(
        model: openAI.model('gpt-4o'),
        prompt: 'go',
        tools: tools,
        maxTurns: toolRounds + 1,
      )) {
        text.write(chunk.text);
      }
      return '$text';
    };
