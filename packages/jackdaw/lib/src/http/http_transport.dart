import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:jackdaw/src/http/read_provider_error.dart';
import 'package:jackdaw/src/http/shared_client.dart';

/// Posts JSON to a model provider and streams the response body.
///
/// Failed responses become a `ProviderException`. Cancelling the returned
/// stream aborts the request. Requests share connections, which close after a
/// second without a request; pass a `client` to keep them longer, add a
/// proxy or record traffic.
final class HttpTransport {
  /// Creates a transport for [provider].
  const factory({required String provider, http.Client? client}) =
      HttpTransport._;

  const new _({required this.provider, this._client});

  /// Provider name used in errors, such as `anthropic`.
  final String provider;

  final http.Client? _client;

  /// Posts [body] as JSON to [url] with [headers] and streams the bytes.
  Stream<List<int>> postJson(
    Uri url, {
    required Map<String, String> headers,
    required Object? body,
  }) async* {
    final abort = Completer<void>();
    final shared = _client == null ? SharedClient() : null;
    final client = _client ?? shared!.acquire();
    var finished = false;
    try {
      final request =
          http.AbortableRequest('POST', url, abortTrigger: abort.future)
            ..headers.addAll({...headers, 'content-type': 'application/json'})
            ..body = jsonEncode(body);
      final response = await client.send(request);
      if (response.statusCode < 200 || response.statusCode > 299) {
        throw await readProviderError(provider, response);
      }
      yield* response.stream;
      finished = true;
    } finally {
      if (!finished) abort.complete();
      shared?.release();
    }
  }

  /// Posts [body] as JSON to [url] with [headers] and decodes the JSON
  /// answer.
  Future<Object?> postForJson(
    Uri url, {
    required Map<String, String> headers,
    required Object? body,
  }) async {
    final text = await utf8.decoder
        .bind(postJson(url, headers: headers, body: body))
        .join();
    return jsonDecode(text);
  }
}
