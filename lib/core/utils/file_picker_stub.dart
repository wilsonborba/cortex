import 'file_picker.dart';

Future<List<PickedFile>> pickFiles() async => const [];

Future<void> saveAttachment(String name, String mime, List<int> bytes) async =>
    throw UnsupportedError('File downloads unavailable');
