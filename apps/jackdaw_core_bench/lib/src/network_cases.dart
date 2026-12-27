import 'dart:io';

import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_core_bench/src/chat_server.dart';
import 'package:jackdaw_core_bench/src/measure.dart';
import 'package:jackdaw_core_bench/src/trust_local.dart';
import 'package:jackdaw_openai/jackdaw_openai.dart';

/// Times whole requests to a TLS server on this machine, with the client
/// each model makes on its own.
Future<void> networkCases() async {
  HttpOverrides.global = TrustLocal();
  for (final (name, deltas) in [('short', 1), ('1000_deltas', 1000)]) {
    final server = await ChatServer.start(deltas: deltas);
    final model = OpenAiModel(model: 'bench', baseUrl: server.url);
    final request = ModelRequest(messages: [Message.user('go')]);
    await measure('openai_call_$name', rounds: 60, () async {
      await model.generate(request).drain<void>();
    });
    await server.close();
  }
}
