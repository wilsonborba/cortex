import 'file_picker_stub.dart'
    if (dart.library.js_interop) 'file_picker_web.dart'
    if (dart.library.io) 'file_picker_io.dart'
    as impl;

/// A file the user picked: name, content type and bytes.
typedef PickedFile = ({String name, String contentType, List<int> bytes});

/// A selected attachment exceeds the backend's per-file upload limit.
class AttachmentTooLargeException implements Exception {}

/// Opens the platform file picker and returns the selected file bytes.
Future<List<PickedFile>> pickFiles() => impl.pickFiles();

/// Android may identify DOCX by its ZIP signature and browsers may omit a MIME.
String? remoteAttachmentType(PickedFile file) {
  final type = file.contentType.toLowerCase().split(';').first.trim();
  if (type.startsWith('image/') || type.startsWith('text/')) return type;
  const docx =
      'application/vnd.openxmlformats-officedocument.wordprocessingml.document';
  if (type == 'application/pdf' || type == docx) return type;
  final ext = file.name.toLowerCase().split('.').last;
  return switch (ext) {
    'pdf' => 'application/pdf',
    'docx' => docx,
    'txt' || 'md' || 'markdown' || 'csv' || 'tsv' || 'log' => 'text/plain',
    'jpg' || 'jpeg' => 'image/jpeg',
    'png' || 'webp' || 'bmp' || 'gif' || 'heic' || 'heif' => 'image/$ext',
    _ => null,
  };
}
