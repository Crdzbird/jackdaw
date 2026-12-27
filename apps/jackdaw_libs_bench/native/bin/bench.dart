import 'package:libs_bench_kit/libs_bench_kit.dart';
import 'package:libs_bench_native/native_library.dart';

/// Times jackdaw_native.
Future<void> main(List<String> args) => runLocal(args, NativeLibrary.open);
