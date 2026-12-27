import 'package:jackdaw/src/session/batch_session_store.dart';
import 'package:jackdaw/src/session/session_record.dart';
import 'package:jackdaw/src/session/session_store.dart';

/// Appends [records] to [sessionId] of [store], together when it can.
Future<void> appendRecords(
  SessionStore store,
  String sessionId,
  List<SessionRecord> records,
) async {
  if (records.isEmpty) return;
  if (store is BatchSessionStore) {
    return await store.appendAll(sessionId, records);
  }
  for (final record in records) {
    await store.append(sessionId, record);
  }
}
