import 'dart:io';

/// Returns the folder with the C++ sources of `libjackdaw`: [chosen] when
/// given, or the one next to the packages in a checkout of the repository.
///
/// Packages from pub.dev do not hold the sources, so without [chosen] they
/// fail here with a message that says what to do.
Uri nativeSource(Uri packageRoot, Uri? chosen) {
  final source = Directory.fromUri(
    chosen ?? packageRoot.resolve('../../native/'),
  );
  if (File('${source.path}/CMakeLists.txt').existsSync()) return source.uri;
  throw UnsupportedError(
    'No sources of libjackdaw in ${source.path}. Clone '
    'https://github.com/Crdzbird/jackdaw and set the user define '
    '"jackdaw_native: source" to its native folder.',
  );
}
