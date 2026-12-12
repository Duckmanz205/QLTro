import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trosmart/models/user_model.dart';

import '../../shared/api_constants.dart';

class AuthService {
  final http.Client? _httpClient;

  AuthService({http.Client? client}) : _httpClient = client;

  static final RegExp _usernameRegex = RegExp(r'^[a-zA-Z0-9_]{3,50}$');
  static final RegExp _phoneRegex = RegExp(r'^0\d{9,10}$');

  String get _baseUrl => ApiConstants.baseOrigin;

  /// Validates username format: 3-50 ASCII letters, digits, or underscores.
  static String? validateUsername(String username) {
    if (username.isEmpty) {
      return 'Tên đăng nhập là bắt buộc!';
    }
    if (username.length < 3 || username.length > 50) {
      return 'Tên đăng nhập phải từ 3 đến 50 ký tự!';
    }
    if (!_usernameRegex.hasMatch(username)) {
      return 'Tên đăng nhập chỉ được chứa chữ cái không dấu, số và dấu gạch dưới (_)!';
    }
    return null;
  }

  /// Validates password length: minimum 6 characters.
  static String? validatePassword(String password) {
    if (password.isEmpty) {
      return 'Mật khẩu là bắt buộc!';
    }
    if (password.length < 6) {
      return 'Mật khẩu phải có ít nhất 6 ký tự!';
    }
    return null;
  }

  /// Removes all whitespace characters from a phone number string.
  static String normalizePhone(String phone) =>
      phone.replaceAll(RegExp(r'\s+'), '');

  /// Validates required Vietnamese phone number (10-11 digits starting with 0).
  static String? validatePhone(String phone) {
    final normalized = normalizePhone(phone);
    if (normalized.isEmpty) {
      return 'Số điện thoại là bắt buộc!';
    }
    if (!_phoneRegex.hasMatch(normalized)) {
      return 'Số điện thoại phải gồm 10–11 chữ số và bắt đầu bằng số 0!';
    }
    return null;
  }

  static dynamic _tryDecodeJson(String rawBody) {
    if (rawBody.trim().isEmpty) return null;
    try {
      return jsonDecode(rawBody);
    } on FormatException {
      return null;
    }
  }

  /// Extracts a human-readable error message from custom API payloads or ASP.NET ValidationProblemDetails.
  static String extractErrorMessage(
    dynamic body, {
    String fallback = 'Đăng ký thất bại',
  }) {
    if (body is Map) {
      final message = body['message']?.toString().trim();
      final detail = body['detail']?.toString().trim();
      if (message != null && message.isNotEmpty) {
        if (detail != null && detail.isNotEmpty) {
          return '$message\nChi tiết: $detail';
        }
        return message;
      }

      final errors = body['errors'];
      if (errors is Map) {
        for (final entry in errors.values) {
          if (entry is List && entry.isNotEmpty) {
            final first = entry.first?.toString().trim();
            if (first != null && first.isNotEmpty) return first;
          } else if (entry != null) {
            final text = entry.toString().trim();
            if (text.isNotEmpty) return text;
          }
        }
      }

      final title = body['title']?.toString().trim();
      if (title != null && title.isNotEmpty) {
        return title;
      }
    }
    return fallback;
  }

  /// Notifies Header/Sidebar widgets whenever session display info changes.
  static final ValueNotifier<int> sessionVersion = ValueNotifier<int>(0);

  // ── SharedPreferences keys ──
  static const String _keyToken = 'auth_token';
  static const String _keyVaiTro = 'vai_tro';
  static const String _keyMaKhach = 'ma_khach';
  static const String _keyMaQuanLy = 'ma_quan_ly';
  static const String _keyHoTen = 'ho_ten';
  static const String _keyTenDangNhap = 'ten_dang_nhap';
  static const String _keyEmail = 'user_email';
  static const String _keyMaTaiKhoan = 'ma_tai_khoan';

  // ────────────────────────────────────────
  // LOGIN
  // ────────────────────────────────────────
  Future<AuthResponse> login(String tenDangNhap, String matKhau) async {
    final url = Uri.parse('$_baseUrl/api/auth/login');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'tenDangNhap': tenDangNhap.trim(),
        'matKhau': matKhau,
      }),
    );

    final body = _tryDecodeJson(response.body);

    if (response.statusCode == 200) {
      if (body is! Map<String, dynamic>) {
        throw Exception('Phản hồi đăng nhập không hợp lệ');
      }
      final authResponse = AuthResponse.fromJson(body);
      await _saveSession(authResponse);
      return authResponse;
    } else {
      // Lấy message từ response body để hiển thị SnackBar
      throw Exception(extractErrorMessage(body, fallback: 'Đăng nhập thất bại'));
    }
  }

  // ────────────────────────────────────────
  // REGISTER → tự động gọi login sau đó
  // ────────────────────────────────────────
  Future<AuthResponse> register(
    String tenDangNhap,
    String matKhau,
    String hoTen,
    String sDT,
    String vaiTro,
  ) async {
    final url = Uri.parse('$_baseUrl/api/auth/register');
    final normalizedHoTen = hoTen.trim().replaceAll(RegExp(r'\s+'), ' ');
    final normalizedPhone = normalizePhone(sDT);
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'tenDangNhap': tenDangNhap.trim(),
        'matKhau': matKhau,
        'hoTen': normalizedHoTen,
        'sDT': normalizedPhone,
        'vaiTro': vaiTro,
      }),
    );

    final body = _tryDecodeJson(response.body);

    if (response.statusCode == 200 || response.statusCode == 201) {
      // Đăng ký thành công → gọi login ngay
      return await login(tenDangNhap, matKhau);
    } else {
      throw Exception(extractErrorMessage(body, fallback: 'Đăng ký thất bại'));
    }
  }

  // ────────────────────────────────────────
  // LOGOUT
  // ────────────────────────────────────────
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_keyToken);

    try {
      if (token != null && token.isNotEmpty) {
        final url = Uri.parse('$_baseUrl/api/auth/logout');
        final headers = {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        };
        final postFuture = _httpClient != null
            ? _httpClient.post(url, headers: headers)
            : http.post(url, headers: headers);
        await postFuture.timeout(const Duration(seconds: 5));
      }
    } catch (_) {
      // Vẫn tiếp tục xóa phiên cục bộ nếu mất kết nối hoặc server đã thu hồi trước đó
    } finally {
      await prefs.remove(_keyToken);
      await prefs.remove(_keyVaiTro);
      await prefs.remove(_keyMaKhach);
      await prefs.remove(_keyMaQuanLy);
      await prefs.remove(_keyHoTen);
      await prefs.remove(_keyTenDangNhap);
      await prefs.remove(_keyEmail);
      await prefs.remove(_keyMaTaiKhoan);
      sessionVersion.value++;
    }
  }

  // ────────────────────────────────────────
  // GET TOKEN
  // ────────────────────────────────────────
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyToken);
  }

  // ────────────────────────────────────────
  // HELPER: Lưu session vào SharedPreferences
  // ────────────────────────────────────────
  Future<void> _saveSession(AuthResponse auth) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyToken, auth.token);
    await prefs.setString(_keyVaiTro, auth.vaiTro);
    await prefs.setString(_keyHoTen, auth.hoTen);
    await prefs.setString(_keyTenDangNhap, auth.tenDangNhap);
    await prefs.setInt(_keyMaTaiKhoan, auth.maTaiKhoan);
    if (auth.maKhach != null) {
      await prefs.setInt(_keyMaKhach, auth.maKhach!);
    } else {
      await prefs.remove(_keyMaKhach);
    }
    if (auth.maQuanLy != null) {
      await prefs.setInt(_keyMaQuanLy, auth.maQuanLy!);
    } else {
      await prefs.remove(_keyMaQuanLy);
    }
    sessionVersion.value++;
  }

  Future<void> updateLocalProfileDisplay({
    required String hoTen,
    String? email,
    int? maKhach,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyHoTen, hoTen);
    if (email != null && email.isNotEmpty) {
      await prefs.setString(_keyEmail, email);
    } else {
      await prefs.remove(_keyEmail);
    }
    if (maKhach != null) {
      await prefs.setInt(_keyMaKhach, maKhach);
    }
    sessionVersion.value++;
  }

  Future<void> clearLocalMaKhach() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyMaKhach);
    await prefs.remove(_keyEmail);
    sessionVersion.value++;
  }

  Future<Map<String, String>> getSessionDisplayInfo() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'hoTen': prefs.getString(_keyHoTen) ?? '',
      'vaiTro': prefs.getString(_keyVaiTro) ?? '',
      'tenDangNhap': prefs.getString(_keyTenDangNhap) ?? '',
      'email': prefs.getString(_keyEmail) ?? '',
    };
  }

  Future<int?> getMaTaiKhoan() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyMaTaiKhoan);
  }

  Future<int?> getMaQuanLy() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyMaQuanLy);
  }

  Future<int?> getMaKhach() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_keyMaKhach);
  }

  // ────────────────────────────────────────
  // FORGOT PASSWORD / RESET PASSWORD
  // ────────────────────────────────────────
  Future<void> forgotPassword(String tenDangNhap, String newPassword) async {
    final url = Uri.parse('$_baseUrl/api/auth/forgot-password');
    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'tenDangNhap': tenDangNhap.trim(),
        'newPassword': newPassword,
      }),
    );

    if (response.statusCode != 200) {
      final body = _tryDecodeJson(response.body);
      throw Exception(
        extractErrorMessage(body, fallback: 'Đặt lại mật khẩu thất bại'),
      );
    }
  }
}
