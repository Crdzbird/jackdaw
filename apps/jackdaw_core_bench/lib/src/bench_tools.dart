import 'package:jackdaw/jackdaw.dart';

/// A tool that returns its argument.
final Tool<String> echoTool = Tool<String>(
  name: 'echo',
  description: 'Returns the text',
  input: const ObjectSchema(
    properties: {'text': Schema.string()},
    required: ['text'],
  ),
  decode: (json) => json['text']! as String,
  run: (text) => {'text': text},
);
