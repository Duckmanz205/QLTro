import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import '../logic/auth/auth_service.dart';
import 'api_constants.dart';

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

  throw Exception('Lỗi tải ảnh lên máy chủ (${response.statusCode})');
}

