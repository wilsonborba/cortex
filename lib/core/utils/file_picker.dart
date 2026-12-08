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

Future<void> saveAttachment(String name, String mime, List<int> bytes) =>
    impl.saveAttachment(
      name.split(RegExp(r'[/\\]')).last.replaceAll(RegExp(r'[\x00-\x1f]'), '_'),
      mime,
      bytes,
    );
