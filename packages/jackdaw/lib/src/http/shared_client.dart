import 'dart:async';

import 'package:http/http.dart' as http;

/// HTTP clients that requests made without one of their own share, so the
/// next request to a server finds its connection open.
///
/// Zones may replace the client or the way it connects, so each zone has
/// its own. A client closes after [idle] without a request in progress; its
/// open connections would otherwise keep a finished program alive.
final class SharedClient {
  /// Returns the shared client of the current zone.
  factory() => _clients[Zone.current] ??= SharedClient._();

  new _();

  /// How long a client stays open for the next request.
  static const Duration idle = Duration(seconds: 1);

  static final Expando<SharedClient> _clients = Expando();

  http.Client? _client;
  int _users = 0;
  Timer? _closing;

  /// Returns the client for one request; [release] must follow.
  http.Client acquire() {
    _users++;
    _closing?.cancel();
    return _client ??= http.Client();
  }

  /// Ends one use of the client.
  void release() {
    _users--;
    if (_users > 0) return;
    _closing = Zone.root.createTimer(idle, () {
      _client?.close();
      _client = null;
    });
  }
}
