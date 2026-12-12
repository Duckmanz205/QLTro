import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:trosmart/shared/upload_helper.dart';

void main() {
  group('validateImageFile', () {
    test('accepts valid PNG, JPEG, GIF, and WEBP headers with allowed extensions', () {
      final png = [0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00];
      final jpg = [0xFF, 0xD8, 0xFF, 0xE0, 0x00, 0x10];
      final gif = [0x47, 0x49, 0x46, 0x38, 0x39, 0x61, 0x01, 0x00];
      final webp = [
        0x52, 0x49, 0x46, 0x46,
        0x24, 0x00, 0x00, 0x00,
        0x57, 0x45, 0x42, 0x50,
      ];

      expect(validateImageFile('photo.png', png), isNull);
      expect(validateImageFile('photo.jpg', jpg), isNull);
      expect(validateImageFile('photo.JPEG', jpg), isNull);
      expect(validateImageFile('anim.gif', gif), isNull);
      expect(validateImageFile('room.webp', webp), isNull);
    });

    test('rejects .txt and other non-image files', () {
      final txtBytes = utf8.encode('plain text content');
      expect(validateImageFile('notes.txt', txtBytes), isNotNull);
      expect(validateImageFile('doc.pdf', utf8.encode('%PDF-1.4')), isNotNull);
      expect(validateImageFile('noextension', [0xFF, 0xD8, 0xFF]), isNotNull);
    });

    test('rejects spoofed text file renamed to .png or .jpg', () {
      final fakeBytes = utf8.encode('not actually an image');
      expect(validateImageFile('fake.png', fakeBytes), isNotNull);
      expect(validateImageFile('fake.jpg', fakeBytes), isNotNull);
    });

    test('rejects empty files and files exceeding 10 MB', () {
      expect(validateImageFile('empty.png', const []), isNotNull);
      final oversized = List<int>.filled(maxImageUploadBytes + 1, 0);
      oversized[0] = 0xFF;
      oversized[1] = 0xD8;
      oversized[2] = 0xFF;
      expect(validateImageFile('huge.jpg', oversized), isNotNull);
    });
  });
}

