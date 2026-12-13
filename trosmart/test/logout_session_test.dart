import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:trosmart/logic/auth/auth_service.dart';

void main() {
  group('AuthService.logout', () {
    test('calls POST /api/auth/logout with Bearer token and clears local session',
        () async {
      SharedPreferences.setMockInitialValues({
        'auth_token': 'jwt_token_123',
        'vai_tro': 'Admin',
        'ho_ten': 'Nguyễn Văn A',
        'ten_dang_nhap': 'admin',
        'ma_tai_khoan': 1,
      });

      Uri? capturedUri;
      String? capturedMethod;
      String? capturedAuthHeader;

      final client = MockClient((request) async {
        capturedUri = request.url;
        capturedMethod = request.method;
        capturedAuthHeader = request.headers['Authorization'];
        return http.Response(
          jsonEncode({'message': 'Đăng xuất thành công.'}),
          200,
        );
      });

      await AuthService(client: client).logout();

      expect(capturedMethod, 'POST');
      expect(capturedUri?.path, '/api/auth/logout');
      expect(capturedAuthHeader, 'Bearer jwt_token_123');

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth_token'), isNull);
      expect(prefs.getString('vai_tro'), isNull);
      expect(prefs.getString('ten_dang_nhap'), isNull);
      expect(prefs.getInt('ma_tai_khoan'), isNull);
    });

    test('still clears local session even if server logout request fails',
        () async {
      SharedPreferences.setMockInitialValues({
        'auth_token': 'jwt_token_456',
        'ten_dang_nhap': 'khach1',
      });

      final client = MockClient((_) async {
        throw Exception('Network unreachable');
      });

      await AuthService(client: client).logout();

      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('auth_token'), isNull);
      expect(prefs.getString('ten_dang_nhap'), isNull);
    });
  });
}

