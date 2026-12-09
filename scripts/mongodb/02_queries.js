// ============================================================================
// HỆ CSDL: MongoDB 6.0 (Document Database)
// MỤC 5.4 & 5.5: TRUY VẤN CƠ BẢN VÀ TRUY VẤN NÂNG CAO
// Lưu ý: Các thao tác ghi/sửa/xóa đều dùng bản ghi tạm hoặc khôi phục lại
// để có thể chạy lặp lại nhiều lần (idempotent).
// ============================================================================

db = db.getSiblingDB("TroSmartDB");

print("=================================================================");
print("MỤC 5.4: TRUY VẤN CƠ BẢN (MONGODB)");
print("=================================================================");

// [MG-B01] Nghiệp vụ: Thêm mới một phòng trọ mới vào hệ thống (bản ghi tạm phục vụ kiểm thử)
print("\n--- [MG-B01] Thêm phòng trọ mới (insertOne) ---");
db.Phong.deleteOne({ _id: NumberInt(9001) });
const resInsert = db.Phong.insertOne({
  _id: NumberInt(9001),
  MaCoSo: NumberInt(1),
  SoPhong: "A901",
  Tang: NumberInt(9),
  DienTich: 28.5,
  GiaThue: NumberDecimal("2800000.0"),
  SoNguoiToiDa: NumberInt(2),
  TrangThai: "Trống",
  MoTa: "Phòng kiểm thử mới có máy lạnh, ban công rộng thoáng mát.",
  NgayTao: new Date(),
  HinhAnhPhongs: [],
  TienIches: [
    { MaTienIch: NumberInt(1), TenTienIch: "Wifi" },
    { MaTienIch: NumberInt(2), TenTienIch: "Máy lạnh" }
  ]
});
printjson(resInsert);

// [MG-B02] Nghiệp vụ: Tìm các phòng đang trống thuộc cơ sở 1 có giá thuê dưới 3.000.000đ, sắp xếp giá tăng dần
print("\n--- [MG-B02] Tìm phòng trống cơ sở 1 giá < 3 triệu, sắp xếp tăng dần ---");
printjson(
  db.Phong.find({
    MaCoSo: NumberInt(1),
    TrangThai: "Trống",
    GiaThue: { $lt: NumberDecimal("3000000") }
  }).sort({ GiaThue: 1 }).toArray()
);

// [MG-B03] Nghiệp vụ: Hiển thị danh sách phòng rút gọn (chỉ lấy các trường cần thiết) kèm phân trang
print("\n--- [MG-B03] Danh sách phòng có projection và phân trang (skip 5, limit 5) ---");
printjson(
  db.Phong.find(
    {},
    { _id: 1, MaCoSo: 1, SoPhong: 1, GiaThue: 1, DienTich: 1, TrangThai: 1 }
  ).sort({ _id: 1 }).skip(5).limit(5).toArray()
);

// [MG-B04] Nghiệp vụ: Điều chỉnh giá thuê và mô tả cho phòng trọ (updateOne)
print("\n--- [MG-B04] Cập nhật giá thuê phòng tạm 9001 (updateOne) ---");
const resUpdateOne = db.Phong.updateOne(
  { _id: NumberInt(9001) },
  {
    $set: {
      GiaThue: NumberDecimal("2950000.0"),
      MoTa: "Phòng kiểm thử đã cập nhật giá và trang bị thêm nội thất."
    }
  }
);
printjson(resUpdateOne);
printjson(db.Phong.findOne({ _id: NumberInt(9001) }, { SoPhong: 1, GiaThue: 1, MoTa: 1 }));

// [MG-B05] Nghiệp vụ: Đánh dấu hàng loạt hóa đơn quá hạn khi vượt quá ngày hạn thanh toán (updateMany)
print("\n--- [MG-B05] Cập nhật hàng loạt hóa đơn tạm sang trạng thái Quá hạn (updateMany) ---");
db.HoaDon.deleteMany({ _id: { $in: [NumberInt(9001), NumberInt(9002)] } });
db.HoaDon.insertMany([
  {
    _id: NumberInt(9001), MaPhong: NumberInt(2), MaKhach: NumberInt(1),
    Thang: NumberInt(1), Nam: NumberInt(2026), TienPhong: NumberDecimal("2200000.0"),
    ChiSoDienCu: NumberInt(100), ChiSoDienMoi: NumberInt(150), DonGiaDien: NumberDecimal("3500.0"),
    ChiSoNuocCu: NumberInt(20), ChiSoNuocMoi: NumberInt(25), DonGiaNuoc: NumberDecimal("20000.0"),
    TienDichVu: NumberDecimal("100000.0"), PhuPhi: NumberDecimal("0.0"),
    TongTien: NumberDecimal("2575000.0"), TrangThai: "Chưa thanh toán",
    NgayLap: ISODate("2026-01-28T00:00:00Z"), HanThanhToan: ISODate("2026-02-05T00:00:00Z"),
    NgayThanhToan: null, LichSuThanhToans: []
  },
  {
    _id: NumberInt(9002), MaPhong: NumberInt(12), MaKhach: NumberInt(2),
    Thang: NumberInt(1), Nam: NumberInt(2026), TienPhong: NumberDecimal("2000000.0"),
    ChiSoDienCu: NumberInt(200), ChiSoDienMoi: NumberInt(240), DonGiaDien: NumberDecimal("3500.0"),
    ChiSoNuocCu: NumberInt(30), ChiSoNuocMoi: NumberInt(34), DonGiaNuoc: NumberDecimal("20000.0"),
    TienDichVu: NumberDecimal("100000.0"), PhuPhi: NumberDecimal("0.0"),
    TongTien: NumberDecimal("2320000.0"), TrangThai: "Chưa thanh toán",
    NgayLap: ISODate("2026-01-28T00:00:00Z"), HanThanhToan: ISODate("2026-02-05T00:00:00Z"),
    NgayThanhToan: null, LichSuThanhToans: []
  }
]);
const resUpdateMany = db.HoaDon.updateMany(
  { _id: { $in: [NumberInt(9001), NumberInt(9002)] }, TrangThai: "Chưa thanh toán", HanThanhToan: { $lt: new Date() } },
  { $set: { TrangThai: "Quá hạn" } }
);
printjson(resUpdateMany);
db.HoaDon.deleteMany({ _id: { $in: [NumberInt(9001), NumberInt(9002)] } });

// [MG-B06] Nghiệp vụ: Xóa phòng trọ không còn sử dụng (deleteOne)
print("\n--- [MG-B06] Xóa phòng tạm 9001 (deleteOne) ---");
printjson(db.Phong.deleteOne({ _id: NumberInt(9001) }));

// [MG-B07] Nghiệp vụ: Đếm số lượng phòng theo từng trạng thái (Trống, Đang thuê, Bảo trì)
print("\n--- [MG-B07] Đếm số lượng phòng theo trạng thái (countDocuments) ---");
["Trống", "Đang thuê", "Bảo trì"].forEach(tt => {
  print("  Trạng thái '" + tt + "': " + db.Phong.countDocuments({ TrangThai: tt }));
});

// [MG-B08] Nghiệp vụ: Tra cứu nhanh khách thuê theo đầu số điện thoại hoặc tên bằng biểu thức chính quy
print("\n--- [MG-B08] Tìm khách thuê theo đầu số 090 hoặc tên chứa 'An' ($regex) ---");
printjson(
  db.KhachThue.find(
    { $or: [{ sdt: { $regex: "^090" } }, { hoTen: { $regex: "An", $options: "i" } }] },
    { _id: 1, hoTen: 1, sdt: 1, trangThai: 1 }
  ).toArray()
);


print("\n=================================================================");
print("MỤC 5.5: TRUY VẤN NÂNG CAO (MONGODB)");
print("=================================================================");

// [MG-A01] Nghiệp vụ: Thống kê doanh thu đã thu và chưa thu theo từng cơ sở và từng tháng
print("\n--- [MG-A01] Doanh thu theo từng cơ sở và từng tháng ($lookup + $group) ---");
printjson(
  db.HoaDon.aggregate([
    { $lookup: { from: "Phong", localField: "MaPhong", foreignField: "_id", as: "PhongInfo" } },
    { $unwind: "$PhongInfo" },
    { $lookup: { from: "CoSo", localField: "PhongInfo.MaCoSo", foreignField: "_id", as: "CoSoInfo" } },
    { $unwind: "$CoSoInfo" },
    {
      $group: {
        _id: {
          MaCoSo: "$CoSoInfo._id",
          TenCoSo: "$CoSoInfo.TenCoSo",
          Nam: "$Nam",
          Thang: "$Thang"
        },
        TongHoaDon: { $sum: 1 },
        DoanhThuDaThu: {
          $sum: { $cond: [{ $eq: ["$TrangThai", "Đã thanh toán"] }, "$TongTien", NumberDecimal("0")] }
        },
        CongNoChuaThu: {
          $sum: { $cond: [{ $ne: ["$TrangThai", "Đã thanh toán"] }, "$TongTien", NumberDecimal("0")] }
        }
      }
    },
    { $sort: { "_id.Nam": -1, "_id.Thang": -1, "_id.MaCoSo": 1 } },
    { $limit: 10 }
  ]).toArray()
);

// [MG-A02] Nghiệp vụ: Báo cáo tổng quan phân bổ phòng theo trạng thái, phân khúc giá và đơn giá trung bình
print("\n--- [MG-A02] Tổng hợp đa chiều về phòng ($facet + $bucket) ---");
printjson(
  db.Phong.aggregate([
    {
      $facet: {
        TheoTrangThai: [
          { $group: { _id: "$TrangThai", SoPhong: { $sum: 1 }, GiaTrungBinh: { $avg: "$GiaThue" } } },
          { $sort: { SoPhong: -1 } }
        ],
        PhanKhucGia: [
          {
            $bucket: {
              groupBy: "$GiaThue",
              boundaries: [
                NumberDecimal("0"),
                NumberDecimal("2500000"),
                NumberDecimal("3500000"),
                NumberDecimal("10000000")
              ],
              default: "Khác",
              output: { SoPhong: { $sum: 1 }, DanhSachPhong: { $push: "$SoPhong" } }
            }
          }
        ],
        TongQuan: [
          {
            $group: {
              _id: null,
              TongSoPhong: { $sum: 1 },
              GiaThapNhat: { $min: "$GiaThue" },
              GiaCaoNhat: { $max: "$GiaThue" },
              GiaTrungBinh: { $avg: "$GiaThue" }
            }
          }
        ]
      }
    }
  ]).toArray()
);

// [MG-A03] Nghiệp vụ: Lấy danh sách hợp đồng đang hiệu lực kèm đầy đủ thông tin khách thuê và phòng
print("\n--- [MG-A03] Chi tiết hợp đồng đang hiệu lực kèm thông tin khách và phòng ($lookup x2) ---");
printjson(
  db.HopDongThue.aggregate([
    { $match: { TrangThai: "Đang hiệu lực" } },
    { $lookup: { from: "KhachThue", localField: "MaKhach", foreignField: "_id", as: "Khach" } },
    { $unwind: "$Khach" },
    { $lookup: { from: "Phong", localField: "MaPhong", foreignField: "_id", as: "Phong" } },
    { $unwind: "$Phong" },
    {
      $project: {
        _id: 1,
        TrangThai: 1,
        NgayBatDau: 1,
        TienCoc: 1,
        TenKhach: "$Khach.hoTen",
        SdtKhach: "$Khach.sdt",
        SoPhong: "$Phong.SoPhong",
        GiaThue: "$Phong.GiaThue",
        SoLanGiaHan: { $size: { $ifNull: ["$LichSuGiaHans", []] } }
      }
    },
    { $sort: { _id: 1 } }
  ]).toArray()
);

// [MG-A04] Nghiệp vụ: Thống kê mức độ phổ biến của từng tiện ích được trang bị trên toàn bộ phòng trọ
print("\n--- [MG-A04] Thống kê tiện ích phổ biến nhất ($unwind + $group) ---");
printjson(
  db.Phong.aggregate([
    { $unwind: "$TienIches" },
    {
      $group: {
        _id: "$TienIches.MaTienIch",
        TenTienIch: { $first: "$TienIches.TenTienIch" },
        SoPhongTrangBi: { $sum: 1 }
      }
    },
    { $sort: { SoPhongTrangBi: -1, _id: 1 } }
  ]).toArray()
);

// [MG-A05] Nghiệp vụ: Tính sản lượng tiêu thụ và tiền điện, tiền nước phát sinh từ chỉ số công tơ và đơn giá cơ sở
print("\n--- [MG-A05] Tính tiêu thụ điện/nước và thành tiền theo chỉ số tháng 11/2026 ---");
printjson(
  db.ChiSoDienNuoc.aggregate([
    { $match: { Nam: NumberInt(2026), Thang: NumberInt(11), ChiSoDienMoi: { $ne: null } } },
    { $lookup: { from: "Phong", localField: "MaPhong", foreignField: "_id", as: "Phong" } },
    { $unwind: "$Phong" },
    { $lookup: { from: "CoSo", localField: "Phong.MaCoSo", foreignField: "_id", as: "CoSo" } },
    { $unwind: "$CoSo" },
    {
      $project: {
        _id: 0,
        MaPhong: 1,
        SoPhong: "$Phong.SoPhong",
        TenCoSo: "$CoSo.TenCoSo",
        SoDienTieuThu: { $subtract: ["$ChiSoDienMoi", "$ChiSoDienCu"] },
        SoNuocTieuThu: { $subtract: ["$ChiSoNuocMoi", "$ChiSoNuocCu"] },
        TienDien: {
          $multiply: [{ $subtract: ["$ChiSoDienMoi", "$ChiSoDienCu"] }, "$CoSo.DonGiaDien"]
        },
        TienNuoc: {
          $multiply: [{ $subtract: ["$ChiSoNuocMoi", "$ChiSoNuocCu"] }, "$CoSo.DonGiaNuoc"]
        },
        DaLapHoaDon: 1
      }
    },
    { $sort: { MaPhong: 1 } }
  ]).toArray()
);

// [MG-A06] Nghiệp vụ: Tìm kiếm toàn văn phòng trọ theo mô tả tiện nghi kèm điểm độ phù hợp
print("\n--- [MG-A06] Tìm kiếm toàn văn mô tả phòng ($text + textScore) ---");
printjson(
  db.Phong.find(
    { $text: { $search: "máy lạnh ban công" } },
    { score: { $meta: "textScore" }, SoPhong: 1, GiaThue: 1, TrangThai: 1, MoTa: 1 }
  ).sort({ score: { $meta: "textScore" } }).limit(5).toArray()
);

// [MG-A07] Nghiệp vụ: Cấp phát mã định danh tự tăng an toàn khi đồng thời có nhiều yêu cầu tạo mới
print("\n--- [MG-A07] Cấp phát sequence ID nguyên tử (findOneAndUpdate + $inc) ---");
db.Counters.deleteOne({ _id: "demo_seq_id" });
const seq1 = db.Counters.findOneAndUpdate(
  { _id: "demo_seq_id" },
  { $inc: { SequenceValue: NumberInt(1) } },
  { returnDocument: "after", upsert: true }
);
const seq2 = db.Counters.findOneAndUpdate(
  { _id: "demo_seq_id" },
  { $inc: { SequenceValue: NumberInt(1) } },
  { returnDocument: "after", upsert: true }
);
print("Lần cấp 1: " + seq1.SequenceValue + ", Lần cấp 2: " + seq2.SequenceValue);
db.Counters.deleteOne({ _id: "demo_seq_id" });

// [MG-A08] Nghiệp vụ: Ghi nhận giao dịch thanh toán vào lịch sử lồng nhau của hóa đơn và đổi ảnh đại diện cơ sở
print("\n--- [MG-A08] Cập nhật mảng lồng nhau ($push LichSuThanhToans & arrayFilters trên HinhAnhCoSos) ---");
db.HoaDon.deleteOne({ _id: NumberInt(9003) });
db.HoaDon.insertOne({
  _id: NumberInt(9003), MaPhong: NumberInt(2), MaKhach: NumberInt(1),
  Thang: NumberInt(12), Nam: NumberInt(2026), TienPhong: NumberDecimal("2200000.0"),
  ChiSoDienCu: NumberInt(1800), ChiSoDienMoi: NumberInt(1880), DonGiaDien: NumberDecimal("3500.0"),
  ChiSoNuocCu: NumberInt(500), ChiSoNuocMoi: NumberInt(508), DonGiaNuoc: NumberDecimal("20000.0"),
  TienDichVu: NumberDecimal("100000.0"), PhuPhi: NumberDecimal("0.0"),
  TongTien: NumberDecimal("2740000.0"), TrangThai: "Chờ duyệt",
  NgayLap: ISODate("2026-12-28T00:00:00Z"), HanThanhToan: ISODate("2027-01-05T00:00:00Z"),
  NgayThanhToan: null, LichSuThanhToans: []
});
db.HoaDon.updateOne(
  { _id: NumberInt(9003) },
  {
    $set: { TrangThai: "Đã thanh toán", NgayThanhToan: new Date() },
    $push: {
      LichSuThanhToans: {
        SoTien: NumberDecimal("2740000.0"),
        NgayThanhToan: new Date(),
        PhuongThuc: "Chuyển khoản VietQR",
        GhiChu: "Xác nhận thanh toán tự động"
      }
    }
  }
);
printjson(db.HoaDon.findOne({ _id: NumberInt(9003) }, { TrangThai: 1, LichSuThanhToans: 1 }));
db.HoaDon.deleteOne({ _id: NumberInt(9003) });

// Cập nhật cờ IsMain cho ảnh có MaAnh = 1 của CoSo 1 bằng arrayFilters rồi khôi phục
db.CoSo.updateOne(
  { _id: NumberInt(1) },
  { $set: { "HinhAnhCoSos.$[img].IsMain": false } },
  { arrayFilters: [{ "img.MaAnh": { $ne: NumberInt(1) } }] }
);
db.CoSo.updateOne(
  { _id: NumberInt(1) },
  { $set: { "HinhAnhCoSos.$[img].IsMain": true } },
  { arrayFilters: [{ "img.MaAnh": NumberInt(1) }] }
);
printjson(db.CoSo.findOne({ _id: NumberInt(1) }, { TenCoSo: 1, HinhAnhCoSos: 1 }));

// [MG-A09] Nghiệp vụ: Tổng hợp danh sách khách thuê còn công nợ hóa đơn (chưa thanh toán, chờ duyệt, quá hạn)
print("\n--- [MG-A09] Tổng hợp công nợ hóa đơn theo từng khách thuê ---");
printjson(
  db.HoaDon.aggregate([
    { $match: { TrangThai: { $in: ["Chưa thanh toán", "Chờ duyệt", "Quá hạn"] } } },
    {
      $group: {
        _id: "$MaKhach",
        SoHoaDonNo: { $sum: 1 },
        TongTienNo: { $sum: "$TongTien" },
        CacTrangThai: { $addToSet: "$TrangThai" }
      }
    },
    { $lookup: { from: "KhachThue", localField: "_id", foreignField: "_id", as: "Khach" } },
    { $unwind: "$Khach" },
    {
      $project: {
        _id: 0,
        MaKhach: "$_id",
        HoTen: "$Khach.hoTen",
        Sdt: "$Khach.sdt",
        SoHoaDonNo: 1,
        TongTienNo: 1,
        CacTrangThai: 1
      }
    },
    { $sort: { TongTienNo: -1 } }
  ]).toArray()
);

// [MG-A10] Nghiệp vụ: Kiểm chứng hiệu quả tối ưu truy vấn lọc phòng giữa dùng chỉ mục (IXSCAN) và quét toàn bảng (COLLSCAN)
print("\n--- [MG-A10] So sánh explain() giữa IXSCAN và COLLSCAN ---");
const expIdx = db.Phong.find({
  MaCoSo: NumberInt(1),
  TrangThai: "Trống",
  GiaThue: { $lte: NumberDecimal("3000000") }
}).explain("executionStats");
const expCol = db.Phong.find({
  MaCoSo: NumberInt(1),
  TrangThai: "Trống",
  GiaThue: { $lte: NumberDecimal("3000000") }
}).hint({ $natural: 1 }).explain("executionStats");
print("  [Có Index] Stage: " + expIdx.queryPlanner.winningPlan.inputStage.stage +
      ", totalDocsExamined: " + expIdx.executionStats.totalDocsExamined +
      ", totalKeysExamined: " + expIdx.executionStats.totalKeysExamined +
      ", nReturned: " + expIdx.executionStats.nReturned);
print("  [COLLSCAN] Stage: " + expCol.queryPlanner.winningPlan.stage +
      ", totalDocsExamined: " + expCol.executionStats.totalDocsExamined +
      ", totalKeysExamined: " + expCol.executionStats.totalKeysExamined +
      ", nReturned: " + expCol.executionStats.nReturned);

// [MG-A11] Nghiệp vụ: Ngăn chặn lưu dữ liệu phòng trọ không hợp lệ bằng cơ chế ràng buộc $jsonSchema
print("\n--- [MG-A11] Kiểm chứng $jsonSchema validation từ chối bản ghi thiếu trường bắt buộc ---");
try {
  db.Phong.insertOne({
    _id: NumberInt(9999),
    SoPhong: "INVALID_ROOM"
    // Thiếu trường bắt buộc MaCoSo và GiaThue
  });
  print("Cảnh báo: Bản ghi không hợp lệ đã lọt qua validation!");
} catch (err) {
  print("Đã chặn thành công bản ghi sai schema (DocumentValidationFailure): " + err.message);
}
