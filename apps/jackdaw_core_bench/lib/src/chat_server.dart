import 'dart:convert';
import 'dart:io';

/// An OpenAI-compatible server on this machine, over TLS with a
/// certificate made for the run, that streams the same answer every time.
final class ChatServer {
  new _(this._server, this._folder);

  /// Starts a server whose answers have [deltas] text deltas.
  static Future<ChatServer> start({required int deltas}) async {
    final folder = await Directory.systemTemp.createTemp('jackdaw_tls');
    await Process.run('openssl', [
      ...['req', '-x509', '-newkey', 'rsa:2048', '-nodes', '-days', '1'],
      ...['-subj', '/CN=localhost'],
      ...['-keyout', '${folder.path}/key.pem'],
      ...['-out', '${folder.path}/cert.pem'],
    ]);
    final context = SecurityContext()
      ..useCertificateChain('${folder.path}/cert.pem')
      ..usePrivateKey('${folder.path}/key.pem');
    final server = await HttpServer.bindSecure('localhost', 0, context);
    final body = utf8.encode(_answer(deltas));
    server.listen((request) async {
      await request.drain<void>();
      request.response.headers.contentType = ContentType(
        'text',
        'event-stream',
      );
      request.response.add(body);
      await request.response.close();
    });
    return ChatServer._(server, folder);
  }

  final HttpServer _server;
  final Directory _folder;

  /// Where a client finds the API.
  Uri get url => Uri.parse('https://localhost:${_server.port}/v1/');

  /// Stops the server.
  Future<void> close() async {
    await _server.close(force: true);
    await _folder.delete(recursive: true);
  }

  static String _answer(int deltas) {
    String event(Map<String, Object?> choice) =>
        'data: ${jsonEncode({
          'id': 'c',
          'object': 'chat.completion.chunk',
          'choices': [choice],
        })}\n\n';
    return [
      for (var i = 0; i < deltas; i++)
        event({
          'index': 0,
          'delta': {'content': 'word '},
        }),
      event({
        'index': 0,
        'delta': <String, Object?>{},
        'finish_reason': 'stop',
      }),
      'data: [DONE]\n\n',
    ].join();
  }
}
