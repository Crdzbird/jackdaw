import 'dart:convert';
import 'dart:io';

import 'package:libs_bench_kit/src/chat_answers.dart';

/// Serves the OpenAI chat API over TLS on this machine, with the
/// certificate and key in the folder given, and prints its port.
Future<void> main(List<String> args) async {
  final folder = args.single;
  final server = await HttpServer.bindSecure(
    'localhost',
    0,
    SecurityContext()
      ..useCertificateChain('$folder/cert.pem')
      ..usePrivateKey('$folder/key.pem'),
  );
  stdout.writeln(server.port);
  await for (final request in server) {
    final json = jsonDecode(await utf8.decodeStream(request));
    final body = json as Map<String, Object?>;
    final streams = body['stream'] == true;
    request.response.headers.contentType = streams
        ? ContentType('text', 'event-stream', charset: 'utf-8')
        : ContentType.json;
    request.response.add(chatResponse(request.uri.pathSegments.first, body));
    await request.response.close();
  }
}
