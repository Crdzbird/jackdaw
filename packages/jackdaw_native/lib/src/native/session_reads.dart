import 'dart:ffi';
import 'dart:typed_data';

import 'package:ffi/ffi.dart';
import 'package:jackdaw_native/src/ffi/jackdaw_bindings.g.dart';
import 'package:jackdaw_native/src/native/native_stats.dart';

/// Bytes that hold nearly every token, so one call reads it.
const _usualPiece = 64;

/// Copies the piece in [slot] out of [session] and frees the slot.
///
/// Returns no bytes when the slot was already released, which happens for
/// pieces of a request that was cancelled.
Uint8List readPiece(Pointer<jackdaw_session> session, int slot) =>
    using((arena) {
      final length = arena<Int32>();
      Uint8List? read(int capacity) {
        final buffer = arena<Uint8>(capacity);
        final status = jackdaw_session_read(
          session,
          slot,
          buffer.cast(),
          capacity,
          length,
        );
        if (status != jackdaw_status.JACKDAW_OK.value) return null;
        return Uint8List.fromList(buffer.asTypedList(length.value));
      }

      return read(_usualPiece) ?? read(length.value) ?? Uint8List(0);
    });

/// Returns the message of the last failed generation on [session].
String readSessionError(Pointer<jackdaw_session> session) => using((arena) {
  final buffer = arena<Uint8>(1024);
  final length = arena<Int32>();
  jackdaw_session_error(session, buffer.cast(), 1024, length);
  return buffer.cast<Utf8>().toDartString(length: length.value);
});

/// Returns the statistics of the last finished generation on [session].
NativeStats readStats(Pointer<jackdaw_session> session) => using((arena) {
  final s = arena<jackdaw_session_stats>();
  jackdaw_session_get_stats(session, s);
  return NativeStats(
    promptTokens: s.ref.prompt_tokens,
    reusedTokens: s.ref.reused_tokens,
    generatedTokens: s.ref.generated_tokens,
    promptMs: s.ref.prompt_ms,
    firstTokenMs: s.ref.first_token_ms,
    totalMs: s.ref.generate_ms,
  );
});
