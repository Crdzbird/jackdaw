import 'package:jackdaw/src/agent/agent.dart';
import 'package:jackdaw/src/agent/agent_request.dart';
import 'package:jackdaw/src/model/preparable_model.dart';
import 'package:jackdaw/src/session/session_state.dart';
import 'package:jackdaw/src/tool/tool_box.dart';

/// Gets an [Agent] ready before the user writes.
extension AgentPreparation on Agent {
  /// Has a model that runs on the device read the instructions, the tools
  /// and, when given, the messages of [sessionId] ahead of time, so the
  /// next answer starts sooner. Call it while the user is still writing.
  /// Does nothing for models that cannot be prepared, such as cloud ones.
  Future<void> prepare({String? sessionId}) async {
    final model = this.model;
    if (model is! PreparableModel) return;
    final records = sessionId == null ? null : await store?.load(sessionId);
    final messages = SessionState(records ?? const []).messages;
    await model.prepare(agentRequest(this, ToolBox(tools), messages));
  }
}
