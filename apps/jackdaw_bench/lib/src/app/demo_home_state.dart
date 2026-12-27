import 'package:flutter/material.dart';
import 'package:jackdaw_bench/src/app/agent_chat.dart';
import 'package:jackdaw_bench/src/app/demo_home.dart';
import 'package:jackdaw_bench/src/app/playground_view.dart';
import 'package:jackdaw_bench/src/app/ui_studio.dart';

/// State of [DemoHome]: which tab is shown. After the first screen the UI
/// tab builds, the processed prompt is saved, and opening the tab loads it
/// instead of processing the long UI prompt again.
class DemoHomeState extends State<DemoHome> {
  int _tab = 0;

  void _open(int tab) {
    if (tab == 1 && _tab != 1) widget.device.recallPrompt().ignore();
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('jackdaw on device')),
    body: IndexedStack(
      index: _tab,
      children: [
        AgentChat(device: widget.device),
        UiStudio(model: widget.device.model, onBuilt: widget.device.keepPrompt),
        PlaygroundView(device: widget.device),
      ],
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: _tab,
      onDestinationSelected: _open,
      destinations: const [
        NavigationDestination(icon: Icon(Icons.forum_outlined), label: 'Chat'),
        NavigationDestination(
          icon: Icon(Icons.dashboard_customize_outlined),
          label: 'UI',
        ),
        NavigationDestination(icon: Icon(Icons.tune), label: 'Playground'),
      ],
    ),
  );
}
