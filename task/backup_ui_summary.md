# Tóm tắt bổ sung Backup & Restore trên giao diện Chủ trọ (Admin)

## 1. Các thay đổi đã thực hiện
- **Backend — [BackupController.cs](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/PhongTroAPI/PhongTroAPI/Controllers/BackupController.cs)** *(tạo mới)*
  - Bảo vệ bằng `[Authorize(Roles = "Admin,NguoiQuanLy")]`, lưu snapshot dạng `CanonicalExtendedJson` trong thư mục `backups/`.
  - 4 endpoint: `GET /api/backup/list`, `POST /api/backup/create`, `POST /api/backup/restore/{fileName}` (kèm đồng bộ lại Elasticsearch), `DELETE /api/backup/{fileName}`.
- **Frontend — [backup_service.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/services/backup_service.dart)** *(tạo mới)*
  - Kết nối `GET /api/backup/list`, `POST /api/backup/create`, `POST /api/backup/restore/{fileName}`, `DELETE /api/backup/{fileName}` kèm JWT token.
- **Frontend — [settings_screen.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/settings_screen.dart)** *(cập nhật)*
  - Giao diện **Cài đặt & Sao lưu** đồng bộ phong cách sáng của Admin (`#F8F7FA`, `#6D28D9`, `#F3E5F5`, `GoogleFonts.inter`), hiển thị trực tiếp số lượng collections & tổng bản ghi trong `TroSmartDB`, nút **`Tạo bản sao lưu ngay`**, danh sách các bản snapshot kèm nút **`Khôi phục`** (có dialog xác nhận) / **`Xóa`**, và nút **Đăng xuất**.
- **Cấu hình & Tài liệu:** Thêm `PhongTroAPI/PhongTroAPI/backups/` vào [.gitignore](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/.gitignore) và cập nhật [Architecture_system.md](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/Architecture_system.md).

## 2. Kết quả kiểm chứng
- `dotnet build PhongTroAPI\PhongTroAPI\PhongTroAPI.csproj --no-restore`: **Pass (`0 Error(s)`)**.
- `dart analyze lib/services/backup_service.dart lib/views/admin/settings_screen.dart`: **Pass (`No issues found!`)**.
- Deploy `BackupController.cs` lên VPS `100.90.128.5`: `dotnet build` đạt `0 Error(s)`, `trosmart-api.service` trạng thái `active`.
- Kiểm thử live trên `http://100.90.128.5:5137`:
  - `GET /api/backup/list` trả về `db=TroSmartDB`, `cols=12`, `docs=82`.
  - `POST /api/backup/create` tạo thành công `backup_20261209_205700.json` (`42.7 KB`, `12` collections, `82` bản ghi) và hiển thị lại trong `GET /api/backup/list`.
