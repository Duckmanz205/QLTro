# Tóm tắt bổ sung giao diện Sao lưu & Khôi phục dữ liệu (Backup UI)

## 1. Kiến trúc & Các file đã tạo mới / chỉnh sửa (giữ tối giản code cũ)

### File tạo mới
1. **[BackupController.cs](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/PhongTroAPI/PhongTroAPI/Controllers/BackupController.cs)**
   - Bảo vệ bằng `[Authorize(Roles = "Admin,NguoiQuanLy")]`.
   - 4 endpoint:
     - `GET /api/backup/status`: Đếm bản ghi live từng collection trong `TroSmartDB` và liệt kê các file `backup_*.json` trong `Backups/`.
     - `POST /api/backup/create`: Xuất toàn bộ collection theo chuẩn **MongoDB Canonical Extended JSON** (bảo toàn 100% kiểu `int`, `Decimal128`, `DateTime`, nested document).
     - `POST /api/backup/restore/{fileName}?collection=...`: Khôi phục toàn bộ CSDL hoặc 1 collection cụ thể (xóa & chèn lại chính xác dữ liệu BSON).
     - `DELETE /api/backup/{fileName}`: Xóa file sao lưu đã chọn.
2. **[backup_service.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/services/backup_service.dart)**: Service gọi 4 endpoint trên kèm JWT.
3. **[AD_SaoLuuDuLieu.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_SaoLuuDuLieu.dart)**: Màn hình Admin hiển thị tổng quan bản ghi từng collection, nút **Tạo bản sao lưu mới**, danh sách bản sao lưu với nút **Khôi phục** (cho chọn toàn bộ hoặc 1 collection) và **Xóa**.

### File cũ chỉnh sửa tối thiểu (chỉ thêm route/gitignore, không đổi logic cũ)
- [admin_pages.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/models/admin/admin_pages.dart) (+1 dòng `AdminPages.saoLuu`)
- [admin_drawer.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/widgets/common/admin/admin_drawer.dart) (+1 dòng menu `Sao lưu dữ liệu`)
- [navigation_screen_admin.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/navigation_screen_admin.dart) (+3 dòng gắn `AdSaoLuuDuLieu` vào `IndexedStack`)
- [.gitignore](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/.gitignore) (+1 dòng chặn `PhongTroAPI/PhongTroAPI/Backups/`)
- [Architecture_system.md](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/Architecture_system.md) (cập nhật mô tả `BackupController` và `AD_SaoLuuDuLieu.dart`).

## 2. Kết quả kiểm chứng
- **Build local .NET 8:** `dotnet build PhongTroAPI\PhongTroAPI\PhongTroAPI.csproj --no-restore` → `0 Error(s)` (0 warning mới ở `BackupController.cs`).
- **Flutter analyze:** `flutter analyze --no-pub` trên 5 file liên quan → **0 lỗi** và **0 lint mới** ở các file mới/dòng mới thêm.
- **Deploy & Smoke Test live trên VPS `100.90.128.5:5137`:**
  - `POST /api/auth/login` (`admin`) → `200 OK` (`role=Admin`).
  - `GET /api/backup/status` → `TroSmartDB`, `12` collections, `82` bản ghi, `TienIch=11`.
  - `POST /api/backup/create` → Tạo thành công `backup_20261209_214530.json` (`43,674` bytes, `12` collections, `82` bản ghi).
  - `POST /api/backup/restore/backup_20261209_214530.json?collection=TienIch` → `restored=True`, `restoredCollections=1`, `restoredDocuments=11` (khớp 100% dữ liệu gốc).
