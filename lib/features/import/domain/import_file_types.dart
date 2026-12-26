import 'package:file_selector/file_selector.dart';

/// L2-156: one file format the import screen offers, with the name each
/// platform's file window knows it by. The window only narrows the choice;
/// what a file is, is judged by its content after picking.
class ImportFileType {
  const ImportFileType({
    required this.extension,
    required this.mimeTypes,
    required this.uniformTypeIdentifier,
  });

  /// Without the dot. Read by Android, macOS, Windows and Linux.
  final String extension;

  /// Read by Android, where the app that holds the file names its type:
  /// a table is called by more than one name there.
  final List<String> mimeTypes;

  /// The only thing iOS reads; a group without one throws and no window
  /// opens. A format the system has no identifier for takes `public.data`
  /// (any file), so that it can still be picked.
  final String uniformTypeIdentifier;
}

const kImportFileTypes = [
  ImportFileType(
    extension: 'csv',
    mimeTypes: [
      'text/csv',
      'text/comma-separated-values',
      'application/csv',
      'application/vnd.ms-excel',
    ],
    uniformTypeIdentifier: 'public.comma-separated-values-text',
  ),
  ImportFileType(
    extension: 'zip',
    mimeTypes: ['application/zip', 'application/x-zip-compressed'],
    uniformTypeIdentifier: 'public.zip-archive',
  ),
  ImportFileType(
    extension: 'txt',
    mimeTypes: ['text/plain'],
    uniformTypeIdentifier: 'public.plain-text',
  ),
  ImportFileType(
    extension: 'pdf',
    mimeTypes: ['application/pdf'],
    uniformTypeIdentifier: 'com.adobe.pdf',
  ),
];

/// The journal of Day One, taken out of its archive. Only the file sources
/// of the strip read it, so it is offered only while they are on.
const kImportJsonFileType = ImportFileType(
  extension: 'json',
  mimeTypes: ['application/json'],
  uniformTypeIdentifier: 'public.json',
);

/// What an Android app says of a file whose type it does not know; without
/// it such a file is grey in the window and can not be chosen.
const _unknownMimeType = 'application/octet-stream';

/// The one group handed to the file window.
XTypeGroup importTypeGroup({required bool withSources}) {
  final types = [...kImportFileTypes, if (withSources) kImportJsonFileType];
  return XTypeGroup(
    label: 'import',
    extensions: [for (final t in types) t.extension],
    mimeTypes: [for (final t in types) ...t.mimeTypes, _unknownMimeType],
    uniformTypeIdentifiers: [for (final t in types) t.uniformTypeIdentifier],
  );
}
