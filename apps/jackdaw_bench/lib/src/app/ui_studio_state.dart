import 'package:flutter/material.dart';
import 'package:jackdaw_bench/src/app/describe_build.dart';
import 'package:jackdaw_bench/src/app/genui_renderer.dart';
import 'package:jackdaw_bench/src/app/jackdaw_renderer.dart';
import 'package:jackdaw_bench/src/app/studio_renderer.dart';
import 'package:jackdaw_bench/src/app/studio_request.dart';
import 'package:jackdaw_bench/src/app/ui_studio.dart';
import 'package:jackdaw_bench/src/app/ui_studio_bar.dart';

const String _ready = 'Describe a form, card, list or screen.';

/// State of [UiStudio]: each request gets a fresh renderer, and earlier
/// requests go with it, so a follow-up changes the screen.
class UiStudioState extends State<UiStudio> {
  final TextEditingController _prompt = TextEditingController(
    text: firstStudioPrompt,
  );
  List<String> _asked = [];
  StudioRenderer? _renderer;
  bool _official = false;
  String _status = _ready;
  bool _busy = false;

  @override
  void dispose() {
    _renderer?.dispose();
    _prompt.dispose();
    super.dispose();
  }

  void _snack(String text) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

  Future<void> _build() async {
    if (_prompt.text.trim().isEmpty) {
      return setState(() => _status = _ready);
    }
    final renderer = _official
        ? GenuiRenderer(_snack)
        : JackdawRenderer(_snack);
    setState(() {
      _busy = true;
      _status = _asked.isEmpty
          ? 'Generating... The first screen takes longest.'
          : 'Generating...';
    });
    try {
      final status = await _generate(renderer);
      if (!mounted) return renderer.dispose();
      _show(renderer, status);
    } on Object catch (error) {
      renderer.dispose();
      final reason = '$error'.split('\n').first;
      if (mounted) _show(_renderer, 'The model stopped: $reason');
    }
  }

  Future<String> _generate(StudioRenderer renderer) async {
    final text = _prompt.text;
    final asked = _asked.lastOrNull == text ? _asked : [..._asked, text];
    final watch = Stopwatch()..start();
    final problems = await renderer.generate(
      widget.model,
      studioRequest(asked),
    );
    _asked = asked;
    if (problems.every((p) => p.warning)) await widget.onBuilt?.call();
    return describeBuild(problems, watch.elapsed);
  }

  void _switch(bool official) {
    _official = official;
    _show(null, _asked.isEmpty ? _ready : 'Press Build to draw it here.');
  }

  void _reset() {
    _asked = [];
    _show(null, _ready);
  }

  void _show(StudioRenderer? renderer, String status) {
    final old = _renderer;
    setState(() {
      _busy = false;
      _renderer = renderer;
      _status = status;
    });
    if (identical(old, renderer)) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => old?.dispose());
  }

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        UiStudioBar(
          prompt: _prompt,
          status: _status,
          busy: _busy,
          official: _official,
          onOfficial: _switch,
          onBuild: _build,
          onReset: _reset,
        ),
        const SizedBox(height: 8),
        Expanded(child: _renderer?.view() ?? const SizedBox.shrink()),
      ],
    ),
  );
}
