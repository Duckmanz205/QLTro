import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trosmart/logic/admin/co_so_service.dart';
import 'package:trosmart/models/admin/co_so_detail_model.dart';
import 'package:trosmart/models/admin/co_so_model.dart';
import 'package:trosmart/views/admin/AD_ChiTietCoSo.dart';
import 'package:trosmart/widgets/admin/co_so_card.dart';

void main() {
  group('CoSoService.validateTenCoSo', () {
    test('rejects null, empty, and whitespace-only facility names', () {
      expect(CoSoService.validateTenCoSo(null), 'Vui lòng nhập tên cơ sở');
      expect(CoSoService.validateTenCoSo(''), 'Vui lòng nhập tên cơ sở');
      expect(CoSoService.validateTenCoSo('   '), 'Vui lòng nhập tên cơ sở');
    });

    test('accepts valid names up to 255 characters after trimming', () {
      expect(CoSoService.validateTenCoSo('Cơ sở Quận 7'), isNull);
      expect(CoSoService.validateTenCoSo('a' * 255), isNull);
      expect(CoSoService.validateTenCoSo('  ${'a' * 255}  '), isNull);
    });

    test('rejects names exceeding 255 characters (e.g. 256 and 300 chars)', () {
      expect(
        CoSoService.validateTenCoSo('a' * 256),
        'Tên cơ sở tối đa 255 ký tự',
      );
      expect(
        CoSoService.validateTenCoSo('a' * 300),
        'Tên cơ sở tối đa 255 ký tự',
      );
    });
  });

  group('CoSoService.validateDiaChi', () {
    test('rejects null, empty, and whitespace-only facility addresses', () {
      expect(CoSoService.validateDiaChi(null), 'Vui lòng nhập địa chỉ');
      expect(CoSoService.validateDiaChi(''), 'Vui lòng nhập địa chỉ');
      expect(CoSoService.validateDiaChi('   '), 'Vui lòng nhập địa chỉ');
    });

    test('accepts valid addresses up to 500 characters after trimming', () {
      expect(CoSoService.validateDiaChi('123 Nguyễn Văn Linh'), isNull);
      expect(CoSoService.validateDiaChi('a' * 500), isNull);
      expect(CoSoService.validateDiaChi('  ${'a' * 500}  '), isNull);
    });

    test('rejects addresses exceeding 500 characters (e.g. 501 and 600 chars)', () {
      expect(
        CoSoService.validateDiaChi('a' * 501),
        'Địa chỉ tối đa 500 ký tự',
      );
      expect(
        CoSoService.validateDiaChi('a' * 600),
        'Địa chỉ tối đa 500 ký tự',
      );
    });
  });

  group('CoSo description mapping and card display', () {
    test('CoSoDashboardModel and CoSoDetailModel parse moTa', () {
      final dashboard = CoSoDashboardModel.fromJson({
        'maCoSo': 1,
        'tenCoSo': 'Cơ sở A',
        'diaChi': 'Quận 7',
        'moTa': 'Gần đại học Tôn Đức Thắng, giờ giấc tự do',
        'status': 'Hoạt động',
      });
      expect(dashboard.moTa, 'Gần đại học Tôn Đức Thắng, giờ giấc tự do');

      final detail = CoSoDetailModel.fromJson({
        'maCoSo': 1,
        'tenCoSo': 'Cơ sở A',
        'diaChi': 'Quận 7',
        'loaiHinh': 'Nhà trọ',
        'moTa': 'Khu vực an ninh, có thang máy',
      });
      expect(detail.moTa, 'Khu vực an ninh, có thang máy');
    });

    testWidgets('CoSoCard displays moTa when present', (tester) async {
      final model = CoSoDashboardModel(
        maCoSo: 1,
        tenCoSo: 'Cơ sở Sunrise',
        diaChi: '123 Nguyễn Hữu Thọ',
        status: 'Hoạt động',
        tongPhong: 10,
        phongTrong: 3,
        daThue: 7,
        moTa: 'Phòng rộng rãi, an ninh 24/7',
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(
              child: CoSoCard(coSo: model),
            ),
          ),
        ),
      );

      expect(find.text('Phòng rộng rãi, an ninh 24/7'), findsOneWidget);
    });
  });

  group('CoSo detail room preview price and status', () {
    test('PhongMiniModel parses giaThue and preserves Bảo trì statusLabel', () {
      final trong = PhongMiniModel.fromJson({
        'maPhong': 1,
        'soPhong': 'P101',
        'trangThai': 'Trống',
        'giaThue': 3500000,
      });
      final baoTri = PhongMiniModel.fromJson({
        'maPhong': 2,
        'soPhong': 'P102',
        'trangThai': 'Bảo trì',
        'giaThue': 4200000,
      });
      final dangThue = PhongMiniModel.fromJson({
        'maPhong': 3,
        'soPhong': 'P103',
        'trangThai': 'Đang thuê',
        'giaThue': 5000000,
      });

      expect(trong.giaThue, 3500000);
      expect(trong.statusLabel, 'Trống');
      expect(baoTri.giaThue, 4200000);
      expect(baoTri.baoTri, isTrue);
      expect(baoTri.statusLabel, 'Bảo trì');
      expect(dangThue.statusLabel, 'Đang thuê');
    });

    testWidgets('CoSoRoomPreviewCard shows formatted rent and Bảo trì badge',
        (tester) async {
      final roomBaoTri = PhongMiniModel(
        maPhong: 2,
        soPhong: '202',
        trangThai: 'Bảo trì',
        giaThue: 4250000,
      );
      final roomTrong = PhongMiniModel(
        maPhong: 1,
        soPhong: '101',
        trangThai: 'Trống',
        giaThue: 3500000,
      );
      final roomDangThue = PhongMiniModel(
        maPhong: 3,
        soPhong: '303',
        trangThai: 'Đang thuê',
        giaThue: 5000000,
      );

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Column(
              children: [
                CoSoRoomPreviewCard(room: roomTrong),
                CoSoRoomPreviewCard(room: roomBaoTri),
                CoSoRoomPreviewCard(room: roomDangThue),
              ],
            ),
          ),
        ),
      );

      expect(find.text('3.500.000 đ/tháng'), findsOneWidget);
      expect(find.text('4.250.000 đ/tháng'), findsOneWidget);
      expect(find.text('5.000.000 đ/tháng'), findsOneWidget);

      expect(find.text('Trống'), findsOneWidget);
      expect(find.text('Bảo trì'), findsOneWidget);
      expect(find.text('Đang thuê'), findsOneWidget);
    });
  });
}

