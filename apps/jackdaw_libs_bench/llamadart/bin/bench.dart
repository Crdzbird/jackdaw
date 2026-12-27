import 'package:libs_bench_kit/libs_bench_kit.dart';
import 'package:libs_bench_llamadart/llamadart_library.dart';

/// Times llamadart.
Future<void> main(List<String> args) => runLocal(args, LlamadartLibrary.open);
