@TestOn('vm')
library;

import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw/src/http/shared_client.dart';
import 'package:test/test.dart';

Future<String> _post(int port) => const HttpTransport(provider: 'p')
    .postForJson(
      Uri.parse('http://127.0.0.1:$port/'),
      headers: const {},
      body: null,
    )
    .then((json) => '$json');

void main() {
  test('requests after each other share a connection that closes', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    final ports = <int>[];
    server.listen((request) async {
      ports.add(request.connectionInfo!.remotePort);
      await request.drain<void>();
      request.response.write('1');
      await request.response.close();
    });
    await _post(server.port);
    await _post(server.port);
    expect(ports.toSet(), hasLength(1));
    expect(server.connectionsInfo().total, 1);
    await Future<void>.delayed(SharedClient.idle * 1.5);
    expect(server.connectionsInfo().total, 0);
    await _post(server.port);
    expect(ports.toSet(), hasLength(2));
    await server.close(force: true);
  });

  test('a zone with its own client keeps it', () async {
    final answers = await Future.wait([
      for (final name in ['1', '2'])
        http.runWithClient(
          () => _post(1),
          () => MockClient((_) async => http.Response(name, 200)),
        ),
    ]);
    expect(answers, ['1', '2']);
  });

  test('a client in use is not closed', () async {
    final first = SharedClient().acquire();
    expect(SharedClient().acquire(), same(first));
    SharedClient().release();
    await Future<void>.delayed(SharedClient.idle * 1.2);
    expect(SharedClient().acquire(), same(first));
    SharedClient()
      ..release()
      ..release();
  });
}
