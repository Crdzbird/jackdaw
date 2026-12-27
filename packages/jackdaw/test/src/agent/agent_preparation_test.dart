import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_test/jackdaw_test.dart';
import 'package:test/test.dart';

import 'support/counting_tool.dart';
import 'support/preparable_script.dart';

void main() {
  test('prepares the instructions, the tools and the session', () async {
    final model = PreparableScript();
    final store = InMemorySessionStore();
    await store.append('s', MessageRecord(Message.user('Hi')));
    final agent = Agent(
      model: model,
      instructions: 'Be brief.',
      tools: [
        countingTool('add', [0]),
      ],
      store: store,
    );
    await agent.prepare();
    await agent.prepare(sessionId: 's');
    List<String> texts(ModelRequest r) => [for (final m in r.messages) m.text];
    expect(model.prepared.map(texts), [
      ['Be brief.'],
      ['Be brief.', 'Hi'],
    ]);
    expect(model.prepared.first.tools.single.name, 'add');
  });

  test('does nothing for a model that cannot be prepared', () async {
    final model = ScriptedModel(const []);
    await Agent(model: model).prepare();
    expect(model.requests, isEmpty);
  });
}
