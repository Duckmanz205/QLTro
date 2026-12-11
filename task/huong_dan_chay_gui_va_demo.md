# Hướng Dẫn Chạy 4 GUI Tool, App Flutter (Samsung) & Kịch Bản Quay Video Demo — TroSmart

> **Hạ tầng đang dùng:** VPS Tailscale `100.90.128.5` (`instance-19473408`) đang chạy sẵn 4 Docker container NoSQL (`mongodb`, `redis`, `neo4j`, `elasticsearch`) + Backend ASP.NET Core 8 (`trosmart-api.service`, cổng `5137`).
> **Ưu điểm:** Không cần mở Docker Desktop trên laptop (nhẹ RAM khi quay video) và **tránh hoàn toàn lỗi xung đột cổng `127.0.0.1:27017`** của Windows Service MongoDB local.

---

## 1. Danh Sách 4 GUI Tool Đã Sẵn Sàng Trên Máy

| # | Hệ CSDL | Công cụ GUI | Phiên bản | Đường dẫn mở nhanh trên máy |
|---|---|---|---|---|
| 1 | **MongoDB** | **MongoDB Compass** | `1.50.0` | `C:\Users\MsVy\AppData\Local\MongoDBCompass\MongoDBCompass.exe` |
| 2 | **Redis** | **Redis Insight** | `3.0.2` | `C:\Users\MsVy\AppData\Local\Programs\Redis Insight\Redis Insight.exe` |
| 3 | **Neo4j** | **Neo4j Browser** *(hoặc Neo4j Desktop 2)* | `Neo4j 5.12` / `Desktop 2.3.1` | Trình duyệt web: `http://100.90.128.5:7474` *(hoặc `C:\Users\MsVy\AppData\Local\Programs\Neo4j Desktop 2\Neo4j Desktop 2.exe`)* |
| 4 | **Elasticsearch** | **Elasticvue Desktop** *(vừa tải)* | `2.0.1` | Shortcut **`Elasticvue`** trên Desktop (`C:\Users\MsVy\AppData\Local\Programs\Elasticvue\elasticvue.exe`) |

---

## 2. Bước 1 — Kiểm Tra VPS (`100.90.128.5`) & Tailscale Trước Khi Chạy

VPS `instance-19473408` đã cấu hình `restart: unless-stopped` cho 4 container Docker và `systemd` (`trosmart-api.service`) cho Backend nên mỗi khi bạn bật VPS trên trang quản trị cloud, toàn bộ dịch vụ sẽ tự khởi động sau ~30–60 giây.

Mở PowerShell trên laptop và chạy lệnh kiểm tra nhanh 6 cổng:

```powershell
tailscale status
@(5137, 27017, 6379, 7474, 7687, 9200) | ForEach-Object {
    $ok = Test-NetConnection -ComputerName 100.90.128.5 -Port $_ -InformationLevel Quiet
    Write-Output "100.90.128.5:$_ => $ok"
}
```

- **Kết quả đạt:** Cả 6 cổng đều trả `True`.
- Mở nhanh Swagger API trên trình duyệt để kiểm tra: `http://100.90.128.5:5137/swagger/index.html`

> **Lưu ý về dữ liệu hiện tại trên VPS:**
> - `DataSeeder` của `PhongTroAPI` đã tự động seed dữ liệu vào **MongoDB (`TroSmartDB`)**, **Neo4j** và index **`phong_search` (`26` phòng)** trên **Elasticsearch** — đủ dùng ngay cho toàn bộ luồng demo App Flutter.
> - Nếu bạn muốn quay/chụp thêm các truy vấn nâng cao của **Chương 5** cần đủ 3 index Elasticsearch (`phong_search` với analyzer `vi_folding`, `hoa_don_analytics`, `co_so_geo`) và bộ dữ liệu chuẩn 55 nút Neo4j / 26 key Redis từ thư mục `scripts/`, bạn có thể chạy bộ `scripts/` lên VPS (hoặc chạy trực tiếp từng câu lệnh trong `scripts/{mongodb,elasticsearch,neo4j,redis}/02_queries.*` ngay trên 4 GUI Tool).

---

## 3. Bước 2 — Kết Nối 4 GUI Tool Tới VPS `100.90.128.5`

Hãy mở sẵn cả 4 công cụ trên laptop trước khi bấm quay video để chuyển cửa sổ mượt mà:

### 3.1. MongoDB Compass (Document DB)
1. Mở **MongoDB Compass** → bấm **+ Add new connection**.
2. Dán chuỗi kết nối vào ô **URI**:
   ```text
   mongodb://admin:adminpassword@100.90.128.5:27017/?authSource=admin
   ```
3. Đặt tên gợi nhớ `TroSmart VPS` → bấm **Save & Connect**.
4. Ở cột bên trái, mở Database **`TroSmartDB`** → kiểm tra các collection (`TaiKhoan`, `Phong`, `CoSo`, `KhachThue`, `HopDongThue`, `HoaDon`, `ChiSoDienNuoc`, `LichHen`, `SuCo`, `Counters`...).
5. Để chạy lệnh tổng hợp / `explain()`, bấm nút **`>_ Open MongoDB Shell`** (góc dưới) và chạy `use TroSmartDB`.

### 3.2. Redis Insight (Key-Value / Session & Cache)
1. Mở **Redis Insight** → bấm **+ Add Redis Database** → chọn **Connection Settings** (Add manually).
2. Điền thông số:
   - **Host:** `100.90.128.5`
   - **Port:** `6379`
   - **Database Alias:** `TroSmart VPS Redis`
   - **Username / Password:** *(để trống)*
3. Bấm **Add Redis Database** → bấm vào `TroSmart VPS Redis` để mở màn hình **Browser**.
4. Khi đăng nhập trên App, bấm nút **Refresh** ở tab **Browser** để thấy key `session:<jwt_token>` cùng **TTL** đếm lùi (`~604800` giây = 7 ngày).
5. Để chạy các lệnh Redis nâng cao (Sorted Set, `MULTI/EXEC`, Lua script), chuyển sang tab **Workbench** ở thanh bên trái.

### 3.3. Neo4j Browser (Graph DB & Recommendation)
1. Mở trình duyệt Chrome/Edge và truy cập:
   ```text
   http://100.90.128.5:7474
   ```
   *(Hoặc mở **Neo4j Desktop 2** → thêm Remote connection tới `bolt://100.90.128.5:7687`)*
2. Điền thông tin đăng nhập:
   - **Connect URL:** `bolt://100.90.128.5:7687`
   - **Authentication type:** `Username / Password`
   - **Username:** `neo4j`
   - **Password:** `adminpassword`
3. Bấm **Connect** → chạy thử lệnh đầu tiên trên thanh `neo4j$`:
   ```cypher
   MATCH (n) RETURN n LIMIT 50;
   ```

### 3.4. Elasticvue Desktop (Elasticsearch Full-Text Search & Analytics)
1. Mở shortcut **`Elasticvue`** trên Desktop *(hoặc chạy `C:\Users\MsVy\AppData\Local\Programs\Elasticvue\elasticvue.exe`)*.
2. Bấm **Add cluster** → chọn **Connect to cluster**:
   - **Cluster name:** `TroSmart VPS`
   - **URI:** `http://100.90.128.5:9200`
   - **Authentication:** `None`
3. Bấm **Test connection** → hiện màu xanh/vàng → bấm **Connect**.
4. Vào mục **Indices** để xem `phong_search` (`26` docs), bấm vào tên index → chọn **Documents** để xem dữ liệu phòng.
5. Vào mục **REST** trên thanh menu để gửi trực tiếp truy vấn JSON (`POST phong_search/_search`).

---

## 4. Bước 3 — Chạy App Flutter (`trosmart`) Trên Điện Thoại Samsung Qua USB

### 4.1. Chuẩn bị trên điện thoại Samsung (làm 1 lần)
1. *Cài đặt → Thông tin điện thoại → Thông tin phần mềm* → chạm 7 lần vào **Số hiệu bản tạo**.
2. *Cài đặt → Cài đặt cho người phát triển* → bật **Gỡ lỗi USB (USB Debugging)**.
3. **Quan trọng (One UI 6+):** *Cài đặt → Bảo mật và riêng tư → Trình chặn tự động (Auto Blocker)* → **TẮT** để không bị chặn cài APK qua USB.
4. Cắm cáp dữ liệu USB vào laptop → chọn **Truyền tệp (MTP)** → bấm **Cho phép gỡ lỗi USB** trên điện thoại.
5. Kiểm tra laptop đã nhận máy Samsung:
   ```powershell
   adb devices -l
   ```
   *(Phải thấy 1 dòng có trạng thái `device`, không phải `unauthorized`)*

### 4.2. Chọn 1 trong 2 cách để Samsung kết nối được tới Backend VPS (`100.90.128.5:5137`)

#### Cách 1 (Khuyên dùng — Nhanh & ổn định nhất)
1. Cài app **Tailscale** từ Google Play trên điện thoại Samsung, đăng nhập đúng tài khoản **`lengocphuongthuy110205@`** và bật nút VPN Tailscale.
2. Mở PowerShell trên laptop và chạy:
   ```powershell
   cd T:\OneDrive\Backup\My_Document\N4_HK1_NoSQL\QLTro\trosmart
   flutter run --dart-define=API_HOST=100.90.128.5
   ```

#### Cách 2 (Không cần cài Tailscale lên điện thoại Samsung)
Dùng cầu nối SSH Tailscale từ laptop sang VPS kết hợp `adb reverse`:
1. Mở **PowerShell #1** (giữ nguyên cửa sổ này chạy nền trong lúc demo):
   ```powershell
   ssh -N -L 5137:127.0.0.1:5137 root@100.90.128.5
   ```
2. Mở **PowerShell #2** để forward cổng USB và chạy Flutter:
   ```powershell
   adb reverse tcp:5137 tcp:5137
   cd T:\OneDrive\Backup\My_Document\N4_HK1_NoSQL\QLTro\trosmart
   flutter run --dart-define=API_HOST=127.0.0.1
   ```

### 4.3. Mẹo hiển thị màn hình Samsung song song với 4 GUI Tool khi quay video
- **Cách 1 (Đẹp & nét nhất — dùng sẵn CapCut trên máy):** Bấm quay màn hình laptop (bằng `Win + Alt + R` / Snipping Tool) và bấm quay màn hình trên Samsung cùng lúc → đưa cả 2 video vào **CapCut**, đặt màn hình Samsung dạng khung điện thoại ở góc phải cạnh cửa sổ 4 GUI Tool, rồi lồng tiếng.
- **Cách 2 (Quay trực tiếp 1 màn hình):** Dùng tính năng **Liên kết với Windows (Link to Windows / Phone Link)** hoặc **Samsung DeX** để chiếu màn hình điện thoại ngay bên cạnh cửa sổ GUI Tool trên laptop.

---

## 5. Bước 4 — Kịch Bản Test & Quay Video Demo (5–7 Phút, Đúng Yêu Cầu Cô Giáo)

Bám sát khung chấm điểm trong `docs/REFS_NoSQL_SRS&SDS_Template.docx`:

### Tài khoản kiểm thử có sẵn
| Vai trò | Tên đăng nhập | Mật khẩu | Ghi chú |
|---|---|---|---|
| **Admin / Chủ trọ** | `admin` | `123456` | Quản lý cơ sở, phòng, hợp đồng, hóa đơn, thống kê |
| **Khách thuê 1** | `khach1` | `123456` | Tìm phòng, xem phòng (tạo cạnh `[:XEM]`), xem gợi ý Neo4j |
| **Khách thuê 2** | `khach2` | `123456` | Test đa người dùng, ở ghép, tin nhắn |

### Timeline quay video từng phần

#### 0:00 – 1:00 | Phần 1: Giới thiệu & Kiến trúc Multi-Model NoSQL
- Giới thiệu tên đề tài **TroSmart — Hệ thống quản lý phòng trọ thông minh**, danh sách thành viên, công nghệ (`Flutter` + `ASP.NET Core 8` + Docker Compose).
- Chiếu sơ đồ kiến trúc và nêu rõ vai trò của từng hệ NoSQL:
  - **MongoDB** (Document): CSDL nghiệp vụ chính (`TroSmartDB`).
  - **Redis** (Key-Value): Session đăng nhập có TTL, Cache & Thông báo.
  - **Neo4j** (Graph): Lưu quan hệ `[:XEM]`, `[:THUE]` phục vụ gợi ý phòng.
  - **Elasticsearch** (Search & Analytics): Full-text search & thống kê doanh thu.

#### 1:00 – 3:00 | Phần 2: Giao diện & 4 nhóm chức năng theo phân quyền (Kèm GUI Tool live)
Mỗi thao tác trên App Samsung, chuyển ngay sang GUI Tool tương ứng bấm **Refresh** để chứng minh dữ liệu thay đổi thật:

1. **Quản trị người dùng & phiên đăng nhập (MongoDB + Redis):**
   - Trên App Samsung: đăng nhập **`khach1` / `123456`** (hoặc đăng ký thử 1 tài khoản mới).
   - Mở **MongoDB Compass** → collection `TaiKhoan` → Refresh thấy document tài khoản.
   - Mở **Redis Insight** → tab **Browser** → Refresh thấy ngay key `session:eyJhbG...` với giá trị UserId và **TTL** đang đếm lùi (`~604800s`).
   - *(Tuỳ chọn)* Bấm Đăng xuất → Refresh Redis Insight thấy key `session:...` bị xóa ngay lập tức.

2. **Tìm kiếm phòng thông minh (Elasticsearch):**
   - Trên App Samsung (`khach1`): vào mục tìm kiếm phòng, gõ từ khóa (ví dụ `A101`, hoặc lọc theo khoảng giá / tiện ích).
   - Mở **Elasticvue Desktop** → mục **Indices → `phong_search` → Documents** xem 26 bản ghi phòng đã đồng bộ; chuyển sang tab **REST** chạy thử truy vấn tìm kiếm `POST phong_search/_search`:
     ```json
     {
       "query": {
         "bool": {
           "must": [
             { "range": { "giaThue": { "lte": 3000000 } } }
           ],
           "filter": [
             { "term": { "trangThai": 1 } }
           ]
         }
       },
       "sort": [{ "giaThue": "asc" }]
     }
     ```

3. **Xem chi tiết phòng & Gợi ý đồ thị (Neo4j):**
   - Trên App Samsung (`khach1`): nhấn vào xem chi tiết 1 phòng bất kỳ (ví dụ phòng `A102` / `A103`).
   - Mở **Neo4j Browser** (`http://100.90.128.5:7474`) → chạy lệnh để thấy mũi tên `[:XEM]` vừa được tạo:
     ```cypher
     MATCH (k:KhachThue)-[r:XEM|THUE]->(p:Phong)
     RETURN k, r, p LIMIT 50;
     ```

4. **Nghiệp vụ quản trị Chủ trọ — CRUD & Hóa đơn (MongoDB):**
   - Đăng nhập **`admin` / `123456`** trên App Samsung.
   - Thực hiện 1 thao tác nghiệp vụ (thêm/sửa giá phòng, duyệt hợp đồng thuê, ghi chỉ số điện nước hoặc tạo hóa đơn, xem biểu đồ thống kê / xuất PDF hợp đồng).
   - Mở **MongoDB Compass** → vào collection `Phong` / `HopDongThue` / `HoaDon` → bấm **Refresh** để chỉ ra bản ghi vừa thêm/sửa xuất hiện ngay lập tức.

#### 3:00 – 5:30 | Phần 3: Tính năng nâng cao & Tối ưu hệ thống (Chứng minh trên GUI Tool)
Chạy nhanh các câu lệnh đặc trưng cho 4 hệ ngay trên 4 GUI Tool:

1. **Neo4j — Thuật toán gợi ý Collaborative Filtering (2 bước) & `PROFILE`:**
   Chạy trên **Neo4j Browser**:
   ```cypher
   MATCH (k:KhachThue {id: 1})-[:XEM]->(p:Phong)<-[:XEM]-(other:KhachThue)
   MATCH (other)-[:XEM]->(rec:Phong)
   WHERE NOT (k)-[:XEM]->(rec)
   RETURN DISTINCT rec.id AS recommendedId, rec.giaThue AS giaThue
   LIMIT 5;
   ```
   *(Và có thể mở xem mục gợi ý phòng trên App `khach1` khớp với danh sách trả về từ Neo4j).*

2. **MongoDB — Aggregation thống kê & `explain("executionStats")` chứng minh Index (`IXSCAN` vs `COLLSCAN`):**
   Chạy trong tab **`>_ MONGOSH`** của **MongoDB Compass**:
   ```javascript
   use TroSmartDB;
   // Thống kê số phòng theo trạng thái & giá trung bình
   db.Phong.aggregate([
     { $group: { _id: "$TrangThai", soPhong: { $sum: 1 }, giaTB: { $avg: "$GiaThue" } } }
   ]);
   // Kiểm tra kế hoạch thực thi (Explain)
   db.Phong.find({ TrangThai: "Trống", GiaThue: { $lt: 3000000 } }).explain("executionStats").executionStats;
   ```

3. **Elasticsearch — Aggregation thống kê giá phòng theo cơ sở:**
   Chạy trên **Elasticvue Desktop** (tab **REST**, `POST phong_search/_search`):
   ```json
   {
     "size": 0,
     "aggs": {
       "theo_co_so": {
         "terms": { "field": "maCoSo" },
         "aggs": {
           "thong_ke_gia": { "stats": { "field": "giaThue" } }
         }
       }
     }
   }
   ```

4. **Redis — TTL, Sorted Set bảng xếp hạng & Transaction `MULTI/EXEC`:**
   Chạy trong tab **Workbench** của **Redis Insight**:
   ```redis
   ZINCRBY top:phong:xem 15 "phong:1"
   ZINCRBY top:phong:xem 22 "phong:2"
   ZINCRBY top:phong:xem 9 "phong:3"
   ZREVRANGE top:phong:xem 0 4 WITHSCORES
   ```

#### 5:30 – 7:00 | Phần 4: Kết quả đạt được, Hạn chế & Hướng phát triển
- Tóm tắt các tính năng đã hoàn thiện trên cả 4 hệ NoSQL và App Flutter.
- Nêu hạn chế hiện tại (đang triển khai single-node trên 1 VPS Docker Compose, chưa bật cụm Replica Set / Sharding đa node).
- Hướng phát triển: triển khai cụm phân tán (MongoDB Replica Set / Atlas, Redis Cluster, Neo4j Aura), đẩy thông báo realtime qua SignalR + Redis Pub/Sub, tìm kiếm ngữ nghĩa Vector Search.

---

## 6. Tham Chiếu Bộ Script Chương 5 (Chụp Ảnh Báo Cáo Mục 5.2 – 5.6)

Toàn bộ các truy vấn cơ bản, nâng cao và kịch bản Backup/Restore (xóa dữ liệu → khôi phục → đếm lại bản ghi) đã được chuẩn bị sẵn trong thư mục `scripts/`:

- **MongoDB:** `scripts/mongodb/01_create_insert.js`, `02_queries.js` (`MG-B01..B08`, `MG-A01..A11`), `03_backup_restore.ps1`
- **Elasticsearch:** `scripts/elasticsearch/01_create_insert.ps1`, `02_queries.ps1` (`ES-B01..B06`, `ES-A01..A07`), `03_backup_restore.ps1`
- **Neo4j:** `scripts/neo4j/01_create_insert.cypher`, `02_queries.cypher` (`NJ-B01..B06`, `NJ-A01..A08`), `03_backup_restore.ps1`
- **Redis:** `scripts/redis/01_create_insert.redis`, `02_queries.redis` (`RD-B01..B06`, `RD-A01..A07`), `03_backup_restore.ps1`
- Xem bảng ánh xạ chi tiết từng mã truy vấn tại `scripts/README.md`.
