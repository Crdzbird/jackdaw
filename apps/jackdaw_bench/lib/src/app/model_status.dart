import 'package:flutter/material.dart';

/// What the demo shows before the model is ready: the download, the
/// load, or what went wrong with a way to try again.
class ModelStatus extends StatelessWidget {
  const new({
    required this.text,
    required this.done,
    required this.error,
    required this.onRetry,
    super.key,
  });

  /// What is happening.
  final String text;

  /// How much of it is done, from 0 to 1, if known.
  final double? done;

  /// Why the model could not be loaded, if it could not.
  final Object? error;

  /// Starts again after an error.
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final failure = error;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            failure == null ? text : 'Could not get the model: $failure',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (failure == null) LinearProgressIndicator(value: done),
          if (failure != null)
            FilledButton(onPressed: onRetry, child: const Text('Try again')),
        ],
      ),
    );
  }
}
