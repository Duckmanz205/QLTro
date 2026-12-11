// Các câu lệnh truy vấn cơ bản và nâng cao MongoDB

db = db.getSiblingDB("TroSmartDB");

print("=================================================================");
print("TRUY VẤN CƠ BẢN (MONGODB)");
print("=================================================================");

// Thêm mới 1 phòng trọ mới
print("\n--- Thêm mới 1 phòng trọ mới ---");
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

// Tìm phòng trống ở cơ sở 1 giá dưới 3 triệu, sắp xếp tăng dần
print("\n--- Tìm phòng trống cơ sở 1 giá < 3 triệu, sắp xếp tăng dần ---");
printjson(
  db.Phong.find({
    MaCoSo: NumberInt(1),
    TrangThai: "Trống",
    GiaThue: { $lt: NumberDecimal("3000000") }
  }).sort({ GiaThue: 1 }).toArray()
);

// Lấy danh sách phòng rút gọn có phân trang
print("\n--- Danh sách phòng rút gọn có phân trang ---");
printjson(
  db.Phong.find(
    {},
    { _id: 1, MaCoSo: 1, SoPhong: 1, GiaThue: 1, DienTich: 1, TrangThai: 1 }
  ).sort({ _id: 1 }).skip(5).limit(5).toArray()
);

// Cập nhật giá thuê và mô tả phòng
print("\n--- Cập nhật giá thuê và mô tả phòng ---");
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

// Cập nhật hàng loạt hóa đơn quá hạn thanh toán
print("\n--- Cập nhật hàng loạt hóa đơn quá hạn ---");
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

// Xóa 1 phòng trọ
print("\n--- Xóa 1 phòng trọ ---");
printjson(db.Phong.deleteOne({ _id: NumberInt(9001) }));

// Đếm số phòng theo từng trạng thái
print("\n--- Đếm số phòng theo trạng thái ---");
["Trống", "Đang thuê", "Bảo trì"].forEach(tt => {
  print("  Trạng thái '" + tt + "': " + db.Phong.countDocuments({ TrangThai: tt }));
});

// Tìm khách thuê theo đầu số 090 hoặc tên chứa 'An'
print("\n--- Tìm khách thuê theo SĐT hoặc tên ---");
printjson(
  db.KhachThue.find(
    { $or: [{ sdt: { $regex: "^090" } }, { hoTen: { $regex: "An", $options: "i" } }] },
    { _id: 1, hoTen: 1, sdt: 1, trangThai: 1 }
  ).toArray()
);


print("\n=================================================================");
print("TRUY VẤN NÂNG CAO (MONGODB)");
print("=================================================================");

// Thống kê doanh thu đã thu và công nợ theo từng cơ sở và tháng
print("\n--- Doanh thu theo từng cơ sở và từng tháng ---");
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

// Thống kê phân bổ phòng theo trạng thái và phân khúc giá
print("\n--- Tổng hợp phòng theo trạng thái và phân khúc giá ---");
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

// Lấy danh sách hợp đồng đang hiệu lực kèm thông tin khách và phòng
print("\n--- Danh sách hợp đồng đang hiệu lực ---");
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

// Thống kê mức độ phổ biến của các tiện ích
print("\n--- Thống kê tiện ích phổ biến ---");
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

// Tính lượng tiêu thụ và tiền điện, nước theo chỉ số tháng 11/2026
print("\n--- Tính tiền điện nước theo chỉ số tháng 11/2026 ---");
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

// Tìm kiếm toàn văn mô tả phòng theo từ khóa
print("\n--- Tìm kiếm toàn văn mô tả phòng ---");
printjson(
  db.Phong.find(
    { $text: { $search: "máy lạnh ban công" } },
    { score: { $meta: "textScore" }, SoPhong: 1, GiaThue: 1, TrangThai: 1, MoTa: 1 }
  ).sort({ score: { $meta: "textScore" } }).limit(5).toArray()
);

// Cấp phát mã tự tăng bằng Counters
print("\n--- Cấp phát mã tự tăng ---");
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

// Thêm giao dịch thanh toán vào hóa đơn và đổi ảnh đại diện cơ sở
print("\n--- Cập nhật lịch sử thanh toán và ảnh đại diện cơ sở ---");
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

// Đổi ảnh đại diện cơ sở rồi khôi phục lại trạng thái ban đầu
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

// Tổng hợp công nợ hóa đơn theo từng khách thuê
print("\n--- Tổng hợp công nợ theo khách thuê ---");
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

// So sánh hiệu năng truy vấn khi dùng index (IXSCAN) và quét toàn bộ (COLLSCAN)
print("\n--- So sánh hiệu năng IXSCAN và COLLSCAN ---");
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

// Kiểm tra ràng buộc schema từ chối dữ liệu thiếu trường bắt buộc
print("\n--- Kiểm tra ràng buộc schema ---");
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
