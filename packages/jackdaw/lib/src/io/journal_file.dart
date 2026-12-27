import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

const _newline = 0x0A;

/// Reads the lines of a journal, and the text after the last line break,
/// which a process killed mid-write may have left unfinished.
Future<(List<String> lines, String rest)> readJournal(File file) async {
  final bytes = await file.readAsBytes();
  final end = bytes.lastIndexOf(_newline) + 1;
  final lines = utf8.decode(Uint8List.sublistView(bytes, 0, end));
  return (const LineSplitter().convert(lines), _text(bytes, end));
}

/// Opens [file] to append to, creating its folder when missing.
Future<RandomAccessFile> openJournal(File file) async {
  try {
    return await file.open(mode: FileMode.append);
  } on PathNotFoundException {
    await file.parent.create(recursive: true);
    return await file.open(mode: FileMode.append);
  }
}

/// Makes the open [journal] end with a line break, so the next line starts
/// on its own: text after the last one is kept when [isWhole] and removed
/// when it is the torn end of an interrupted write.
void endLastLine(
  RandomAccessFile journal, {
  required bool Function(String line) isWhole,
}) {
  final length = journal.lengthSync();
  if (length == 0) return;
  journal.setPositionSync(length - 1);
  if (journal.readByteSync() == _newline) return;
  journal.setPositionSync(0);
  final bytes = journal.readSync(length);
  final start = bytes.lastIndexOf(_newline) + 1;
  if (isWhole(_text(bytes, start))) {
    journal.writeByteSync(_newline);
    return;
  }
  journal
    ..truncateSync(start)
    ..setPositionSync(start);
}

String _text(Uint8List bytes, int start) =>
    utf8.decode(Uint8List.sublistView(bytes, start), allowMalformed: true);
