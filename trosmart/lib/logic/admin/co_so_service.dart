import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../models/admin/co_so_model.dart';
import '../../models/admin/co_so_detail_model.dart';
import '../../models/admin/manager_model.dart';
import 'package:image_picker/image_picker.dart';
import '../../models/admin/co_so_image_model.dart';
import '../../models/admin/tien_ich_model.dart';
import '../../shared/api_constants.dart';
import '../../shared/upload_helper.dart';
import '../auth/auth_service.dart';

class CoSoService {
  static const int maxTenCoSoLength = 255;
  static const int maxDiaChiLength = 500;

  String get baseUrl => ApiConstants.baseUrl;

  static String? _validateRequiredMaxLength(
    String? value, {
    required String emptyMessage,
    required int maxLength,
    required String fieldLabel,
  }) {
    final trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return emptyMessage;
    }
    if (trimmed.length > maxLength) {
      return '$fieldLabel tối đa $maxLength ký tự';
    }
    return null;
  }

  /// Validates facility name is non-empty and at most 255 characters after trimming.
  static String? validateTenCoSo(String? value) => _validateRequiredMaxLength(
        value,
        emptyMessage: 'Vui lòng nhập tên cơ sở',
        maxLength: maxTenCoSoLength,
        fieldLabel: 'Tên cơ sở',
      );

  /// Validates facility address is non-empty and at most 500 characters after trimming.
  static String? validateDiaChi(String? value) => _validateRequiredMaxLength(
        value,
        emptyMessage: 'Vui lòng nhập địa chỉ',
        maxLength: maxDiaChiLength,
        fieldLabel: 'Địa chỉ',
      );

  String _extractErrorMessage(http.Response response, String fallback) {
    if (response.body.trim().isEmpty) {
      return '$fallback (Status: ${response.statusCode})';
    }
    try {
      final decoded = jsonDecode(response.body);
      return AuthService.extractErrorMessage(decoded, fallback: response.body);
    } on FormatException {
      return response.body;
    }
  }

  Future<Map<String, String>> _getHeaders({bool isJson = false}) async {
    final token = await AuthService().getToken();
    final headers = <String, String>{};
    if (isJson) {
      headers['Content-Type'] = 'application/json';
    }
    if (token != null) {
      headers['Authorization'] = 'Bearer $token';
    }
    return headers;
  }

  Future<List<ManagerModel>> getManagers() async {
    final uri = Uri.parse('$baseUrl/CoSo/managers');

    final response = await http.get(uri, headers: await _getHeaders());

    if (response.statusCode != 200) {
      throw Exception(
        'Không tải được danh sách quản lý. '
        'Status: ${response.statusCode}, Body: ${response.body}',
      );
    }

    final List data = jsonDecode(response.body);
    return data.map((item) => ManagerModel.fromJson(item)).toList();
  }

  Future<List<CoSoDashboardModel>> getDashboard({int? maQuanLy}) async {
    final uri = maQuanLy == null
        ? Uri.parse('$baseUrl/CoSo/dashboard')
        : Uri.parse('$baseUrl/CoSo/dashboard?maQuanLy=$maQuanLy');

    final response = await http.get(uri, headers: await _getHeaders());

    if (response.statusCode != 200) {
      throw Exception(
        'Không tải được danh sách cơ sở. '
        'Status: ${response.statusCode}, Body: ${response.body}',
      );
    }

    final List data = jsonDecode(response.body);

    return data
        .map((item) => CoSoDashboardModel.fromJson(item))
        .toList();
  }

  Future<CoSoDetailModel> getDetail(int id) async {
    final uri = Uri.parse('$baseUrl/CoSo/$id');

    final response = await http.get(uri, headers: await _getHeaders());

    if (response.statusCode != 200) {
      throw Exception(
        'Không tải được chi tiết cơ sở. '
        'Status: ${response.statusCode}, Body: ${response.body}',
      );
    }

    final data = jsonDecode(response.body);
    return CoSoDetailModel.fromJson(data);
  }

  Future<int> createCoSo({
    required String tenCoSo,
    required String diaChi,
    required String loaiHinh,
    String? moTa,
    int? maQuanLy,
    double? latitude,
    double? longitude,
    List<int> maTienIchIds = const [],
  }) async {
    final nameError = validateTenCoSo(tenCoSo);
    if (nameError != null) {
      throw Exception(nameError);
    }
    final addressError = validateDiaChi(diaChi);
    if (addressError != null) {
      throw Exception(addressError);
    }

    final uri = Uri.parse('$baseUrl/CoSo');

    final response = await http.post(
      uri,
      headers: await _getHeaders(isJson: true),
      body: jsonEncode({
        'tenCoSo': tenCoSo.trim(),
        'diaChi': diaChi.trim(),
        'loaiHinh': loaiHinh,
        'maQuanLy': maQuanLy,
        'moTa': moTa,
        'latitude': latitude,
        'longitude': longitude,
        'maTienIchIds': maTienIchIds,
      }),
    );

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception(
        _extractErrorMessage(response, 'Không thêm được cơ sở'),
      );
    }

    final data = jsonDecode(response.body);
    return data['maCoSo'] ?? data['MaCoSo'] ?? 0;
  }

  Future<void> updateCoSo({
    required int maCoSo,
    required String tenCoSo,
    required String diaChi,
    required String loaiHinh,
    String? moTa,
    int? maQuanLy,
    double? latitude,
    double? longitude,
    List<int> maTienIchIds = const [],
  }) async {
    final nameError = validateTenCoSo(tenCoSo);
    if (nameError != null) {
      throw Exception(nameError);
    }
    final addressError = validateDiaChi(diaChi);
    if (addressError != null) {
      throw Exception(addressError);
    }

    final uri = Uri.parse('$baseUrl/CoSo/$maCoSo');

    final response = await http.put(
      uri,
      headers: await _getHeaders(isJson: true),
      body: jsonEncode({
        'maCoSo': maCoSo,
        'tenCoSo': tenCoSo.trim(),
        'diaChi': diaChi.trim(),
        'loaiHinh': loaiHinh,
        'maQuanLy': maQuanLy,
        'moTa': moTa,
        'latitude': latitude,
        'longitude': longitude,
        'maTienIchIds': maTienIchIds,
      }),
    );

    if (response.statusCode != 200) {
      throw Exception(
        _extractErrorMessage(response, 'Không cập nhật được cơ sở'),
      );
    }
  }

  Future<void> deleteCoSo(int maCoSo) async {
    final uri = Uri.parse('$baseUrl/CoSo/$maCoSo');

    final response = await http.delete(uri, headers: await _getHeaders());

    if (response.statusCode != 200) {
      throw Exception(
        'Không xóa được cơ sở. '
        'Status: ${response.statusCode}, Body: ${response.body}',
      );
    }
  }

  Future<List<CoSoImageModel>> getCoSoImages(int maCoSo) async {
  final uri = Uri.parse('$baseUrl/CoSo/$maCoSo/images');

  final response = await http.get(uri, headers: await _getHeaders());

  if (response.statusCode != 200) {
    throw Exception(
      'Không tải được danh sách ảnh cơ sở. '
      'Status: ${response.statusCode}, Body: ${response.body}',
    );
  }

  final List data = jsonDecode(response.body);
  return data.map((e) => CoSoImageModel.fromJson(e)).toList();
}

Future<CoSoImageModel> uploadCoSoImage({
  required int maCoSo,
  required XFile file,
}) async {
  final bytes = await file.readAsBytes();
  final fileName = file.name.isNotEmpty ? file.name : 'upload.jpg';
  final validationError = validateImageFile(fileName, bytes);
  if (validationError != null) {
    throw Exception(validationError);
  }

  final uri = Uri.parse('$baseUrl/CoSo/$maCoSo/images');
  final request = http.MultipartRequest('POST', uri);
  final headers = await _getHeaders();
  request.headers.addAll(headers);

  request.files.add(
    http.MultipartFile.fromBytes(
      'file',
      bytes,
      filename: fileName,
    ),
  );

  final streamedResponse = await request.send();
  final response = await http.Response.fromStream(streamedResponse);

  if (response.statusCode != 200 && response.statusCode != 201) {
    throw Exception(
      extractUploadErrorMessage(response, 'Không lưu được ảnh vào backend'),
    );
  }

  return CoSoImageModel.fromJson(jsonDecode(response.body));
}

Future<void> setMainCoSoImage(int maAnh) async {
  final uri = Uri.parse('$baseUrl/CoSo/images/$maAnh/set-main');

  final response = await http.put(uri, headers: await _getHeaders());

  if (response.statusCode != 200) {
    throw Exception(
      'Không cập nhật được ảnh chính. '
      'Status: ${response.statusCode}, Body: ${response.body}',
    );
  }
}

Future<void> deleteCoSoImage(int maAnh, String urlAnh) async {
  final uri = Uri.parse('$baseUrl/CoSo/images/$maAnh');

  final response = await http.delete(uri, headers: await _getHeaders());

  if (response.statusCode != 200) {
    throw Exception(
      'Không xóa được ảnh. '
      'Status: ${response.statusCode}, Body: ${response.body}',
    );
  }
}

Future<List<TienIchModel>> getTienIchList() async {
  final uri = Uri.parse('$baseUrl/CoSo/tien-ich');

  final response = await http.get(uri, headers: await _getHeaders());

  if (response.statusCode != 200) {
    throw Exception(
      'Không tải được tiện ích. Status: ${response.statusCode}, Body: ${response.body}',
    );
  }

  final List data = jsonDecode(response.body);
  return data.map((e) => TienIchModel.fromJson(e)).toList();
}

Future<TienIchModel> createTienIch({
  required String tenTienIch,
}) async {
  final uri = Uri.parse('$baseUrl/CoSo/tien-ich');

  final response = await http.post(
    uri,
    headers: await _getHeaders(isJson: true),
    body: jsonEncode({
      'tenTienIch': tenTienIch,
    }),
  );

  if (response.statusCode != 200 && response.statusCode != 201) {
    throw Exception(
      'Không thêm được tiện ích. Status: ${response.statusCode}, Body: ${response.body}',
    );
  }

  final data = jsonDecode(response.body);
  return TienIchModel.fromJson(data);
}
}
