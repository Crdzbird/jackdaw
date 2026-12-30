## 1.8.0

- No changes. Released together with the other packages.

## 1.7.1

- No changes. Released together with the other packages.

## 1.7.0

- No changes. Released together with the other packages.

## 1.6.0

- Fixes a program that froze when a request had a UI tool or asked for a UI
  reply: the schema was written out in full, which never ended. Parts used
  more than once are now sent once, under `$defs`.
- Small tool schemas are still sent in full, since Ollama does not show
  references in them to the model.

## 1.5.0

- No changes. Released together with the other packages.

## 1.4.0

- No changes. Released together with the other packages.

## 1.3.0

- Requests made without a `client` share connections, so the next call to
  the same server skips the TCP and TLS handshakes.

## 1.2.0

- No changes. Released together with the other packages.

## 1.1.0

- Tested on Dart 3.14 with current dependencies. No changes to the API.

## 1.0.0

- Native /api/chat adapter with tools, JSON schema output and options.
