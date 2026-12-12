import 'package:flutter_test/flutter_test.dart';
import 'package:trosmart/shared/api_constants.dart';

void main() {
  group('ApiConstants.formatImageUrlForOrigin', () {
    test('rewrites localhost and default port to custom VM host and port', () {
      final result = ApiConstants.formatImageUrlForOrigin(
        'http://localhost:5137/uploads/co_so/img1.jpg',
        'http://192.168.1.20:5200',
      );
      expect(result, 'http://192.168.1.20:5200/uploads/co_so/img1.jpg');
    });

    test('rewrites 10.0.2.2 and 127.0.0.1 with new port', () {
      expect(
        ApiConstants.formatImageUrlForOrigin(
          'http://10.0.2.2:5137/uploads/phong/a.png',
          'http://localhost:5200',
        ),
        'http://localhost:5200/uploads/phong/a.png',
      );
      expect(
        ApiConstants.formatImageUrlForOrigin(
          'http://127.0.0.1:5137/uploads/phong/b.png',
          'http://localhost:5200',
        ),
        'http://localhost:5200/uploads/phong/b.png',
      );
    });

    test('expands relative /uploads and uploads paths using active origin', () {
      expect(
        ApiConstants.formatImageUrlForOrigin(
          '/uploads/co_so/a.jpg',
          'http://192.168.1.20:5200/',
        ),
        'http://192.168.1.20:5200/uploads/co_so/a.jpg',
      );
      expect(
        ApiConstants.formatImageUrlForOrigin(
          'uploads/co_so/b.jpg',
          'http://192.168.1.20:5200',
        ),
        'http://192.168.1.20:5200/uploads/co_so/b.jpg',
      );
    });

    test('preserves query parameters when rewriting upload URLs', () {
      final result = ApiConstants.formatImageUrlForOrigin(
        'http://localhost:5137/uploads/phong/a.jpg?v=2',
        'http://10.0.2.2:6000',
      );
      expect(result, 'http://10.0.2.2:6000/uploads/phong/a.jpg?v=2');
    });

    test('preserves assets paths and external URLs untouched', () {
      expect(
        ApiConstants.formatImageUrlForOrigin(
          'assets/images/phong/a101.jpg',
          'http://192.168.1.20:5200',
        ),
        'assets/images/phong/a101.jpg',
      );
      expect(
        ApiConstants.formatImageUrlForOrigin(
          'https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/a102.jpg',
          'http://192.168.1.20:5200',
        ),
        'https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/a102.jpg',
      );
    });

    test('returns null for null or blank strings', () {
      expect(ApiConstants.formatImageUrlForOrigin(null, 'http://localhost:5137'), isNull);
      expect(ApiConstants.formatImageUrlForOrigin('   ', 'http://localhost:5137'), isNull);
    });
  });
}
