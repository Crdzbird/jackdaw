import 'package:flutter/material.dart';

/// The box the user writes a request to the model in.
class PromptField extends StatelessWidget {
  /// Creates a box named [label] that edits [controller].
  const new({required this.controller, required this.label, super.key});

  /// Holds what the user wrote.
  final TextEditingController controller;

  /// What the box is for.
  final String label;

  @override
  Widget build(BuildContext context) => TextField(
    controller: controller,
    maxLines: 3,
    minLines: 1,
    decoration: InputDecoration(
      labelText: label,
      border: const OutlineInputBorder(),
    ),
  );
}
