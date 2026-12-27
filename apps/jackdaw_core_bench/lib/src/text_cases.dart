import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_core_bench/src/bench_tools.dart';
import 'package:jackdaw_core_bench/src/measure.dart';

/// Times the work on text around a model call: the injection screen, the
/// prompt and grammar of a local model, and chunking.
Future<void> textCases() async {
  final target = UiTarget.surfaces(basicCatalog);
  final page = 'The quick brown fox jumps over the lazy dog. ' * 400;
  final output = ToolResultPart(callId: '1', name: 'web', output: {'p': page});
  await measure('injection_screen_18k_chars', () async {
    const InjectionScreen().check(output);
  });
  final request = ModelRequest(
    messages: [Message.user('Hello')],
    tools: [uiTool(target).spec, echoTool.spec],
  );
  await measure('local_prompt_with_ui_tool', () async => localPrompt(request));
  await measure('grammar_cold_ui_tool', rounds: 60, () async {
    final fresh = UiTarget.surfaces(basicCatalog);
    toolCallGrammar([uiTool(fresh).spec]);
  });
  final document = Document(id: 'd', text: page);
  await measure('chunk_18k_chars', () async => TextChunker().split(document));
}
