import 'package:flutter_test/flutter_test.dart';
import 'package:trosmart/models/admin/co_so_detail_model.dart';
import 'package:trosmart/models/admin/co_so_model.dart';
import 'package:trosmart/models/admin/phong_model.dart';
import 'package:trosmart/models/admin/phong_view_model.dart';
import 'package:trosmart/shared/tien_ich_parser.dart';

void main() {
  group('parseTienIchNames', () {
    test('parses clean string lists and deduplicates case-insensitively', () {
      final result = parseTienIchNames([' Wifi ', 'Máy lạnh', 'wifi', '  ']);
      expect(result, ['Wifi', 'Máy lạnh']);
    });

    test('extracts tenTienIch from object list and falls back safely when empty', () {
      final result = parseTienIchNames([
        {'maTienIch': 1, 'tenTienIch': 'Wifi'},
        {'MaTienIch': 2, 'TenTienIch': 'Máy lạnh'},
        {'maTienIch': 3, 'tenTienIch': ''},
      ]);
      expect(result, ['Wifi', 'Máy lạnh', 'Tiện ích #3']);
    });
  });

  group('Model integration for tienIches', () {
    test('PhongModel.fromJson never renders raw map string', () {
      final model = PhongModel.fromJson({
        'maPhong': 1,
        'soPhong': 'P.A101',
        'giaThue': 2000000,
        'trangThai': 'Trống',
        'maCoSo': 1,
        'tienIches': [
          {'maTienIch': 1, 'tenTienIch': 'Wifi'},
          {'maTienIch': 2, 'tenTienIch': ''},
        ],
      });

      expect(model.tienIches, ['Wifi', 'Tiện ích #2']);
      expect(model.tienIches.any((e) => e.contains('maTienIch')), isFalse);
    });

    test('PhongViewModel.fromJson supports string list and object list', () {
      final model = PhongViewModel.fromJson({
        'maPhong': 1,
        'maCoSo': 1,
        'tenCoSo': 'KTX A',
        'diaChi': '123 ABC',
        'soPhong': 'P.101',
        'tang': 1,
        'dienTich': 20,
        'giaThue': 2000000,
        'soNguoiToiDa': 2,
        'trangThai': 'Trống',
        'nguoiQuanLyId': 1,
        'tenNguoiQuanLy': 'Admin',
        'tienIches': [
          {'maTienIch': 4, 'tenTienIch': 'Ban công'},
          'Chỗ để xe',
        ],
      });

      expect(model.tienIches, ['Ban công', 'Chỗ để xe']);
    });

    test('CoSoDashboardModel.fromJson parses object amenities cleanly', () {
      final model = CoSoDashboardModel.fromJson({
        'maCoSo': 1,
        'tenCoSo': 'Cơ sở 1',
        'diaChi': 'TP.HCM',
        'status': 'Hoạt động',
        'tongPhong': 5,
        'phongTrong': 2,
        'daThue': 3,
        'tienIches': [
          {'maTienIch': 1, 'tenTienIch': 'Wifi'},
        ],
      });

      expect(model.tienIches, ['Wifi']);
    });

    test('CoSoDetailModel.fromJson parses TienIchMiniModel from map or string', () {
      final detail = CoSoDetailModel.fromJson({
        'maCoSo': 1,
        'tenCoSo': 'Cơ sở 1',
        'diaChi': 'TP.HCM',
        'loaiHinh': 'Nhà trọ',
        'tongPhong': 1,
        'phongTrong': 1,
        'daThue': 0,
        'tienIches': [
          {'maTienIch': 1, 'tenTienIch': 'Wifi'},
          {'maTienIch': 2, 'tenTienIch': ''},
          'Bảo vệ',
        ],
        'phongs': [],
      });

      expect(detail.tienIches.length, 3);
      expect(detail.tienIches[0].tenTienIch, 'Wifi');
      expect(detail.tienIches[1].tenTienIch, 'Tiện ích #2');
      expect(detail.tienIches[2].tenTienIch, 'Bảo vệ');
    });
  });
}

