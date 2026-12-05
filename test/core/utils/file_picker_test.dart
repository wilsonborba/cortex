import 'dart:typed_data';

import 'package:cortex/core/utils/file_picker.dart';
import 'package:file_picker/file_picker.dart' as native_picker;
import 'package:flutter_test/flutter_test.dart';

class _PlatformPicker extends native_picker.FilePicker {
  _PlatformPicker(this.result);

  final native_picker.FilePickerResult? result;
  int calls = 0;
  native_picker.FileType? type;
  bool? allowMultiple;
  bool? withData;
  bool? withReadStream;

  @override
  Future<native_picker.FilePickerResult?> pickFiles({
    String? dialogTitle,
    String? initialDirectory,
    native_picker.FileType type = native_picker.FileType.any,
    List<String>? allowedExtensions,
    Function(native_picker.FilePickerStatus)? onFileLoading,
    bool allowCompression = true,
    int compressionQuality = 30,
    bool allowMultiple = false,
    bool withData = false,
    bool withReadStream = false,
    bool lockParentWindow = false,
    bool readSequential = false,
  }) async {
    calls++;
    this.type = type;
    this.allowMultiple = allowMultiple;
    this.withData = withData;
    this.withReadStream = withReadStream;
    return result;
  }
}

void main() {
  test('default native picker routes through file_picker with bytes', () async {
    final bytes = Uint8List.fromList(const [0x25, 0x50, 0x44, 0x46]);
    final picker = _PlatformPicker(
      native_picker.FilePickerResult([
        native_picker.PlatformFile(
          name: 'notes.pdf',
          path: '/fixture/private/notes.pdf',
          size: bytes.length,
          readStream: Stream.value(bytes),
        ),
      ]),
    );
    native_picker.FilePicker.platform = picker;
    addTearDown(() {
      native_picker.FilePicker.platform = native_picker.FilePickerIO();
    });

    final picked = await pickFiles();

    expect(picker.calls, 1);
    expect(picker.type, native_picker.FileType.any);
    expect(picker.allowMultiple, isTrue);
    expect(picker.withData, isFalse);
    expect(picker.withReadStream, isTrue);
    expect(picked, hasLength(1));
    expect(picked.single.name, 'notes.pdf');
    expect(picked.single.contentType, 'application/pdf');
    expect(picked.single.bytes, bytes);
    expect(picked.single.toString(), isNot(contains('/fixture/private')));
  });

  test('native picker cancellation returns no files', () async {
    native_picker.FilePicker.platform = _PlatformPicker(null);
    addTearDown(() {
      native_picker.FilePicker.platform = native_picker.FilePickerIO();
    });

    expect(await pickFiles(), isEmpty);
  });

  test(
    'native picker rejects oversize metadata before reading file bytes',
    () async {
      final picker = _PlatformPicker(
        native_picker.FilePickerResult([
          native_picker.PlatformFile(
            name: 'large.pdf',
            size: 25 * 1024 * 1024 + 1,
            readStream: Stream<List<int>>.error(StateError('must not read')),
          ),
        ]),
      );
      native_picker.FilePicker.platform = picker;
      addTearDown(() {
        native_picker.FilePicker.platform = native_picker.FilePickerIO();
      });

      await expectLater(
        pickFiles(),
        throwsA(isA<AttachmentTooLargeException>()),
      );
    },
  );

  test(
    'native picker bounds streamed bytes when reported size is smaller',
    () async {
      final picker = _PlatformPicker(
        native_picker.FilePickerResult([
          native_picker.PlatformFile(
            name: 'large.pdf',
            size: 1,
            readStream: Stream.value(Uint8List(25 * 1024 * 1024 + 1)),
          ),
        ]),
      );
      native_picker.FilePicker.platform = picker;
      addTearDown(() {
        native_picker.FilePicker.platform = native_picker.FilePickerIO();
      });

      await expectLater(
        pickFiles(),
        throwsA(isA<AttachmentTooLargeException>()),
      );
    },
  );
}
