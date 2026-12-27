import 'package:flutter/material.dart';
import 'package:jackdaw/jackdaw.dart';
import 'package:jackdaw_bench/src/app/demo_catalog.dart';
import 'package:jackdaw_bench/src/app/demo_home.dart';
import 'package:jackdaw_bench/src/app/device/demo_device.dart';
import 'package:jackdaw_bench/src/app/device/open_device.dart';
import 'package:jackdaw_bench/src/app/model_loader.dart';
import 'package:jackdaw_bench/src/app/model_status.dart';

const (String, double?) _loading = ('Loading the model...', null);

/// State of [ModelLoader]. Opens the model where the demo runs, then keeps
/// it for the life of the app.
class ModelLoaderState extends State<ModelLoader> {
  late Future<DemoDevice> _device = _load();
  (String, double?) _status = _loading;

  Future<DemoDevice> _load() async {
    final device = await openDevice((text, done) {
      if (mounted) setState(() => _status = (text, done));
    });
    gbnfGrammar(demoCatalog.schemas.tree);
    return device;
  }

  void _retry() => setState(() {
    _status = _loading;
    _device = _load();
  });

  @override
  Widget build(BuildContext context) => FutureBuilder<DemoDevice>(
    future: _device,
    builder: (context, snapshot) {
      if (snapshot.data case final device?) return DemoHome(device: device);
      return Scaffold(
        appBar: AppBar(title: const Text('jackdaw on device')),
        body: Center(
          child: ModelStatus(
            text: _status.$1,
            done: _status.$2,
            error: snapshot.error,
            onRetry: _retry,
          ),
        ),
      );
    },
  );
}
