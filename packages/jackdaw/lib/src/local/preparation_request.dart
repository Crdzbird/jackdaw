import 'package:jackdaw/src/message/message.dart';
import 'package:jackdaw/src/model/generation_options.dart';
import 'package:jackdaw/src/model/model_request.dart';

/// The smallest generation that makes a local model read what [request]
/// starts with: an empty message in place of the next one, and one token.
///
/// Its answer means nothing and must be dropped.
ModelRequest preparationRequest(ModelRequest request) => ModelRequest(
  messages: [...request.messages, Message.user('')],
  tools: request.tools,
  options: const GenerationOptions(maxOutputTokens: 1),
  responseSchema: request.responseSchema,
);
