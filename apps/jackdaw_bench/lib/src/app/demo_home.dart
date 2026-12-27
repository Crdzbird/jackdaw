import 'package:flutter/material.dart';
import 'package:jackdaw_bench/src/app/demo_home_state.dart';
import 'package:jackdaw_bench/src/app/device/demo_device.dart';

/// The demo once the model is loaded: an agent chat, a
/// generative UI studio and a raw playground.
class DemoHome extends StatefulWidget {
  const new({required this.device, super.key});

  /// The loaded model and where the demo keeps things.
  final DemoDevice device;

  @override
  State<DemoHome> createState() => DemoHomeState();
}
