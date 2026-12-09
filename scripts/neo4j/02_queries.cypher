// ============================================================================
// HỆ CSDL: Neo4j 5.12 (Graph Database)
// MỤC 5.4 & 5.5: TRUY VẤN CƠ BẢN VÀ TRUY VẤN NÂNG CAO
// Lưu ý: Các thao tác ghi/xóa dùng bản ghi tạm để chạy lặp lại nhiều lần (idempotent).
// ============================================================================

// =================================================================
// MỤC 5.4: TRUY VẤN CƠ BẢN (NEO4J)
// =================================================================

// [NJ-B01] Nghiệp vụ: Thêm nút khách thuê mới vào đồ thị quan hệ (bản ghi tạm kiểm thử)
MERGE (k:KhachThue {id: 9001, hoTen: 'Khách Kiểm Thử'})
RETURN k;

// [NJ-B02] Nghiệp vụ: Liệt kê các phòng thuộc cơ sở 1 sắp xếp giá tăng dần và phân trang
MATCH (p:Phong)-[:THUOC]->(c:CoSo {id: 1})
RETURN p.id AS MaPhong, p.soPhong AS SoPhong, p.giaThue AS GiaThue, p.trangThai AS TrangThai
ORDER BY p.giaThue ASC
SKIP 0 LIMIT 5;

// [NJ-B03] Nghiệp vụ: Cập nhật thông tin họ tên khách thuê trên nút đồ thị
MATCH (k:KhachThue {id: 9001})
SET k.hoTen = 'Khách Kiểm Thử (Đã Cập Nhật)'
RETURN k.id AS MaKhach, k.hoTen AS HoTen;

// [NJ-B04] Nghiệp vụ: Ghi nhận hành vi khách thuê xem chi tiết phòng bằng cạnh [:XEM]
MATCH (k:KhachThue {id: 9001}), (p:Phong {id: 1})
MERGE (k)-[r:XEM {soLan: 1, lanCuoi: '2026-12-01'}]->(p)
RETURN k.hoTen AS KhachThue, type(r) AS HanhVi, p.soPhong AS SoPhong;

// Dọn cạnh tạm [:XEM] vừa tạo
MATCH (k:KhachThue {id: 9001})-[r:XEM]->(p:Phong {id: 1})
DELETE r;

// [NJ-B05] Nghiệp vụ: Xóa nút khách thuê tạm cùng mọi quan hệ liên quan
MATCH (k:KhachThue {id: 9001})
DETACH DELETE k;

// [NJ-B06] Nghiệp vụ: Thống kê tổng số nút theo từng loại thực thể trong đồ thị
MATCH (n)
RETURN labels(n)[0] AS LoaiThucThe, count(n) AS SoLuong
ORDER BY SoLuong DESC;


// =================================================================
// MỤC 5.5: TRUY VẤN NÂNG CAO (NEO4J)
// =================================================================

// [NJ-A01] Nghiệp vụ: Gợi ý phòng trọ phù hợp cho khách thuê dựa trên hành vi cùng xem phòng (lọc cộng tác 2 bước)
MATCH (k:KhachThue {id: 1})-[:XEM]->(p:Phong)<-[:XEM]-(other:KhachThue)
MATCH (other)-[:XEM]->(rec:Phong)
WHERE NOT (k)-[:XEM]->(rec)
RETURN rec.id AS MaPhongGoiY, rec.soPhong AS SoPhong, rec.giaThue AS GiaThue, count(DISTINCT other) AS DiemTuongDong
ORDER BY DiemTuongDong DESC, rec.giaThue ASC
LIMIT 5;

// [NJ-A02] Nghiệp vụ: Gợi ý top 5 phòng phổ biến nhất cho khách thuê mới chưa có lịch sử xem phòng
MATCH (p:Phong)
OPTIONAL MATCH (p)<-[:XEM]-(k:KhachThue)
RETURN p.id AS MaPhong, p.soPhong AS SoPhong, p.giaThue AS GiaThue, count(k) AS SoLuotXem
ORDER BY SoLuotXem DESC, p.id ASC
LIMIT 5;

// [NJ-A03] Nghiệp vụ: Tìm các phòng có tiện nghi tương đồng với phòng 1 theo hệ số tương đồng Jaccard
MATCH (p1:Phong {id: 1})-[:CO_TIEN_ICH]->(t:TienIch)<-[:CO_TIEN_ICH]-(p2:Phong)
WHERE p1 <> p2
WITH p1, p2, count(DISTINCT t) AS soTienIchChung
MATCH (p1)-[:CO_TIEN_ICH]->(t1:TienIch)
WITH p1, p2, soTienIchChung, count(DISTINCT t1) AS tongT1
MATCH (p2)-[:CO_TIEN_ICH]->(t2:TienIch)
WITH p2, soTienIchChung, tongT1, count(DISTINCT t2) AS tongT2
RETURN p2.id AS MaPhong, p2.soPhong AS SoPhong, p2.giaThue AS GiaThue,
       soTienIchChung,
       round(toFloat(soTienIchChung) / (tongT1 + tongT2 - soTienIchChung), 3) AS HeSoJaccard
ORDER BY HeSoJaccard DESC, p2.giaThue ASC
LIMIT 5;

// [NJ-A04] Nghiệp vụ: Tìm chuỗi liên kết ngắn nhất giữa 2 khách thuê qua các phòng cùng quan tâm
MATCH (k1:KhachThue {id: 1}), (k2:KhachThue {id: 6})
MATCH path = shortestPath((k1)-[:XEM*..6]-(k2))
RETURN [n IN nodes(path) | coalesce(n.hoTen, n.soPhong)] AS ChuoiLienKet,
       length(path) AS SoBuoc;

// [NJ-A05] Nghiệp vụ: Truy vết chuỗi quản lý 3 bước từ người quản lý -> cơ sở -> phòng -> khách đang thuê
MATCH (ql:NguoiQuanLy)-[:QUAN_LY]->(cs:CoSo)<-[:THUOC]-(p:Phong)<-[r:THUE]-(k:KhachThue)
WHERE r.trangThai = 'Đang hiệu lực'
RETURN ql.hoTen AS QuanLy, cs.tenCoSo AS CoSo, p.soPhong AS Phong, k.hoTen AS KhachDangThue, r.tuNgay AS TuNgay
ORDER BY cs.id, p.soPhong;

// [NJ-A06] Nghiệp vụ: Xếp hạng mức độ thu hút của phòng dựa trên bậc kết nối (số lượt xem và thuê)
MATCH (p:Phong)
OPTIONAL MATCH (p)<-[vx:XEM]-()
OPTIONAL MATCH (p)<-[vt:THUE]-()
WITH p, count(DISTINCT vx) AS luotXem, count(DISTINCT vt) AS luotThue
RETURN p.id AS MaPhong, p.soPhong AS SoPhong, luotXem, luotThue,
       (luotXem + luotThue * 2) AS DiemThuHut
ORDER BY DiemThuHut DESC, p.id ASC
LIMIT 8;

// [NJ-A07] Nghiệp vụ: Phân tích kế hoạch thực thi truy vấn tra cứu có sử dụng chỉ mục bằng PROFILE
PROFILE
MATCH (k:KhachThue {id: 1})-[:XEM]->(p:Phong)
RETURN p.id AS MaPhong, p.soPhong AS SoPhong, p.giaThue AS GiaThue;

// [NJ-A08] Nghiệp vụ: Tìm kiếm phòng trên đồ thị theo từ khóa mô tả bằng chỉ mục toàn văn
CALL db.index.fulltext.queryNodes('phong_fulltext', 'máy lạnh') YIELD node, score
RETURN node.id AS MaPhong, node.soPhong AS SoPhong, round(score, 3) AS DiemPhuHop, node.moTa AS MoTa
LIMIT 5;
