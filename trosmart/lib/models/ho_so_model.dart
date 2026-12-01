/// Model dùng chung cho Hồ sơ cá nhân (HoSoDto) và Hồ sơ Khách thuê (KhachThue).
class HoSoModel {
  final int maHoSo;
  final String vaiTro;
  final String hoTen;
  final String? sdt;
  final String? email;
  final String? trangThai;
  final String? cccd;
  final String? ngaySinh;
  final String? gioiTinh;
  final String? diaChiThuongTru;
  final String? ngayCapCccd;
  final String? noiCapCccd;

  const HoSoModel({
    required this.maHoSo,
    this.vaiTro = 'KhachThue',
    required this.hoTen,
    this.sdt,
    this.email,
    this.trangThai,
    this.cccd,
    this.ngaySinh,
    this.gioiTinh,
    this.diaChiThuongTru,
    this.ngayCapCccd,
    this.noiCapCccd,
  });

  factory HoSoModel.fromJson(Map<String, dynamic> json) {
    return HoSoModel(
      maHoSo: (json['maHoSo'] ?? json['maKhach'] ?? 0) as int,
      vaiTro: (json['vaiTro'] as String?) ?? 'KhachThue',
      hoTen: (json['hoTen'] as String?) ?? '',
      sdt: json['sdt'] as String?,
      email: json['email'] as String?,
      trangThai: json['trangThai'] as String?,
      cccd: json['cccd'] as String?,
      ngaySinh: _parseDateString(json['ngaySinh']),
      gioiTinh: json['gioiTinh'] as String?,
      diaChiThuongTru: json['diaChiThuongTru'] as String?,
      ngayCapCccd: _parseDateString(json['ngayCapCccd']),
      noiCapCccd: json['noiCapCccd'] as String?,
    );
  }

  Map<String, dynamic> toProfilePayload() {
    String? nullIfEmpty(String? val) =>
        (val == null || val.trim().isEmpty) ? null : val.trim();

    return {
      'hoTen': hoTen.trim(),
      'sdt': nullIfEmpty(sdt),
      'email': nullIfEmpty(email),
      'cccd': nullIfEmpty(cccd),
      'ngaySinh': nullIfEmpty(ngaySinh),
      'gioiTinh': nullIfEmpty(gioiTinh),
      'diaChiThuongTru': nullIfEmpty(diaChiThuongTru),
      'ngayCapCccd': nullIfEmpty(ngayCapCccd),
      'noiCapCccd': nullIfEmpty(noiCapCccd),
    };
  }

  Map<String, dynamic> toKhachThueJson() {
    final map = toProfilePayload();
    map['maKhach'] = maHoSo;
    map['trangThai'] = trangThai;
    return map;
  }

  static String? _parseDateString(dynamic raw) {
    if (raw == null) return null;
    final str = raw.toString().trim();
    if (str.isEmpty) return null;
    return str.length >= 10 ? str.substring(0, 10) : str;
  }
}

