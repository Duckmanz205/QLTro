class NguoiQuanLy {
  final int maQuanLy;
  final String hoTen;
  final String? sdt;
  final String? email;
  final int? maNganHang;
  final String? tenNganHang;
  final String? soTaiKhoan;
  final String? chuTaiKhoan;

  NguoiQuanLy({
    required this.maQuanLy,
    required this.hoTen,
    this.sdt,
    this.email,
    this.maNganHang,
    this.tenNganHang,
    this.soTaiKhoan,
    this.chuTaiKhoan,
  });

  factory NguoiQuanLy.fromJson(Map<String, dynamic> json) {
    final bankJson = json['thongTinNganHang'] as Map<String, dynamic>?;
    return NguoiQuanLy(
      maQuanLy: (json['maQuanLy'] ?? 0) as int,
      hoTen: (json['hoTen'] ?? '') as String,
      sdt: json['sdt'] as String?,
      email: json['email'] as String?,
      maNganHang: (bankJson?['maNganHang'] ?? json['maNganHang']) as int?,
      tenNganHang: (bankJson?['tenNganHang'] ?? json['tenNganHang']) as String?,
      soTaiKhoan: (bankJson?['soTaiKhoan'] ?? json['soTaiKhoan']) as String?,
      chuTaiKhoan: (bankJson?['chuTaiKhoan'] ??
          json['chuTaiKhoan'] ??
          json['tenTaiKhoan']) as String?,
    );
  }

  Map<String, dynamic> toJson() {
    String? nullIfEmpty(String? val) =>
        (val == null || val.trim().isEmpty) ? null : val.trim();

    return {
      'maQuanLy': maQuanLy,
      'hoTen': hoTen.trim(),
      'sdt': nullIfEmpty(sdt),
      'email': nullIfEmpty(email),
      'thongTinNganHang': {
        'maNganHang': maNganHang,
        'tenNganHang': nullIfEmpty(tenNganHang),
        'soTaiKhoan': nullIfEmpty(soTaiKhoan),
        'chuTaiKhoan': nullIfEmpty(chuTaiKhoan),
      },
    };
  }
}
