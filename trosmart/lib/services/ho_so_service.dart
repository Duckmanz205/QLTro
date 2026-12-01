import 'dart:convert';
import 'package:http/http.dart' as http;
import '../logic/auth/auth_service.dart';
import '../models/ho_so_model.dart';
import '../shared/api_constants.dart';

class HoSoNotFoundException implements Exception {
  final String message;
  HoSoNotFoundException(this.message);
  @override
  String toString() => message;
}

class HoSoService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _authHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  String _extractErrorMessage(http.Response response, String fallback) {
    if (response.body.isEmpty) return '$fallback (${response.statusCode})';
    try {
      final decoded = jsonDecode(response.body);
      if (decoded is Map<String, dynamic>) {
        if (decoded['detail'] != null) return decoded['detail'].toString();
        if (decoded['message'] != null) return decoded['message'].toString();
        if (decoded['title'] != null) return decoded['title'].toString();
        if (decoded['errors'] is Map) {
          final firstErr = (decoded['errors'] as Map).values.first;
          if (firstErr is List && firstErr.isNotEmpty) {
            return firstErr.first.toString();
          }
        }
      }
      return response.body;
    } catch (_) {
      return response.body;
    }
  }

  // ── KHÁCH THUÊ TỰ THAO TÁC HỒ SƠ BẢN THÂN ─────────────────────────

  Future<HoSoModel> getMyProfile() async {
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/ho-so/toi'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200) {
      return HoSoModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    if (response.statusCode == 404) {
      throw HoSoNotFoundException(
        _extractErrorMessage(response, 'Tài khoản chưa có hồ sơ cá nhân'),
      );
    }
    throw Exception(_extractErrorMessage(response, 'Không thể tải hồ sơ cá nhân'));
  }

  Future<HoSoModel> createMyProfile(HoSoModel profile) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/ho-so/toi'),
      headers: await _authHeaders(),
      body: jsonEncode(profile.toProfilePayload()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final created = HoSoModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      await _authService.updateLocalProfileDisplay(
        hoTen: created.hoTen,
        email: created.email,
        maKhach: created.maHoSo,
      );
      return created;
    }
    throw Exception(_extractErrorMessage(response, 'Không thể tạo hồ sơ cá nhân'));
  }

  Future<HoSoModel> updateMyProfile(HoSoModel profile) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.baseUrl}/ho-so/toi'),
      headers: await _authHeaders(),
      body: jsonEncode(profile.toProfilePayload()),
    );

    if (response.statusCode == 200) {
      final updated = HoSoModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
      await _authService.updateLocalProfileDisplay(
        hoTen: updated.hoTen,
        email: updated.email,
      );
      return updated;
    }
    throw Exception(_extractErrorMessage(response, 'Không thể cập nhật hồ sơ'));
  }

  Future<void> deleteMyProfile() async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.baseUrl}/ho-so/toi'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      await _authService.clearLocalMaKhach();
      return;
    }
    throw Exception(_extractErrorMessage(response, 'Không thể xóa hồ sơ cá nhân'));
  }

  Future<void> changePassword(String oldPassword, String newPassword) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/auth/change-password'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'matKhauCu': oldPassword,
        'matKhauMoi': newPassword,
      }),
    );

    if (response.statusCode == 200) return;
    throw Exception(_extractErrorMessage(response, 'Đổi mật khẩu thất bại'));
  }

  // ── ADMIN QUẢN LÝ DANH SÁCH HỒ SƠ KHÁCH THUÊ ─────────────────────

  Future<List<HoSoModel>> getAllKhachThue() async {
    final response = await http.get(
      Uri.parse('${ApiConstants.baseUrl}/KhachThue'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200) {
      final list = jsonDecode(response.body) as List<dynamic>;
      return list
          .map((item) => HoSoModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    throw Exception(_extractErrorMessage(response, 'Không thể tải danh sách khách thuê'));
  }

  Future<HoSoModel> createKhachThue(HoSoModel khach) async {
    final response = await http.post(
      Uri.parse('${ApiConstants.baseUrl}/KhachThue'),
      headers: await _authHeaders(),
      body: jsonEncode(khach.toKhachThueJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      return HoSoModel.fromJson(jsonDecode(response.body) as Map<String, dynamic>);
    }
    throw Exception(_extractErrorMessage(response, 'Không thể thêm khách thuê'));
  }

  Future<void> updateKhachThue(HoSoModel khach) async {
    final response = await http.put(
      Uri.parse('${ApiConstants.baseUrl}/KhachThue/${khach.maHoSo}'),
      headers: await _authHeaders(),
      body: jsonEncode(khach.toKhachThueJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 204) return;
    throw Exception(_extractErrorMessage(response, 'Không thể cập nhật khách thuê'));
  }

  Future<void> deleteKhachThue(int maKhach) async {
    final response = await http.delete(
      Uri.parse('${ApiConstants.baseUrl}/KhachThue/$maKhach'),
      headers: await _authHeaders(),
    );

    if (response.statusCode == 200 || response.statusCode == 204) return;
    throw Exception(_extractErrorMessage(response, 'Không thể xóa khách thuê'));
  }
}

