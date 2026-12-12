import 'package:flutter_test/flutter_test.dart';
import 'package:trosmart/models/admin/phong_view_model.dart';

PhongViewModel _buildSampleRoom(double giaThue) {
  return PhongViewModel(
    maPhong: 1,
    maCoSo: 1,
    tenCoSo: 'Trọ Hoa Sen',
    diaChi: 'Q. Tân Bình',
    soPhong: 'P102',
    tang: 1,
    dienTich: 20,
    giaThue: giaThue,
    soNguoiToiDa: 2,
    trangThai: 'Trống',
    moTa: null,
    nguoiQuanLyId: 1,
    tenNguoiQuanLy: 'Admin',
    hinhAnhPhong: null,
    tienIches: const ['Wifi'],
    latitude: 10.8,
    longitude: 106.6,
    hinhAnhCoSo: null,
  );
}

void main() {
  group('PhongViewModel.giaThueText full VND formatting', () {
    test('formats round millions in full with dot separators instead of short tr', () {
      expect(_buildSampleRoom(2000000).giaThueText, '2.000.000đ');
      expect(_buildSampleRoom(3000000).giaThueText, '3.000.000đ');
    });

    test('formats non-round prices, small prices, zero, and negative safely', () {
      expect(_buildSampleRoom(1850000).giaThueText, '1.850.000đ');
      expect(_buildSampleRoom(12500000).giaThueText, '12.500.000đ');
      expect(_buildSampleRoom(500).giaThueText, '500đ');
      expect(_buildSampleRoom(0).giaThueText, '0đ');
      expect(_buildSampleRoom(-150000).giaThueText, '-150.000đ');
    });
  });
}
