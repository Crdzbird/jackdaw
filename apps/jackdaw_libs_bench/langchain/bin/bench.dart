import 'package:langchain/langchain.dart';
import 'package:langchain_openai/langchain_openai.dart';
import 'package:libs_bench_kit/libs_bench_kit.dart';

/// Times LangChain.dart. Its agent does not stream, so the tool case waits
/// for whole responses.
Future<void> main(List<String> args) => runLibrary(
  args,
  LibraryCases(
    stream: (url) {
      final chain = _model(url).pipe(const StringOutputParser());
      final prompt = PromptValue.string('go');
      return () => chain.stream(prompt).join();
    },
    tools: (url, used) {
      final echo = Tool.fromFunction<Map<String, dynamic>, String>(
        name: toolName,
        description: toolDescription,
        inputJsonSchema: toolSchema,
        func: (input) {
          used();
          return '{"text":"${input['text']}"}';
        },
      );
      final agent = ToolsAgent.fromLLMAndTools(llm: _model(url), tools: [echo]);
      final executor = AgentExecutor(agent: agent);
      return () => executor.run('go');
    },
  ),
);

ChatOpenAI _model(Uri url) => ChatOpenAI(
  apiKey: 'none',
  baseUrl: '$url',
  defaultOptions: const ChatOpenAIOptions(model: 'bench'),
);
