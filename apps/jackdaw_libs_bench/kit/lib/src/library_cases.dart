/// How one library does each case. Every case returns the text of the
/// answer, which is checked.
final class LibraryCases {
  /// Creates the cases of a library.
  const new({required this.stream, required this.tools});

  /// Sends one question and reads the streamed answer to its end.
  final Future<String> Function() Function(Uri baseUrl) stream;

  /// Runs the agent of the library until the model stops asking for the
  /// tool. [Function] is called for every use of the tool.
  final Future<String> Function() Function(Uri baseUrl, void Function() used)
  tools;
}
