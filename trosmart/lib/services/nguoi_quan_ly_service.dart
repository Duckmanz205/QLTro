import 'dart:convert';
import 'package:http/http.dart' as http;
import '../logic/auth/auth_service.dart';
import '../models/nguoi_quan_ly.dart';
import '../shared/api_constants.dart';

class NguoiQuanLyService {
  final AuthService _authService = AuthService();

  Future<Map<String, String>> _authHeaders() async {
    final token = await _authService.getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<NguoiQuanLy> getAdminProfile(int id) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/NguoiQuanLy/$id');
    final response = await http.get(url, headers: await _authHeaders());
    if (response.statusCode == 200) {
      return NguoiQuanLy.fromJson(
        json.decode(response.body) as Map<String, dynamic>,
      );
    }
    throw Exception('Không thể tải hồ sơ quản lý (${response.statusCode})');
  }

  Future<bool> updateAdminProfile(NguoiQuanLy profile) async {
    final url = Uri.parse('${ApiConstants.baseUrl}/NguoiQuanLy/${profile.maQuanLy}');
    final response = await http.put(
      url,
      headers: await _authHeaders(),
      body: json.encode(profile.toJson()),
    );
    if (response.statusCode == 204 || response.statusCode == 200) {
      await _authService.updateLocalProfileDisplay(
        hoTen: profile.hoTen,
        email: profile.email,
      );
      return true;
    }
    throw Exception('Cập nhật thất bại (${response.statusCode})');
  }

  Future<List<Map<String, dynamic>>> getBanks() async {
    final url = Uri.parse('${ApiConstants.baseUrl}/Bank');
    final response = await http.get(url, headers: await _authHeaders());
    if (response.statusCode == 200) {
      final list = json.decode(response.body) as List<dynamic>;
      return list.cast<Map<String, dynamic>>();
    }
    return [];
  }
}
