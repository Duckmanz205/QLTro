// ============================================================================
// HỆ CSDL: Neo4j 5.12 (Graph Database)
// MỤC 5.2 & 5.3: TẠO RÀNG BUỘC, CHỈ MỤC VÀ NẠP ĐỒ THỊ QUAN HỆ
// ============================================================================

// --- [5.2] Làm sạch đồ thị cũ ---
MATCH (n) DETACH DELETE n;

// Chỉ tạo RANGE index cho KhachThue(id) và Phong(id) để tương thích lệnh MERGE của ứng dụng
CREATE INDEX idx_khachthue_id IF NOT EXISTS FOR (k:KhachThue) ON (k.id);
CREATE INDEX idx_phong_id IF NOT EXISTS FOR (p:Phong) ON (p.id);
CREATE INDEX idx_phong_giathue IF NOT EXISTS FOR (p:Phong) ON (p.giaThue);

// Ràng buộc duy nhất cho các thực thể mở rộng minh họa
CREATE CONSTRAINT uq_coso_id IF NOT EXISTS FOR (c:CoSo) REQUIRE c.id IS UNIQUE;
CREATE CONSTRAINT uq_tienich_id IF NOT EXISTS FOR (t:TienIch) REQUIRE t.id IS UNIQUE;
CREATE CONSTRAINT uq_nguoiquanly_id IF NOT EXISTS FOR (q:NguoiQuanLy) REQUIRE q.id IS UNIQUE;

// Chỉ mục toàn văn tìm kiếm nhanh phòng theo số phòng và mô tả
CREATE FULLTEXT INDEX phong_fulltext IF NOT EXISTS FOR (p:Phong) ON EACH [p.soPhong, p.moTa];

SHOW INDEXES;
SHOW CONSTRAINTS;

// --- [5.3] Nạp nút và cạnh quan hệ khớp ID với MongoDB ---
UNWIND [{id: 1, hoTen: "Nguyễn Văn A", sdt: "0900000001"}, {id: 2, hoTen: "Trần Văn B", sdt: "0900000002"}] AS row
MERGE (q:NguoiQuanLy {id: row.id}) SET q.hoTen = row.hoTen, q.sdt = row.sdt;

UNWIND [{id: 1, tenCoSo: "KTX Sinh Viên A", diaChi: "Quận 1", maQuanLy: 1}, {id: 2, tenCoSo: "Nhà trọ Trung Tâm B", diaChi: "Quận 3", maQuanLy: 1}, {id: 3, tenCoSo: "Chung cư mini C", diaChi: "Thủ Đức", maQuanLy: 2}, {id: 5, tenCoSo: "Nhà trọ Bến Thành D", diaChi: "111 Nguyễn Thái Bình, Quận 1", maQuanLy: 2}] AS row
MERGE (c:CoSo {id: row.id}) SET c.tenCoSo = row.tenCoSo, c.diaChi = row.diaChi
WITH c, row MATCH (q:NguoiQuanLy {id: row.maQuanLy}) MERGE (q)-[:QUAN_LY]->(c);

UNWIND [{id: 1, ten: "Wifi"}, {id: 2, ten: "Máy lạnh"}, {id: 3, ten: "Chỗ để xe"}, {id: 4, ten: "Camera"}, {id: 5, ten: "Giặt đồ"}, {id: 6, ten: "Bếp"}, {id: 7, ten: "Tủ lạnh"}, {id: 8, ten: "Ban công"}, {id: 9, ten: "Nội thất"}, {id: 10, ten: "Bảo vệ"}, {id: 11, ten: "Gym"}] AS row
MERGE (t:TienIch {id: row.id}) SET t.ten = row.ten;

UNWIND [{id: 1, hoTen: "Nguyễn Văn An"}, {id: 2, hoTen: "Trần Thị Bích"}, {id: 3, hoTen: "Lê Minh Tuấn"}, {id: 4, hoTen: "Phạm Thị Thu Hà"}, {id: 5, hoTen: "Hoàng Đức Mạnh"}, {id: 6, hoTen: "Đặng Ngọc Ánh"}, {id: 7, hoTen: "Vũ Quốc Bảo"}, {id: 8, hoTen: "Bùi Thanh Thảo"}, {id: 9, hoTen: "Ngô Minh Khang"}, {id: 10, hoTen: "Đỗ Hoàng Yến"}, {id: 11, hoTen: "Lý Gia Huy"}, {id: 12, hoTen: "Trương Mỹ Linh"}] AS row
MERGE (k:KhachThue {id: row.id, hoTen: row.hoTen});

UNWIND [{id: 1, giaThue: 2000000.0, dienTich: 20.0, soPhong: "A101", trangThai: "Trống", moTa: "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", maCoSo: 1, tienIchIds: [1, 2, 8, 9]}, {id: 2, giaThue: 2200000.0, dienTich: 22.0, soPhong: "A102", trangThai: "Đang thuê", moTa: "Phòng yên tĩnh đầy đủ nội thất, có bếp nấu ăn riêng, camera an ninh 24/7.", maCoSo: 1, tienIchIds: [1, 3, 4]}, {id: 3, giaThue: 2500000.0, dienTich: 25.0, soPhong: "A103", trangThai: "Trống", moTa: "Phòng rộng có cửa sổ thoáng, máy lạnh, máy giặt chung và bảo vệ trực 24/24.", maCoSo: 1, tienIchIds: [1, 2, 8]}, {id: 4, giaThue: 3000000.0, dienTich: 30.0, soPhong: "A104", trangThai: "Bảo trì", moTa: "Phòng mới sửa đẹp, có ban công đón nắng, wifi miễn phí và phòng tập gym.", maCoSo: 1, tienIchIds: [1, 3, 4]}, {id: 5, giaThue: 2800000.0, dienTich: 28.0, soPhong: "A105", trangThai: "Đang thuê", moTa: "Phòng thoáng mát có máy lạnh, wifi tốc độ cao, ban công rộng và nội thất cơ bản.", maCoSo: 1, tienIchIds: [1, 2, 4]}, {id: 6, giaThue: 1800000.0, dienTich: 18.0, soPhong: "A106", trangThai: "Trống", moTa: "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", maCoSo: 1, tienIchIds: [1, 3, 5, 8]}, {id: 7, giaThue: 3500000.0, dienTich: 35.0, soPhong: "A107", trangThai: "Trống", moTa: "Phòng yên tĩnh đầy đủ nội thất, có bếp nấu ăn riêng, camera an ninh 24/7.", maCoSo: 1, tienIchIds: [1, 2, 4, 6]}, {id: 8, giaThue: 4000000.0, dienTich: 40.0, soPhong: "A108", trangThai: "Đang thuê", moTa: "Phòng rộng có cửa sổ thoáng, máy lạnh, máy giặt chung và bảo vệ trực 24/24.", maCoSo: 1, tienIchIds: [1, 3, 4, 7]}, {id: 9, giaThue: 2200000.0, dienTich: 22.0, soPhong: "A109", trangThai: "Trống", moTa: "Phòng mới sửa đẹp, có ban công đón nắng, wifi miễn phí và phòng tập gym.", maCoSo: 1, tienIchIds: [1, 2, 8]}, {id: 10, giaThue: 4500000.0, dienTich: 45.0, soPhong: "A110", trangThai: "Trống", moTa: "Phòng thoáng mát có máy lạnh, wifi tốc độ cao, ban công rộng và nội thất cơ bản.", maCoSo: 1, tienIchIds: [1, 3, 4, 9]}, {id: 11, giaThue: 1800000.0, dienTich: 18.0, soPhong: "B101", trangThai: "Trống", moTa: "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", maCoSo: 2, tienIchIds: [1, 2, 6, 7]}, {id: 12, giaThue: 2000000.0, dienTich: 20.0, soPhong: "B102", trangThai: "Đang thuê", moTa: "Phòng yên tĩnh đầy đủ nội thất, có bếp nấu ăn riêng, camera an ninh 24/7.", maCoSo: 2, tienIchIds: [1, 3, 5, 8]}, {id: 13, giaThue: 2200000.0, dienTich: 22.0, soPhong: "B103", trangThai: "Trống", moTa: "Phòng rộng có cửa sổ thoáng, máy lạnh, máy giặt chung và bảo vệ trực 24/24.", maCoSo: 2, tienIchIds: [1, 2, 8, 9]}, {id: 14, giaThue: 2500000.0, dienTich: 25.0, soPhong: "B104", trangThai: "Trống", moTa: "Phòng mới sửa đẹp, có ban công đón nắng, wifi miễn phí và phòng tập gym.", maCoSo: 2, tienIchIds: [1, 2, 3, 10, 11]}, {id: 15, giaThue: 2700000.0, dienTich: 27.0, soPhong: "B105", trangThai: "Đang thuê", moTa: "Phòng thoáng mát có máy lạnh, wifi tốc độ cao, ban công rộng và nội thất cơ bản.", maCoSo: 2, tienIchIds: [1, 2, 3, 4]}, {id: 16, giaThue: 3000000.0, dienTich: 30.0, soPhong: "B106", trangThai: "Trống", moTa: "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", maCoSo: 2, tienIchIds: [1, 2, 6, 7]}, {id: 17, giaThue: 3200000.0, dienTich: 32.0, soPhong: "B107", trangThai: "Bảo trì", moTa: "Phòng yên tĩnh đầy đủ nội thất, có bếp nấu ăn riêng, camera an ninh 24/7.", maCoSo: 2, tienIchIds: [1, 3, 5, 8]}, {id: 18, giaThue: 3500000.0, dienTich: 35.0, soPhong: "B108", trangThai: "Trống", moTa: "Phòng rộng có cửa sổ thoáng, máy lạnh, máy giặt chung và bảo vệ trực 24/24.", maCoSo: 2, tienIchIds: [1, 2, 8, 9]}, {id: 19, giaThue: 2100000.0, dienTich: 20.0, soPhong: "C101", trangThai: "Trống", moTa: "Phòng mới sửa đẹp, có ban công đón nắng, wifi miễn phí và phòng tập gym.", maCoSo: 3, tienIchIds: [1, 2, 3, 10, 11]}, {id: 20, giaThue: 2300000.0, dienTich: 22.0, soPhong: "C102", trangThai: "Đang thuê", moTa: "Phòng thoáng mát có máy lạnh, wifi tốc độ cao, ban công rộng và nội thất cơ bản.", maCoSo: 3, tienIchIds: [1, 2, 3, 4]}, {id: 21, giaThue: 2600000.0, dienTich: 25.0, soPhong: "C103", trangThai: "Trống", moTa: "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", maCoSo: 3, tienIchIds: [1, 2, 6, 7]}, {id: 22, giaThue: 2900000.0, dienTich: 28.0, soPhong: "C104", trangThai: "Đang thuê", moTa: "Phòng yên tĩnh đầy đủ nội thất, có bếp nấu ăn riêng, camera an ninh 24/7.", maCoSo: 3, tienIchIds: [1, 3, 5, 8]}, {id: 23, giaThue: 3100000.0, dienTich: 30.0, soPhong: "C105", trangThai: "Trống", moTa: "Phòng rộng có cửa sổ thoáng, máy lạnh, máy giặt chung và bảo vệ trực 24/24.", maCoSo: 3, tienIchIds: [1, 2, 8, 9]}, {id: 24, giaThue: 3600000.0, dienTich: 35.0, soPhong: "C106", trangThai: "Đang thuê", moTa: "Phòng mới sửa đẹp, có ban công đón nắng, wifi miễn phí và phòng tập gym.", maCoSo: 3, tienIchIds: [1, 2, 3, 10, 11]}, {id: 25, giaThue: 3800000.0, dienTich: 38.0, soPhong: "C107", trangThai: "Bảo trì", moTa: "Phòng thoáng mát có máy lạnh, wifi tốc độ cao, ban công rộng và nội thất cơ bản.", maCoSo: 3, tienIchIds: [1, 2, 3, 4]}, {id: 26, giaThue: 4000000.0, dienTich: 40.0, soPhong: "C108", trangThai: "Trống", moTa: "Phòng sạch sẽ, trang bị máy lạnh inverter, tủ lạnh, chỗ để xe an toàn gần trung tâm.", maCoSo: 3, tienIchIds: [1, 2, 6, 7]}] AS row
MERGE (p:Phong {id: row.id, giaThue: row.giaThue, dienTich: row.dienTich})
SET p.soPhong = row.soPhong, p.trangThai = row.trangThai, p.moTa = row.moTa
WITH p, row
MATCH (c:CoSo {id: row.maCoSo}) MERGE (p)-[:THUOC]->(c)
WITH p, row
UNWIND row.tienIchIds AS tid
MATCH (t:TienIch {id: tid}) MERGE (p)-[:CO_TIEN_ICH]->(t);

UNWIND [{maKhach: 1, maPhong: 1, lanCuoi: "2026-10-05", soLan: 1}, {maKhach: 1, maPhong: 2, lanCuoi: "2026-10-02", soLan: 2}, {maKhach: 1, maPhong: 3, lanCuoi: "2026-10-08", soLan: 1}, {maKhach: 1, maPhong: 7, lanCuoi: "2026-10-12", soLan: 1}, {maKhach: 2, maPhong: 1, lanCuoi: "2026-10-06", soLan: 1}, {maKhach: 2, maPhong: 3, lanCuoi: "2026-10-09", soLan: 1}, {maKhach: 2, maPhong: 6, lanCuoi: "2026-10-15", soLan: 1}, {maKhach: 2, maPhong: 9, lanCuoi: "2026-10-16", soLan: 1}, {maKhach: 2, maPhong: 11, lanCuoi: "2026-10-14", soLan: 1}, {maKhach: 2, maPhong: 13, lanCuoi: "2026-10-18", soLan: 1}, {maKhach: 3, maPhong: 1, lanCuoi: "2026-10-07", soLan: 1}, {maKhach: 3, maPhong: 6, lanCuoi: "2026-10-17", soLan: 2}, {maKhach: 3, maPhong: 11, lanCuoi: "2026-10-18", soLan: 1}, {maKhach: 3, maPhong: 19, lanCuoi: "2026-10-11", soLan: 1}, {maKhach: 3, maPhong: 21, lanCuoi: "2026-10-15", soLan: 1}, {maKhach: 4, maPhong: 1, lanCuoi: "2026-10-11", soLan: 2}, {maKhach: 4, maPhong: 3, lanCuoi: "2026-10-10", soLan: 1}, {maKhach: 4, maPhong: 9, lanCuoi: "2026-10-16", soLan: 1}, {maKhach: 4, maPhong: 14, lanCuoi: "2026-10-20", soLan: 1}, {maKhach: 5, maPhong: 3, lanCuoi: "2026-10-21", soLan: 1}, {maKhach: 5, maPhong: 7, lanCuoi: "2026-10-19", soLan: 1}, {maKhach: 5, maPhong: 10, lanCuoi: "2026-10-22", soLan: 1}, {maKhach: 6, maPhong: 11, lanCuoi: "2026-10-22", soLan: 1}, {maKhach: 6, maPhong: 13, lanCuoi: "2026-10-23", soLan: 1}, {maKhach: 10, maPhong: 1, lanCuoi: "2026-11-20", soLan: 1}, {maKhach: 10, maPhong: 13, lanCuoi: "2026-11-21", soLan: 1}, {maKhach: 11, maPhong: 16, lanCuoi: "2026-11-22", soLan: 1}, {maKhach: 12, maPhong: 23, lanCuoi: "2026-11-24", soLan: 1}] AS row
MATCH (k:KhachThue {id: row.maKhach}), (p:Phong {id: row.maPhong})
MERGE (k)-[r:XEM]->(p) SET r.soLan = row.soLan, r.lanCuoi = row.lanCuoi;

UNWIND [{maKhach: 1, maPhong: 2, tuNgay: "2023-01-01", trangThai: "Đang hiệu lực"}, {maKhach: 2, maPhong: 12, tuNgay: "2023-05-15", trangThai: "Đang hiệu lực"}, {maKhach: 3, maPhong: 24, tuNgay: "2024-02-10", trangThai: "Đang hiệu lực"}, {maKhach: 4, maPhong: 5, tuNgay: "2025-06-01", trangThai: "Đang hiệu lực"}, {maKhach: 5, maPhong: 8, tuNgay: "2025-08-15", trangThai: "Đang hiệu lực"}, {maKhach: 6, maPhong: 15, tuNgay: "2025-10-01", trangThai: "Đang hiệu lực"}, {maKhach: 7, maPhong: 20, tuNgay: "2025-11-10", trangThai: "Đang hiệu lực"}, {maKhach: 8, maPhong: 22, tuNgay: "2026-01-05", trangThai: "Chờ kết thúc sớm"}, {maKhach: 9, maPhong: 6, tuNgay: "2024-05-01", trangThai: "Đã kết thúc"}] AS row
MATCH (k:KhachThue {id: row.maKhach}), (p:Phong {id: row.maPhong})
MERGE (k)-[r:THUE]->(p) SET r.tuNgay = row.tuNgay, r.trangThai = row.trangThai;

// Thống kê tổng số nút và quan hệ sau khi nạp
MATCH (n) RETURN labels(n)[0] AS Nhan, count(n) AS SoLuong ORDER BY SoLuong DESC;
MATCH ()-[r]->() RETURN type(r) AS QuanHe, count(r) AS SoLuong ORDER BY SoLuong DESC;
