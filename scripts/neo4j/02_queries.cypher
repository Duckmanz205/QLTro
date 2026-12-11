// Các câu lệnh truy vấn cơ bản và nâng cao Neo4j

// =================================================================
// TRUY VẤN CƠ BẢN (NEO4J)
// =================================================================

// Thêm nút khách thuê mới vào đồ thị
MERGE (k:KhachThue {id: 9001, hoTen: 'Khách Kiểm Thử'})
RETURN k;

// Liệt kê các phòng thuộc cơ sở 1 theo giá tăng dần có phân trang
MATCH (p:Phong)-[:THUOC]->(c:CoSo {id: 1})
RETURN p.id AS MaPhong, p.soPhong AS SoPhong, p.giaThue AS GiaThue, p.trangThai AS TrangThai
ORDER BY p.giaThue ASC
SKIP 0 LIMIT 5;

// Cập nhật họ tên khách thuê trên nút đồ thị
MATCH (k:KhachThue {id: 9001})
SET k.hoTen = 'Khách Kiểm Thử (Đã Cập Nhật)'
RETURN k.id AS MaKhach, k.hoTen AS HoTen;

// Tạo quan hệ [:XEM] khi khách thuê xem chi tiết phòng
MATCH (k:KhachThue {id: 9001}), (p:Phong {id: 1})
MERGE (k)-[r:XEM {soLan: 1, lanCuoi: '2026-12-01'}]->(p)
RETURN k.hoTen AS KhachThue, type(r) AS HanhVi, p.soPhong AS SoPhong;

// Dọn cạnh tạm [:XEM] vừa tạo
MATCH (k:KhachThue {id: 9001})-[r:XEM]->(p:Phong {id: 1})
DELETE r;

// Xóa nút khách thuê và mọi quan hệ liên quan
MATCH (k:KhachThue {id: 9001})
DETACH DELETE k;

// Thống kê số lượng nút theo từng loại thực thể
MATCH (n)
RETURN labels(n)[0] AS LoaiThucThe, count(n) AS SoLuong
ORDER BY SoLuong DESC;


// =================================================================
// TRUY VẤN NÂNG CAO (NEO4J)
// =================================================================

// Gợi ý phòng dựa trên khách thuê khác có cùng lịch sử xem phòng
MATCH (k:KhachThue {id: 1})-[:XEM]->(p:Phong)<-[:XEM]-(other:KhachThue)
MATCH (other)-[:XEM]->(rec:Phong)
WHERE NOT (k)-[:XEM]->(rec)
RETURN rec.id AS MaPhongGoiY, rec.soPhong AS SoPhong, rec.giaThue AS GiaThue, count(DISTINCT other) AS DiemTuongDong
ORDER BY DiemTuongDong DESC, rec.giaThue ASC
LIMIT 5;

// Gợi ý top 5 phòng được xem nhiều nhất cho khách mới
MATCH (p:Phong)
OPTIONAL MATCH (p)<-[:XEM]-(k:KhachThue)
RETURN p.id AS MaPhong, p.soPhong AS SoPhong, p.giaThue AS GiaThue, count(k) AS SoLuotXem
ORDER BY SoLuotXem DESC, p.id ASC
LIMIT 5;

// Tìm các phòng có tiện nghi tương đồng với phòng 1 theo hệ số Jaccard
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

// Tìm đường liên kết ngắn nhất giữa 2 khách thuê qua các phòng cùng xem
MATCH (k1:KhachThue {id: 1}), (k2:KhachThue {id: 6})
MATCH path = shortestPath((k1)-[:XEM*..6]-(k2))
RETURN [n IN nodes(path) | coalesce(n.hoTen, n.soPhong)] AS ChuoiLienKet,
       length(path) AS SoBuoc;

// Truy vết từ người quản lý -> cơ sở -> phòng -> khách đang thuê
MATCH (ql:NguoiQuanLy)-[:QUAN_LY]->(cs:CoSo)<-[:THUOC]-(p:Phong)<-[r:THUE]-(k:KhachThue)
WHERE r.trangThai = 'Đang hiệu lực'
RETURN ql.hoTen AS QuanLy, cs.tenCoSo AS CoSo, p.soPhong AS Phong, k.hoTen AS KhachDangThue, r.tuNgay AS TuNgay
ORDER BY cs.id, p.soPhong;

// Xếp hạng mức độ thu hút của phòng theo số lượt xem và thuê
MATCH (p:Phong)
OPTIONAL MATCH (p)<-[vx:XEM]-()
OPTIONAL MATCH (p)<-[vt:THUE]-()
WITH p, count(DISTINCT vx) AS luotXem, count(DISTINCT vt) AS luotThue
RETURN p.id AS MaPhong, p.soPhong AS SoPhong, luotXem, luotThue,
       (luotXem + luotThue * 2) AS DiemThuHut
ORDER BY DiemThuHut DESC, p.id ASC
LIMIT 8;

// Kiểm tra kế hoạch thực thi truy vấn bằng PROFILE
PROFILE
MATCH (k:KhachThue {id: 1})-[:XEM]->(p:Phong)
RETURN p.id AS MaPhong, p.soPhong AS SoPhong, p.giaThue AS GiaThue;

// Tìm kiếm phòng trên đồ thị theo mô tả bằng fulltext index
CALL db.index.fulltext.queryNodes('phong_fulltext', 'máy lạnh') YIELD node, score
RETURN node.id AS MaPhong, node.soPhong AS SoPhong, round(score, 3) AS DiemPhuHop, node.moTa AS MoTa
LIMIT 5;
