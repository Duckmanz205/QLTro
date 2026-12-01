# 🏠 TroSmart - Smart Hostel Management System (Multi-Model NoSQL)

Dự án **TroSmart** là hệ thống quản lý phòng trọ thông minh, được xây dựng theo kiến trúc phân tách Client-Server hiện đại. Dự án vừa trải qua quá trình Migration lớn từ hệ quản trị CSDL quan hệ (SQL Server) sang kiến trúc **Multi-Model NoSQL** nhằm giải quyết các bài toán về hiệu suất, khả năng mở rộng và tìm kiếm thông minh.

Hệ thống hỗ trợ đa vai trò (Người thuê & Chủ trọ), với khả năng gợi ý phòng, tìm kiếm toàn văn bản siêu tốc, và quản lý linh hoạt.

---

## 🏗 Kiến Trúc Hệ Thống

### 1. Backend API (`/PhongTroAPI`) - Multi-Model NoSQL
Backend được phát triển bằng **ASP.NET Core 8 Web API**, tích hợp 4 cơ sở dữ liệu NoSQL khác nhau để phân tải và chuyên biệt hóa từng luồng xử lý:

* **MongoDB (Document DB):** Đóng vai trò là Cơ sở dữ liệu chính (Primary Database). Lưu trữ toàn bộ dữ liệu nghiệp vụ (Cơ sở, Phòng, Khách thuê, Hợp đồng, Hóa đơn) dưới dạng JSON Document để tránh các truy vấn JOIN phức tạp.
* **Elasticsearch (Search Engine):** Đóng vai trò làm Search Engine và Analytics Engine. Lưu trữ các chỉ mục (indexes) của Phòng để hỗ trợ tính năng Full-text search, lọc nâng cao theo giá/tiện ích, và tính toán báo cáo thống kê doanh thu tốc độ cao.
* **Neo4j (Graph DB):** Đóng vai trò hệ thống khuyến nghị (Recommendation Engine). Quản lý mối quan hệ giữa người thuê (KhachThue) và phòng (Phong) qua các action như `[:XEM]`, `[:THUE]` để gợi ý phòng thông minh dựa trên hành vi của người dùng khác.
* **Redis (Key-Value DB):** Đóng vai trò làm Cache & Session store. Lưu trữ và quản lý token/session đăng nhập, caching dữ liệu tần suất cao (danh sách phòng trống), và TTL cho hệ thống thông báo.

### 2. Frontend App (`/trosmart`) - Flutter
Ứng dụng di động được xây dựng bằng **Flutter**, tuân theo cấu trúc phân lớp (Layer-based Architecture) chia tách minh bạch giữa Giao diện, Dịch vụ và Data Models.

---

## 📂 Cấu trúc thư mục Frontend (trosmart)

```text
trosmart/
├── assets/                 # Tài nguyên tĩnh (Hình ảnh, Icons)
├── lib/
│   ├── logic/              # XỬ LÝ LOGIC & DỊCH VỤ (API Services, Controllers)
│   │   ├── admin/          # Logic xử lý phía chủ trọ (CoSo, Invoice, Phong...)
│   │   └── user/           # Logic xử lý phía người thuê
│   ├── models/             # ĐỊNH NGHĨA DỮ LIỆU (DTOs, Entities)
│   ├── shared/             # CẤU HÌNH DÙNG CHUNG (App Colors, Themes)
│   ├── views/              # LỚP HIỂN THỊ (Screens)
│   │   ├── admin/          # Giao diện dành cho Chủ trọ (Quản lý phòng, Thống kê, v.v.)
│   │   └── user/           # Giao diện dành cho Người thuê (Tìm kiếm, Chi tiết phòng, Thanh toán)
│   ├── widgets/            # THÀNH PHẦN GIAO DIỆN NHỎ (Components tái sử dụng)
│   └── main.dart           # Điểm khởi chạy ứng dụng (Entry Point)
└── pubspec.yaml            # Quản lý dependencies
```

---

## 🚀 Hướng Dẫn Khởi Chạy Môi Trường Cục Bộ

Để chạy dự án TroSmart trên máy tính local, bạn cần làm theo các bước sau:

### Bước 1: Khởi động hệ sinh thái NoSQL Databases
Dự án cung cấp sẵn file `docker-compose.yml` để dễ dàng dựng 4 database cùng lúc.
Yêu cầu: Đã cài đặt **Docker** và **Docker Compose**.

Mở terminal tại thư mục gốc của dự án (`TroSmart-main`) và chạy:
```bash
docker-compose up -d
```
Lệnh này sẽ tải image và chạy 4 container: `mongodb` (port 27017), `elasticsearch` (port 9200), `neo4j` (port 7474, 7687) và `redis` (port 6379).

### Bước 2: Khởi động Backend API
1. Chuyển vào thư mục Backend:
```bash
cd PhongTroAPI/PhongTroAPI
```
2. Phục hồi các packages và build:
```bash
dotnet restore
dotnet build
```
3. Chạy API:
```bash
dotnet run
```
API sẽ chạy ở địa chỉ mặc định (vd: `http://localhost:5137`). (Lưu ý: Data seeding từ file SQL cũ đã được tích hợp qua module `DataSeeder`).

### Bước 3: Khởi động Frontend Flutter
1. Chuyển sang thư mục ứng dụng Flutter:
```bash
cd trosmart
```
2. Cập nhật các dependencies:
```bash
flutter pub get
```
3. Chạy ứng dụng trên thiết bị (hoặc máy ảo/web):
```bash
flutter run
```
*(Hãy chắc chắn đổi Base URL trong source code Flutter về `http://localhost:5137/api` hoặc IPv4 của máy tính nếu chạy trên máy ảo di động).*

---

## 📋 Thông Tin Bổ Sung

- **API Swagger Documentation:** Có thể truy cập thông qua `http://localhost:5137/swagger/index.html` khi backend đang chạy.
- **Cẩm nang kiểm tra 4 CSDL NoSQL:** Xem chi tiết hướng dẫn kết nối Desktop GUI (MongoDB Compass, Redis Insight, Neo4j Browser, Elasticvue) tại [HUONG_DAN_KIEM_TRA_DATABASE_DESKTOP.md](./HUONG_DAN_KIEM_TRA_DATABASE_DESKTOP.md).

---

## 🔑 Danh Sách Tài Khoản Kiểm Thử Thực Tế (Test Accounts)

Dưới đây là các tài khoản thực tế được tích hợp sẵn trong bộ dữ liệu Seed (`SeedData/Data/TaiKhoan.json`) sẵn sàng để kiểm thử ngay lập tức trên App Flutter hoặc Swagger API:

| Tên Đăng Nhập | Mật Khẩu | Vai Trò (Role) | Người Đại Diện / Thông Tin | Quyền Hạn & Mục Đích Kiểm Thử |
| :--- | :--- | :--- | :--- | :--- |
| **`admin`** | `123456` | **Admin / Quản lý** | Nguyễn Văn A<br>*(SĐT: 0900000001, Email: a@gmail.com)* | • Truy cập giao diện Quản Trị / Chủ Trọ (`AdminNavigationScreen`).<br>• Quản lý danh sách Cơ sở & Phòng trọ.<br>• Quản lý Hợp đồng thuê, lập Hóa đơn tiền phòng.<br>• Nhập chỉ số điện nước, xử lý Sự cố.<br>• Xem bảng thống kê doanh thu tốc độ cao (Elasticsearch Analytics). |
| **`khach1`** | `123456` | **Khách Thuê** | Nguyễn Văn An<br>*(CCCD: 079099001122, SĐT: 0901234567)* | • Truy cập giao diện Người Thuê (`MainNavigationScreen`).<br>• Tìm kiếm phòng thông minh bằng Full-text search (Elasticsearch).<br>• Xem chi tiết phòng (Tự động ghi nhận đồ thị tương tác Neo4j `[:XEM]`).<br>• Xem danh sách phòng được AI gợi ý dựa trên hành vi (Neo4j Graph Recommendation).<br>• Đặt lịch hẹn xem phòng, gửi yêu cầu ở ghép. |
| **`khach2`** | `123456` | **Khách Thuê** | Trần Thị Bích<br>*(CCCD: 079099001133, SĐT: 0912345678)* | • Tài khoản người thuê thứ 2.<br>• Kiểm thử kịch bản tương tác giữa nhiều người dùng (Collaborative filtering trên Neo4j, gửi tin nhắn, ghép phòng). |

> [!NOTE]
> Bạn cũng có thể đăng ký thêm tài khoản mới bất kỳ lúc nào trực tiếp trên màn hình **Đăng ký** của ứng dụng TroSmart hoặc thông qua API `POST /api/auth/register`.

---

## 🖥️ Giám Sát CSDL NoSQL Qua Ứng Dụng Desktop

Khi khởi chạy hệ thống bằng lệnh `docker-compose up -d`, bạn có thể kiểm tra trực quan dữ liệu được cập nhật trong từng cơ sở dữ liệu qua các công cụ Desktop sau:

1. **MongoDB** (`port 27017`): Sử dụng **MongoDB Compass** để xem các collections nghiệp vụ (`TaiKhoan`, `Phong`, `KhachThue`, `HopDongThue`...).
2. **Redis** (`port 6379`): Sử dụng **Redis Insight** để kiểm tra Key `session:{token}` (TTL 7 ngày) được tạo tự động khi người dùng đăng nhập.
3. **Neo4j** (`port 7474 / 7687`): Truy cập **Neo4j Browser** tại `http://localhost:7474` (tài khoản `neo4j` / `adminpassword`) để xem biểu đồ đồ thị quan hệ `[:XEM]` và `[:THUE]`.
4. **Elasticsearch** (`port 9200`): Sử dụng **Elasticvue** để xem các index `phong_search`, `hoa_don_analytics` và kiểm tra tính năng tìm kiếm toàn văn.

👉 **Xem hướng dẫn chi tiết từng bước tại:** [HUONG_DAN_KIEM_TRA_DATABASE_DESKTOP.md](./HUONG_DAN_KIEM_TRA_DATABASE_DESKTOP.md)
