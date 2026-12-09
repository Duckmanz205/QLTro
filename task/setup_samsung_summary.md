# Tổng Kết Kiểm Tra & Bổ Sung Chạy TroSmart Trên Máy Thật Samsung

## 1. Các Thay Đổi Tối Thiểu Đã Thực Hiện (Không xóa code cũ, giữ nguyên `SeedData/Data/*.json`)

1. **`Architecture_system.md`** (Tạo mới): Ghi lại kiến trúc hiện tại của TroSmart (4 NoSQL DBs trong Docker + ASP.NET Core 8 `PhongTroAPI` + Flutter `trosmart`).
2. **`.gitignore`** (Bổ sung cuối file): Thêm `Architecture_system.md`, `task/`, `*.pt`, `*.bin`, `*.safetensors`, `wandb/`, `mlruns/`.
3. **`PhongTroAPI/PhongTroAPI/appsettings.json`**:
   - Cập nhật chuỗi kết nối `MongoDb` thành `mongodb://admin:adminpassword@localhost:27017/?authSource=admin` để khớp với tài khoản root trong `docker-compose.yml`.
4. **`PhongTroAPI/PhongTroAPI/DataAccess/ElasticDbContext.cs`**:
   - Bổ sung `.EnableApiVersioningHeader()` vào `ConnectionSettings` để `NEST 7.17.5` tương thích với `elasticsearch:8.10.2`.
5. **`trosmart/pubspec.yaml`**:
   - Thêm `- assets/images/login/` vào mục `assets:` để màn hình `login_screen.dart` load được icon Google & Facebook.
6. **`trosmart/lib/shared/api_constants.dart`**:
   - Giữ nguyên hành vi mặc định cũ (`10.0.2.2:5137` cho Android Emulator, `localhost:5137` cho Web/Desktop).
   - Bổ sung tùy chọn `--dart-define=API_HOST=...` và `--dart-define=API_PORT=5137` cho `baseUrl` và `formatImageUrl()` để chạy trên máy thật Samsung qua USB (`127.0.0.1`), Wi-Fi LAN (`192.168.0.100`), hoặc máy chủ thuê ngoài/VPS.
7. **`trosmart/android/app/src/main/AndroidManifest.xml`**:
   - Thêm `android:usesCleartextTraffic="true"` trên `<application>` để Android 9+ cho phép gọi HTTP local/VPS.
   - Thêm `<intent>` `ACTION_VIEW` (`https`, `http`) vào `<queries>` cho `url_launcher` (mở Google Maps).

---

## 2. Kết Quả Cài Đặt & Kiểm Tra

- **Android SDK Licenses**: Đã accept toàn bộ (`All SDK package licenses accepted.` với Java 21 của Android Studio JBR).
- **Flutter Dependencies**: Đã chạy `flutter pub get` thành công (`Got dependencies!`).
- **`flutter doctor`**: `• No issues found!` (Flutter `3.41.0`, Android toolchain `36.1.0`, Chrome, Visual Studio 2026 đều xanh).
- **`flutter analyze lib/shared/api_constants.dart`**: `No issues found!`.
- **`.NET 8.0 SDK` (Còn chờ bạn bấm xác nhận UAC/Admin)**:
  - Lệnh `winget install --id Microsoft.DotNet.SDK.8` đã tải xong và kiểm tra hash hợp lệ, nhưng shell không có quyền Admin nên bị Windows chặn ở bước bật UAC (`Installer failed with exit code: 50` / `Error 0x80070032: Failed to elevate`).
  - Bộ cài chính hãng đã tải sẵn tại: `C:\Users\MsVy\AppData\Local\Temp\WinGet\Microsoft.DotNet.SDK.8.8.0.428\dotnet-sdk-8.0.428-win-x64.exe` (hoặc chạy `winget install --id Microsoft.DotNet.SDK.8 --exact` bằng PowerShell **Run as Administrator**, hoặc tải tại `https://dotnet.microsoft.com/en-us/download/dotnet/8.0`).
  - *(Lưu ý: Nếu bạn thuê VPS chạy cả Backend + 4 DB bên ngoài thì laptop thậm chí không cần cài `.NET 8.0 SDK` hay mở Docker)*.

---

## 3. Hướng Dẫn Chạy Nhanh Trên Máy Thật Samsung

### Chuẩn bị trên điện thoại Samsung (làm 1 lần)
1. *Cài đặt → Thông tin điện thoại → Thông tin phần mềm* → chạm 7 lần vào **Số hiệu bản tạo**.
2. *Cài đặt → Cài đặt cho người phát triển* → bật **Gỡ lỗi USB (USB Debugging)**.
3. **Quan trọng (One UI 6+)**: *Cài đặt → Bảo mật và riêng tư → Trình chặn tự động (Auto Blocker)* → **TẮT** để không bị chặn cài APK qua USB.
4. Cắm cáp dữ liệu vào laptop → chọn **Truyền tệp / MTP** → bấm **Cho phép gỡ lỗi USB** trên màn hình điện thoại.

### Kịch bản A: Chạy tất cả trên Laptop + cắm Samsung qua USB (`adb reverse`)
1. Mở Docker Desktop và chạy:
   ```powershell
   docker-compose up -d
   ```
2. Sau khi cài `.NET 8.0 SDK`, chạy Backend (mở cửa sổ terminal mới):
   ```powershell
   cd PhongTroAPI\PhongTroAPI
   dotnet restore
   dotnet run
   ```
3. Mở forward cổng USB và chạy Flutter lên Samsung:
   ```powershell
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" devices -l
   & "$env:LOCALAPPDATA\Android\Sdk\platform-tools\adb.exe" reverse tcp:5137 tcp:5137
   cd trosmart
   flutter run --dart-define=API_HOST=127.0.0.1
   ```

### Kịch bản B: Thuê VPS ngoài chạy 4 DB + Backend (nhẹ nhất cho Laptop)
1. Trên VPS: chạy `docker-compose up -d` và `dotnet run` (mở port `5137` hoặc kết nối qua **Tailscale**).
2. Trên Laptop + máy Samsung: không cần bật Docker hay Backend, chỉ cắm cáp Samsung và chạy:
   ```powershell
   cd trosmart
   flutter run --dart-define=API_HOST=<IP_VPS_HOAC_TAILSCALE>
   ```

---

## 4. Trạng Thái Triển Khai Thực Tế Trên VPS (`100.90.128.5` - `instance-19473408`)

- **UFW Firewall**: Đang bật, chỉ cho phép `22/tcp` và giao diện mạng `tailscale0`.
- **Docker Compose**: 4 container (`mongodb`, `neo4j`, `redis`, `elasticsearch`) đang chạy (`Up`).
- **Backend `PhongTroAPI`**: Build `0 Error(s)`, chạy ngầm trong `tmux` session `backend` (`http://0.0.0.0:5137`), đã seed thành công vào MongoDB, Elasticsearch và Neo4j.
- **Kết quả kiểm tra từ Laptop qua Tailscale (`100.90.128.5`)**:
  - Swagger (`http://100.90.128.5:5137/swagger/index.html`): `HTTP 200`
  - API (`http://100.90.128.5:5137/api/CoSo`): `HTTP 200` (có dữ liệu seed)
  - Các cổng TCP `5137`, `27017`, `6379`, `7474`, `7687`, `9200`: đều `TcpTestSucceeded=True`
- **Chuỗi kết nối Desktop GUI từ Laptop**:
  - MongoDB Compass: `mongodb://admin:adminpassword@100.90.128.5:27017/?authSource=admin`
  - Redis Insight: `100.90.128.5` port `6379`
  - Neo4j Browser: `http://100.90.128.5:7474` (`neo4j` / `adminpassword`)
  - Elasticvue: `http://100.90.128.5:9200`
- **Lệnh chạy Flutter lên Samsung**:
  ```powershell
  cd t:\OneDrive\Backup\My_Document\N4_HK1_NoSQL\QLTro\trosmart
  flutter run --dart-define=API_HOST=100.90.128.5
  ```

---

## 5. Tự Khởi Động (`systemd`) & Script Dựng Nhanh VPS Mới

- Trên VPS hiện tại (`100.90.128.5`), Backend đã chuyển từ `tmux` sang **`trosmart-api.service`** (`systemd` auto-start khi bật máy).
- Đã tạo script **`task/deploy_vps.ps1`** để dựng lại toàn bộ môi trường (Swap, `vm.max_map_count`, Docker, .NET 8, Tailscale, Firewall, 4 DB + `trosmart-api.service`) trên bất kỳ VPS Ubuntu mới nào bằng 1 lệnh:
  ```powershell
  .\task\deploy_vps.ps1 -VpsHost <IP_VPS_MOI>
  ```
