import 'package:flutter_test/flutter_test.dart';
import 'package:trosmart/logic/auth/auth_service.dart';

void main() {
  group('AuthService.validateUsername', () {
    test('accepts valid alphanumeric and underscore usernames within 3-50 chars', () {
      expect(AuthService.validateUsername('admin'), isNull);
      expect(AuthService.validateUsername('khach1'), isNull);
      expect(AuthService.validateUsername('nguoithue_moi01'), isNull);
      expect(AuthService.validateUsername('abc'), isNull);
      expect(AuthService.validateUsername('a' * 50), isNull);
    });

    test('rejects usernames containing special characters', () {
      for (final invalid in [
        'user@123',
        'user#01',
        r'user$01',
        'user!01',
        'user.name',
        'user-name',
        "admin'--",
      ]) {
        expect(
          AuthService.validateUsername(invalid),
          isNotNull,
          reason: 'Expected "$invalid" to be rejected',
        );
      }
    });

    test('rejects usernames with spaces or Vietnamese diacritics', () {
      expect(AuthService.validateUsername('bao long'), isNotNull);
      expect(AuthService.validateUsername('minhđức01'), isNotNull);
      expect(AuthService.validateUsername('nguyễn01'), isNotNull);
    });

    test('rejects empty, too short (<3), and too long (>50) usernames', () {
      expect(AuthService.validateUsername(''), isNotNull);
      expect(AuthService.validateUsername('ab'), isNotNull);
      expect(AuthService.validateUsername('a' * 51), isNotNull);
    });
  });

  group('AuthService.validatePassword', () {
    test('accepts passwords with at least 6 characters', () {
      expect(AuthService.validatePassword('123456'), isNull);
      expect(AuthService.validatePassword('matkhau_manh123'), isNull);
    });

    test('rejects empty and short (<6) passwords with clear message', () {
      expect(AuthService.validatePassword(''), 'Mật khẩu là bắt buộc!');
      expect(
        AuthService.validatePassword('1'),
        'Mật khẩu phải có ít nhất 6 ký tự!',
      );
      expect(
        AuthService.validatePassword('12345'),
        'Mật khẩu phải có ít nhất 6 ký tự!',
      );
    });
  });

  group('AuthService.normalizePhone & validatePhone', () {
    test('normalizePhone strips leading, trailing and internal whitespace', () {
      expect(AuthService.normalizePhone(' 0912 345 678 '), '0912345678');
      expect(AuthService.normalizePhone('0123\t456\n789'), '0123456789');
      expect(AuthService.normalizePhone('   '), '');
    });

    test('validatePhone accepts 10-11 digit numbers starting with 0 (even with spaces before normalization)', () {
      expect(AuthService.validatePhone('0912345678'), isNull);
      expect(AuthService.validatePhone(' 0912 345 678 '), isNull);
      expect(AuthService.validatePhone('02812345678'), isNull);
    });

    test('validatePhone rejects empty, whitespace-only, non-digits, wrong length, or not starting with 0', () {
      expect(AuthService.validatePhone(''), 'Số điện thoại là bắt buộc!');
      expect(AuthService.validatePhone('   '), 'Số điện thoại là bắt buộc!');
      expect(AuthService.validatePhone('09123'), isNotNull);
      expect(AuthService.validatePhone('091234567890'), isNotNull);
      expect(AuthService.validatePhone('9123456789'), isNotNull);
      expect(AuthService.validatePhone('0912abc678'), isNotNull);
    });
  });

  group('AuthService.extractErrorMessage', () {
    test('prefers explicit message and optional detail', () {
      expect(
        AuthService.extractErrorMessage({'message': 'Tên đăng nhập đã được sử dụng'}),
        'Tên đăng nhập đã được sử dụng',
      );
      expect(
        AuthService.extractErrorMessage({
          'message': 'Đăng ký thất bại',
          'detail': 'Timeout',
        }),
        'Đăng ký thất bại\nChi tiết: Timeout',
      );
    });

    test('extracts first validation message from ASP.NET ValidationProblemDetails', () {
      final body = {
        'title': 'One or more validation errors occurred.',
        'status': 400,
        'errors': {
          'TenDangNhap': [
            'Tên đăng nhập chỉ được chứa chữ cái không dấu, số và dấu gạch dưới (_)',
          ],
        },
      };
      expect(
        AuthService.extractErrorMessage(body),
        'Tên đăng nhập chỉ được chứa chữ cái không dấu, số và dấu gạch dưới (_)',
      );

      final passwordBody = {
        'title': 'One or more validation errors occurred.',
        'status': 400,
        'errors': {
          'MatKhau': ['Mật khẩu phải có ít nhất 6 ký tự'],
        },
      };
      expect(
        AuthService.extractErrorMessage(passwordBody),
        'Mật khẩu phải có ít nhất 6 ký tự',
      );
    });

    test('falls back cleanly when body has no usable message', () {
      expect(AuthService.extractErrorMessage({}), 'Đăng ký thất bại');
      expect(AuthService.extractErrorMessage(null), 'Đăng ký thất bại');
    });
  });
}

