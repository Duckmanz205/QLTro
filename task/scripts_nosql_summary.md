# Tổng kết: Bộ Script 4 Hệ CSDL NoSQL — TroSmart

## 1. Các tệp đã tạo và cập nhật
- **Hạ tầng & cấu hình**:
  - `.gitignore`: bổ sung `scripts/_backup/`.
  - `docker-compose.yml`: bổ sung `path.repo=/usr/share/elasticsearch/backup` và volume `es_backup` cho dịch vụ `elasticsearch`.
  - `Architecture_system.md`: bổ sung mục `Database Scripts (scripts/)` và thông số snapshot ES.
- **Bộ script tại `scripts/` (tổ chức theo Option C — 3 file chính/hệ)**:
  - `scripts/run_all.ps1`: runner tổng hợp (`-Db mongodb|elasticsearch|neo4j|redis|all`, `-Step create_insert|queries|backup|all|full`).
  - `scripts/README.md`: hướng dẫn chạy, lưu ý cổng `27017` trên Windows, và bảng ánh xạ đầy đủ mã truy vấn (`MG-*`, `ES-*`, `NJ-*`, `RD-*`) sang Mục 5.2–5.6.
  - `scripts/mongodb/`: `01_create_insert.js`, `02_queries.js` (8 cơ bản + 11 nâng cao), `03_backup_restore.ps1`.
  - `scripts/elasticsearch/`: `_es_helper.ps1`, `01_create_insert.ps1`, `02_queries.ps1` (6 cơ bản + 7 nâng cao), `03_backup_restore.ps1`, `data/*.ndjson`.
  - `scripts/neo4j/`: `01_create_insert.cypher`, `02_queries.cypher` (6 cơ bản + 8 nâng cao), `03_backup_restore.ps1`.
  - `scripts/redis/`: `01_create_insert.redis`, `02_queries.redis` (6 cơ bản + 7 nâng cao), `03_backup_restore.ps1`.

## 2. Kết quả kiểm chứng
- **Chạy toàn bộ `run_all.ps1 -Db all -Step full`**: Exit code `0`, toàn bộ 4 hệ vượt qua các bước tạo cấu trúc, nạp dữ liệu đồng nhất (26 phòng, 12 khách, 9 hợp đồng, 53 chỉ số, 46 hóa đơn, 18 lịch hẹn, 8 sự cố, 12 thông báo, 10 tin nhắn, 8 ở ghép, 16 counters), truy vấn cơ bản/nâng cao và kiểm chứng Backup/Restore:
  - MongoDB: `MG-A10` xác nhận `IXSCAN` (4 docs examined) vs `COLLSCAN` (26 docs examined); `MG-A11` chặn bản ghi sai `$jsonSchema`; `03_backup_restore.ps1` khôi phục `46/46` bản ghi `HoaDon`.
  - Elasticsearch: `phong_search` (26 docs), `hoa_don_analytics` (46 docs), `co_so_geo` (4 docs); `03_backup_restore.ps1` snapshot và restore `46/46` bản ghi `hoa_don_analytics`.
  - Neo4j: 55 nút, 169 quan hệ; `NJ-A01` trả 5 gợi ý cho khách 1; `NJ-A04` tìm thấy `shortestPath` 4 bước; `03_backup_restore.ps1` dump/load khôi phục đủ `55` nút và `169` quan hệ.
  - Redis: 26 keys ban đầu; Lua rate-limit trả `1, 2, 3, 0`; `03_backup_restore.ps1` `BGSAVE` + `FLUSHALL` + restore `dump.rdb` khôi phục `26/26` keys.
- **Kiểm tra idempotent**: Chạy lại `.\scripts\run_all.ps1 -Db all -Step all` lần 2 thành công (exit code `0`) với số lượng bản ghi giữ nguyên.
- **Kiểm tra tương thích `PhongTroAPI`**: Chạy `dotnet run --no-build` (trỏ MongoDB tới `[::1]:27017` để tránh Windows Service MongoDB trên `127.0.0.1:27017`): `DataSeeder` chạy xong không lỗi, `POST /api/Auth/login` (`admin`/`123456`) tạo key `session:<token>` trên Redis, `GET /api/Phong` (18 phòng trống), `GET /api/Search/phong?keyword=may%20lanh` (10 kết quả), `GET /api/Search/recommendations/1` (`10,9,13,11,14`) đều hoạt động bình thường.
- **Dọn dẹp**: Đã xóa `task/gen_seed.py` và các file log tạm `task/api_*.log`, chạy lại seed sạch cho Redis.
