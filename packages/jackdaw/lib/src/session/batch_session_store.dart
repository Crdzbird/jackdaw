import 'package:jackdaw/src/session/session_record.dart';
import 'package:jackdaw/src/session/session_store.dart';

/// A [SessionStore] that writes several records at once, which is faster
/// than one after the other where every write waits for the disk.
///
/// Agents use [appendAll] when their store has it.
abstract interface class BatchSessionStore implements SessionStore {
  /// Appends [records] to [sessionId] in order. They are durable before the
  /// future completes; after a crash a first part of them may be there.
  Future<void> appendAll(String sessionId, List<SessionRecord> records);
}
