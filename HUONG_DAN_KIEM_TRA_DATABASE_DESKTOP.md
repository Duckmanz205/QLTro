# 🧭 Cẩm Nang Giám Sát Multi-Model NoSQL Qua Desktop GUI
> **Dự án:** TroSmart - Smart Hostel Management System  
> **Môi trường:** Chạy nền tảng Database thông qua `docker-compose up -d`

Tài liệu này hướng dẫn chi tiết cách kết nối, cấu hình và trực quan hóa dữ liệu trên **4 cơ sở dữ liệu NoSQL** (MongoDB, Elasticsearch, Neo4j, Redis) bằng các **ứng dụng Desktop / GUI chuyên dụng**. Bạn sẽ thấy dữ liệu thay đổi theo thời gian thực (real-time) khi tương tác với ứng dụng TroSmart (App Flutter & Backend ASP.NET Core).

---

## 📊 1. Bảng Tổng Hợp Thông Số Kết Nối (Connection Details)

Các thông số này được trích xuất trực tiếp từ file [docker-compose.yml](./docker-compose.yml) và cấu hình [appsettings.json](./PhongTroAPI/PhongTroAPI/appsettings.json):

| Cơ sở dữ liệu | Cổng Docker (Port) | Tài khoản / Mật khẩu | Chuỗi kết nối (Connection String) | Công cụ Desktop GUI khuyên dùng |
| :--- | :--- | :--- | :--- | :--- |
| **MongoDB** | `27017` | `admin` / `adminpassword` | `mongodb://admin:adminpassword@localhost:27017/?authSource=admin` | **MongoDB Compass** |
| **Redis** | `6379` | *(Không mật khẩu)* | `localhost:6379` | **Redis Insight** |
| **Neo4j** | `7474` (HTTP) / `7687` (Bolt) | `neo4j` / `adminpassword` | `bolt://localhost:7687` | **Neo4j Browser** *(Web Desktop có sẵn)* hoặc **Neo4j Desktop** |
| **Elasticsearch**| `9200` | *(Tắt auth: single-node)* | `http://localhost:9200` | **Elasticvue Desktop** hoặc **Postman** |

---

## 🍃 2. MongoDB: Giám sát Document Database với MongoDB Compass

MongoDB là cơ sở dữ liệu chính lưu trữ toàn bộ dữ liệu nghiệp vụ của hệ thống dưới dạng JSON Document.

### 2.1. Cài đặt & Kết nối
1. **Tải phần mềm:** [MongoDB Compass (Chính thức từ MongoDB)](https://www.mongodb.com/try/download/compass).
2. **Khởi động Compass** và dán chuỗi kết nối vào ô **URI**:
   ```text
   mongodb://admin:adminpassword@localhost:27017/?authSource=admin
   ```
   *(Hoặc nếu kết nối không cần authSource: `mongodb://localhost:27017`)*.
3. Bấm **Connect**.

### 2.2. Vị trí dữ liệu & Các Collection cốt lõi
- Sau khi kết nối, chọn Database: **`TroSmartDB`**.
- Bạn sẽ thấy danh sách các collection tương ứng với các thực thể trong hệ thống:
  - `TaiKhoan`: Thông tin đăng nhập, mật khẩu, vai trò (`Admin`, `KhachThue`).
  - `Phong`: Danh sách phòng trọ, diện tích, giá thuê, tiện ích đính kèm.
  - `CoSo`: Thông tin các khu nhà trọ / tòa nhà.
  - `KhachThue`: Hồ sơ cá nhân khách thuê (Họ tên, CCCD, SĐT).
  - `NguoiQuanLy`: Hồ sơ chủ trọ/quản lý.
  - `HopDongThue`: Hợp đồng thuê phòng giữa khách và chủ trọ.
  - `HoaDon`: Hóa đơn tiền phòng, phụ phí hàng tháng.
  - `ChiSoDienNuoc`: Lịch sử ghi điện/nước từng tháng của các phòng.
  - `Counters`: Quản lý ID tự tăng tương tự SQL identity.

### 2.3. Cách kiểm tra dữ liệu cập nhật (Test Thực Tế)
1. **Kiểm tra khi đăng ký tài khoản mới:**
   - Trên app Flutter hoặc Swagger (`POST /api/auth/register`), đăng ký 1 tài khoản mới.
   - Trong MongoDB Compass, mở collection `TaiKhoan` -> Bấm nút **Refresh** (hoặc nhấn phím `Find`).
   - Kết quả: Thấy xuất hiện ngay 1 Document mới chứa username vừa đăng ký.
2. **Kiểm tra bộ lọc (Query Filter):**
   - Tìm các phòng đang trống: Nhập vào ô Filter: `{ "TrangThai": "Trống" }` -> Bấm **Find**.
   - Tìm tài khoản admin: `{ "TenDangNhap": "admin" }`.

---

## ⚡ 3. Redis: Giám sát Cache & Session với Redis Insight

Redis đóng vai trò là In-Memory Cache và lưu trữ Token Session đăng nhập của người dùng với thời gian hết hạn (TTL).

### 3.1. Cài đặt & Kết nối
1. **Tải phần mềm:** [Redis Insight (Chính thức từ Redis Ltd)](https://redis.io/insight/).
2. **Thêm kết nối mới:**
   - Bấm **Add Redis Database** -> Chọn **Add database manually**.
   - **Host:** `localhost`
   - **Port:** `6379`
   - **Database Alias:** `TroSmart Cache`
   - Các trường Username, Password để trống.
3. Bấm **Add Database** và nhấn vào connection vừa tạo để mở bảng điều khiển.

### 3.2. Cấu trúc Key trong hệ thống
- **Session đăng nhập:** Key có dạng `session:{jwt_token}`. Value chứa mã tài khoản (`userId`), kèm thời hạn sống TTL là 7 ngày (`604800` giây).
- **Cache dữ liệu:** Key bắt đầu bằng tiền tố nghiệp vụ, ví dụ `cache:...` hoặc `notification:...`.

### 3.3. Cách kiểm tra dữ liệu cập nhật (Test Thực Tế)
1. **Kiểm tra Session khi Đăng nhập:**
   - Mở màn hình đăng nhập app Flutter, đăng nhập bằng tài khoản `khach1` / `123456`.
   - Chuyển sang **Redis Insight** -> Vào mục **Browser** (icon kính lúp bên thanh trái).
   - Bạn sẽ thấy ngay 1 key mới dạng:
     ```text
     session:eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
     ```
   - Nhấn vào key đó:
     - Giá trị Value: `2` (Mã tài khoản của `khach1`).
     - Mục **TTL**: Đang đếm lùi thời gian hết hạn (xấp xỉ 604,800 giây).
2. **Kiểm tra khi Đăng xuất:**
   - Bấm đăng xuất trên app -> Refresh Redis Insight -> Key session trên sẽ biến mất.

---

## 🕸️ 4. Neo4j: Giám sát Đồ Thị & Quan Hệ Gợi Ý (Graph & Recommendations)

Neo4j quản lý mạng lưới quan hệ giữa Khách thuê và Phòng trọ, phục vụ thuật toán gợi ý phòng thông minh (Recommendation Engine).

### 4.1. Cài đặt & Kết nối
> [!TIP]
> Bạn **KHÔNG CẦN CÀI ĐẶT** thêm phần mềm nào nếu muốn xem ngay! Neo4j đã tích hợp sẵn **Neo4j Browser** chạy trực tiếp qua cổng 7474 trên nền web. (Nếu muốn dùng bản app desktop, bạn có thể tải thêm [Neo4j Desktop](https://neo4j.com/download/)).

1. Mở trình duyệt Web (Chrome, Edge, Brave...) và truy cập:
   ```text
   http://localhost:7474
   ```
2. Cửa sổ đăng nhập xuất hiện:
   - **Connect URL:** `bolt://localhost:7687`
   - **Authentication type:** `Username / Password`
   - **Username:** `neo4j`
   - **Password:** `adminpassword`
3. Bấm **Connect**.

### 4.2. Khám phá Graph trực quan qua Cypher Queries
Tại thanh nhập lệnh Cypher ở cạnh trên màn hình (`neo4j$`), bạn dán các câu lệnh sau và nhấn nút **Run** (Ctrl + Enter):

1. **Xem toàn bộ đồ thị hiện có (Visual Graph):**
   ```cypher
   MATCH (n) RETURN n LIMIT 50;
   ```
   *Kết quả:* Các nút tròn màu sắc hiện ra:
   - Nút `KhachThue` (chứa `id`, `hoTen`).
   - Nút `Phong` (chứa `id`, `giaThue`, `dienTich`).
   - Các đường mũi tên nối giữa các nút thể hiện mối quan hệ.

2. **Xem danh sách những khách đã XEM phòng nào:**
   ```cypher
   MATCH (k:KhachThue)-[r:XEM]->(p:Phong)
   RETURN k, r, p;
   ```

3. **Xem danh sách hợp đồng THUÊ phòng:**
   ```cypher
   MATCH (k:KhachThue)-[r:THUE]->(p:Phong)
   RETURN k, r, p;
   ```

4. **Kiểm tra thuật toán gợi ý phòng cho khách có `MaKhach = 1`:**
   ```cypher
   MATCH (k:KhachThue {id: 1})-[:XEM]->(p:Phong)<-[:XEM]-(other:KhachThue)
   MATCH (other)-[:XEM]->(rec:Phong)
   WHERE NOT (k)-[:XEM]->(rec)
   RETURN DISTINCT rec.id AS recommendedId
   LIMIT 5;
   ```

### 4.3. Cách kiểm tra dữ liệu cập nhật (Test Thực Tế)
1. Trên app Flutter (đang đăng nhập `khach1`), mở danh sách phòng và nhấn vào xem **Chi tiết Phòng 102**.
2. Ngay lập tức, Backend kích hoạt `GraphRepository.AddViewRelationAsync(1, 102)`.
3. Trong Neo4j Browser, chạy lại:
   ```cypher
   MATCH (k:KhachThue {id: 1})-[r:XEM]->(p:Phong {id: 102}) RETURN k, r, p;
   ```
4. Bạn sẽ thấy mũi tên `[:XEM]` nối từ nút Khách 1 đến Phòng 102 được tạo mới ngay lập tức trên màn hình!

---

## 🔍 5. Elasticsearch: Giám sát Search Engine & Phân Tích với Elasticvue

Elasticsearch hỗ trợ tìm kiếm toàn văn bản (Full-text search) và tổng hợp số liệu thống kê doanh thu tốc độ cao.

### 5.1. Cài đặt & Kết nối
1. **Tải phần mềm GUI:** [Elasticvue Desktop App](https://elasticvue.com/) (hoặc cài Extension Elasticvue trên Chrome Web Store).
2. Mở Elasticvue -> Bấm **Add cluster**.
3. **Cluster URL:** `http://localhost:9200`
4. **Authentication:** Chọn **None** (Do container docker cấu hình `xpack.security.enabled=false`).
5. Bấm **Connect**. Trạng thái Cluster sẽ hiện màu xanh lá (**green** hoặc **yellow**).

### 5.2. Các Index cốt lõi trong TroSmart
Vào mục **Indices** trên menu Elasticvue, bạn sẽ thấy:
- **`phong_search`**: Chứa tài liệu tìm kiếm phòng. Mỗi document gồm:
  - `id`: Mã phòng
  - `tenPhong`: Số phòng
  - `giaThue`: Giá thuê phòng (để lọc theo khoảng giá `minPrice` - `maxPrice`)
  - `dienTich`: Diện tích phòng
  - `moTa`: Mô tả chi tiết phòng
  - `tienIch`: Mảng ID các tiện ích (Wifi, máy lạnh, gác lửng,...)
  - `trangThai`: 1 (Trống) / 0 (Đã thuê)
- **`hoa_don_analytics`**: Chứa dữ liệu hóa đơn phục vụ tổng hợp doanh thu bằng Aggregation.

### 5.3. Cách kiểm tra dữ liệu cập nhật (Test Thực Tế)
1. **Xem tài liệu và kiểm tra cập nhật:**
   - Trong Elasticvue, bấm vào index `phong_search` -> chọn tab **Documents**.
   - Bạn sẽ thấy toàn bộ danh sách phòng đã được `SyncService` đồng bộ từ MongoDB sang dạng search documents.
   - Khi Admin cập nhật giá phòng hoặc thêm phòng mới, số lượng `Documents Count` sẽ tự động tăng lên.
2. **Thử nghiệm tìm kiếm toàn văn (Search Test) trực tiếp trên GUI:**
   - Vào tab **Rest** (hoặc Search) trên Elasticvue, thực hiện truy vấn tìm phòng có từ khóa:
     - **Method:** `POST`
     - **Path:** `phong_search/_search`
     - **Body:**
       ```json
       {
         "query": {
           "multi_match": {
             "query": "máy lạnh",
             "fields": ["tenPhong", "moTa"]
           }
         }
       }
       ```
   - Nhấn **Send request** và quan sát kết quả trả về tức thì cùng điểm số liên quan `_score`.

---

## 🎯 6. Kịch Bản Kiểm Thử Tích Hợp (End-to-End Multi-DB Test)

Để tận mắt chứng kiến cả 4 cơ sở dữ liệu phối hợp đồng bộ, bạn hãy thực hiện kịch bản mẫu sau:

```mermaid
flowchart TD
    User["Người dùng thao tác trên App Flutter"] --> Action1["1. Đăng nhập"]
    User --> Action2["2. Tìm kiếm phòng"]
    User --> Action3["3. Xem chi tiết phòng"]
    User --> Action4["4. Ký hợp đồng thuê"]

    Action1 -->|"Tạo token & lưu TTL"| R[("Redis: session:token")]
    Action2 -->|"Truy vấn Full-text & Filter"| ES[("Elasticsearch: phong_search")]
    Action3 -->|"Ghi nhận tương tác"| N1[("Neo4j: (Khach)-[:XEM]->(Phong)")]
    Action4 -->|"Lưu Hợp đồng Document"| M[("MongoDB: HopDongThue")]
    Action4 -->|"Nối cạnh thuê phòng"| N2[("Neo4j: (Khach)-[:THUE]->(Phong)")]
```

1. **Bước 1 (Đăng nhập):** Mở app Flutter, đăng nhập `khach1` -> Mở **Redis Insight** xem key `session:***` xuất hiện.
2. **Bước 2 (Tìm kiếm):** Trên app gõ tìm kiếm "phòng trọ giá rẻ" -> Quan sát **Elasticsearch** (qua Elasticvue) xử lý truy vấn tìm kiếm nhanh chóng.
3. **Bước 3 (Gợi ý & Xem phòng):** Bấm xem phòng số 101 -> Mở **Neo4j Browser** chạy query xem cạnh `[:XEM]` nối giữa khách và phòng.
4. **Bước 4 (Dữ liệu gốc):** Chuyển sang tài khoản `admin`, duyệt hợp đồng thuê hoặc thêm hóa đơn -> Mở **MongoDB Compass** xem Document lưu trữ vĩnh viễn trong `TroSmartDB`.

