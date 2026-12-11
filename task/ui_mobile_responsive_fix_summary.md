# Tóm tắt sửa lỗi hiển thị UI đa kích thước điện thoại (Phương án A)

## 1. Nguyên nhân gốc (màn hình Tạo tài khoản mới)
- Trên thiết bị `SM-G990U3` (~`360dp`), card trắng trong [register_screen.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/auth/register_screen.dart) có tổng padding ngang `96dp` (`24*2` ngoài + `24*2` trong card), khiến mỗi nút chọn vai trò (`Khách Thuê` / `Quản Lý`) chỉ còn ~`120dp` bề rộng bên trong. Nội dung `Icon(24) + SizedBox(8) + "Khách Thuê"` (~`128dp`) vượt quá bề rộng khả dụng gây lỗi `RIGHT OVERFLOWED BY 7.6 PIXELS`.
- Kiểm tra toàn bộ codebase cũng phát hiện các điểm `Row` không bọc co giãn, `GridView` có `childAspectRatio` hơi dẹt, `Dialog`/`BottomSheet` thiếu `SingleChildScrollView` khi mở bàn phím, và `AppBar`/`BottomNav` thiếu giới hạn `textScaler` / `SafeArea` trên màn hình `320dp–430dp+`.

## 2. Các nhóm thay đổi đã áp dụng (37 files UI + 1 file test)

### Nhóm 1: Toàn cục & Dùng chung (5 files)
- [main.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/main.dart): Kẹp `MediaQuery.textScaler` trong `0.85 – 1.1` tại `MaterialApp.builder`.
- [user_app_bar.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/widgets/common/user/user_app_bar.dart): Bọc `title` bằng `FittedBox(fit: BoxFit.scaleDown)`, thu gọn `maxWidth` pill tên user `140 -> 105` và padding ngang `14 -> 10`.
- [custom_app_bar.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/widgets/common/admin/custom_app_bar.dart): Bọc `title` bằng `FittedBox(fit: BoxFit.scaleDown)`.
- [custom_bottom_navigation.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/widgets/common/admin/custom_bottom_navigation.dart): Bọc `SafeArea(top: false)` cho thanh điều hướng dưới, giảm padding ngang `24 -> 16`, và bọc từng mục trong `Expanded` + `FittedBox(fit: BoxFit.scaleDown)`.
- [change_password_dialog.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/widgets/common/change_password_dialog.dart): Bật `scrollable: true` trên `AlertDialog` và đổi `SizedBox(width: 380)` thành `ConstrainedBox(maxWidth: 380)`.

### Nhóm 2: Auth (3 files)
- [register_screen.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/auth/register_screen.dart): Sửa `_buildRoleSelector` (khoảng cách `16 -> 12`, thêm padding ngang `8`, bọc `Row` mỗi nút bằng `FittedBox(fit: BoxFit.scaleDown)`, `Icon` size `20`, `SizedBox(width: 6)`), bọc `Flexible` cho nhãn `"VAI TRÒ TÀI KHOẢN"` và các `_buildInputField`, bọc `Expanded` cho tiêu đề header, đổi `Row` link đăng nhập thành `Wrap`.
- [login_screen.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/auth/login_screen.dart): Đổi dòng `"Nhớ thiết bị / Quên mật khẩu?"` và link `"Đăng ký ngay"` sang `Wrap`, chuyển `_buildHeader` dùng `SafeArea(bottom: false)`, và bọc `_buildQuickLoginBtn` / `_buildSocialBtn` bằng `FittedBox(fit: BoxFit.scaleDown)`.
- [role_selection_screen.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/auth/role_selection_screen.dart): Bọc nội dung chính trong `Center(child: SingleChildScrollView(...))`.

### Nhóm 3: Khách thuê — User (13 files)
- [UR_TrangChu.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_TrangChu.dart)
- [UR_ChiTietPhong.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_ChiTietPhong.dart)
- [UR_ChiTietHoaDon.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_ChiTietHoaDon.dart)
- [UR_DatLichXemPhong.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_DatLichXemPhong.dart)
- [UR_Frofile.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_Frofile.dart)
- [UR_HopDong.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_HopDong.dart)
- [UR_KyHopDongOnline.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_KyHopDongOnline.dart)
- [UR_LichSuXemPhong.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_LichSuXemPhong.dart)
- [UR_OGhep.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_OGhep.dart)
- [UR_ThongKe.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_ThongKe.dart)
- [UR_VietQRPage.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/user/UR_VietQRPage.dart)
- [issue_reporting_widgets.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/widgets/user/issue_reporting_widgets.dart)
- [payment_widgets.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/widgets/user/payment_widgets.dart)

### Nhóm 4: Quản lý — Admin (16 files)
- [admin_profile_screen.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/admin_profile_screen.dart)
- [AD_TrangChu.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_TrangChu.dart)
- [AD_QLHopDong.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_QLHopDong.dart)
- [AD_EditHopDong.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_EditHopDong.dart)
- [AD_GiaHanHopDong.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_GiaHanHopDong.dart)
- [AD_QLHoSo.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_QLHoSo.dart)
- [AD_AddLich.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_AddLich.dart)
- [AD_EditLich.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_EditLich.dart)
- [AD_DeleteLich.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_DeleteLich.dart)
- [AD_ThemHoaDon.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_ThemHoaDon.dart)
- [AD_SuaHoaDon.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_SuaHoaDon.dart)
- [AD_DuyetThanhToan.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_DuyetThanhToan.dart)
- [AD_ThongBao.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/views/admin/AD_ThongBao.dart)
- [incident_management_widgets.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/widgets/admin/incident_management_widgets.dart)
- [invoice_detail_widgets.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/widgets/admin/invoice_detail_widgets.dart)
- [utility_management_widgets.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/widgets/admin/utility_management_widgets.dart)

## 3. Kết quả kiểm tra
- `flutter analyze --no-pub` (toàn dự án sau chỉnh sửa chính): 0 lỗi biên dịch (`error`).
- `flutter analyze --no-pub lib/views/auth/register_screen.dart lib/views/auth/login_screen.dart lib/widgets/common/admin/custom_bottom_navigation.dart test/mobile_responsive_test.dart`: 0 `error`, 0 `warning` (chỉ có 7 `info` có sẵn về `withOpacity` / `use_build_context_synchronously` / `use_super_parameters`).
- `flutter test --no-pub test/mobile_responsive_test.dart`: **32/32 tests passed** trên các màn hình `320x568`, `360x800`, `430x932` với `textScale` `1.0`, `1.3` và `1.5` (kẹp về `1.1`).
