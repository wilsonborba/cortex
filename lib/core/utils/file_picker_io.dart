import 'dart:typed_data';

import 'package:file_picker/file_picker.dart' as native_picker;
import 'package:mime/mime.dart';

import 'file_picker.dart';

const _maxAttachmentBytes = 25 * 1024 * 1024;

Future<List<PickedFile>> pickFiles() async {
  final selection = await native_picker.FilePicker.platform.pickFiles(
    type: native_picker.FileType.any,
    allowMultiple: true,
    withData: false,
    withReadStream: true,
  );
  if (selection == null || selection.files.isEmpty) return const [];

  final picked = <PickedFile>[];
  for (final file in selection.files) {
    if (file.size > _maxAttachmentBytes) {
      throw AttachmentTooLargeException();
    }
    final stream = file.readStream;
    if (stream == null) throw StateError('Native picker returned no stream.');

    final builder = BytesBuilder(copy: false);
    var byteCount = 0;
    await for (final chunk in stream) {
      if (byteCount + chunk.length > _maxAttachmentBytes) {
        throw AttachmentTooLargeException();
      }
      builder.add(chunk);
      byteCount += chunk.length;
    }
    final bytes = builder.takeBytes();
    picked.add((
      name: file.name,
      contentType:
          lookupMimeType(file.name, headerBytes: bytes) ??
          'application/octet-stream',
      bytes: bytes,
    ));
  }
  return picked;
}
