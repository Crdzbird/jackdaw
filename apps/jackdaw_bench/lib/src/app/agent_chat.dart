import 'package:flutter/material.dart';
import 'package:jackdaw_bench/src/app/agent_chat_state.dart';
import 'package:jackdaw_bench/src/app/device/demo_device.dart';

/// A multi-turn chat with an agent over the on-device model, using the
/// jackdaw_flutter widgets; it can also show the forms and cards the agent
/// builds. On a phone or a desktop the session is a file, so it survives an
/// app restart.
class AgentChat extends StatefulWidget {
  const new({required this.device, super.key});

  /// The model, and where the chat is kept.
  final DemoDevice device;

  @override
  State<AgentChat> createState() => AgentChatState();
}
