import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';
import 'package:web/web.dart' as web;

/// Triggers a browser download for the given PDF bytes.
Future<void> saveAndOpenPdf(Uint8List bytes, String fileName) async {
  final List<web.BlobPart> parts = [bytes.toJS];
  final blob = web.Blob(
    parts.toJS,
    web.BlobPropertyBag(type: 'application/pdf'),
  );
  final url = web.URL.createObjectURL(blob);
  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = fileName
    ..style.display = 'none';

  web.document.body?.appendChild(anchor);
  anchor.click();
  anchor.remove();

  // Delay revoking so the browser finishes initiating the download.
  unawaited(Future.delayed(const Duration(seconds: 5), () {
    web.URL.revokeObjectURL(url);
  }));
}

