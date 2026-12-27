import 'package:flutter/material.dart';
import 'package:jackdaw_bench/src/app/device/demo_device.dart';
import 'package:jackdaw_bench/src/app/playground_view_state.dart';

/// Raw generation: prompt box, streamed answer, stop button, JSON mode
/// switch and timings.
class PlaygroundView extends StatefulWidget {
  const new({required this.device, super.key});

  /// The model that answers.
  final DemoDevice device;

  @override
  State<PlaygroundView> createState() => PlaygroundViewState();
}
