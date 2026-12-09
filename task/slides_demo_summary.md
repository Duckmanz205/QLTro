# Bộ 3 Slide Giới Thiệu Video Demo — TroSmart (Multi-Model NoSQL)

## 1. Danh sách sản phẩm đã tạo trong `task/`
1. **[slides_demo_trosmart.html](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/task/slides_demo_trosmart.html)** — Bộ slide tương tác tỷ lệ 16:9 (`1920×1080`), đúng phong cách gradient xanh cyan–tím (`#72D1F7` → `#7C65F6`) theo 2 mẫu cậu gửi:
   - **Slide 1 (Giới thiệu):** Tiêu đề 2 dòng `TROSMART / QUẢN LÝ PHÒNG TRỌ`, pill môn học, khung thông tin nhóm + công nghệ (**bấm trực tiếp vào `[Mã nhóm]` và tên/MSSV từng thành viên để sửa ngay trên trình duyệt**, tự lưu vào `localStorage`), cùng sàn lưới phối cảnh 3D ở cạnh dưới.
   - **Slide 2 (Kiến trúc & 4 hệ NoSQL):** Luồng `App Flutter ➔ ASP.NET Core 8 Web API ➔ Docker Compose` và 4 thẻ gradient cho **MongoDB 6.0**, **Redis 7.2**, **Elasticsearch 8.10**, **Neo4j 5.12** kèm hình trang trí đồ thị nút–cạnh.
   - **Slide 3 (Kết luận):** Bố cục 3 thẻ gradient chuẩn mẫu cho **Kết quả đạt được**, **Hạn chế hiện tại** và **Hướng phát triển**.
2. **[TroSmart_Demo_Slides.pptx](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/task/TroSmart_Demo_Slides.pptx)** — File PowerPoint 16:9 widescreen đóng gói sẵn 3 slide độ phân giải Full HD (`1920×1080`).
3. **3 ảnh Full HD (`1920×1080` PNG):** [slide_1.png](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/task/slide_1.png), [slide_2.png](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/task/slide_2.png), [slide_3.png](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/task/slide_3.png) (tiện chèn trực tiếp vào CapCut hoặc xem trước).

## 2. Cách sử dụng nhanh khi quay video
- **Cách 1 (Khuyên dùng — sắc nét nhất & sửa được tên thành viên):** Mở [slides_demo_trosmart.html](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/task/slides_demo_trosmart.html) bằng Chrome/Edge → bấm sửa trực tiếp `[Mã nhóm]` và tên/MSSV ở Slide 1 → nhấn **`F11`** (hoặc nút `Toàn màn hình`) → dùng phím **`←` / `→`** hoặc bấm thanh menu trên cùng để chuyển slide khi quay. Muốn xuất PDF thì nhấn **`Ctrl + P`** (chọn Save as PDF, Margins: None).
- **Cách 2:** Mở trực tiếp [TroSmart_Demo_Slides.pptx](file:///t:/OneDrive/Backup/My_Document/N4_HK1_NoSQL/QLTro/task/TroSmart_Demo_Slides.pptx) bằng PowerPoint / Google Slides, hoặc kéo 3 file ảnh `.png` vào CapCut làm intro/outro cho video demo.

## 3. Kiểm chứng đã chạy
- Headless Chrome render 3 ảnh `slide_1.png`, `slide_2.png`, `slide_3.png` kích thước chuẩn `(1920, 1080) RGB` và đã kiểm tra trực quan từng ảnh (không tràn chữ, dấu tiếng Việt sắc nét).
- Kiểm tra toàn vẹn file PowerPoint `TroSmart_Demo_Slides.pptx` bằng Python `zipfile.ZipFile.testzip()` trả về `None` (18 file thành phần, dung lượng ~1.37 MB).
