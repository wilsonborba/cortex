import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;
import 'file_picker.dart';

Future<List<PickedFile>> pickFiles() async {
  final input = web.HTMLInputElement()
    ..type = 'file'
    ..multiple = true;
  // A detached input can be collected before its change event on some
  // browsers, so it stays hidden in the page while the picker is open.
  input.style.display = 'none';
  web.document.body?.append(input);
  final picked = Completer<List<PickedFile>>();
  input.oncancel = (web.Event _) {
    if (!picked.isCompleted) picked.complete(const []);
  }.toJS;
  input.onchange = (web.Event _) {
    final list = input.files;
    if (list == null) return picked.complete(const []);
    if (List.generate(
      list.length,
      (i) => list.item(i)!,
    ).any((f) => f.size > 25 * 1024 * 1024)) {
      picked.completeError(AttachmentTooLargeException());
      return;
    }
    final futures = <Future<PickedFile>>[];
    for (var i = 0; i < list.length; i++) {
      final file = list.item(i)!;
      futures.add(
        file.arrayBuffer().toDart.then(
          (b) => (
            name: file.name,
            contentType: file.type.isEmpty
                ? 'application/octet-stream'
                : file.type,
            bytes: Uint8List.view(b.toDart).toList(),
          ),
        ),
      );
    }
    Future.wait(futures).then(picked.complete, onError: picked.completeError);
  }.toJS;
  input.click();
  return picked.future.whenComplete(() => input.remove());
}

Future<void> saveAttachment(String name, String mime, List<int> bytes) async {
  final blob = web.Blob(
    [Uint8List.fromList(bytes).toJS].toJS,
    web.BlobPropertyBag(type: mime),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.HTMLAnchorElement()
    ..href = url
    ..download = name;
  anchor.click();
  Timer(const Duration(minutes: 1), () => web.URL.revokeObjectURL(url));
}
