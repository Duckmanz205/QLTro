import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../logic/auth/auth_service.dart';
import 'api_constants.dart';

const int maxImageUploadBytes = 10 * 1024 * 1024; // 10 MB

const Set<String> allowedImageExtensions = {
  'jpg',
  'jpeg',
  'png',
  'gif',
  'webp',
};

/// Validates image file extension, size (<= 10 MB), and binary magic bytes.
/// Returns `null` if valid, or a Vietnamese error message otherwise.
String? validateImageFile(String fileName, List<int> bytes) {
  if (bytes.isEmpty) {
    return 'Tệp ảnh đang trống hoặc không hợp lệ.';
  }
  if (bytes.length > maxImageUploadBytes) {
    return 'Kích thước tệp ảnh tối đa là 10 MB.';
  }

  final dotIndex = fileName.lastIndexOf('.');
  final extension = dotIndex >= 0 && dotIndex < fileName.length - 1
      ? fileName.substring(dotIndex + 1).toLowerCase().trim()
      : '';

  if (!allowedImageExtensions.contains(extension)) {
    return 'Định dạng tệp không hợp lệ. Chỉ cho phép tệp ảnh (.jpg, .jpeg, .png, .gif, .webp).';
  }

  if (!_isKnownImageSignature(bytes)) {
    return 'Nội dung tệp không phải là ảnh hợp lệ (.jpg, .jpeg, .png, .gif, .webp).';
  }

  return null;
}

bool _isKnownImageSignature(List<int> bytes) {
  final length = bytes.length;
  final isJpeg = length >= 3 &&
      bytes[0] == 0xFF &&
      bytes[1] == 0xD8 &&
      bytes[2] == 0xFF;
  final isPng = length >= 8 &&
      bytes[0] == 0x89 &&
      bytes[1] == 0x50 &&
      bytes[2] == 0x4E &&
      bytes[3] == 0x47 &&
      bytes[4] == 0x0D &&
      bytes[5] == 0x0A &&
      bytes[6] == 0x1A &&
      bytes[7] == 0x0A;
  final isGif = length >= 6 &&
      bytes[0] == 0x47 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x38 &&
      (bytes[4] == 0x37 || bytes[4] == 0x39) &&
      bytes[5] == 0x61;
  final isWebp = length >= 12 &&
      bytes[0] == 0x52 &&
      bytes[1] == 0x49 &&
      bytes[2] == 0x46 &&
      bytes[3] == 0x46 &&
      bytes[8] == 0x57 &&
      bytes[9] == 0x45 &&
      bytes[10] == 0x42 &&
      bytes[11] == 0x50;

  return isJpeg || isPng || isGif || isWebp;
}

/// Extracts a readable error message from an upload endpoint response.
String extractUploadErrorMessage(http.Response response, String fallback) {
  final raw = response.body.trim();
  if (raw.isEmpty) {
    return '$fallback (${response.statusCode})';
  }
  try {
    final decoded = jsonDecode(raw);
    return AuthService.extractErrorMessage(decoded, fallback: raw);
  } on FormatException {
    return raw;
  }
}

/// Cross-platform helper for uploading an [XFile] via multipart/form-data using bytes.
Future<String> uploadPickedImage({
  required String endpointPath,
  required XFile pickedFile,
  String fieldName = 'file',
}) async {
  final bytes = await pickedFile.readAsBytes();
  final fileName = pickedFile.name.isNotEmpty
      ? pickedFile.name
      : 'upload_${DateTime.now().millisecondsSinceEpoch}.jpg';

  final validationError = validateImageFile(fileName, bytes);
  if (validationError != null) {
    throw Exception(validationError);
  }

  final uri = Uri.parse('${ApiConstants.baseUrl}$endpointPath');
  final request = http.MultipartRequest('POST', uri);

  final token = await AuthService().getToken();
  if (token != null) {
    request.headers['Authorization'] = 'Bearer $token';
  }

  request.files.add(
    http.MultipartFile.fromBytes(fieldName, bytes, filename: fileName),
  );

  final streamedResponse = await request.send();
  final response = await http.Response.fromStream(streamedResponse);

  if (response.statusCode == 200 || response.statusCode == 201) {
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final url = data['url'] as String?;
    if (url != null && url.isNotEmpty) {
      return url;
    }
    throw Exception('Phản hồi máy chủ không chứa URL tệp tin.');
  }

  throw Exception(
    extractUploadErrorMessage(
      response,
      'Lỗi tải ảnh lên máy chủ (${response.statusCode})',
    ),
  );
}
