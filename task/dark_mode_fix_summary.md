# Tóm tắt xử lý lỗi hiển thị Chế độ tối (Dark Mode) trên TroSmart

## 1. Nguyên nhân gốc rễ
- `MaterialApp` trong [main.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/main.dart) trước đây khai báo `darkTheme: AppTheme.darkTheme` nhưng không đặt `themeMode`, khiến Flutter tự động chuyển sang bảng màu tối khi điện thoại bật Dark Mode, trong khi các màn hình trong `lib/views/` hầu hết dùng màu nền sáng cố định (`Colors.white`, `#F8F9FA`, `#F7F7FA`) → gây lỗi chữ trắng trên nền trắng, hộp thoại/menu tối loang lổ.
- Ở tầng Android native, [values-night/styles.xml](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/android/app/src/main/res/values-night/styles.xml) sử dụng `Theme.Black.NoTitleBar` và chưa có thuộc tính `android:forceDarkAllowed="false"` (Android 10+ / Samsung One UI).

## 2. Các thay đổi đã thực hiện
- **[main.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/main.dart)**
  - Khóa `theme: AppTheme.lightTheme`, `darkTheme: AppTheme.lightTheme`, `themeMode: ThemeMode.light`.
  - Ép `platformBrightness: Brightness.light` trong `MediaQuery` builder.
  - Cấu hình `SystemUiOverlayStyle` sáng (`statusBarIconBrightness: Brightness.dark`, `systemNavigationBarColor: Colors.white`, `systemNavigationBarIconBrightness: Brightness.dark`) qua `SystemChrome.setSystemUIOverlayStyle` và `AnnotatedRegion`.
- **[app_theme.dart](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/lib/shared/app_theme.dart)**
  - Bổ sung cấu hình bề mặt sáng tường minh cho `AppTheme.lightTheme` (`scaffoldBackgroundColor`, `colorScheme.brightness = Brightness.light`, `dialogTheme`, `bottomSheetTheme`, `GoogleFonts.interTextTheme(ThemeData.light().textTheme)`).
- **Android Native Resources**
  - [values-night/styles.xml](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/android/app/src/main/res/values-night/styles.xml): Chuyển `LaunchTheme` và `NormalTheme` sang `Theme.Light.NoTitleBar`.
  - [values-v29/styles.xml](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/android/app/src/main/res/values-v29/styles.xml) *(mới)*: Thêm `<item name="android:forceDarkAllowed">false</item>` cho Android 10+.
  - [values-night-v29/styles.xml](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/trosmart/android/app/src/main/res/values-night-v29/styles.xml) *(mới)*: Giữ `Theme.Light.NoTitleBar` và tắt `android:forceDarkAllowed` khi hệ thống bật Dark Mode.

## 3. Kết quả kiểm chứng
- `flutter analyze --no-pub lib/main.dart lib/shared/app_theme.dart`: **Pass (`No issues found!`, exit code 0)**.
- `.\gradlew.bat :app:processDebugResources` trong `trosmart\android`: **Pass (`BUILD SUCCESSFUL`, exit code 0)**.
