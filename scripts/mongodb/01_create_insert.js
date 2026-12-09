// ============================================================================
// HỆ CSDL: MongoDB 6.0 (Document Database)
// MỤC 5.2 & 5.3: TẠO DATABASE, COLLECTION, SCHEMA VALIDATION, INDEX & INSERT DỮ LIỆU
// ============================================================================

db = db.getSiblingDB("TroSmartDB");

print("--- [5.2] Xóa dữ liệu cũ và tạo mới 16 collection kèm $jsonSchema ---");
const collectionsToReset = [
  "NganHang", "TienIch", "NguoiQuanLy", "TaiKhoan", "KhachThue",
  "CoSo", "Phong", "HopDongThue", "ChiSoDienNuoc", "HoaDon",
  "LichHenXemPhong", "SuCo", "ThongBao", "TinNhan", "OGhep", "Counters"
];
collectionsToReset.forEach(c => db.getCollection(c).drop());

// 1. NganHang
db.createCollection("NganHang", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "TenNganHang", "MaBin"],
      properties: {
        _id: { bsonType: "int" },
        TenNganHang: { bsonType: "string" },
        TenVietTat: { bsonType: ["string", "null"] },
        MaBin: { bsonType: "string" }
      }
    }
  }
});

// 2. TienIch
db.createCollection("TienIch", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id"],
      properties: {
        _id: { bsonType: "int" },
        TenTienIch: { bsonType: ["string", "null"] }
      }
    }
  }
});

// 3. NguoiQuanLy (nhúng ThongTinNganHang)
db.createCollection("NguoiQuanLy", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "HoTen"],
      properties: {
        _id: { bsonType: "int" },
        HoTen: { bsonType: "string" },
        Sdt: { bsonType: ["string", "null"] },
        Email: { bsonType: ["string", "null"] },
        TrangThai: { bsonType: ["string", "null"] },
        NgayTao: { bsonType: ["date", "null"] },
        ThongTinNganHang: { bsonType: ["object", "null"] }
      }
    }
  }
});

// 4. TaiKhoan
db.createCollection("TaiKhoan", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "TenDangNhap", "MatKhau", "VaiTro"],
      properties: {
        _id: { bsonType: "int" },
        TenDangNhap: { bsonType: "string" },
        MatKhau: { bsonType: "string" },
        VaiTro: { bsonType: "string", enum: ["Admin", "KhachThue"] },
        MaQuanLy: { bsonType: ["int", "null"] },
        MaKhach: { bsonType: ["int", "null"] },
        TrangThai: { bsonType: ["string", "null"] },
        NgayTao: { bsonType: ["date", "null"] }
      }
    }
  }
});

// 5. KhachThue
db.createCollection("KhachThue", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id"],
      properties: {
        _id: { bsonType: "int" },
        hoTen: { bsonType: ["string", "null"] },
        sdt: { bsonType: ["string", "null"] },
        cccd: { bsonType: ["string", "null"] },
        email: { bsonType: ["string", "null"] },
        ngaySinh: { bsonType: ["date", "null"] },
        gioiTinh: { bsonType: ["string", "null"] },
        diaChiThuongTru: { bsonType: ["string", "null"] },
        ngayCapCccd: { bsonType: ["date", "null"] },
        noiCapCccd: { bsonType: ["string", "null"] },
        trangThai: { bsonType: ["string", "null"] }
      }
    }
  }
});

// 6. CoSo (nhúng HinhAnhCoSos và TienIches)
db.createCollection("CoSo", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "TenCoSo", "DiaChi", "DonGiaDien", "DonGiaNuoc"],
      properties: {
        _id: { bsonType: "int" },
        TenCoSo: { bsonType: "string" },
        DiaChi: { bsonType: "string" },
        MoTa: { bsonType: ["string", "null"] },
        LoaiHinh: { bsonType: ["string", "null"] },
        MaQuanLy: { bsonType: ["int", "null"] },
        Latitude: { bsonType: ["double", "int", "null"] },
        Longitude: { bsonType: ["double", "int", "null"] },
        DanhGia: { bsonType: ["double", "int", "null"] },
        TrangThai: { bsonType: ["string", "null"] },
        NgayTao: { bsonType: ["date", "null"] },
        DonGiaDien: { bsonType: "decimal" },
        DonGiaNuoc: { bsonType: "decimal" },
        HinhAnhCoSos: { bsonType: "array" },
        TienIches: { bsonType: "array" }
      }
    }
  }
});

// 7. Phong (nhúng HinhAnhPhongs và TienIches)
db.createCollection("Phong", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "MaCoSo", "SoPhong", "GiaThue"],
      properties: {
        _id: { bsonType: "int" },
        MaCoSo: { bsonType: "int" },
        SoPhong: { bsonType: "string" },
        Tang: { bsonType: ["int", "null"] },
        DienTich: { bsonType: ["double", "int", "null"] },
        GiaThue: { bsonType: "decimal" },
        SoNguoiToiDa: { bsonType: ["int", "null"] },
        TrangThai: { bsonType: ["string", "null"] },
        MoTa: { bsonType: ["string", "null"] },
        NgayTao: { bsonType: ["date", "null"] },
        HinhAnhPhongs: { bsonType: "array" },
        TienIches: { bsonType: "array" }
      }
    }
  }
});

// 8. HopDongThue (nhúng LichSuGiaHans)
db.createCollection("HopDongThue", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "MaPhong", "MaKhach", "NgayBatDau"],
      properties: {
        _id: { bsonType: "int" },
        MaPhong: { bsonType: "int" },
        MaKhach: { bsonType: "int" },
        NgayBatDau: { bsonType: "date" },
        NgayKetThuc: { bsonType: ["date", "null"] },
        TienCoc: { bsonType: ["decimal", "null"] },
        TrangThai: { bsonType: ["string", "null"] },
        NgayTao: { bsonType: ["date", "null"] },
        LichSuGiaHans: { bsonType: "array" }
      }
    }
  }
});

// 9. ChiSoDienNuoc
db.createCollection("ChiSoDienNuoc", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "MaPhong", "Thang", "Nam", "ChiSoDienCu", "ChiSoNuocCu", "DaLapHoaDon"],
      properties: {
        _id: { bsonType: "int" },
        MaPhong: { bsonType: "int" },
        Thang: { bsonType: "int", minimum: 1, maximum: 12 },
        Nam: { bsonType: "int" },
        ChiSoDienCu: { bsonType: "int" },
        ChiSoDienMoi: { bsonType: ["int", "null"] },
        ChiSoNuocCu: { bsonType: "int" },
        ChiSoNuocMoi: { bsonType: ["int", "null"] },
        DaLapHoaDon: { bsonType: "bool" },
        NgayCapNhat: { bsonType: ["date", "null"] }
      }
    }
  }
});

// 10. HoaDon (nhúng LichSuThanhToans)
db.createCollection("HoaDon", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "MaPhong", "Thang", "Nam", "TienPhong", "TongTien"],
      properties: {
        _id: { bsonType: "int" },
        MaPhong: { bsonType: "int" },
        MaKhach: { bsonType: ["int", "null"] },
        Thang: { bsonType: "int", minimum: 1, maximum: 12 },
        Nam: { bsonType: "int" },
        TienPhong: { bsonType: "decimal" },
        ChiSoDienCu: { bsonType: "int" },
        ChiSoDienMoi: { bsonType: "int" },
        DonGiaDien: { bsonType: "decimal" },
        ChiSoNuocCu: { bsonType: "int" },
        ChiSoNuocMoi: { bsonType: "int" },
        DonGiaNuoc: { bsonType: "decimal" },
        TienDichVu: { bsonType: ["decimal", "null"] },
        PhuPhi: { bsonType: ["decimal", "null"] },
        TongTien: { bsonType: "decimal" },
        TrangThai: { bsonType: ["string", "null"] },
        NgayLap: { bsonType: ["date", "null"] },
        HanThanhToan: { bsonType: ["date", "null"] },
        NgayThanhToan: { bsonType: ["date", "null"] },
        LichSuThanhToans: { bsonType: "array" }
      }
    }
  }
});

// 11. LichHenXemPhong
db.createCollection("LichHenXemPhong", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "HoTenKhach", "Sdtkhach", "MaPhong", "ThoiGianHen"],
      properties: {
        _id: { bsonType: "int" },
        MaKhach: { bsonType: ["int", "null"] },
        HoTenKhach: { bsonType: "string" },
        Sdtkhach: { bsonType: "string" },
        MaPhong: { bsonType: "int" },
        ThoiGianHen: { bsonType: "date" },
        GhiChu: { bsonType: ["string", "null"] },
        TrangThai: { bsonType: ["string", "null"] },
        NgayTao: { bsonType: ["date", "null"] }
      }
    }
  }
});

// 12. SuCo
db.createCollection("SuCo", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "MaPhong", "MaKhach", "TieuDe"],
      properties: {
        _id: { bsonType: "int" },
        MaPhong: { bsonType: "int" },
        MaKhach: { bsonType: "int" },
        TieuDe: { bsonType: "string" },
        MoTa: { bsonType: ["string", "null"] },
        HinhAnh: { bsonType: ["string", "null"] },
        TrangThai: { bsonType: ["string", "null"] },
        NgayBao: { bsonType: ["date", "null"] },
        NgayXuLy: { bsonType: ["date", "null"] }
      }
    }
  }
});

// 13. ThongBao
db.createCollection("ThongBao", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "MaKhach", "TieuDe"],
      properties: {
        _id: { bsonType: "int" },
        MaKhach: { bsonType: "int" },
        TieuDe: { bsonType: "string" },
        NoiDung: { bsonType: ["string", "null"] },
        DaDoc: { bsonType: ["bool", "null"] },
        NgayGui: { bsonType: ["date", "null"] },
        MaQuanLy: { bsonType: ["int", "null"] }
      }
    }
  }
});

// 14. TinNhan
db.createCollection("TinNhan", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "VaiTroNguoiGui", "VaiTroNguoiNhan", "NoiDung"],
      properties: {
        _id: { bsonType: "int" },
        MaNguoiGui: { bsonType: ["int", "null"] },
        VaiTroNguoiGui: { bsonType: "string" },
        MaNguoiNhan: { bsonType: ["int", "null"] },
        VaiTroNguoiNhan: { bsonType: "string" },
        NoiDung: { bsonType: "string" },
        NgayGui: { bsonType: ["date", "null"] },
        DaDoc: { bsonType: ["bool", "null"] },
        MaQuanLy: { bsonType: ["int", "null"] },
        ConversationKey: { bsonType: ["string", "null"] }
      }
    }
  }
});

// 15. OGhep
db.createCollection("OGhep", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "MaKhach", "TieuDe", "ChiPhiDuKien"],
      properties: {
        _id: { bsonType: "int" },
        MaKhach: { bsonType: "int" },
        TieuDe: { bsonType: "string" },
        NoiDung: { bsonType: ["string", "null"] },
        ChiPhiDuKien: { bsonType: "decimal" },
        KhuVuc: { bsonType: ["string", "null"] },
        YeuCauGioiTinh: { bsonType: ["string", "null"] },
        TrangThai: { bsonType: ["string", "null"] },
        NgayDang: { bsonType: ["date", "null"] }
      }
    }
  }
});

// 16. Counters (cấp phát mã tự tăng nguyên tử)
db.createCollection("Counters", {
  validationLevel: "moderate",
  validationAction: "error",
  validator: {
    $jsonSchema: {
      bsonType: "object",
      required: ["_id", "SequenceValue"],
      properties: {
        _id: { bsonType: "string" },
        SequenceValue: { bsonType: "int" }
      }
    }
  }
});

print("--- [5.2] Tạo các Index tối ưu theo quy tắc ESR (Equality - Sort - Range) ---");
db.TaiKhoan.createIndex({ TenDangNhap: 1 }, { unique: true, name: "idx_taikhoan_tendangnhap_unique" });
db.KhachThue.createIndex({ cccd: 1 }, { unique: true, partialFilterExpression: { cccd: { $type: "string" } }, name: "idx_khachthue_cccd_unique" });
db.Phong.createIndex({ MaCoSo: 1, TrangThai: 1, GiaThue: 1 }, { name: "idx_phong_coso_trangthai_gia" });
db.Phong.createIndex({ SoPhong: "text", MoTa: "text" }, { name: "idx_phong_text" });
db.Phong.createIndex({ "TienIches.MaTienIch": 1 }, { name: "idx_phong_tienich_multikey" });
db.HopDongThue.createIndex({ MaKhach: 1, TrangThai: 1 }, { name: "idx_hopdong_khach_trangthai" });
db.HopDongThue.createIndex({ MaPhong: 1 }, { name: "idx_hopdong_phong" });
db.HoaDon.createIndex({ MaPhong: 1, Nam: -1, Thang: -1 }, { name: "idx_hoadon_phong_ky" });
db.HoaDon.createIndex({ TrangThai: 1, HanThanhToan: 1 }, { name: "idx_hoadon_trangthai_han" });
db.ChiSoDienNuoc.createIndex({ MaPhong: 1, Nam: -1, Thang: -1 }, { name: "idx_chiso_phong_ky" });
db.TinNhan.createIndex({ ConversationKey: 1, NgayGui: -1 }, { name: "idx_tinnhan_conv_ngay" });
db.ThongBao.createIndex({ MaKhach: 1, DaDoc: 1, NgayGui: -1 }, { name: "idx_thongbao_khach_dadoc" });
db.LichHenXemPhong.createIndex({ MaPhong: 1, ThoiGianHen: 1 }, { name: "idx_lichhen_phong_thoigian" });

print("--- [5.3] Chèn dữ liệu đầy đủ cho toàn bộ 16 collection ---");

db.NganHang.insertMany([
  { "_id": NumberInt(1), "TenNganHang": "Ngân hàng TMCP Công Thương Việt Nam", "TenVietTat": "VietinBank", "MaBin": "970415" },
  { "_id": NumberInt(2), "TenNganHang": "Ngân hàng TMCP Ngoại thương Việt Nam", "TenVietTat": "Vietcombank", "MaBin": "970436" },
  { "_id": NumberInt(3), "TenNganHang": "Ngân hàng TMCP Đầu tư và Phát triển Việt Nam", "TenVietTat": "BIDV", "MaBin": "970418" },
  { "_id": NumberInt(4), "TenNganHang": "Ngân hàng Nông nghiệp và Phát triển Nông thôn Việt Nam", "TenVietTat": "Agribank", "MaBin": "970405" },
  { "_id": NumberInt(5), "TenNganHang": "Ngân hàng TMCP Kỹ Thương Việt Nam", "TenVietTat": "Techcombank", "MaBin": "970407" },
  { "_id": NumberInt(6), "TenNganHang": "Ngân hàng TMCP Quân đội", "TenVietTat": "MBBank", "MaBin": "970422" },
  { "_id": NumberInt(7), "TenNganHang": "Ngân hàng TMCP Á Châu", "TenVietTat": "ACB", "MaBin": "970416" },
  { "_id": NumberInt(8), "TenNganHang": "Ngân hàng TMCP Sài Gòn Thương Tín", "TenVietTat": "Sacombank", "MaBin": "970403" },
  { "_id": NumberInt(9), "TenNganHang": "Ngân hàng TMCP Việt Nam Thịnh Vượng", "TenVietTat": "VPBank", "MaBin": "970432" },
  { "_id": NumberInt(10), "TenNganHang": "Ngân hàng TMCP Tiên Phong", "TenVietTat": "TPBank", "MaBin": "970423" }
]);
db.TienIch.insertMany([
  { "_id": NumberInt(1), "TenTienIch": "Wifi" },
  { "_id": NumberInt(2), "TenTienIch": "Máy lạnh" },
  { "_id": NumberInt(3), "TenTienIch": "Chỗ để xe" },
  { "_id": NumberInt(4), "TenTienIch": "Camera" },
  { "_id": NumberInt(5), "TenTienIch": "Giặt đồ" },
  { "_id": NumberInt(6), "TenTienIch": "Bếp" },
  { "_id": NumberInt(7), "TenTienIch": "Tủ lạnh" },
  { "_id": NumberInt(8), "TenTienIch": "Ban công" },
  { "_id": NumberInt(9), "TenTienIch": "Nội thất" },
  { "_id": NumberInt(10), "TenTienIch": "Bảo vệ" },
  { "_id": NumberInt(11), "TenTienIch": "Gym" }
]);
db.NguoiQuanLy.insertMany([
  { "_id": NumberInt(1), "HoTen": "Nguyễn Văn A", "Sdt": "0900000001", "Email": "a@gmail.com", "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "ThongTinNganHang": { "MaNganHang": NumberInt(2), "SoTaiKhoan": "1029384756", "ChuTaiKhoan": "NGUYEN VAN A", "TenNganHang": "Vietcombank" } },
  { "_id": NumberInt(2), "HoTen": "Trần Văn B", "Sdt": "0900000002", "Email": "b@gmail.com", "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "ThongTinNganHang": { "MaNganHang": NumberInt(1), "SoTaiKhoan": "1098765432", "ChuTaiKhoan": "TRAN VAN B", "TenNganHang": "VietinBank" } }
]);
db.TaiKhoan.insertMany([
  { "_id": NumberInt(1), "TenDangNhap": "admin", "MatKhau": "123456", "VaiTro": "Admin", "MaQuanLy": NumberInt(1), "MaKhach": null, "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-05T15:11:41.920Z") },
  { "_id": NumberInt(2), "TenDangNhap": "khach1", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(1), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-05T15:11:41.920Z") },
  { "_id": NumberInt(3), "TenDangNhap": "khach2", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(2), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-05T15:11:41.920Z") },
  { "_id": NumberInt(4), "TenDangNhap": "quanly2", "MatKhau": "123456", "VaiTro": "Admin", "MaQuanLy": NumberInt(2), "MaKhach": null, "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-06T08:00:00Z") },
  { "_id": NumberInt(5), "TenDangNhap": "khach4", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(4), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-09T09:00:00Z") },
  { "_id": NumberInt(6), "TenDangNhap": "khach5", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(5), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-10T09:00:00Z") },
  { "_id": NumberInt(7), "TenDangNhap": "khach6", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(6), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-11T09:00:00Z") },
  { "_id": NumberInt(8), "TenDangNhap": "khach7", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(7), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-12T09:00:00Z") },
  { "_id": NumberInt(9), "TenDangNhap": "khach8", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(8), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-13T09:00:00Z") },
  { "_id": NumberInt(10), "TenDangNhap": "khach9", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(9), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-14T09:00:00Z") },
  { "_id": NumberInt(11), "TenDangNhap": "khach10", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(10), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-15T09:00:00Z") },
  { "_id": NumberInt(12), "TenDangNhap": "khach11", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(11), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-16T09:00:00Z") },
  { "_id": NumberInt(13), "TenDangNhap": "khach12", "MatKhau": "123456", "VaiTro": "KhachThue", "MaQuanLy": null, "MaKhach": NumberInt(12), "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-17T09:00:00Z") }
]);
db.KhachThue.insertMany([
  { "_id": NumberInt(1), "hoTen": "Nguyễn Văn An", "sdt": "0901234567", "cccd": "079099001122", "email": "nguyenvanan@gmail.com", "ngaySinh": ISODate("1999-03-15T00:00:00Z"), "gioiTinh": "Nam", "diaChiThuongTru": "123 Nguyễn Huệ, Quận 1, TP.HCM", "ngayCapCccd": ISODate("2021-05-10T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang thuê" },
  { "_id": NumberInt(2), "hoTen": "Trần Thị Bích", "sdt": "0912345678", "cccd": "079099001133", "email": "tranthibich@gmail.com", "ngaySinh": ISODate("2000-07-22T00:00:00Z"), "gioiTinh": "Nữ", "diaChiThuongTru": "45 Võ Văn Tần, Quận 3, TP.HCM", "ngayCapCccd": ISODate("2021-08-14T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang thuê" },
  { "_id": NumberInt(3), "hoTen": "Lê Minh Tuấn", "sdt": "0923456789", "cccd": "079099001144", "email": "leminhtuan@gmail.com", "ngaySinh": ISODate("1998-11-05T00:00:00Z"), "gioiTinh": "Nam", "diaChiThuongTru": "88 Võ Văn Ngân, TP. Thủ Đức, TP.HCM", "ngayCapCccd": ISODate("2022-01-20T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang thuê" },
  { "_id": NumberInt(4), "hoTen": "Phạm Thị Thu Hà", "sdt": "0934567890", "cccd": "079099001155", "email": "phamthuha@gmail.com", "ngaySinh": ISODate("2001-02-18T00:00:00Z"), "gioiTinh": "Nữ", "diaChiThuongTru": "12 Pasteur, Quận 1, TP.HCM", "ngayCapCccd": ISODate("2022-06-15T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang thuê" },
  { "_id": NumberInt(5), "hoTen": "Hoàng Đức Mạnh", "sdt": "0945678901", "cccd": "079099001166", "email": "hoangducmanh@gmail.com", "ngaySinh": ISODate("1999-09-12T00:00:00Z"), "gioiTinh": "Nam", "diaChiThuongTru": "56 Cách Mạng Tháng 8, Quận 3, TP.HCM", "ngayCapCccd": ISODate("2022-06-15T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang thuê" },
  { "_id": NumberInt(6), "hoTen": "Đặng Ngọc Ánh", "sdt": "0956789012", "cccd": "079099001177", "email": "dangngocanh@gmail.com", "ngaySinh": ISODate("2002-04-25T00:00:00Z"), "gioiTinh": "Nữ", "diaChiThuongTru": "210 Đặng Văn Bi, TP. Thủ Đức, TP.HCM", "ngayCapCccd": ISODate("2022-06-15T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang thuê" },
  { "_id": NumberInt(7), "hoTen": "Vũ Quốc Bảo", "sdt": "0967890123", "cccd": "079099001188", "email": "vuquocbao@gmail.com", "ngaySinh": ISODate("1997-12-03T00:00:00Z"), "gioiTinh": "Nam", "diaChiThuongTru": "34 Hai Bà Trưng, Quận 1, TP.HCM", "ngayCapCccd": ISODate("2022-06-15T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang thuê" },
  { "_id": NumberInt(8), "hoTen": "Bùi Thanh Thảo", "sdt": "0978901234", "cccd": "079099001199", "email": "buithanhthao@gmail.com", "ngaySinh": ISODate("2001-06-30T00:00:00Z"), "gioiTinh": "Nữ", "diaChiThuongTru": "77 Lê Văn Sỹ, Quận 3, TP.HCM", "ngayCapCccd": ISODate("2022-06-15T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang thuê" },
  { "_id": NumberInt(9), "hoTen": "Ngô Minh Khang", "sdt": "0989012345", "cccd": "079099001200", "email": "ngominhkhang@gmail.com", "ngaySinh": ISODate("2000-01-14T00:00:00Z"), "gioiTinh": "Nam", "diaChiThuongTru": "19 Hoàng Diệu 2, TP. Thủ Đức, TP.HCM", "ngayCapCccd": ISODate("2022-06-15T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đã trả phòng" },
  { "_id": NumberInt(10), "hoTen": "Đỗ Hoàng Yến", "sdt": "0903456781", "cccd": "079099001211", "email": "dohoangyen@gmail.com", "ngaySinh": ISODate("2002-08-09T00:00:00Z"), "gioiTinh": "Nữ", "diaChiThuongTru": "90 Nguyễn Thị Minh Khai, Quận 1, TP.HCM", "ngayCapCccd": ISODate("2022-06-15T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang tìm phòng" },
  { "_id": NumberInt(11), "hoTen": "Lý Gia Huy", "sdt": "0914567892", "cccd": "079099001222", "email": "lygiahuy@gmail.com", "ngaySinh": ISODate("1998-05-19T00:00:00Z"), "gioiTinh": "Nam", "diaChiThuongTru": "105 Xô Viết Nghệ Tĩnh, Bình Thạnh, TP.HCM", "ngayCapCccd": ISODate("2022-06-15T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang tìm phòng" },
  { "_id": NumberInt(12), "hoTen": "Trương Mỹ Linh", "sdt": "0925678903", "cccd": "079099001233", "email": "truongmylinh@gmail.com", "ngaySinh": ISODate("2003-10-28T00:00:00Z"), "gioiTinh": "Nữ", "diaChiThuongTru": "14 Điện Biên Phủ, Bình Thạnh, TP.HCM", "ngayCapCccd": ISODate("2022-06-15T00:00:00Z"), "noiCapCccd": "Cục CSQLHC về TTXH", "trangThai": "Đang tìm phòng" }
]);
db.CoSo.insertMany([
  { "_id": NumberInt(1), "TenCoSo": "KTX Sinh Viên A", "DiaChi": "Quận 1", "MoTa": "quy tac", "LoaiHinh": "KTX", "MaQuanLy": NumberInt(1), "Latitude": 10.759842459095909, "Longitude": 106.69904139371432, "DanhGia": 4.5, "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "DonGiaDien": NumberDecimal("3500.0"), "DonGiaNuoc": NumberDecimal("20000.0"), "HinhAnhCoSos": [
    { "MaAnh": NumberInt(1), "Url": "assets/images/co_so/co_so_1.jpg", "MoTa": "Ảnh cơ sở KTX Sinh Viên A #1", "IsMain": false },
    { "MaAnh": NumberInt(2), "Url": "assets/images/co_so/co_so_1_2.jpg", "MoTa": "Ảnh cơ sở KTX Sinh Viên A #2", "IsMain": false },
    { "MaAnh": NumberInt(12), "Url": "http://localhost:5137/uploads/co_so/f99e54465dae432aa258153d0d288143.jpg", "MoTa": "Ảnh cơ sở KTX Sinh Viên A #3", "IsMain": false },
    { "MaAnh": NumberInt(13), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/trosmart-images/coso_1_1780540798074.jpg", "MoTa": "Ảnh cơ sở KTX Sinh Viên A #4", "IsMain": true }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" },
    { "MaTienIch": NumberInt(5), "TenTienIch": "Giặt đồ" },
    { "MaTienIch": NumberInt(10), "TenTienIch": "Bảo vệ" }
  ] },
  { "_id": NumberInt(2), "TenCoSo": "Nhà trọ Trung Tâm B", "DiaChi": "Quận 3", "MoTa": "Cơ sở sạch sẽ, an ninh 24/7", "LoaiHinh": "Nhà trọ", "MaQuanLy": NumberInt(1), "Latitude": 10.7868, "Longitude": 106.6822, "DanhGia": 4.2, "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "DonGiaDien": NumberDecimal("3500.0"), "DonGiaNuoc": NumberDecimal("20000.0"), "HinhAnhCoSos": [
    { "MaAnh": NumberInt(3), "Url": "assets/images/co_so/co_so_2.jpg", "MoTa": "Ảnh cơ sở Nhà trọ Trung Tâm B #1", "IsMain": false },
    { "MaAnh": NumberInt(4), "Url": "assets/images/co_so/co_so_2_2.jpg", "MoTa": "Ảnh cơ sở Nhà trọ Trung Tâm B #2", "IsMain": false },
    { "MaAnh": NumberInt(7), "Url": "http://localhost:5137/uploads/co_so/aa886217b8bd47fa9aed71ed772bc24e.jpg", "MoTa": "Ảnh cơ sở Nhà trọ Trung Tâm B #3", "IsMain": false },
    { "MaAnh": NumberInt(8), "Url": "http://localhost:5137/uploads/co_so/d78ec6aba78b455dbafa1a5fa292c004.jpg", "MoTa": "Ảnh cơ sở Nhà trọ Trung Tâm B #4", "IsMain": false },
    { "MaAnh": NumberInt(9), "Url": "http://localhost:5137/uploads/co_so/e35e1dfd2cf9408eb7ea0527a2ebf037.jpg", "MoTa": "Ảnh cơ sở Nhà trọ Trung Tâm B #5", "IsMain": true }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" }
  ] },
  { "_id": NumberInt(3), "TenCoSo": "Chung cư mini C", "DiaChi": "Thủ Đức", "MoTa": "Cơ sở sạch sẽ, an ninh 24/7", "LoaiHinh": "Chung cư", "MaQuanLy": NumberInt(2), "Latitude": 10.8506, "Longitude": 106.7719, "DanhGia": 4.7, "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "DonGiaDien": NumberDecimal("3500.0"), "DonGiaNuoc": NumberDecimal("20000.0"), "HinhAnhCoSos": [
    { "MaAnh": NumberInt(5), "Url": "assets/images/co_so/co_so_3.jpg", "MoTa": "Ảnh cơ sở Chung cư mini C #1", "IsMain": true },
    { "MaAnh": NumberInt(6), "Url": "assets/images/co_so/co_so_3_2.jpg", "MoTa": "Ảnh cơ sở Chung cư mini C #2", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" },
    { "MaTienIch": NumberInt(7), "TenTienIch": "Tủ lạnh" },
    { "MaTienIch": NumberInt(9), "TenTienIch": "Nội thất" },
    { "MaTienIch": NumberInt(10), "TenTienIch": "Bảo vệ" }
  ] },
  { "_id": NumberInt(5), "TenCoSo": "Nhà trọ Bến Thành D", "DiaChi": "111 Nguyễn Thái Bình, Quận 1", "MoTa": "Nhà trọ tiện nghi ngay trung tâm Quận 1, gần chợ Bến Thành", "LoaiHinh": "Nhà trọ", "MaQuanLy": NumberInt(2), "Latitude": 10.775654529488586, "Longitude": 106.70153376752974, "DanhGia": 4.5, "TrangThai": "Hoạt động", "NgayTao": ISODate("2026-05-07T14:10:36.947Z"), "DonGiaDien": NumberDecimal("3500.0"), "DonGiaNuoc": NumberDecimal("20000.0"), "HinhAnhCoSos": [
    { "MaAnh": NumberInt(11), "Url": "http://localhost:5137/uploads/co_so/cbb6293dfa3f4acd974cbeff04c8bc3c.jpg", "MoTa": "Ảnh cơ sở t1 #1", "IsMain": true }
  ], "TienIches": [
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(11), "TenTienIch": "Gym" }
  ] }
]);
db.Phong.insertMany([
  { "_id": NumberInt(1), "MaCoSo": NumberInt(1), "SoPhong": "A101", "Tang": NumberInt(1), "DienTich": 20.0, "GiaThue": NumberDecimal("2000000.0"), "SoNguoiToiDa": NumberInt(2), "TrangThai": "Trống", "MoTa": "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(30), "Url": "http://localhost:5137/uploads/phong/scaled_co_so_2_2_1_e38412914930425289b3ebe2ee5902e8.jpg", "MoTa": "Hình ảnh phòng A101", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(8), "TenTienIch": "Ban công" },
    { "MaTienIch": NumberInt(9), "TenTienIch": "Nội thất" }
  ] },
  { "_id": NumberInt(2), "MaCoSo": NumberInt(1), "SoPhong": "A102", "Tang": NumberInt(1), "DienTich": 22.0, "GiaThue": NumberDecimal("2200000.0"), "SoNguoiToiDa": NumberInt(2), "TrangThai": "Đang thuê", "MoTa": "Phòng yên tĩnh đầy đủ nội thất, có bếp nấu ăn riêng, camera an ninh 24/7.", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(33), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/a102_coso1_20260604094127472.jpg", "MoTa": "Hình ảnh phòng A102", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" }
  ] },
  { "_id": NumberInt(3), "MaCoSo": NumberInt(1), "SoPhong": "A103", "Tang": NumberInt(1), "DienTich": 25.0, "GiaThue": NumberDecimal("2500000.0"), "SoNguoiToiDa": NumberInt(3), "TrangThai": "Trống", "MoTa": "Phòng rộng có cửa sổ thoáng, máy lạnh, máy giặt chung và bảo vệ trực 24/24.", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(34), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/a103_coso1_20260604094208968.jpg", "MoTa": "Hình ảnh phòng A103", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(8), "TenTienIch": "Ban công" }
  ] },
  { "_id": NumberInt(4), "MaCoSo": NumberInt(1), "SoPhong": "A104", "Tang": NumberInt(2), "DienTich": 30.0, "GiaThue": NumberDecimal("3000000.0"), "SoNguoiToiDa": NumberInt(4), "TrangThai": "Bảo trì", "MoTa": "Phòng mới sửa đẹp, có ban công đón nắng, wifi miễn phí và phòng tập gym.", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(35), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/a104_coso1_20260604094223480.jpg", "MoTa": "Hình ảnh phòng A104", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" }
  ] },
  { "_id": NumberInt(5), "MaCoSo": NumberInt(1), "SoPhong": "A105", "Tang": NumberInt(2), "DienTich": 28.0, "GiaThue": NumberDecimal("2800000.0"), "SoNguoiToiDa": NumberInt(3), "TrangThai": "Đang thuê", "MoTa": "Phòng thoáng mát có máy lạnh, wifi tốc độ cao, ban công rộng và nội thất cơ bản.", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(32), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/a105_coso1_20260604094105845.jpg", "MoTa": "Hình ảnh phòng A105", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" }
  ] },
  { "_id": NumberInt(6), "MaCoSo": NumberInt(1), "SoPhong": "A106", "Tang": NumberInt(2), "DienTich": 18.0, "GiaThue": NumberDecimal("1800000.0"), "SoNguoiToiDa": NumberInt(2), "TrangThai": "Trống", "MoTa": "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(6), "Url": "assets/images/phong/a106.jpg", "MoTa": "Hình ảnh phòng A106", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(5), "TenTienIch": "Giặt đồ" },
    { "MaTienIch": NumberInt(8), "TenTienIch": "Ban công" }
  ] },
  { "_id": NumberInt(7), "MaCoSo": NumberInt(1), "SoPhong": "A107", "Tang": NumberInt(3), "DienTich": 35.0, "GiaThue": NumberDecimal("3500000.0"), "SoNguoiToiDa": NumberInt(4), "TrangThai": "Trống", "MoTa": "Phòng yên tĩnh đầy đủ nội thất, có bếp nấu ăn riêng, camera an ninh 24/7.", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(7), "Url": "assets/images/phong/a107.jpg", "MoTa": "Hình ảnh phòng A107", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" },
    { "MaTienIch": NumberInt(6), "TenTienIch": "Bếp" }
  ] },
  { "_id": NumberInt(8), "MaCoSo": NumberInt(1), "SoPhong": "A108", "Tang": NumberInt(3), "DienTich": 40.0, "GiaThue": NumberDecimal("4000000.0"), "SoNguoiToiDa": NumberInt(5), "TrangThai": "Đang thuê", "MoTa": "Phòng rộng có cửa sổ thoáng, máy lạnh, máy giặt chung và bảo vệ trực 24/24.", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(8), "Url": "assets/images/phong/a108.jpg", "MoTa": "Hình ảnh phòng A108", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" },
    { "MaTienIch": NumberInt(7), "TenTienIch": "Tủ lạnh" }
  ] },
  { "_id": NumberInt(9), "MaCoSo": NumberInt(1), "SoPhong": "A109", "Tang": NumberInt(3), "DienTich": 22.0, "GiaThue": NumberDecimal("2200000.0"), "SoNguoiToiDa": NumberInt(2), "TrangThai": "Trống", "MoTa": "Phòng mới sửa đẹp, có ban công đón nắng, wifi miễn phí và phòng tập gym.", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(9), "Url": "assets/images/phong/a109.jpg", "MoTa": "Hình ảnh phòng A109", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(8), "TenTienIch": "Ban công" }
  ] },
  { "_id": NumberInt(10), "MaCoSo": NumberInt(1), "SoPhong": "A110", "Tang": NumberInt(4), "DienTich": 45.0, "GiaThue": NumberDecimal("4500000.0"), "SoNguoiToiDa": NumberInt(5), "TrangThai": "Trống", "MoTa": "Phòng thoáng mát có máy lạnh, wifi tốc độ cao, ban công rộng và nội thất cơ bản.", "NgayTao": ISODate("2026-05-05T15:11:41.920Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(31), "Url": "http://localhost:5137/uploads/phong/scaled_co_so_2_2_1_07ebe15911cf411dabcd96a1407a53e9.jpg", "MoTa": "Hình ảnh phòng A110", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" },
    { "MaTienIch": NumberInt(9), "TenTienIch": "Nội thất" }
  ] },
  { "_id": NumberInt(11), "MaCoSo": NumberInt(2), "SoPhong": "B101", "Tang": NumberInt(1), "DienTich": 18.0, "GiaThue": NumberDecimal("1800000.0"), "SoNguoiToiDa": NumberInt(2), "TrangThai": "Trống", "MoTa": "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(36), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/b101_coso2_20260604094239536.jpg", "MoTa": "Hình ảnh phòng B101", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(6), "TenTienIch": "Bếp" },
    { "MaTienIch": NumberInt(7), "TenTienIch": "Tủ lạnh" }
  ] },
  { "_id": NumberInt(12), "MaCoSo": NumberInt(2), "SoPhong": "B102", "Tang": NumberInt(1), "DienTich": 20.0, "GiaThue": NumberDecimal("2000000.0"), "SoNguoiToiDa": NumberInt(2), "TrangThai": "Đang thuê", "MoTa": "Phòng yên tĩnh đầy đủ nội thất, có bếp nấu ăn riêng, camera an ninh 24/7.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(37), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/b102_coso2_20260604094250783.jpg", "MoTa": "Hình ảnh phòng B102", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(5), "TenTienIch": "Giặt đồ" },
    { "MaTienIch": NumberInt(8), "TenTienIch": "Ban công" }
  ] },
  { "_id": NumberInt(13), "MaCoSo": NumberInt(2), "SoPhong": "B103", "Tang": NumberInt(2), "DienTich": 22.0, "GiaThue": NumberDecimal("2200000.0"), "SoNguoiToiDa": NumberInt(2), "TrangThai": "Trống", "MoTa": "Phòng rộng có cửa sổ thoáng, máy lạnh, máy giặt chung và bảo vệ trực 24/24.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(38), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/b103_coso2_20260604094301313.jpg", "MoTa": "Hình ảnh phòng B103", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(8), "TenTienIch": "Ban công" },
    { "MaTienIch": NumberInt(9), "TenTienIch": "Nội thất" }
  ] },
  { "_id": NumberInt(14), "MaCoSo": NumberInt(2), "SoPhong": "B104", "Tang": NumberInt(2), "DienTich": 25.0, "GiaThue": NumberDecimal("2500000.0"), "SoNguoiToiDa": NumberInt(3), "TrangThai": "Trống", "MoTa": "Phòng mới sửa đẹp, có ban công đón nắng, wifi miễn phí và phòng tập gym.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(39), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/b104_coso2_20260604094311516.webp", "MoTa": "Hình ảnh phòng B104", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(10), "TenTienIch": "Bảo vệ" },
    { "MaTienIch": NumberInt(11), "TenTienIch": "Gym" }
  ] },
  { "_id": NumberInt(15), "MaCoSo": NumberInt(2), "SoPhong": "B105", "Tang": NumberInt(2), "DienTich": 27.0, "GiaThue": NumberDecimal("2700000.0"), "SoNguoiToiDa": NumberInt(3), "TrangThai": "Đang thuê", "MoTa": "Phòng thoáng mát có máy lạnh, wifi tốc độ cao, ban công rộng và nội thất cơ bản.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(40), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/b105_coso2_20260604094323480.jpg", "MoTa": "Hình ảnh phòng B105", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" }
  ] },
  { "_id": NumberInt(16), "MaCoSo": NumberInt(2), "SoPhong": "B106", "Tang": NumberInt(3), "DienTich": 30.0, "GiaThue": NumberDecimal("3000000.0"), "SoNguoiToiDa": NumberInt(4), "TrangThai": "Trống", "MoTa": "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(41), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/b106_coso2_20260604094334315.jpg", "MoTa": "Hình ảnh phòng B106", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(6), "TenTienIch": "Bếp" },
    { "MaTienIch": NumberInt(7), "TenTienIch": "Tủ lạnh" }
  ] },
  { "_id": NumberInt(17), "MaCoSo": NumberInt(2), "SoPhong": "B107", "Tang": NumberInt(3), "DienTich": 32.0, "GiaThue": NumberDecimal("3200000.0"), "SoNguoiToiDa": NumberInt(4), "TrangThai": "Bảo trì", "MoTa": "Phòng yên tĩnh đầy đủ nội thất, có bếp nấu ăn riêng, camera an ninh 24/7.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(42), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/b107_coso2_20260604094347000.jpg", "MoTa": "Hình ảnh phòng B107", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(5), "TenTienIch": "Giặt đồ" },
    { "MaTienIch": NumberInt(8), "TenTienIch": "Ban công" }
  ] },
  { "_id": NumberInt(18), "MaCoSo": NumberInt(2), "SoPhong": "B108", "Tang": NumberInt(3), "DienTich": 35.0, "GiaThue": NumberDecimal("3500000.0"), "SoNguoiToiDa": NumberInt(4), "TrangThai": "Trống", "MoTa": "Phòng rộng có cửa sổ thoáng, máy lạnh, máy giặt chung và bảo vệ trực 24/24.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(43), "Url": "https://rqrsmfmcnbptpuftbdiv.supabase.co/storage/v1/object/public/phong/b108_coso2_20260604094401602.jpg", "MoTa": "Hình ảnh phòng B108", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(8), "TenTienIch": "Ban công" },
    { "MaTienIch": NumberInt(9), "TenTienIch": "Nội thất" }
  ] },
  { "_id": NumberInt(19), "MaCoSo": NumberInt(3), "SoPhong": "C101", "Tang": NumberInt(1), "DienTich": 20.0, "GiaThue": NumberDecimal("2100000.0"), "SoNguoiToiDa": NumberInt(2), "TrangThai": "Trống", "MoTa": "Phòng mới sửa đẹp, có ban công đón nắng, wifi miễn phí và phòng tập gym.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(19), "Url": "assets/images/phong/c101.jpg", "MoTa": "Hình ảnh phòng C101", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(10), "TenTienIch": "Bảo vệ" },
    { "MaTienIch": NumberInt(11), "TenTienIch": "Gym" }
  ] },
  { "_id": NumberInt(20), "MaCoSo": NumberInt(3), "SoPhong": "C102", "Tang": NumberInt(1), "DienTich": 22.0, "GiaThue": NumberDecimal("2300000.0"), "SoNguoiToiDa": NumberInt(2), "TrangThai": "Đang thuê", "MoTa": "Phòng thoáng mát có máy lạnh, wifi tốc độ cao, ban công rộng và nội thất cơ bản.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(20), "Url": "assets/images/phong/c102.jpg", "MoTa": "Hình ảnh phòng C102", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" }
  ] },
  { "_id": NumberInt(21), "MaCoSo": NumberInt(3), "SoPhong": "C103", "Tang": NumberInt(2), "DienTich": 25.0, "GiaThue": NumberDecimal("2600000.0"), "SoNguoiToiDa": NumberInt(3), "TrangThai": "Trống", "MoTa": "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(21), "Url": "assets/images/phong/c103.jpg", "MoTa": "Hình ảnh phòng C103", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(6), "TenTienIch": "Bếp" },
    { "MaTienIch": NumberInt(7), "TenTienIch": "Tủ lạnh" }
  ] },
  { "_id": NumberInt(22), "MaCoSo": NumberInt(3), "SoPhong": "C104", "Tang": NumberInt(2), "DienTich": 28.0, "GiaThue": NumberDecimal("2900000.0"), "SoNguoiToiDa": NumberInt(3), "TrangThai": "Đang thuê", "MoTa": "Phòng yên tĩnh đầy đủ nội thất, có bếp nấu ăn riêng, camera an ninh 24/7.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(22), "Url": "assets/images/phong/c104.jpg", "MoTa": "Hình ảnh phòng C104", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(5), "TenTienIch": "Giặt đồ" },
    { "MaTienIch": NumberInt(8), "TenTienIch": "Ban công" }
  ] },
  { "_id": NumberInt(23), "MaCoSo": NumberInt(3), "SoPhong": "C105", "Tang": NumberInt(2), "DienTich": 30.0, "GiaThue": NumberDecimal("3100000.0"), "SoNguoiToiDa": NumberInt(4), "TrangThai": "Trống", "MoTa": "Phòng rộng có cửa sổ thoáng, máy lạnh, máy giặt chung và bảo vệ trực 24/24.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(23), "Url": "assets/images/phong/c105.jpg", "MoTa": "Hình ảnh phòng C105", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(8), "TenTienIch": "Ban công" },
    { "MaTienIch": NumberInt(9), "TenTienIch": "Nội thất" }
  ] },
  { "_id": NumberInt(24), "MaCoSo": NumberInt(3), "SoPhong": "C106", "Tang": NumberInt(3), "DienTich": 35.0, "GiaThue": NumberDecimal("3600000.0"), "SoNguoiToiDa": NumberInt(4), "TrangThai": "Đang thuê", "MoTa": "Phòng mới sửa đẹp, có ban công đón nắng, wifi miễn phí và phòng tập gym.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(24), "Url": "assets/images/phong/c106.jpg", "MoTa": "Hình ảnh phòng C106", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(10), "TenTienIch": "Bảo vệ" },
    { "MaTienIch": NumberInt(11), "TenTienIch": "Gym" }
  ] },
  { "_id": NumberInt(25), "MaCoSo": NumberInt(3), "SoPhong": "C107", "Tang": NumberInt(3), "DienTich": 38.0, "GiaThue": NumberDecimal("3800000.0"), "SoNguoiToiDa": NumberInt(4), "TrangThai": "Bảo trì", "MoTa": "Phòng thoáng mát có máy lạnh, wifi tốc độ cao, ban công rộng và nội thất cơ bản.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(25), "Url": "assets/images/phong/c107.jpg", "MoTa": "Hình ảnh phòng C107", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(3), "TenTienIch": "Chỗ để xe" },
    { "MaTienIch": NumberInt(4), "TenTienIch": "Camera" }
  ] },
  { "_id": NumberInt(26), "MaCoSo": NumberInt(3), "SoPhong": "C108", "Tang": NumberInt(3), "DienTich": 40.0, "GiaThue": NumberDecimal("4000000.0"), "SoNguoiToiDa": NumberInt(5), "TrangThai": "Trống", "MoTa": "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", "NgayTao": ISODate("2026-05-05T15:11:41.923Z"), "HinhAnhPhongs": [
    { "MaAnh": NumberInt(26), "Url": "assets/images/phong/c108.jpg", "MoTa": "Hình ảnh phòng C108", "IsMain": false }
  ], "TienIches": [
    { "MaTienIch": NumberInt(1), "TenTienIch": "Wifi" },
    { "MaTienIch": NumberInt(2), "TenTienIch": "Máy lạnh" },
    { "MaTienIch": NumberInt(6), "TenTienIch": "Bếp" },
    { "MaTienIch": NumberInt(7), "TenTienIch": "Tủ lạnh" }
  ] }
]);
db.HopDongThue.insertMany([
  { "_id": NumberInt(1), "MaPhong": NumberInt(2), "MaKhach": NumberInt(1), "NgayBatDau": ISODate("2023-01-01T00:00:00Z"), "NgayKetThuc": ISODate("2027-01-01T00:00:00Z"), "TienCoc": NumberDecimal("2200000.0"), "TrangThai": "Đang hiệu lực", "NgayTao": ISODate("2026-06-04T09:32:22.960Z"), "ChuKy": "12 tháng", "ChiSoDienCu": NumberInt(1250), "ChiSoNuocCu": NumberInt(430), "UrlChuKyKhach": null, "ContractHash": "SHA256_HD_0001", "PublicKeyKhach": null, "NgayKy": ISODate("2026-06-04T09:32:22.960Z"), "LyDoKetThucSom": null, "NgayMuonKetThuc": null, "LichSuGiaHans": [
    { "NgayGiaHan": ISODate("2025-01-01T09:00:00Z"), "TuNgay": ISODate("2025-01-01T00:00:00Z"), "DenNgay": ISODate("2027-01-01T00:00:00Z"), "GhiChu": "Gia hạn hợp đồng thêm 2 năm" }
  ] },
  { "_id": NumberInt(2), "MaPhong": NumberInt(12), "MaKhach": NumberInt(2), "NgayBatDau": ISODate("2023-05-15T00:00:00Z"), "NgayKetThuc": null, "TienCoc": NumberDecimal("2000000.0"), "TrangThai": "Đang hiệu lực", "NgayTao": ISODate("2026-06-04T09:32:22.960Z"), "ChuKy": "12 tháng", "ChiSoDienCu": NumberInt(2100), "ChiSoNuocCu": NumberInt(150), "UrlChuKyKhach": null, "ContractHash": "SHA256_HD_0002", "PublicKeyKhach": null, "NgayKy": ISODate("2026-06-04T09:32:22.960Z"), "LyDoKetThucSom": null, "NgayMuonKetThuc": null, "LichSuGiaHans": [] },
  { "_id": NumberInt(3), "MaPhong": NumberInt(24), "MaKhach": NumberInt(3), "NgayBatDau": ISODate("2024-02-10T00:00:00Z"), "NgayKetThuc": null, "TienCoc": NumberDecimal("2900000.0"), "TrangThai": "Đang hiệu lực", "NgayTao": ISODate("2026-06-04T09:32:22.960Z"), "ChuKy": "12 tháng", "ChiSoDienCu": NumberInt(300), "ChiSoNuocCu": NumberInt(80), "UrlChuKyKhach": null, "ContractHash": "SHA256_HD_0003", "PublicKeyKhach": null, "NgayKy": ISODate("2026-06-04T09:32:22.960Z"), "LyDoKetThucSom": null, "NgayMuonKetThuc": null, "LichSuGiaHans": [] },
  { "_id": NumberInt(4), "MaPhong": NumberInt(5), "MaKhach": NumberInt(4), "NgayBatDau": ISODate("2025-06-01T00:00:00Z"), "NgayKetThuc": ISODate("2027-06-01T00:00:00Z"), "TienCoc": NumberDecimal("2800000.0"), "TrangThai": "Đang hiệu lực", "NgayTao": ISODate("2025-06-01T09:00:00Z"), "ChuKy": "12 tháng", "ChiSoDienCu": NumberInt(800), "ChiSoNuocCu": NumberInt(200), "UrlChuKyKhach": null, "ContractHash": "SHA256_HD_0004", "PublicKeyKhach": null, "NgayKy": ISODate("2025-06-01T09:30:00Z"), "LyDoKetThucSom": null, "NgayMuonKetThuc": null, "LichSuGiaHans": [
    { "NgayGiaHan": ISODate("2026-05-01T10:00:00Z"), "TuNgay": ISODate("2026-05-01T00:00:00Z"), "DenNgay": ISODate("2027-06-01T00:00:00Z"), "GhiChu": "Gia hạn lần 1 - 12 tháng" }
  ] },
  { "_id": NumberInt(5), "MaPhong": NumberInt(8), "MaKhach": NumberInt(5), "NgayBatDau": ISODate("2025-08-15T00:00:00Z"), "NgayKetThuc": ISODate("2027-08-15T00:00:00Z"), "TienCoc": NumberDecimal("4000000.0"), "TrangThai": "Đang hiệu lực", "NgayTao": ISODate("2025-08-15T09:00:00Z"), "ChuKy": "12 tháng", "ChiSoDienCu": NumberInt(1500), "ChiSoNuocCu": NumberInt(350), "UrlChuKyKhach": null, "ContractHash": "SHA256_HD_0005", "PublicKeyKhach": null, "NgayKy": ISODate("2025-08-15T09:30:00Z"), "LyDoKetThucSom": null, "NgayMuonKetThuc": null, "LichSuGiaHans": [] },
  { "_id": NumberInt(6), "MaPhong": NumberInt(15), "MaKhach": NumberInt(6), "NgayBatDau": ISODate("2025-10-01T00:00:00Z"), "NgayKetThuc": ISODate("2027-10-01T00:00:00Z"), "TienCoc": NumberDecimal("2700000.0"), "TrangThai": "Đang hiệu lực", "NgayTao": ISODate("2025-10-01T09:00:00Z"), "ChuKy": "12 tháng", "ChiSoDienCu": NumberInt(620), "ChiSoNuocCu": NumberInt(140), "UrlChuKyKhach": null, "ContractHash": "SHA256_HD_0006", "PublicKeyKhach": null, "NgayKy": ISODate("2025-10-01T09:30:00Z"), "LyDoKetThucSom": null, "NgayMuonKetThuc": null, "LichSuGiaHans": [] },
  { "_id": NumberInt(7), "MaPhong": NumberInt(20), "MaKhach": NumberInt(7), "NgayBatDau": ISODate("2025-11-10T00:00:00Z"), "NgayKetThuc": ISODate("2027-11-10T00:00:00Z"), "TienCoc": NumberDecimal("2300000.0"), "TrangThai": "Đang hiệu lực", "NgayTao": ISODate("2025-11-10T09:00:00Z"), "ChuKy": "12 tháng", "ChiSoDienCu": NumberInt(410), "ChiSoNuocCu": NumberInt(95), "UrlChuKyKhach": null, "ContractHash": "SHA256_HD_0007", "PublicKeyKhach": null, "NgayKy": ISODate("2025-11-10T09:30:00Z"), "LyDoKetThucSom": null, "NgayMuonKetThuc": null, "LichSuGiaHans": [
    { "NgayGiaHan": ISODate("2026-05-01T10:00:00Z"), "TuNgay": ISODate("2026-05-01T00:00:00Z"), "DenNgay": ISODate("2027-11-10T00:00:00Z"), "GhiChu": "Gia hạn giữ nguyên giá" }
  ] },
  { "_id": NumberInt(8), "MaPhong": NumberInt(22), "MaKhach": NumberInt(8), "NgayBatDau": ISODate("2026-01-05T00:00:00Z"), "NgayKetThuc": ISODate("2027-01-05T00:00:00Z"), "TienCoc": NumberDecimal("2900000.0"), "TrangThai": "Chờ kết thúc sớm", "NgayTao": ISODate("2026-01-05T09:00:00Z"), "ChuKy": "12 tháng", "ChiSoDienCu": NumberInt(530), "ChiSoNuocCu": NumberInt(110), "UrlChuKyKhach": null, "ContractHash": "SHA256_HD_0008", "PublicKeyKhach": null, "NgayKy": ISODate("2026-01-05T09:30:00Z"), "LyDoKetThucSom": "Chuyển công tác sang quận khác", "NgayMuonKetThuc": ISODate("2026-12-31T00:00:00Z"), "LichSuGiaHans": [] },
  { "_id": NumberInt(9), "MaPhong": NumberInt(6), "MaKhach": NumberInt(9), "NgayBatDau": ISODate("2024-05-01T00:00:00Z"), "NgayKetThuc": ISODate("2026-05-01T00:00:00Z"), "TienCoc": NumberDecimal("1800000.0"), "TrangThai": "Đã kết thúc", "NgayTao": ISODate("2024-05-01T09:00:00Z"), "ChuKy": "12 tháng", "ChiSoDienCu": NumberInt(110), "ChiSoNuocCu": NumberInt(40), "UrlChuKyKhach": null, "ContractHash": "SHA256_HD_0009", "PublicKeyKhach": null, "NgayKy": ISODate("2024-05-01T09:30:00Z"), "LyDoKetThucSom": null, "NgayMuonKetThuc": null, "LichSuGiaHans": [] }
]);
db.ChiSoDienNuoc.insertMany([
  { "_id": NumberInt(1), "MaPhong": NumberInt(2), "Thang": NumberInt(10), "Nam": NumberInt(2024), "ChiSoDienCu": NumberInt(1250), "ChiSoDienMoi": NumberInt(1342), "ChiSoNuocCu": NumberInt(430), "ChiSoNuocMoi": NumberInt(438), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-04T09:32:22.973Z") },
  { "_id": NumberInt(2), "MaPhong": NumberInt(12), "Thang": NumberInt(10), "Nam": NumberInt(2024), "ChiSoDienCu": NumberInt(2100), "ChiSoDienMoi": NumberInt(2185), "ChiSoNuocCu": NumberInt(150), "ChiSoNuocMoi": NumberInt(156), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-04T09:32:22.973Z") },
  { "_id": NumberInt(3), "MaPhong": NumberInt(24), "Thang": NumberInt(9), "Nam": NumberInt(2024), "ChiSoDienCu": NumberInt(300), "ChiSoDienMoi": NumberInt(450), "ChiSoNuocCu": NumberInt(80), "ChiSoNuocMoi": NumberInt(92), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-04T09:32:22.973Z") },
  { "_id": NumberInt(4), "MaPhong": NumberInt(5), "Thang": NumberInt(10), "Nam": NumberInt(2024), "ChiSoDienCu": NumberInt(800), "ChiSoDienMoi": NumberInt(865), "ChiSoNuocCu": NumberInt(200), "ChiSoNuocMoi": NumberInt(210), "DaLapHoaDon": false, "NgayCapNhat": ISODate("2026-06-04T09:32:22.973Z") },
  { "_id": NumberInt(5), "MaPhong": NumberInt(8), "Thang": NumberInt(10), "Nam": NumberInt(2024), "ChiSoDienCu": NumberInt(1500), "ChiSoDienMoi": null, "ChiSoNuocCu": NumberInt(350), "ChiSoNuocMoi": null, "DaLapHoaDon": false, "NgayCapNhat": ISODate("2026-06-04T09:32:22.973Z") },
  { "_id": NumberInt(6), "MaPhong": NumberInt(2), "Thang": NumberInt(6), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1400), "ChiSoDienMoi": NumberInt(1475), "ChiSoNuocCu": NumberInt(450), "ChiSoNuocMoi": NumberInt(457), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-28T10:00:00Z") },
  { "_id": NumberInt(7), "MaPhong": NumberInt(12), "Thang": NumberInt(6), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(2250), "ChiSoDienMoi": NumberInt(2333), "ChiSoNuocCu": NumberInt(170), "ChiSoNuocMoi": NumberInt(178), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-28T10:00:00Z") },
  { "_id": NumberInt(8), "MaPhong": NumberInt(24), "Thang": NumberInt(6), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(520), "ChiSoDienMoi": NumberInt(611), "ChiSoNuocCu": NumberInt(105), "ChiSoNuocMoi": NumberInt(114), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-28T10:00:00Z") },
  { "_id": NumberInt(9), "MaPhong": NumberInt(5), "Thang": NumberInt(6), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(920), "ChiSoDienMoi": NumberInt(1019), "ChiSoNuocCu": NumberInt(220), "ChiSoNuocMoi": NumberInt(230), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-28T10:00:00Z") },
  { "_id": NumberInt(10), "MaPhong": NumberInt(8), "Thang": NumberInt(6), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1650), "ChiSoDienMoi": NumberInt(1757), "ChiSoNuocCu": NumberInt(380), "ChiSoNuocMoi": NumberInt(387), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-28T10:00:00Z") },
  { "_id": NumberInt(11), "MaPhong": NumberInt(15), "Thang": NumberInt(6), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(700), "ChiSoDienMoi": NumberInt(815), "ChiSoNuocCu": NumberInt(155), "ChiSoNuocMoi": NumberInt(163), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-28T10:00:00Z") },
  { "_id": NumberInt(12), "MaPhong": NumberInt(20), "Thang": NumberInt(6), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(480), "ChiSoDienMoi": NumberInt(603), "ChiSoNuocCu": NumberInt(110), "ChiSoNuocMoi": NumberInt(119), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-28T10:00:00Z") },
  { "_id": NumberInt(13), "MaPhong": NumberInt(22), "Thang": NumberInt(6), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(600), "ChiSoDienMoi": NumberInt(731), "ChiSoNuocCu": NumberInt(125), "ChiSoNuocMoi": NumberInt(135), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-06-28T10:00:00Z") },
  { "_id": NumberInt(14), "MaPhong": NumberInt(2), "Thang": NumberInt(7), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1475), "ChiSoDienMoi": NumberInt(1550), "ChiSoNuocCu": NumberInt(457), "ChiSoNuocMoi": NumberInt(464), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-07-28T10:00:00Z") },
  { "_id": NumberInt(15), "MaPhong": NumberInt(12), "Thang": NumberInt(7), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(2333), "ChiSoDienMoi": NumberInt(2416), "ChiSoNuocCu": NumberInt(178), "ChiSoNuocMoi": NumberInt(186), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-07-28T10:00:00Z") },
  { "_id": NumberInt(16), "MaPhong": NumberInt(24), "Thang": NumberInt(7), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(611), "ChiSoDienMoi": NumberInt(702), "ChiSoNuocCu": NumberInt(114), "ChiSoNuocMoi": NumberInt(123), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-07-28T10:00:00Z") },
  { "_id": NumberInt(17), "MaPhong": NumberInt(5), "Thang": NumberInt(7), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1019), "ChiSoDienMoi": NumberInt(1118), "ChiSoNuocCu": NumberInt(230), "ChiSoNuocMoi": NumberInt(240), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-07-28T10:00:00Z") },
  { "_id": NumberInt(18), "MaPhong": NumberInt(8), "Thang": NumberInt(7), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1757), "ChiSoDienMoi": NumberInt(1864), "ChiSoNuocCu": NumberInt(387), "ChiSoNuocMoi": NumberInt(394), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-07-28T10:00:00Z") },
  { "_id": NumberInt(19), "MaPhong": NumberInt(15), "Thang": NumberInt(7), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(815), "ChiSoDienMoi": NumberInt(930), "ChiSoNuocCu": NumberInt(163), "ChiSoNuocMoi": NumberInt(171), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-07-28T10:00:00Z") },
  { "_id": NumberInt(20), "MaPhong": NumberInt(20), "Thang": NumberInt(7), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(603), "ChiSoDienMoi": NumberInt(726), "ChiSoNuocCu": NumberInt(119), "ChiSoNuocMoi": NumberInt(128), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-07-28T10:00:00Z") },
  { "_id": NumberInt(21), "MaPhong": NumberInt(22), "Thang": NumberInt(7), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(731), "ChiSoDienMoi": NumberInt(862), "ChiSoNuocCu": NumberInt(135), "ChiSoNuocMoi": NumberInt(145), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-07-28T10:00:00Z") },
  { "_id": NumberInt(22), "MaPhong": NumberInt(2), "Thang": NumberInt(8), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1550), "ChiSoDienMoi": NumberInt(1625), "ChiSoNuocCu": NumberInt(464), "ChiSoNuocMoi": NumberInt(471), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-08-28T10:00:00Z") },
  { "_id": NumberInt(23), "MaPhong": NumberInt(12), "Thang": NumberInt(8), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(2416), "ChiSoDienMoi": NumberInt(2499), "ChiSoNuocCu": NumberInt(186), "ChiSoNuocMoi": NumberInt(194), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-08-28T10:00:00Z") },
  { "_id": NumberInt(24), "MaPhong": NumberInt(24), "Thang": NumberInt(8), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(702), "ChiSoDienMoi": NumberInt(793), "ChiSoNuocCu": NumberInt(123), "ChiSoNuocMoi": NumberInt(132), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-08-28T10:00:00Z") },
  { "_id": NumberInt(25), "MaPhong": NumberInt(5), "Thang": NumberInt(8), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1118), "ChiSoDienMoi": NumberInt(1217), "ChiSoNuocCu": NumberInt(240), "ChiSoNuocMoi": NumberInt(250), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-08-28T10:00:00Z") },
  { "_id": NumberInt(26), "MaPhong": NumberInt(8), "Thang": NumberInt(8), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1864), "ChiSoDienMoi": NumberInt(1971), "ChiSoNuocCu": NumberInt(394), "ChiSoNuocMoi": NumberInt(401), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-08-28T10:00:00Z") },
  { "_id": NumberInt(27), "MaPhong": NumberInt(15), "Thang": NumberInt(8), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(930), "ChiSoDienMoi": NumberInt(1045), "ChiSoNuocCu": NumberInt(171), "ChiSoNuocMoi": NumberInt(179), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-08-28T10:00:00Z") },
  { "_id": NumberInt(28), "MaPhong": NumberInt(20), "Thang": NumberInt(8), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(726), "ChiSoDienMoi": NumberInt(849), "ChiSoNuocCu": NumberInt(128), "ChiSoNuocMoi": NumberInt(137), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-08-28T10:00:00Z") },
  { "_id": NumberInt(29), "MaPhong": NumberInt(22), "Thang": NumberInt(8), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(862), "ChiSoDienMoi": NumberInt(993), "ChiSoNuocCu": NumberInt(145), "ChiSoNuocMoi": NumberInt(155), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-08-28T10:00:00Z") },
  { "_id": NumberInt(30), "MaPhong": NumberInt(2), "Thang": NumberInt(9), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1625), "ChiSoDienMoi": NumberInt(1700), "ChiSoNuocCu": NumberInt(471), "ChiSoNuocMoi": NumberInt(478), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-09-28T10:00:00Z") },
  { "_id": NumberInt(31), "MaPhong": NumberInt(12), "Thang": NumberInt(9), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(2499), "ChiSoDienMoi": NumberInt(2582), "ChiSoNuocCu": NumberInt(194), "ChiSoNuocMoi": NumberInt(202), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-09-28T10:00:00Z") },
  { "_id": NumberInt(32), "MaPhong": NumberInt(24), "Thang": NumberInt(9), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(793), "ChiSoDienMoi": NumberInt(884), "ChiSoNuocCu": NumberInt(132), "ChiSoNuocMoi": NumberInt(141), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-09-28T10:00:00Z") },
  { "_id": NumberInt(33), "MaPhong": NumberInt(5), "Thang": NumberInt(9), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1217), "ChiSoDienMoi": NumberInt(1316), "ChiSoNuocCu": NumberInt(250), "ChiSoNuocMoi": NumberInt(260), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-09-28T10:00:00Z") },
  { "_id": NumberInt(34), "MaPhong": NumberInt(8), "Thang": NumberInt(9), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1971), "ChiSoDienMoi": NumberInt(2078), "ChiSoNuocCu": NumberInt(401), "ChiSoNuocMoi": NumberInt(408), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-09-28T10:00:00Z") },
  { "_id": NumberInt(35), "MaPhong": NumberInt(15), "Thang": NumberInt(9), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1045), "ChiSoDienMoi": NumberInt(1160), "ChiSoNuocCu": NumberInt(179), "ChiSoNuocMoi": NumberInt(187), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-09-28T10:00:00Z") },
  { "_id": NumberInt(36), "MaPhong": NumberInt(20), "Thang": NumberInt(9), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(849), "ChiSoDienMoi": NumberInt(972), "ChiSoNuocCu": NumberInt(137), "ChiSoNuocMoi": NumberInt(146), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-09-28T10:00:00Z") },
  { "_id": NumberInt(37), "MaPhong": NumberInt(22), "Thang": NumberInt(9), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(993), "ChiSoDienMoi": NumberInt(1124), "ChiSoNuocCu": NumberInt(155), "ChiSoNuocMoi": NumberInt(165), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-09-28T10:00:00Z") },
  { "_id": NumberInt(38), "MaPhong": NumberInt(2), "Thang": NumberInt(10), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1700), "ChiSoDienMoi": NumberInt(1775), "ChiSoNuocCu": NumberInt(478), "ChiSoNuocMoi": NumberInt(485), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-10-28T10:00:00Z") },
  { "_id": NumberInt(39), "MaPhong": NumberInt(12), "Thang": NumberInt(10), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(2582), "ChiSoDienMoi": NumberInt(2665), "ChiSoNuocCu": NumberInt(202), "ChiSoNuocMoi": NumberInt(210), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-10-28T10:00:00Z") },
  { "_id": NumberInt(40), "MaPhong": NumberInt(24), "Thang": NumberInt(10), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(884), "ChiSoDienMoi": NumberInt(975), "ChiSoNuocCu": NumberInt(141), "ChiSoNuocMoi": NumberInt(150), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-10-28T10:00:00Z") },
  { "_id": NumberInt(41), "MaPhong": NumberInt(5), "Thang": NumberInt(10), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1316), "ChiSoDienMoi": NumberInt(1415), "ChiSoNuocCu": NumberInt(260), "ChiSoNuocMoi": NumberInt(270), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-10-28T10:00:00Z") },
  { "_id": NumberInt(42), "MaPhong": NumberInt(8), "Thang": NumberInt(10), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(2078), "ChiSoDienMoi": NumberInt(2185), "ChiSoNuocCu": NumberInt(408), "ChiSoNuocMoi": NumberInt(415), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-10-28T10:00:00Z") },
  { "_id": NumberInt(43), "MaPhong": NumberInt(15), "Thang": NumberInt(10), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1160), "ChiSoDienMoi": NumberInt(1275), "ChiSoNuocCu": NumberInt(187), "ChiSoNuocMoi": NumberInt(195), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-10-28T10:00:00Z") },
  { "_id": NumberInt(44), "MaPhong": NumberInt(20), "Thang": NumberInt(10), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(972), "ChiSoDienMoi": NumberInt(1095), "ChiSoNuocCu": NumberInt(146), "ChiSoNuocMoi": NumberInt(155), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-10-28T10:00:00Z") },
  { "_id": NumberInt(45), "MaPhong": NumberInt(22), "Thang": NumberInt(10), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1124), "ChiSoDienMoi": NumberInt(1255), "ChiSoNuocCu": NumberInt(165), "ChiSoNuocMoi": NumberInt(175), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-10-28T10:00:00Z") },
  { "_id": NumberInt(46), "MaPhong": NumberInt(2), "Thang": NumberInt(11), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1775), "ChiSoDienMoi": NumberInt(1850), "ChiSoNuocCu": NumberInt(485), "ChiSoNuocMoi": NumberInt(492), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-11-28T10:00:00Z") },
  { "_id": NumberInt(47), "MaPhong": NumberInt(12), "Thang": NumberInt(11), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(2665), "ChiSoDienMoi": NumberInt(2748), "ChiSoNuocCu": NumberInt(210), "ChiSoNuocMoi": NumberInt(218), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-11-28T10:00:00Z") },
  { "_id": NumberInt(48), "MaPhong": NumberInt(24), "Thang": NumberInt(11), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(975), "ChiSoDienMoi": NumberInt(1066), "ChiSoNuocCu": NumberInt(150), "ChiSoNuocMoi": NumberInt(159), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-11-28T10:00:00Z") },
  { "_id": NumberInt(49), "MaPhong": NumberInt(5), "Thang": NumberInt(11), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1415), "ChiSoDienMoi": NumberInt(1514), "ChiSoNuocCu": NumberInt(270), "ChiSoNuocMoi": NumberInt(280), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-11-28T10:00:00Z") },
  { "_id": NumberInt(50), "MaPhong": NumberInt(8), "Thang": NumberInt(11), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(2185), "ChiSoDienMoi": NumberInt(2292), "ChiSoNuocCu": NumberInt(415), "ChiSoNuocMoi": NumberInt(422), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-11-28T10:00:00Z") },
  { "_id": NumberInt(51), "MaPhong": NumberInt(15), "Thang": NumberInt(11), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1275), "ChiSoDienMoi": NumberInt(1390), "ChiSoNuocCu": NumberInt(195), "ChiSoNuocMoi": NumberInt(203), "DaLapHoaDon": true, "NgayCapNhat": ISODate("2026-11-28T10:00:00Z") },
  { "_id": NumberInt(52), "MaPhong": NumberInt(20), "Thang": NumberInt(11), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1095), "ChiSoDienMoi": NumberInt(1218), "ChiSoNuocCu": NumberInt(155), "ChiSoNuocMoi": NumberInt(164), "DaLapHoaDon": false, "NgayCapNhat": ISODate("2026-11-28T10:00:00Z") },
  { "_id": NumberInt(53), "MaPhong": NumberInt(22), "Thang": NumberInt(11), "Nam": NumberInt(2026), "ChiSoDienCu": NumberInt(1255), "ChiSoDienMoi": NumberInt(1386), "ChiSoNuocCu": NumberInt(175), "ChiSoNuocMoi": NumberInt(185), "DaLapHoaDon": false, "NgayCapNhat": ISODate("2026-11-28T10:00:00Z") }
]);
db.HoaDon.insertMany([
  { "_id": NumberInt(1), "MaPhong": NumberInt(2), "MaKhach": NumberInt(1), "Thang": NumberInt(6), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2200000.0"), "ChiSoDienCu": NumberInt(1400), "ChiSoDienMoi": NumberInt(1475), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(450), "ChiSoNuocMoi": NumberInt(457), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2702500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-06-28T00:00:00Z"), "HanThanhToan": ISODate("2026-07-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-07-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("2702500.0"), "NgayThanhToan": ISODate("2026-07-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T6/2026" }
  ] },
  { "_id": NumberInt(2), "MaPhong": NumberInt(12), "MaKhach": NumberInt(2), "Thang": NumberInt(6), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2000000.0"), "ChiSoDienCu": NumberInt(2250), "ChiSoDienMoi": NumberInt(2333), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(170), "ChiSoNuocMoi": NumberInt(178), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2550500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-06-28T00:00:00Z"), "HanThanhToan": ISODate("2026-07-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-07-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("2550500.0"), "NgayThanhToan": ISODate("2026-07-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T6/2026" }
  ] },
  { "_id": NumberInt(3), "MaPhong": NumberInt(24), "MaKhach": NumberInt(3), "Thang": NumberInt(6), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("3600000.0"), "ChiSoDienCu": NumberInt(520), "ChiSoDienMoi": NumberInt(611), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(105), "ChiSoNuocMoi": NumberInt(114), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("4198500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-06-28T00:00:00Z"), "HanThanhToan": ISODate("2026-07-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-07-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("4198500.0"), "NgayThanhToan": ISODate("2026-07-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T6/2026" }
  ] },
  { "_id": NumberInt(4), "MaPhong": NumberInt(5), "MaKhach": NumberInt(4), "Thang": NumberInt(6), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2800000.0"), "ChiSoDienCu": NumberInt(920), "ChiSoDienMoi": NumberInt(1019), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(220), "ChiSoNuocMoi": NumberInt(230), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3446500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-06-28T00:00:00Z"), "HanThanhToan": ISODate("2026-07-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-07-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3446500.0"), "NgayThanhToan": ISODate("2026-07-03T14:20:00Z"), "PhuongThuc": "Tiền mặt", "GhiChu": "Thanh toán hóa đơn T6/2026" }
  ] },
  { "_id": NumberInt(5), "MaPhong": NumberInt(8), "MaKhach": NumberInt(5), "Thang": NumberInt(6), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("4000000.0"), "ChiSoDienCu": NumberInt(1650), "ChiSoDienMoi": NumberInt(1757), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(380), "ChiSoNuocMoi": NumberInt(387), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("4614500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-06-28T00:00:00Z"), "HanThanhToan": ISODate("2026-07-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-07-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("4614500.0"), "NgayThanhToan": ISODate("2026-07-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T6/2026" }
  ] },
  { "_id": NumberInt(6), "MaPhong": NumberInt(15), "MaKhach": NumberInt(6), "Thang": NumberInt(6), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2700000.0"), "ChiSoDienCu": NumberInt(700), "ChiSoDienMoi": NumberInt(815), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(155), "ChiSoNuocMoi": NumberInt(163), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3362500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-06-28T00:00:00Z"), "HanThanhToan": ISODate("2026-07-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-07-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3362500.0"), "NgayThanhToan": ISODate("2026-07-03T14:20:00Z"), "PhuongThuc": "Tiền mặt", "GhiChu": "Thanh toán hóa đơn T6/2026" }
  ] },
  { "_id": NumberInt(7), "MaPhong": NumberInt(20), "MaKhach": NumberInt(7), "Thang": NumberInt(6), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2300000.0"), "ChiSoDienCu": NumberInt(480), "ChiSoDienMoi": NumberInt(603), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(110), "ChiSoNuocMoi": NumberInt(119), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3010500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-06-28T00:00:00Z"), "HanThanhToan": ISODate("2026-07-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-07-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3010500.0"), "NgayThanhToan": ISODate("2026-07-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T6/2026" }
  ] },
  { "_id": NumberInt(8), "MaPhong": NumberInt(22), "MaKhach": NumberInt(8), "Thang": NumberInt(6), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2900000.0"), "ChiSoDienCu": NumberInt(600), "ChiSoDienMoi": NumberInt(731), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(125), "ChiSoNuocMoi": NumberInt(135), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3658500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-06-28T00:00:00Z"), "HanThanhToan": ISODate("2026-07-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-07-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3658500.0"), "NgayThanhToan": ISODate("2026-07-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T6/2026" }
  ] },
  { "_id": NumberInt(9), "MaPhong": NumberInt(2), "MaKhach": NumberInt(1), "Thang": NumberInt(7), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2200000.0"), "ChiSoDienCu": NumberInt(1475), "ChiSoDienMoi": NumberInt(1550), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(457), "ChiSoNuocMoi": NumberInt(464), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2702500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-07-28T00:00:00Z"), "HanThanhToan": ISODate("2026-08-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-08-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("2702500.0"), "NgayThanhToan": ISODate("2026-08-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T7/2026" }
  ] },
  { "_id": NumberInt(10), "MaPhong": NumberInt(12), "MaKhach": NumberInt(2), "Thang": NumberInt(7), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2000000.0"), "ChiSoDienCu": NumberInt(2333), "ChiSoDienMoi": NumberInt(2416), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(178), "ChiSoNuocMoi": NumberInt(186), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2550500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-07-28T00:00:00Z"), "HanThanhToan": ISODate("2026-08-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-08-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("2550500.0"), "NgayThanhToan": ISODate("2026-08-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T7/2026" }
  ] },
  { "_id": NumberInt(11), "MaPhong": NumberInt(24), "MaKhach": NumberInt(3), "Thang": NumberInt(7), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("3600000.0"), "ChiSoDienCu": NumberInt(611), "ChiSoDienMoi": NumberInt(702), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(114), "ChiSoNuocMoi": NumberInt(123), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("4198500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-07-28T00:00:00Z"), "HanThanhToan": ISODate("2026-08-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-08-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("4198500.0"), "NgayThanhToan": ISODate("2026-08-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T7/2026" }
  ] },
  { "_id": NumberInt(12), "MaPhong": NumberInt(5), "MaKhach": NumberInt(4), "Thang": NumberInt(7), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2800000.0"), "ChiSoDienCu": NumberInt(1019), "ChiSoDienMoi": NumberInt(1118), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(230), "ChiSoNuocMoi": NumberInt(240), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3446500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-07-28T00:00:00Z"), "HanThanhToan": ISODate("2026-08-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-08-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3446500.0"), "NgayThanhToan": ISODate("2026-08-03T14:20:00Z"), "PhuongThuc": "Tiền mặt", "GhiChu": "Thanh toán hóa đơn T7/2026" }
  ] },
  { "_id": NumberInt(13), "MaPhong": NumberInt(8), "MaKhach": NumberInt(5), "Thang": NumberInt(7), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("4000000.0"), "ChiSoDienCu": NumberInt(1757), "ChiSoDienMoi": NumberInt(1864), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(387), "ChiSoNuocMoi": NumberInt(394), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("4614500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-07-28T00:00:00Z"), "HanThanhToan": ISODate("2026-08-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-08-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("4614500.0"), "NgayThanhToan": ISODate("2026-08-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T7/2026" }
  ] },
  { "_id": NumberInt(14), "MaPhong": NumberInt(15), "MaKhach": NumberInt(6), "Thang": NumberInt(7), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2700000.0"), "ChiSoDienCu": NumberInt(815), "ChiSoDienMoi": NumberInt(930), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(163), "ChiSoNuocMoi": NumberInt(171), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3362500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-07-28T00:00:00Z"), "HanThanhToan": ISODate("2026-08-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-08-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3362500.0"), "NgayThanhToan": ISODate("2026-08-03T14:20:00Z"), "PhuongThuc": "Tiền mặt", "GhiChu": "Thanh toán hóa đơn T7/2026" }
  ] },
  { "_id": NumberInt(15), "MaPhong": NumberInt(20), "MaKhach": NumberInt(7), "Thang": NumberInt(7), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2300000.0"), "ChiSoDienCu": NumberInt(603), "ChiSoDienMoi": NumberInt(726), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(119), "ChiSoNuocMoi": NumberInt(128), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3010500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-07-28T00:00:00Z"), "HanThanhToan": ISODate("2026-08-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-08-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3010500.0"), "NgayThanhToan": ISODate("2026-08-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T7/2026" }
  ] },
  { "_id": NumberInt(16), "MaPhong": NumberInt(22), "MaKhach": NumberInt(8), "Thang": NumberInt(7), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2900000.0"), "ChiSoDienCu": NumberInt(731), "ChiSoDienMoi": NumberInt(862), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(135), "ChiSoNuocMoi": NumberInt(145), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3658500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-07-28T00:00:00Z"), "HanThanhToan": ISODate("2026-08-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-08-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3658500.0"), "NgayThanhToan": ISODate("2026-08-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T7/2026" }
  ] },
  { "_id": NumberInt(17), "MaPhong": NumberInt(2), "MaKhach": NumberInt(1), "Thang": NumberInt(8), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2200000.0"), "ChiSoDienCu": NumberInt(1550), "ChiSoDienMoi": NumberInt(1625), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(464), "ChiSoNuocMoi": NumberInt(471), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("50000.0"), "MoTaPhuPhi": "Phí bảo trì điều hòa định kỳ", "TongTien": NumberDecimal("2752500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-08-28T00:00:00Z"), "HanThanhToan": ISODate("2026-09-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-09-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("2752500.0"), "NgayThanhToan": ISODate("2026-09-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T8/2026" }
  ] },
  { "_id": NumberInt(18), "MaPhong": NumberInt(12), "MaKhach": NumberInt(2), "Thang": NumberInt(8), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2000000.0"), "ChiSoDienCu": NumberInt(2416), "ChiSoDienMoi": NumberInt(2499), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(186), "ChiSoNuocMoi": NumberInt(194), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2550500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-08-28T00:00:00Z"), "HanThanhToan": ISODate("2026-09-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-09-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("2550500.0"), "NgayThanhToan": ISODate("2026-09-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T8/2026" }
  ] },
  { "_id": NumberInt(19), "MaPhong": NumberInt(24), "MaKhach": NumberInt(3), "Thang": NumberInt(8), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("3600000.0"), "ChiSoDienCu": NumberInt(702), "ChiSoDienMoi": NumberInt(793), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(123), "ChiSoNuocMoi": NumberInt(132), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("50000.0"), "MoTaPhuPhi": "Phí bảo trì điều hòa định kỳ", "TongTien": NumberDecimal("4248500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-08-28T00:00:00Z"), "HanThanhToan": ISODate("2026-09-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-09-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("4248500.0"), "NgayThanhToan": ISODate("2026-09-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T8/2026" }
  ] },
  { "_id": NumberInt(20), "MaPhong": NumberInt(5), "MaKhach": NumberInt(4), "Thang": NumberInt(8), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2800000.0"), "ChiSoDienCu": NumberInt(1118), "ChiSoDienMoi": NumberInt(1217), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(240), "ChiSoNuocMoi": NumberInt(250), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3446500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-08-28T00:00:00Z"), "HanThanhToan": ISODate("2026-09-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-09-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3446500.0"), "NgayThanhToan": ISODate("2026-09-03T14:20:00Z"), "PhuongThuc": "Tiền mặt", "GhiChu": "Thanh toán hóa đơn T8/2026" }
  ] },
  { "_id": NumberInt(21), "MaPhong": NumberInt(8), "MaKhach": NumberInt(5), "Thang": NumberInt(8), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("4000000.0"), "ChiSoDienCu": NumberInt(1864), "ChiSoDienMoi": NumberInt(1971), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(394), "ChiSoNuocMoi": NumberInt(401), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("50000.0"), "MoTaPhuPhi": "Phí bảo trì điều hòa định kỳ", "TongTien": NumberDecimal("4664500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-08-28T00:00:00Z"), "HanThanhToan": ISODate("2026-09-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-09-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("4664500.0"), "NgayThanhToan": ISODate("2026-09-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T8/2026" }
  ] },
  { "_id": NumberInt(22), "MaPhong": NumberInt(15), "MaKhach": NumberInt(6), "Thang": NumberInt(8), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2700000.0"), "ChiSoDienCu": NumberInt(930), "ChiSoDienMoi": NumberInt(1045), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(171), "ChiSoNuocMoi": NumberInt(179), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3362500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-08-28T00:00:00Z"), "HanThanhToan": ISODate("2026-09-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-09-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3362500.0"), "NgayThanhToan": ISODate("2026-09-03T14:20:00Z"), "PhuongThuc": "Tiền mặt", "GhiChu": "Thanh toán hóa đơn T8/2026" }
  ] },
  { "_id": NumberInt(23), "MaPhong": NumberInt(20), "MaKhach": NumberInt(7), "Thang": NumberInt(8), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2300000.0"), "ChiSoDienCu": NumberInt(726), "ChiSoDienMoi": NumberInt(849), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(128), "ChiSoNuocMoi": NumberInt(137), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("50000.0"), "MoTaPhuPhi": "Phí bảo trì điều hòa định kỳ", "TongTien": NumberDecimal("3060500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-08-28T00:00:00Z"), "HanThanhToan": ISODate("2026-09-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-09-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3060500.0"), "NgayThanhToan": ISODate("2026-09-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T8/2026" }
  ] },
  { "_id": NumberInt(24), "MaPhong": NumberInt(22), "MaKhach": NumberInt(8), "Thang": NumberInt(8), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2900000.0"), "ChiSoDienCu": NumberInt(862), "ChiSoDienMoi": NumberInt(993), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(145), "ChiSoNuocMoi": NumberInt(155), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3658500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-08-28T00:00:00Z"), "HanThanhToan": ISODate("2026-09-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-09-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3658500.0"), "NgayThanhToan": ISODate("2026-09-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T8/2026" }
  ] },
  { "_id": NumberInt(25), "MaPhong": NumberInt(2), "MaKhach": NumberInt(1), "Thang": NumberInt(9), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2200000.0"), "ChiSoDienCu": NumberInt(1625), "ChiSoDienMoi": NumberInt(1700), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(471), "ChiSoNuocMoi": NumberInt(478), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2702500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-09-28T00:00:00Z"), "HanThanhToan": ISODate("2026-10-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-10-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("2702500.0"), "NgayThanhToan": ISODate("2026-10-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T9/2026" }
  ] },
  { "_id": NumberInt(26), "MaPhong": NumberInt(12), "MaKhach": NumberInt(2), "Thang": NumberInt(9), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2000000.0"), "ChiSoDienCu": NumberInt(2499), "ChiSoDienMoi": NumberInt(2582), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(194), "ChiSoNuocMoi": NumberInt(202), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2550500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-09-28T00:00:00Z"), "HanThanhToan": ISODate("2026-10-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-10-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("2550500.0"), "NgayThanhToan": ISODate("2026-10-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T9/2026" }
  ] },
  { "_id": NumberInt(27), "MaPhong": NumberInt(24), "MaKhach": NumberInt(3), "Thang": NumberInt(9), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("3600000.0"), "ChiSoDienCu": NumberInt(793), "ChiSoDienMoi": NumberInt(884), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(132), "ChiSoNuocMoi": NumberInt(141), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("4198500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-09-28T00:00:00Z"), "HanThanhToan": ISODate("2026-10-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-10-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("4198500.0"), "NgayThanhToan": ISODate("2026-10-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T9/2026" }
  ] },
  { "_id": NumberInt(28), "MaPhong": NumberInt(5), "MaKhach": NumberInt(4), "Thang": NumberInt(9), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2800000.0"), "ChiSoDienCu": NumberInt(1217), "ChiSoDienMoi": NumberInt(1316), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(250), "ChiSoNuocMoi": NumberInt(260), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3446500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-09-28T00:00:00Z"), "HanThanhToan": ISODate("2026-10-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-10-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3446500.0"), "NgayThanhToan": ISODate("2026-10-03T14:20:00Z"), "PhuongThuc": "Tiền mặt", "GhiChu": "Thanh toán hóa đơn T9/2026" }
  ] },
  { "_id": NumberInt(29), "MaPhong": NumberInt(8), "MaKhach": NumberInt(5), "Thang": NumberInt(9), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("4000000.0"), "ChiSoDienCu": NumberInt(1971), "ChiSoDienMoi": NumberInt(2078), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(401), "ChiSoNuocMoi": NumberInt(408), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("4614500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-09-28T00:00:00Z"), "HanThanhToan": ISODate("2026-10-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-10-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("4614500.0"), "NgayThanhToan": ISODate("2026-10-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T9/2026" }
  ] },
  { "_id": NumberInt(30), "MaPhong": NumberInt(15), "MaKhach": NumberInt(6), "Thang": NumberInt(9), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2700000.0"), "ChiSoDienCu": NumberInt(1045), "ChiSoDienMoi": NumberInt(1160), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(179), "ChiSoNuocMoi": NumberInt(187), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3362500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-09-28T00:00:00Z"), "HanThanhToan": ISODate("2026-10-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-10-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3362500.0"), "NgayThanhToan": ISODate("2026-10-03T14:20:00Z"), "PhuongThuc": "Tiền mặt", "GhiChu": "Thanh toán hóa đơn T9/2026" }
  ] },
  { "_id": NumberInt(31), "MaPhong": NumberInt(20), "MaKhach": NumberInt(7), "Thang": NumberInt(9), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2300000.0"), "ChiSoDienCu": NumberInt(849), "ChiSoDienMoi": NumberInt(972), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(137), "ChiSoNuocMoi": NumberInt(146), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3010500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-09-28T00:00:00Z"), "HanThanhToan": ISODate("2026-10-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-10-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3010500.0"), "NgayThanhToan": ISODate("2026-10-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T9/2026" }
  ] },
  { "_id": NumberInt(32), "MaPhong": NumberInt(22), "MaKhach": NumberInt(8), "Thang": NumberInt(9), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2900000.0"), "ChiSoDienCu": NumberInt(993), "ChiSoDienMoi": NumberInt(1124), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(155), "ChiSoNuocMoi": NumberInt(165), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3658500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-09-28T00:00:00Z"), "HanThanhToan": ISODate("2026-10-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-10-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3658500.0"), "NgayThanhToan": ISODate("2026-10-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T9/2026" }
  ] },
  { "_id": NumberInt(33), "MaPhong": NumberInt(2), "MaKhach": NumberInt(1), "Thang": NumberInt(10), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2200000.0"), "ChiSoDienCu": NumberInt(1700), "ChiSoDienMoi": NumberInt(1775), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(478), "ChiSoNuocMoi": NumberInt(485), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2702500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-10-28T00:00:00Z"), "HanThanhToan": ISODate("2026-11-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-11-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("2702500.0"), "NgayThanhToan": ISODate("2026-11-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T10/2026" }
  ] },
  { "_id": NumberInt(34), "MaPhong": NumberInt(12), "MaKhach": NumberInt(2), "Thang": NumberInt(10), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2000000.0"), "ChiSoDienCu": NumberInt(2582), "ChiSoDienMoi": NumberInt(2665), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(202), "ChiSoNuocMoi": NumberInt(210), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2550500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-10-28T00:00:00Z"), "HanThanhToan": ISODate("2026-11-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-11-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("2550500.0"), "NgayThanhToan": ISODate("2026-11-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T10/2026" }
  ] },
  { "_id": NumberInt(35), "MaPhong": NumberInt(24), "MaKhach": NumberInt(3), "Thang": NumberInt(10), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("3600000.0"), "ChiSoDienCu": NumberInt(884), "ChiSoDienMoi": NumberInt(975), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(141), "ChiSoNuocMoi": NumberInt(150), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("4198500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-10-28T00:00:00Z"), "HanThanhToan": ISODate("2026-11-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-11-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("4198500.0"), "NgayThanhToan": ISODate("2026-11-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T10/2026" }
  ] },
  { "_id": NumberInt(36), "MaPhong": NumberInt(5), "MaKhach": NumberInt(4), "Thang": NumberInt(10), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2800000.0"), "ChiSoDienCu": NumberInt(1316), "ChiSoDienMoi": NumberInt(1415), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(260), "ChiSoNuocMoi": NumberInt(270), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3446500.0"), "TrangThai": "Quá hạn", "NgayLap": ISODate("2026-10-28T00:00:00Z"), "HanThanhToan": ISODate("2026-11-05T00:00:00Z"), "NgayThanhToan": null, "LichSuThanhToans": [] },
  { "_id": NumberInt(37), "MaPhong": NumberInt(8), "MaKhach": NumberInt(5), "Thang": NumberInt(10), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("4000000.0"), "ChiSoDienCu": NumberInt(2078), "ChiSoDienMoi": NumberInt(2185), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(408), "ChiSoNuocMoi": NumberInt(415), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("4614500.0"), "TrangThai": "Chưa thanh toán", "NgayLap": ISODate("2026-10-28T00:00:00Z"), "HanThanhToan": ISODate("2026-11-05T00:00:00Z"), "NgayThanhToan": null, "LichSuThanhToans": [] },
  { "_id": NumberInt(38), "MaPhong": NumberInt(15), "MaKhach": NumberInt(6), "Thang": NumberInt(10), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2700000.0"), "ChiSoDienCu": NumberInt(1160), "ChiSoDienMoi": NumberInt(1275), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(187), "ChiSoNuocMoi": NumberInt(195), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3362500.0"), "TrangThai": "Quá hạn", "NgayLap": ISODate("2026-10-28T00:00:00Z"), "HanThanhToan": ISODate("2026-11-05T00:00:00Z"), "NgayThanhToan": null, "LichSuThanhToans": [] },
  { "_id": NumberInt(39), "MaPhong": NumberInt(20), "MaKhach": NumberInt(7), "Thang": NumberInt(10), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2300000.0"), "ChiSoDienCu": NumberInt(972), "ChiSoDienMoi": NumberInt(1095), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(146), "ChiSoNuocMoi": NumberInt(155), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3010500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-10-28T00:00:00Z"), "HanThanhToan": ISODate("2026-11-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-11-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("3010500.0"), "NgayThanhToan": ISODate("2026-11-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T10/2026" }
  ] },
  { "_id": NumberInt(40), "MaPhong": NumberInt(22), "MaKhach": NumberInt(8), "Thang": NumberInt(10), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2900000.0"), "ChiSoDienCu": NumberInt(1124), "ChiSoDienMoi": NumberInt(1255), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(165), "ChiSoNuocMoi": NumberInt(175), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3658500.0"), "TrangThai": "Chưa thanh toán", "NgayLap": ISODate("2026-10-28T00:00:00Z"), "HanThanhToan": ISODate("2026-11-05T00:00:00Z"), "NgayThanhToan": null, "LichSuThanhToans": [] },
  { "_id": NumberInt(41), "MaPhong": NumberInt(2), "MaKhach": NumberInt(1), "Thang": NumberInt(11), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2200000.0"), "ChiSoDienCu": NumberInt(1775), "ChiSoDienMoi": NumberInt(1850), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(485), "ChiSoNuocMoi": NumberInt(492), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2702500.0"), "TrangThai": "Chờ duyệt", "NgayLap": ISODate("2026-11-28T00:00:00Z"), "HanThanhToan": ISODate("2026-12-05T00:00:00Z"), "NgayThanhToan": null, "LichSuThanhToans": [] },
  { "_id": NumberInt(42), "MaPhong": NumberInt(12), "MaKhach": NumberInt(2), "Thang": NumberInt(11), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2000000.0"), "ChiSoDienCu": NumberInt(2665), "ChiSoDienMoi": NumberInt(2748), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(210), "ChiSoNuocMoi": NumberInt(218), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("2550500.0"), "TrangThai": "Chờ duyệt", "NgayLap": ISODate("2026-11-28T00:00:00Z"), "HanThanhToan": ISODate("2026-12-05T00:00:00Z"), "NgayThanhToan": null, "LichSuThanhToans": [] },
  { "_id": NumberInt(43), "MaPhong": NumberInt(24), "MaKhach": NumberInt(3), "Thang": NumberInt(11), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("3600000.0"), "ChiSoDienCu": NumberInt(975), "ChiSoDienMoi": NumberInt(1066), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(150), "ChiSoNuocMoi": NumberInt(159), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("4198500.0"), "TrangThai": "Đã thanh toán", "NgayLap": ISODate("2026-11-28T00:00:00Z"), "HanThanhToan": ISODate("2026-12-05T00:00:00Z"), "NgayThanhToan": ISODate("2026-12-03T00:00:00Z"), "LichSuThanhToans": [
    { "SoTien": NumberDecimal("4198500.0"), "NgayThanhToan": ISODate("2026-12-03T14:20:00Z"), "PhuongThuc": "Chuyển khoản VietQR", "GhiChu": "Thanh toán hóa đơn T11/2026" }
  ] },
  { "_id": NumberInt(44), "MaPhong": NumberInt(5), "MaKhach": NumberInt(4), "Thang": NumberInt(11), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2800000.0"), "ChiSoDienCu": NumberInt(1415), "ChiSoDienMoi": NumberInt(1514), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(270), "ChiSoNuocMoi": NumberInt(280), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3446500.0"), "TrangThai": "Chưa thanh toán", "NgayLap": ISODate("2026-11-28T00:00:00Z"), "HanThanhToan": ISODate("2026-12-05T00:00:00Z"), "NgayThanhToan": null, "LichSuThanhToans": [] },
  { "_id": NumberInt(45), "MaPhong": NumberInt(8), "MaKhach": NumberInt(5), "Thang": NumberInt(11), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("4000000.0"), "ChiSoDienCu": NumberInt(2185), "ChiSoDienMoi": NumberInt(2292), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(415), "ChiSoNuocMoi": NumberInt(422), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("4614500.0"), "TrangThai": "Chưa thanh toán", "NgayLap": ISODate("2026-11-28T00:00:00Z"), "HanThanhToan": ISODate("2026-12-05T00:00:00Z"), "NgayThanhToan": null, "LichSuThanhToans": [] },
  { "_id": NumberInt(46), "MaPhong": NumberInt(15), "MaKhach": NumberInt(6), "Thang": NumberInt(11), "Nam": NumberInt(2026), "TienPhong": NumberDecimal("2700000.0"), "ChiSoDienCu": NumberInt(1275), "ChiSoDienMoi": NumberInt(1390), "DonGiaDien": NumberDecimal("3500.0"), "ChiSoNuocCu": NumberInt(195), "ChiSoNuocMoi": NumberInt(203), "DonGiaNuoc": NumberDecimal("20000.0"), "TienDichVu": NumberDecimal("100000.0"), "MoTaDichVu": "Rác, vệ sinh chung, giữ xe", "PhuPhi": NumberDecimal("0.0"), "MoTaPhuPhi": null, "TongTien": NumberDecimal("3362500.0"), "TrangThai": "Chưa thanh toán", "NgayLap": ISODate("2026-11-28T00:00:00Z"), "HanThanhToan": ISODate("2026-12-05T00:00:00Z"), "NgayThanhToan": null, "LichSuThanhToans": [] }
]);
db.LichHenXemPhong.insertMany([
  { "_id": NumberInt(1), "MaKhach": NumberInt(1), "HoTenKhach": "Nguyễn Văn An", "Sdtkhach": "0901234567", "MaPhong": NumberInt(1), "ThoiGianHen": ISODate("2026-10-05T09:00:00Z"), "GhiChu": "Hẹn xem phòng A101", "TrangThai": "Đã xem", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(2), "MaKhach": NumberInt(1), "HoTenKhach": "Nguyễn Văn An", "Sdtkhach": "0901234567", "MaPhong": NumberInt(3), "ThoiGianHen": ISODate("2026-10-08T14:30:00Z"), "GhiChu": "Hẹn xem phòng A103", "TrangThai": "Đã xem", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(3), "MaKhach": NumberInt(1), "HoTenKhach": "Nguyễn Văn An", "Sdtkhach": "0901234567", "MaPhong": NumberInt(7), "ThoiGianHen": ISODate("2026-10-12T10:00:00Z"), "GhiChu": "Hẹn xem phòng A107", "TrangThai": "Đã xác nhận", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(4), "MaKhach": NumberInt(2), "HoTenKhach": "Trần Thị Bích", "Sdtkhach": "0912345678", "MaPhong": NumberInt(1), "ThoiGianHen": ISODate("2026-10-06T10:00:00Z"), "GhiChu": "Hẹn xem phòng A101", "TrangThai": "Đã xem", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(5), "MaKhach": NumberInt(2), "HoTenKhach": "Trần Thị Bích", "Sdtkhach": "0912345678", "MaPhong": NumberInt(3), "ThoiGianHen": ISODate("2026-10-09T15:00:00Z"), "GhiChu": "Hẹn xem phòng A103", "TrangThai": "Đã xem", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(6), "MaKhach": NumberInt(2), "HoTenKhach": "Trần Thị Bích", "Sdtkhach": "0912345678", "MaPhong": NumberInt(11), "ThoiGianHen": ISODate("2026-10-14T16:00:00Z"), "GhiChu": "Hẹn xem phòng B101", "TrangThai": "Đã xem", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(7), "MaKhach": NumberInt(2), "HoTenKhach": "Trần Thị Bích", "Sdtkhach": "0912345678", "MaPhong": NumberInt(13), "ThoiGianHen": ISODate("2026-10-18T09:30:00Z"), "GhiChu": "Hẹn xem phòng B103", "TrangThai": "Đã xác nhận", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(8), "MaKhach": NumberInt(3), "HoTenKhach": "Lê Minh Tuấn", "Sdtkhach": "0923456789", "MaPhong": NumberInt(1), "ThoiGianHen": ISODate("2026-10-07T11:00:00Z"), "GhiChu": "Hẹn xem phòng A101", "TrangThai": "Đã xem", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(9), "MaKhach": NumberInt(3), "HoTenKhach": "Lê Minh Tuấn", "Sdtkhach": "0923456789", "MaPhong": NumberInt(19), "ThoiGianHen": ISODate("2026-10-11T14:00:00Z"), "GhiChu": "Hẹn xem phòng C101", "TrangThai": "Đã xem", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(10), "MaKhach": NumberInt(3), "HoTenKhach": "Lê Minh Tuấn", "Sdtkhach": "0923456789", "MaPhong": NumberInt(21), "ThoiGianHen": ISODate("2026-10-15T17:00:00Z"), "GhiChu": "Hẹn xem phòng C103", "TrangThai": "Đã xác nhận", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(11), "MaKhach": NumberInt(4), "HoTenKhach": "Phạm Thị Thu Hà", "Sdtkhach": "0934567890", "MaPhong": NumberInt(3), "ThoiGianHen": ISODate("2026-10-10T09:00:00Z"), "GhiChu": "Hẹn xem phòng A103", "TrangThai": "Đã xem", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(12), "MaKhach": NumberInt(4), "HoTenKhach": "Phạm Thị Thu Hà", "Sdtkhach": "0934567890", "MaPhong": NumberInt(9), "ThoiGianHen": ISODate("2026-10-16T15:30:00Z"), "GhiChu": "Hẹn xem phòng A109", "TrangThai": "Đã xem", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(13), "MaKhach": NumberInt(5), "HoTenKhach": "Hoàng Đức Mạnh", "Sdtkhach": "0945678901", "MaPhong": NumberInt(7), "ThoiGianHen": ISODate("2026-10-19T10:00:00Z"), "GhiChu": "Hẹn xem phòng A107", "TrangThai": "Đã xem", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(14), "MaKhach": NumberInt(5), "HoTenKhach": "Hoàng Đức Mạnh", "Sdtkhach": "0945678901", "MaPhong": NumberInt(10), "ThoiGianHen": ISODate("2026-10-22T14:00:00Z"), "GhiChu": "Hẹn xem phòng A110", "TrangThai": "Chờ duyệt", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(15), "MaKhach": NumberInt(10), "HoTenKhach": "Đỗ Hoàng Yến", "Sdtkhach": "0903456781", "MaPhong": NumberInt(1), "ThoiGianHen": ISODate("2026-11-20T09:30:00Z"), "GhiChu": "Hẹn xem phòng A101", "TrangThai": "Đã xác nhận", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(16), "MaKhach": NumberInt(10), "HoTenKhach": "Đỗ Hoàng Yến", "Sdtkhach": "0903456781", "MaPhong": NumberInt(13), "ThoiGianHen": ISODate("2026-11-21T14:00:00Z"), "GhiChu": "Hẹn xem phòng B103", "TrangThai": "Chờ duyệt", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(17), "MaKhach": NumberInt(11), "HoTenKhach": "Lý Gia Huy", "Sdtkhach": "0914567892", "MaPhong": NumberInt(16), "ThoiGianHen": ISODate("2026-11-22T10:30:00Z"), "GhiChu": "Hẹn xem phòng B106", "TrangThai": "Đã xác nhận", "NgayTao": ISODate("2026-10-01T08:00:00Z") },
  { "_id": NumberInt(18), "MaKhach": NumberInt(12), "HoTenKhach": "Trương Mỹ Linh", "Sdtkhach": "0925678903", "MaPhong": NumberInt(23), "ThoiGianHen": ISODate("2026-11-24T16:00:00Z"), "GhiChu": "Hẹn xem phòng C105", "TrangThai": "Chờ duyệt", "NgayTao": ISODate("2026-10-01T08:00:00Z") }
]);
db.SuCo.insertMany([
  { "_id": NumberInt(1), "MaPhong": NumberInt(2), "MaKhach": NumberInt(1), "TieuDe": "Hư bóng đèn", "MoTa": "Bóng đèn nhà vệ sinh bị cháy", "HinhAnh": null, "TrangThai": "Chờ xử lý", "NgayBao": ISODate("2026-11-01T08:30:00Z"), "NgayXuLy": null },
  { "_id": NumberInt(2), "MaPhong": NumberInt(12), "MaKhach": NumberInt(2), "TieuDe": "Rỉ nước bồn rửa chén", "MoTa": "Nước nhỏ giọt liên tục", "HinhAnh": null, "TrangThai": "Đang xử lý", "NgayBao": ISODate("2026-11-01T08:30:00Z"), "NgayXuLy": null },
  { "_id": NumberInt(3), "MaPhong": NumberInt(5), "MaKhach": NumberInt(4), "TieuDe": "Máy lạnh kêu to", "MoTa": "Dàn lạnh phòng A105 rung mạnh khi bật chế độ làm lạnh nhanh", "HinhAnh": null, "TrangThai": "Đã xử lý", "NgayBao": ISODate("2026-10-12T09:00:00Z"), "NgayXuLy": ISODate("2026-10-13T15:00:00Z") },
  { "_id": NumberInt(4), "MaPhong": NumberInt(8), "MaKhach": NumberInt(5), "TieuDe": "Kẹt khóa cửa chính", "MoTa": "Ổ khóa từ mở chậm, cần kiểm tra pin", "HinhAnh": null, "TrangThai": "Chờ xử lý", "NgayBao": ISODate("2026-11-25T18:20:00Z"), "NgayXuLy": null },
  { "_id": NumberInt(5), "MaPhong": NumberInt(15), "MaKhach": NumberInt(6), "TieuDe": "Wifi chập chờn buổi tối", "MoTa": "Tín hiệu tầng 2 yếu từ 20h-22h", "HinhAnh": null, "TrangThai": "Đang xử lý", "NgayBao": ISODate("2026-11-20T21:00:00Z"), "NgayXuLy": null },
  { "_id": NumberInt(6), "MaPhong": NumberInt(20), "MaKhach": NumberInt(7), "TieuDe": "Hỏng vòi sen phòng tắm", "MoTa": "Áp lực nước yếu và rò rỉ khớp nối", "HinhAnh": null, "TrangThai": "Đã xử lý", "NgayBao": ISODate("2026-10-25T10:15:00Z"), "NgayXuLy": ISODate("2026-10-26T11:00:00Z") },
  { "_id": NumberInt(7), "MaPhong": NumberInt(22), "MaKhach": NumberInt(8), "TieuDe": "Thấm nước ban công", "MoTa": "Mưa lớn có nước thấm nhẹ góc tường ban công", "HinhAnh": null, "TrangThai": "Đang xử lý", "NgayBao": ISODate("2026-11-18T07:45:00Z"), "NgayXuLy": null },
  { "_id": NumberInt(8), "MaPhong": NumberInt(24), "MaKhach": NumberInt(3), "TieuDe": "Bóng đèn hành lang tắt", "MoTa": "Đèn cảm biến trước phòng C106 không sáng", "HinhAnh": null, "TrangThai": "Đã xử lý", "NgayBao": ISODate("2026-11-05T19:30:00Z"), "NgayXuLy": ISODate("2026-11-06T09:00:00Z") }
]);
db.ThongBao.insertMany([
  { "_id": NumberInt(1), "MaKhach": NumberInt(1), "TieuDe": "Thông báo hóa đơn tháng 11/2026", "NoiDung": "Hóa đơn phòng A102 đã được lập, vui lòng kiểm tra và thanh toán trước 05/12.", "DaDoc": false, "NgayGui": ISODate("2026-11-28T10:05:00Z"), "MaQuanLy": NumberInt(1) },
  { "_id": NumberInt(2), "MaKhach": NumberInt(1), "TieuDe": "Xác nhận lịch hẹn xem phòng", "NoiDung": "Yêu cầu xem phòng A107 lúc 10:00 ngày 12/10 đã được xác nhận.", "DaDoc": true, "NgayGui": ISODate("2026-10-10T09:00:00Z"), "MaQuanLy": NumberInt(1) },
  { "_id": NumberInt(3), "MaKhach": NumberInt(2), "TieuDe": "Nhắc thanh toán tiền phòng", "NoiDung": "Hóa đơn tháng 11/2026 phòng B102 đang chờ duyệt chứng từ.", "DaDoc": false, "NgayGui": ISODate("2026-11-29T08:00:00Z"), "MaQuanLy": NumberInt(1) },
  { "_id": NumberInt(4), "MaKhach": NumberInt(3), "TieuDe": "Xử lý sự cố hoàn tất", "NoiDung": "Đèn cảm biến hành lang trước phòng C106 đã được thay mới.", "DaDoc": true, "NgayGui": ISODate("2026-11-06T09:15:00Z"), "MaQuanLy": NumberInt(2) },
  { "_id": NumberInt(5), "MaKhach": NumberInt(4), "TieuDe": "Cảnh báo hóa đơn quá hạn", "NoiDung": "Hóa đơn tháng 10/2026 phòng A105 đã quá hạn thanh toán.", "DaDoc": false, "NgayGui": ISODate("2026-11-10T08:30:00Z"), "MaQuanLy": NumberInt(1) },
  { "_id": NumberInt(6), "MaKhach": NumberInt(5), "TieuDe": "Thông báo tiền phòng tháng 11", "NoiDung": "Vui lòng thanh toán hóa đơn tháng 11/2026 cho phòng A108.", "DaDoc": false, "NgayGui": ISODate("2026-11-28T10:10:00Z"), "MaQuanLy": NumberInt(1) },
  { "_id": NumberInt(7), "MaKhach": NumberInt(6), "TieuDe": "Cập nhật tiến độ sửa Wifi", "NoiDung": "Kỹ thuật viên đang kiểm tra bộ phát tầng 2 khu nhà trọ B.", "DaDoc": false, "NgayGui": ISODate("2026-11-21T09:00:00Z"), "MaQuanLy": NumberInt(1) },
  { "_id": NumberInt(8), "MaKhach": NumberInt(7), "TieuDe": "Thông báo ghi chỉ số điện nước", "NoiDung": "Chỉ số điện nước tháng 11/2026 phòng C102 đã được cập nhật.", "DaDoc": true, "NgayGui": ISODate("2026-11-28T11:00:00Z"), "MaQuanLy": NumberInt(2) },
  { "_id": NumberInt(9), "MaKhach": NumberInt(8), "TieuDe": "Tiếp nhận yêu cầu trả phòng sớm", "NoiDung": "Quản lý đã tiếp nhận đề nghị kết thúc sớm hợp đồng phòng C104.", "DaDoc": true, "NgayGui": ISODate("2026-11-19T14:00:00Z"), "MaQuanLy": NumberInt(2) },
  { "_id": NumberInt(10), "MaKhach": NumberInt(10), "TieuDe": "Xác nhận lịch xem phòng A101", "NoiDung": "Mời bạn đến xem phòng A101 vào 09:30 ngày 20/11.", "DaDoc": false, "NgayGui": ISODate("2026-11-18T16:00:00Z"), "MaQuanLy": NumberInt(1) },
  { "_id": NumberInt(11), "MaKhach": NumberInt(11), "TieuDe": "Phòng phù hợp mới mở", "NoiDung": "Phòng B106 diện tích rộng vừa trống, mời bạn tham khảo.", "DaDoc": false, "NgayGui": ISODate("2026-11-21T10:00:00Z"), "MaQuanLy": NumberInt(1) },
  { "_id": NumberInt(12), "MaKhach": NumberInt(12), "TieuDe": "Lịch bảo trì hệ thống nước", "NoiDung": "Khu Chung cư mini C bảo trì bồn nước từ 14h-16h Chủ nhật.", "DaDoc": true, "NgayGui": ISODate("2026-11-15T08:00:00Z"), "MaQuanLy": NumberInt(2) }
]);
db.TinNhan.insertMany([
  { "_id": NumberInt(1), "MaNguoiGui": NumberInt(1), "VaiTroNguoiGui": "KhachThue", "MaNguoiNhan": NumberInt(1), "VaiTroNguoiNhan": "Admin", "NoiDung": "Chào anh quản lý, cho em hỏi phòng A102 tháng này đóng tiền trước ngày mấy ạ?", "NgayGui": ISODate("2026-11-28T10:15:00Z"), "DaDoc": true, "MaQuanLy": NumberInt(1), "ConversationKey": "khach_1_ql_1" },
  { "_id": NumberInt(2), "MaNguoiGui": NumberInt(1), "VaiTroNguoiGui": "Admin", "MaNguoiNhan": NumberInt(1), "VaiTroNguoiNhan": "KhachThue", "NoiDung": "Chào An, hóa đơn hạn đóng trước ngày 05 hàng tháng em nhé.", "NgayGui": ISODate("2026-11-28T10:18:00Z"), "DaDoc": true, "MaQuanLy": NumberInt(1), "ConversationKey": "khach_1_ql_1" },
  { "_id": NumberInt(3), "MaNguoiGui": NumberInt(1), "VaiTroNguoiGui": "KhachThue", "MaNguoiNhan": NumberInt(1), "VaiTroNguoiNhan": "Admin", "NoiDung": "Dạ em vừa chuyển khoản xong rồi ạ, anh duyệt giúp em nhé.", "NgayGui": ISODate("2026-11-29T09:00:00Z"), "DaDoc": false, "MaQuanLy": NumberInt(1), "ConversationKey": "khach_1_ql_1" },
  { "_id": NumberInt(4), "MaNguoiGui": NumberInt(2), "VaiTroNguoiGui": "KhachThue", "MaNguoiNhan": NumberInt(1), "VaiTroNguoiNhan": "Admin", "NoiDung": "Anh ơi bồn rửa chén phòng B102 còn rỉ nhẹ, chiều nay thợ qua sửa được không ạ?", "NgayGui": ISODate("2026-11-20T08:30:00Z"), "DaDoc": true, "MaQuanLy": NumberInt(1), "ConversationKey": "khach_2_ql_1" },
  { "_id": NumberInt(5), "MaNguoiGui": NumberInt(1), "VaiTroNguoiGui": "Admin", "MaNguoiNhan": NumberInt(2), "VaiTroNguoiNhan": "KhachThue", "NoiDung": "14h chiều nay thợ điện nước ghé kiểm tra giúp em nha.", "NgayGui": ISODate("2026-11-20T08:45:00Z"), "DaDoc": true, "MaQuanLy": NumberInt(1), "ConversationKey": "khach_2_ql_1" },
  { "_id": NumberInt(6), "MaNguoiGui": NumberInt(4), "VaiTroNguoiGui": "KhachThue", "MaNguoiNhan": NumberInt(1), "VaiTroNguoiNhan": "Admin", "NoiDung": "Em xin gia hạn đóng tiền phòng A105 sang thứ 6 được không anh?", "NgayGui": ISODate("2026-11-11T11:00:00Z"), "DaDoc": true, "MaQuanLy": NumberInt(1), "ConversationKey": "khach_4_ql_1" },
  { "_id": NumberInt(7), "MaNguoiGui": NumberInt(1), "VaiTroNguoiGui": "Admin", "MaNguoiNhan": NumberInt(4), "VaiTroNguoiNhan": "KhachThue", "NoiDung": "Ok em, nhớ thanh toán đúng hẹn thứ 6 giúp anh nhé.", "NgayGui": ISODate("2026-11-11T11:20:00Z"), "DaDoc": false, "MaQuanLy": NumberInt(1), "ConversationKey": "khach_4_ql_1" },
  { "_id": NumberInt(8), "MaNguoiGui": NumberInt(7), "VaiTroNguoiGui": "KhachThue", "MaNguoiNhan": NumberInt(2), "VaiTroNguoiNhan": "Admin", "NoiDung": "Anh ơi cho em xem lại bảng đơn giá điện nước chung cư mini C với ạ.", "NgayGui": ISODate("2026-11-25T15:00:00Z"), "DaDoc": true, "MaQuanLy": NumberInt(2), "ConversationKey": "khach_7_ql_2" },
  { "_id": NumberInt(9), "MaNguoiGui": NumberInt(2), "VaiTroNguoiGui": "Admin", "MaNguoiNhan": NumberInt(7), "VaiTroNguoiNhan": "KhachThue", "NoiDung": "Điện 3.800đ/kWh và nước 22.000đ/m3 theo bảng giá niêm yết em nhé.", "NgayGui": ISODate("2026-11-25T15:10:00Z"), "DaDoc": true, "MaQuanLy": NumberInt(2), "ConversationKey": "khach_7_ql_2" },
  { "_id": NumberInt(10), "MaNguoiGui": NumberInt(8), "VaiTroNguoiGui": "KhachThue", "MaNguoiNhan": NumberInt(2), "VaiTroNguoiNhan": "Admin", "NoiDung": "Em gửi đơn xin kết thúc hợp đồng sớm cuối tháng 12, anh xem duyệt giúp em.", "NgayGui": ISODate("2026-11-19T13:30:00Z"), "DaDoc": true, "MaQuanLy": NumberInt(2), "ConversationKey": "khach_8_ql_2" }
]);
db.OGhep.insertMany([
  { "_id": NumberInt(1), "MaKhach": NumberInt(1), "TieuDe": "Tìm nam ở ghép phòng A102 gần ĐH Khoa học Tự nhiên", "NoiDung": "Phòng rộng 22m2 có máy lạnh, ban công, chia đôi tiền phòng và điện nước.", "ChiPhiDuKien": NumberDecimal("1100000.0"), "KhuVuc": "Quận 1", "YeuCauGioiTinh": "Nam", "TrangThai": "Đang tìm", "NgayDang": ISODate("2026-11-10T09:00:00Z") },
  { "_id": NumberInt(2), "MaKhach": NumberInt(2), "TieuDe": "Tìm 1 bạn nữ ở ghép phòng B102 Quận 3", "NoiDung": "Ưu tiên sinh viên hoặc nhân viên văn phòng sạch sẽ, giờ giấc tự do.", "ChiPhiDuKien": NumberDecimal("1000000.0"), "KhuVuc": "Quận 3", "YeuCauGioiTinh": "Nữ", "TrangThai": "Đang tìm", "NgayDang": ISODate("2026-11-12T10:30:00Z") },
  { "_id": NumberInt(3), "MaKhach": NumberInt(4), "TieuDe": "Tìm nữ ở ghép KTX Sinh Viên A Quận 1", "NoiDung": "Phòng A105 yên tĩnh, có camera an ninh, gần trạm xe buýt.", "ChiPhiDuKien": NumberDecimal("1400000.0"), "KhuVuc": "Quận 1", "YeuCauGioiTinh": "Nữ", "TrangThai": "Đang tìm", "NgayDang": ISODate("2026-11-14T14:00:00Z") },
  { "_id": NumberInt(4), "MaKhach": NumberInt(5), "TieuDe": "Cần tìm 1 bạn nam share phòng A108 đầy đủ nội thất", "NoiDung": "Đã có sẵn tủ lạnh, máy lạnh, máy giặt, vào ở ngay.", "ChiPhiDuKien": NumberDecimal("2000000.0"), "KhuVuc": "Quận 1", "YeuCauGioiTinh": "Nam", "TrangThai": "Đang tìm", "NgayDang": ISODate("2026-11-15T16:20:00Z") },
  { "_id": NumberInt(5), "MaKhach": NumberInt(6), "TieuDe": "Tìm bạn nữ ở ghép nhà trọ Trung Tâm B", "NoiDung": "Không nấu ăn nặng mùi, chia đều phí dịch vụ.", "ChiPhiDuKien": NumberDecimal("1350000.0"), "KhuVuc": "Quận 3", "YeuCauGioiTinh": "Nữ", "TrangThai": "Đang tìm", "NgayDang": ISODate("2026-11-18T11:15:00Z") },
  { "_id": NumberInt(6), "MaKhach": NumberInt(7), "TieuDe": "Tìm nam ở ghép Chung cư mini C Thủ Đức", "NoiDung": "Gần Làng Đại học, có chỗ để xe và bảo vệ 24/24.", "ChiPhiDuKien": NumberDecimal("1150000.0"), "KhuVuc": "Thủ Đức", "YeuCauGioiTinh": "Nam", "TrangThai": "Đang tìm", "NgayDang": ISODate("2026-11-20T08:45:00Z") },
  { "_id": NumberInt(7), "MaKhach": NumberInt(3), "TieuDe": "Tìm người ở ghép phòng C106 thoáng mát", "NoiDung": "Phòng 36m2 rất rộng, có thể ở 3 người thoải mái.", "ChiPhiDuKien": NumberDecimal("1200000.0"), "KhuVuc": "Thủ Đức", "YeuCauGioiTinh": "Không yêu cầu", "TrangThai": "Đã đủ người", "NgayDang": ISODate("2026-10-05T19:00:00Z") },
  { "_id": NumberInt(8), "MaKhach": NumberInt(8), "TieuDe": "Share phòng C104 Thủ Đức ngắn hạn 1 tháng", "NoiDung": "Phù hợp thực tập sinh, đầy đủ nội thất.", "ChiPhiDuKien": NumberDecimal("1450000.0"), "KhuVuc": "Thủ Đức", "YeuCauGioiTinh": "Nữ", "TrangThai": "Đang tìm", "NgayDang": ISODate("2026-11-22T17:10:00Z") }
]);
db.Counters.insertMany([
  { "_id": "nganhang_id", "SequenceValue": NumberInt(10) },
  { "_id": "tienich_id", "SequenceValue": NumberInt(11) },
  { "_id": "taikhoan_id", "SequenceValue": NumberInt(13) },
  { "_id": "nguoiquanly_id", "SequenceValue": NumberInt(2) },
  { "_id": "khachthue_id", "SequenceValue": NumberInt(12) },
  { "_id": "coso_id", "SequenceValue": NumberInt(5) },
  { "_id": "phong_id", "SequenceValue": NumberInt(26) },
  { "_id": "hopdong_id", "SequenceValue": NumberInt(9) },
  { "_id": "hoadon_id", "SequenceValue": NumberInt(46) },
  { "_id": "chiso_id", "SequenceValue": NumberInt(53) },
  { "_id": "lichhen_id", "SequenceValue": NumberInt(18) },
  { "_id": "tinnhan_id", "SequenceValue": NumberInt(10) },
  { "_id": "suco_id", "SequenceValue": NumberInt(8) },
  { "_id": "oghep_id", "SequenceValue": NumberInt(8) },
  { "_id": "thongbao_id", "SequenceValue": NumberInt(12) },
  { "_id": "hinhanhcoso_id", "SequenceValue": NumberInt(43) }
]);

print("--- Thống kê số bản ghi sau khi nạp dữ liệu ---");
collectionsToReset.forEach(c => {
  print("  - " + c.padEnd(18, " ") + ": " + db.getCollection(c).countDocuments());
});
