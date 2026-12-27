import 'dart:io';

/// Accepts the certificate of the bench server, on localhost only.
final class TrustLocal extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) =>
      super.createHttpClient(context)
        ..badCertificateCallback = (_, host, _) => host == 'localhost';
}
