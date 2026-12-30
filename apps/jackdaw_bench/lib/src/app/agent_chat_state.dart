import 'package:flutter/material.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_bench/src/app/agent_chat.dart';
import 'package:jackdaw_bench/src/app/demo_catalog.dart';
import 'package:jackdaw_bench/src/app/demo_tools.dart';
import 'package:jackdaw_flutter/jackdaw_flutter.dart';

const String _session = 'demo';

/// State of [AgentChat]: restores the journal, then hands it to a
/// [ChatController] that can also show UI the agent builds.
class AgentChatState extends State<AgentChat> {
  late Future<ChatController> _chat = _open();
  bool _restarting = false;

  Future<ChatController> _open() async {
    final device = widget.device;
    final store = device.sessions;
    final records = await store.load(_session);
    final ui = UiSurfaceController(
      demoCatalog,
      host: UiHost(allowUrl: (url) => url.scheme == 'https'),
      builders: demoUiBuilders,
    );
    final agent = Agent(
      model: device.model,
      store: store,
      tools: [...demoTools(device), ui.tool()],
      instructions:
          'You are a helpful assistant running on the device. Answer general '
          'questions yourself. Use the tools whenever the user asks about '
          'the time or about their notes, and render_ui when they ask to '
          'see or change a form, card, list or screen, including its '
          'colors.',
      options: const GenerationOptions(maxOutputTokens: 900),
      budget: ContextBudget(maxTokens: 3000, counter: device.counter),
    );
    agent.prepare(sessionId: _session).ignore();
    return ChatController(
      agent: agent,
      sessionId: _session,
      ui: ui,
      history: [
        for (final MessageRecord(:message)
            in records.whereType<MessageRecord>())
          message,
      ],
    );
  }

  Future<void> _restart() async {
    if (_restarting) return;
    _restarting = true;
    final old = await _chat;
    await old.stop();
    await widget.device.forget(_session);
    if (!mounted) return;
    setState(() {
      _chat = _open();
    });
    await WidgetsBinding.instance.endOfFrame;
    await old.dispose();
    _restarting = false;
  }

  @override
  void dispose() {
    _chat.then((chat) => chat.dispose()).ignore();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<ChatController>(
    future: _chat,
    builder: (context, snapshot) {
      final chat = snapshot.data;
      if (chat == null) return const Center(child: CircularProgressIndicator());
      return Column(
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: _restart,
              icon: const Icon(Icons.refresh),
              label: const Text('New chat'),
            ),
          ),
          Expanded(
            child: ChatView(controller: chat, hint: 'Ask the model'),
          ),
        ],
      );
    },
  );
}
