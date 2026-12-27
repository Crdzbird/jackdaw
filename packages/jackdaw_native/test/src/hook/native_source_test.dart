@TestOn('vm')
library;

import 'dart:io';

import 'package:jackdaw_native/src/hook/native_source.dart';
import 'package:test/test.dart';

void main() {
  late Directory root;

  setUp(() => root = Directory.systemTemp.createTempSync('jackdaw_source'));
  tearDown(() => root.deleteSync(recursive: true));

  Uri folder(String name) {
    File('${root.path}/$name/CMakeLists.txt').createSync(recursive: true);
    return Directory('${root.path}/$name').uri;
  }

  test('a checkout holds the sources next to the packages', () {
    final native = folder('native');
    final package = root.uri.resolve('packages/jackdaw_native/');
    Directory.fromUri(package).createSync(recursive: true);
    expect(nativeSource(package, null).path, native.path);
  });

  test('a chosen folder wins', () {
    folder('native');
    final other = folder('other');
    expect(nativeSource(root.uri, other).path, other.path);
  });

  test('a package without sources says what to do', () {
    expect(
      () => nativeSource(root.uri.resolve('a/b/'), null),
      throwsA(
        isA<UnsupportedError>().having(
          (e) => e.message,
          'message',
          contains('jackdaw_native: source'),
        ),
      ),
    );
  });
}
