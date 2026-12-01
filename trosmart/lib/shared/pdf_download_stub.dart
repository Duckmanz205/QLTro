import 'dart:typed_data';

/// Fallback implementation when neither Web nor IO libraries are available.
Future<void> saveAndOpenPdf(Uint8List bytes, String fileName) {
  throw UnsupportedError('PDF download is not supported on this platform.');
}

