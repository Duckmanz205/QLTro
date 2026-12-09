# Bộ Script 4 Hệ CSDL NoSQL — Dự án TroSmart

Thư mục `scripts/` chứa đầy đủ kịch bản tạo cấu trúc CSDL, nạp dữ liệu mẫu đồng nhất, truy vấn cơ bản, truy vấn nâng cao và sao lưu/khôi phục cho **4 hệ CSDL NoSQL** của đồ án (`MongoDB`, `Elasticsearch`, `Neo4j`, `Redis`), bám sát **Chương 5 (Mục 5.2 – 5.6)** trong đề cương hướng dẫn.

## 1. Cấu trúc thư mục

```text
scripts/
├── README.md
├── run_all.ps1
├── mongodb/
│   ├── 01_create_insert.js         # 5.2 Tạo 16 collection + $jsonSchema + Index & 5.3 Nạp dữ liệu
│   ├── 02_queries.js               # 5.4 Truy vấn cơ bản (MG-B01..B08) & 5.5 Nâng cao (MG-A01..A11)
│   └── 03_backup_restore.ps1       # 5.6 mongoexport / mongoimport & mongodump / mongorestore
├── elasticsearch/
│   ├── _es_helper.ps1              # Hàm gọi REST API Elasticsearch chuẩn UTF-8
│   ├── 01_create_insert.ps1        # 5.2 Tạo 3 index + analyzer vi_folding & 5.3 Nạp NDJSON (_bulk)
│   ├── 02_queries.ps1              # 5.4 Truy vấn cơ bản (ES-B01..B06) & 5.5 Nâng cao (ES-A01..A07)
│   ├── 03_backup_restore.ps1       # 5.6 Export NDJSON, _reindex & Snapshot / Restore
│   └── data/                       # Dữ liệu NDJSON đồng bộ ID với MongoDB/Neo4j
├── neo4j/
│   ├── 01_create_insert.cypher     # 5.2 Tạo Index/Constraint & 5.3 Nạp Node/Relationship
│   ├── 02_queries.cypher           # 5.4 Truy vấn cơ bản (NJ-B01..B06) & 5.5 Nâng cao (NJ-A01..A08)
│   └── 03_backup_restore.ps1       # 5.6 Export CSV / LOAD CSV & neo4j-admin dump / load
└── redis/
    ├── 01_create_insert.redis      # 5.2 Quy ước Key/TTL & 5.3 Nạp dữ liệu mẫu
    ├── 02_queries.redis            # 5.4 Truy vấn cơ bản (RD-B01..B06) & 5.5 Nâng cao (RD-A01..A07)
    └── 03_backup_restore.ps1       # 5.6 Export JSON & Backup / Restore RDB + minh họa AOF
```

## 2. Yêu cầu môi trường & Cách chạy nhanh

1. Khởi động 4 container NoSQL từ thư mục gốc:
   ```powershell
   docker compose up -d
   ```
2. Chạy toàn bộ quá trình tạo DB, nạp dữ liệu và chạy truy vấn cơ bản + nâng cao cho cả 4 hệ:
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\run_all.ps1 -Db all -Step all
   ```
3. Chạy đầy đủ bao gồm cả bài kiểm tra Backup & Restore (Mục 5.6):
   ```powershell
   powershell -ExecutionPolicy Bypass -File .\scripts\run_all.ps1 -Db all -Step full
   ```
4. Chạy riêng lẻ từng hệ / từng bước:
   ```powershell
   .\scripts\run_all.ps1 -Db mongodb -Step queries
   .\scripts\run_all.ps1 -Db elasticsearch -Step create_insert
   .\scripts\run_all.ps1 -Db neo4j -Step backup
   ```

> **Lưu ý khi chạy API trên máy Windows có cài sẵn MongoDB Server local:**
> Nếu máy tính đang chạy sẵn Windows Service `MongoDB` trên `127.0.0.1:27017`, các kết nối `localhost:27017` từ host sẽ đi vào service local thay vì container Docker (đang bind trên `[::1]:27017`). Khi chạy `PhongTroAPI` từ host, có thể trỏ tạm qua biến môi trường:
> ```powershell
> $env:ConnectionStrings__MongoDb = "mongodb://admin:adminpassword@[::1]:27017/?authSource=admin"
> ```
> Các script trong `scripts/mongodb/` thực thi trực tiếp bên trong container `mongodb` nên không bị ảnh hưởng.

## 3. Hướng dẫn chạy từng phần trên GUI Tool (để chụp ảnh báo cáo)

- **MongoDB Compass / MongoSH:** Kết nối `mongodb://admin:adminpassword@localhost:27017/?authSource=admin`, chọn DB `TroSmartDB`, mở tab `>_ MONGOSH` hoặc dán từng đoạn lệnh trong `02_queries.js`.
- **Elasticvue / Kibana Dev Tools:** Kết nối `http://localhost:9200`, mở tab **REST / Dev Tools**, copy từng JSON body từ `02_queries.ps1` để chạy và chụp kết quả.
- **Neo4j Browser (`http://localhost:7474`):** Đăng nhập `neo4j / adminpassword`, copy từng truy vấn kết thúc bằng `;` trong `02_queries.cypher` để hiển thị đồ thị trực quan.
- **Redis Insight:** Kết nối `localhost:6379`, mở tab **Workbench**, dán từng nhóm lệnh trong `02_queries.redis` (riêng `RD-A05` có thể mở tab thứ 2 chạy `SUBSCRIBE thongbao:1` trước khi chạy `PUBLISH`).

---

## 4. Bảng ánh xạ mã truy vấn phục vụ báo cáo (Chương 5)

### 4.1. MongoDB (19 truy vấn + backup)
| Mã | Mục | Kỹ thuật chính | Nghiệp vụ đáp ứng |
|---|---|---|---|
| `MG-B01` | 5.4 | `insertOne` | Thêm mới phòng trọ vào cơ sở |
| `MG-B02` | 5.4 | `find` + `sort` | Tìm phòng trống cơ sở 1 giá < 3 triệu, sắp xếp giá tăng dần |
| `MG-B03` | 5.4 | `projection` + `skip/limit` | Danh sách phòng rút gọn có phân trang |
| `MG-B04` | 5.4 | `updateOne` + `$set` | Điều chỉnh giá thuê và mô tả phòng |
| `MG-B05` | 5.4 | `updateMany` | Đánh dấu hàng loạt hóa đơn quá hạn thanh toán |
| `MG-B06` | 5.4 | `deleteOne` | Xóa phòng trọ tạm |
| `MG-B07` | 5.4 | `countDocuments` | Đếm số lượng phòng theo từng trạng thái |
| `MG-B08` | 5.4 | `$regex` + `$or` | Tra cứu khách thuê theo đầu số điện thoại hoặc tên |
| `MG-A01` | 5.5 | Aggregation (`$lookup` x2, `$group`, `$cond`) | Thống kê doanh thu đã thu và công nợ theo từng cơ sở và từng tháng |
| `MG-A02` | 5.5 | `$facet` + `$bucket` | Báo cáo đa chiều: trạng thái phòng, phân khúc giá, giá min/max/avg |
| `MG-A03` | 5.5 | `$lookup` x2 + `$unwind` + `$project` | Danh sách hợp đồng đang hiệu lực kèm thông tin khách thuê và phòng |
| `MG-A04` | 5.5 | `$unwind` + `$group` | Thống kê mức độ phổ biến của các tiện ích |
| `MG-A05` | 5.5 | `$lookup` + `$subtract` + `$multiply` | Tính sản lượng và tiền điện, nước tiêu thụ từ chỉ số và đơn giá cơ sở |
| `MG-A06` | 5.5 | `$text` + `textScore` | Tìm kiếm toàn văn mô tả phòng kèm điểm độ phù hợp |
| `MG-A07` | 5.5 | `findOneAndUpdate` + `$inc` | Cấp phát mã định danh tự tăng nguyên tử qua bảng `Counters` |
| `MG-A08` | 5.5 | `$push` + `arrayFilters` | Ghi nhận lịch sử thanh toán lồng nhau và đổi ảnh đại diện cơ sở |
| `MG-A09` | 5.5 | `$match` + `$group` + `$lookup` | Tổng hợp công nợ hóa đơn theo từng khách thuê |
| `MG-A10` | 5.5 | `explain("executionStats")` + `hint` | Đối chiếu hiệu năng dùng Index (`IXSCAN`) so với `COLLSCAN` |
| `MG-A11` | 5.5 | `$jsonSchema` validation | Ngăn chặn chèn tài liệu thiếu trường bắt buộc / sai kiểu |
| `MG-BK01..04` | 5.6 | `mongoexport`, `mongoimport`, `mongodump`, `mongorestore` | Export JSON/CSV và kịch bản xóa `HoaDon` → khôi phục → đếm lại |

### 4.2. Elasticsearch (13 truy vấn + backup)
| Mã | Mục | Kỹ thuật chính | Nghiệp vụ đáp ứng |
|---|---|---|---|
| `ES-B01` | 5.4 | `PUT _doc` | Đồng bộ phòng mới vào chỉ mục tìm kiếm |
| `ES-B02` | 5.4 | `match` + analyzer `vi_folding` | Tìm kiếm toàn văn không dấu tiếng Việt (`may lanh`) |
| `ES-B03` | 5.4 | `bool.filter` + `range` + `sort` + `from/size` | Lọc phòng trống theo khoảng giá, sắp xếp tăng dần và phân trang |
| `ES-B04` | 5.4 | `_update` | Cập nhật giá thuê của phòng trên chỉ mục |
| `ES-B05` | 5.4 | `DELETE _doc` | Gỡ bỏ phòng khỏi chỉ mục tìm kiếm |
| `ES-B06` | 5.4 | `_count` | Đếm số phòng trống theo cơ sở |
| `ES-A01` | 5.5 | `multi_match` + `fuzziness` + `highlight` | Tìm kiếm chịu lỗi gõ sai chính tả kèm tô sáng từ khóa |
| `ES-A02` | 5.5 | `terms` + `stats` | Thống kê số phòng và giá min/avg/max theo từng cơ sở |
| `ES-A03` | 5.5 | `range` aggregation | Thống kê phân bổ phòng theo phân khúc giá |
| `ES-A04` | 5.5 | `date_histogram` + `sum` | Tổng hợp doanh thu đã thu và công nợ theo từng tháng |
| `ES-A05` | 5.5 | `geo_distance` + `_geo_distance` sort | Tìm cơ sở trọ trong bán kính 5 km quanh Quận 1 *(mở rộng minh họa)* |
| `ES-A06` | 5.5 | `function_score` | Xếp hạng đề xuất phòng ưu tiên diện tích rộng và giá hợp lý |
| `ES-A07` | 5.5 | Multi-filter `terms` + `top_hits` | Lọc phòng có đủ nhiều tiện ích và lấy top phòng rẻ nhất mỗi cơ sở |
| `ES-BK01..03` | 5.6 | `_bulk` NDJSON, `_reindex`, `_snapshot` / `_restore` | Export/Import NDJSON, sao chép index và khôi phục `hoa_don_analytics` |

### 4.3. Neo4j (14 truy vấn + backup)
| Mã | Mục | Kỹ thuật chính | Nghiệp vụ đáp ứng |
|---|---|---|---|
| `NJ-B01` | 5.4 | `MERGE` Node | Thêm nút khách thuê vào đồ thị |
| `NJ-B02` | 5.4 | `MATCH` + `ORDER BY` + `SKIP/LIMIT` | Liệt kê phòng thuộc cơ sở 1 theo giá tăng dần có phân trang |
| `NJ-B03` | 5.4 | `SET` | Cập nhật thuộc tính họ tên khách thuê |
| `NJ-B04` | 5.4 | `MERGE`/`DELETE` Relationship | Ghi nhận và dọn hành vi xem phòng `[:XEM]` |
| `NJ-B05` | 5.4 | `DETACH DELETE` | Xóa nút khách thuê tạm cùng các cạnh liên quan |
| `NJ-B06` | 5.4 | `labels()` + `count()` | Thống kê số lượng nút theo từng loại thực thể |
| `NJ-A01` | 5.5 | Lọc cộng tác 2 bước (`[:XEM]`) | Gợi ý phòng dựa trên khách thuê khác có cùng lịch sử xem |
| `NJ-A02` | 5.5 | `OPTIONAL MATCH` + `count` | Gợi ý top phòng phổ biến cho khách thuê mới chưa có lượt xem |
| `NJ-A03` | 5.5 | Jaccard Similarity (`[:CO_TIEN_ICH]`) | Tìm phòng có tiện nghi tương đồng với phòng đang xem *(mở rộng)* |
| `NJ-A04` | 5.5 | `shortestPath` | Tìm chuỗi liên kết ngắn nhất giữa 2 khách thuê qua các phòng cùng xem |
| `NJ-A05` | 5.5 | Duyệt 3 bước quan hệ | Truy vết Quản lý → Cơ sở → Phòng → Khách đang thuê *(mở rộng)* |
| `NJ-A06` | 5.5 | Degree Centrality (`[:XEM]` + `[:THUE]`) | Xếp hạng mức độ thu hút của phòng |
| `NJ-A07` | 5.5 | `PROFILE` | Phân tích kế hoạch thực thi truy vấn có sử dụng chỉ mục |
| `NJ-A08` | 5.5 | `db.index.fulltext.queryNodes` | Tìm kiếm toàn văn trên thuộc tính nút `:Phong` |
| `NJ-BK01..02` | 5.6 | `LOAD CSV`, `neo4j-admin database dump / load` | Export/Import CSV và kịch bản xóa đồ thị → load dump → đếm lại |

### 4.4. Redis (13 truy vấn + backup)
| Mã | Mục | Kỹ thuật chính | Nghiệp vụ đáp ứng |
|---|---|---|---|
| `RD-B01` | 5.4 | `SET EX` / `GET` | Lưu và truy xuất phiên đăng nhập theo token |
| `RD-B02` | 5.4 | `HSET` / `HGETALL` / `HINCRBY` | Cache chi tiết phòng dạng Hash và đếm lượt xem *(mở rộng)* |
| `RD-B03` | 5.4 | `LLEN` / `LRANGE` | Đọc danh sách thông báo của khách thuê theo phân trang |
| `RD-B04` | 5.4 | `EXPIRE` / `TTL` / `PERSIST` | Quản lý thời gian sống của mã xác thực tạm thời |
| `RD-B05` | 5.4 | `EXISTS` / `DEL` | Kiểm tra và hủy phiên khi đăng xuất |
| `RD-B06` | 5.4 | `SCAN MATCH` | Quét danh sách phiên hoạt động an toàn không khóa server |
| `RD-A01` | 5.5 | `ZINCRBY` / `ZREVRANGE` / `ZREVRANK` | Bảng xếp hạng Top 5 phòng xem nhiều nhất *(mở rộng)* |
| `RD-A02` | 5.5 | `MULTI` / `EXEC` | Đẩy thông báo và tăng bộ đếm chưa đọc trong một giao dịch |
| `RD-A03` | 5.5 | `WATCH` / `MULTI` / `EXEC` | Cập nhật bộ đếm an toàn với khóa lạc quan *(mở rộng)* |
| `RD-A04` | 5.5 | `EVAL` (Lua script) | Giới hạn tần suất yêu cầu theo IP nguyên tử *(mở rộng)* |
| `RD-A05` | 5.5 | `PUBLISH` / `SUBSCRIBE` | Phát thông báo thời gian thực tới kênh khách thuê *(mở rộng)* |
| `RD-A06` | 5.5 | `SINTER` / `SUNION` / `SDIFF` | Tìm khách thuê đang online đồng thời đang thuê phòng *(mở rộng)* |
| `RD-A07` | 5.5 | `SET NX EX` | Khóa phân tán chống chạy trùng tiến trình lập hóa đơn *(mở rộng)* |
| `RD-BK01..03` | 5.6 | Export JSON, `BGSAVE` (`dump.rdb`), `BGREWRITEAOF` | Export key, `FLUSHALL` → khôi phục RDB → đếm `DBSIZE`, minh họa AOF |
