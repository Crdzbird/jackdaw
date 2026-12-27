import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_native/src/native/native_features.dart';
import 'package:jackdaw_native/src/native/native_generate_options.dart';
import 'package:jackdaw_native/src/native/native_model.dart';
import 'package:jackdaw_native/src/native/native_session.dart';

/// Streams the answer of [session] to [messages], the prompt of [request].
/// The chat template is rendered on the native worker when the library
/// can, not on the calling isolate.
Stream<ModelEvent> startLocal(
  NativeModel model,
  NativeSession session,
  List<(String, String)> messages,
  ModelRequest request,
) => nativeChat
    ? session.generateChat(messages, localOptions(request))
    : session.generate(model.applyTemplate(messages), localOptions(request));

/// The native options for [request]: its sampling settings and the grammar
/// that holds the model to it.
NativeGenerateOptions localOptions(ModelRequest request) =>
    NativeGenerateOptions(
      temperature: request.options.temperature ?? 0,
      maxTokens: request.options.maxOutputTokens ?? 0,
      grammar: localGrammar(request),
    );

/// The grammar that holds a local model to [request]: tool calls or an
/// answer when it offers tools, JSON matching its response schema when it
/// asks for one, and none for free text. Grammars come from caches, so a
/// schema is compiled once.
String? localGrammar(ModelRequest request) =>
    switch ((request.tools.isEmpty, request.responseSchema)) {
      (false, final schema) => toolCallGrammar(request.tools, answer: schema),
      (true, final Schema schema) => gbnfGrammar(schema),
      (true, null) => null,
    };
