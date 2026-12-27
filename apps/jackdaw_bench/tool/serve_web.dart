import 'dart:io';

/// Serves the built demo from `build/web`, with the GGUF file given as its
/// model, on this machine only. The two headers let the browser use
/// several threads.
/// Usage: `dart tool/serve_web.dart model.gguf port`, 8080 without port.
Future<void> main(List<String> args) async {
  final model = File(args.first);
  final web = Directory.fromUri(Platform.script.resolve('../build/web'));
  if (!model.existsSync() || !web.existsSync()) {
    stderr.writeln('Needs a model file and "flutter build web" first.');
    exit(1);
  }
  final port = args.length > 1 ? int.parse(args[1]) : 8080;
  final server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  stdout.writeln('The demo is at http://localhost:${server.port}');
  await for (final request in server) {
    _answer(request, web, model).ignore();
  }
}

Future<void> _answer(HttpRequest request, Directory web, File model) async {
  final segments = request.uri.pathSegments.where((s) => s.isNotEmpty);
  final file = switch (segments.join('/')) {
    'model.gguf' => model,
    '' => File('${web.path}/index.html'),
    final path => File('${web.path}/$path'),
  };
  final response = request.response;
  if (segments.contains('..') || !file.existsSync()) {
    response.statusCode = HttpStatus.notFound;
    return await response.close();
  }
  response.headers
    ..set('Cross-Origin-Opener-Policy', 'same-origin')
    ..set('Cross-Origin-Embedder-Policy', 'require-corp')
    ..contentType = _types[file.path.split('.').last] ?? ContentType.binary
    ..contentLength = file.lengthSync();
  if (request.method != 'HEAD') await response.addStream(file.openRead());
  await response.close();
}

final Map<String, ContentType> _types = {
  'html': ContentType.html,
  'js': ContentType('text', 'javascript', charset: 'utf-8'),
  'mjs': ContentType('text', 'javascript', charset: 'utf-8'),
  'json': ContentType.json,
  'wasm': ContentType('application', 'wasm'),
  'png': ContentType('image', 'png'),
};
