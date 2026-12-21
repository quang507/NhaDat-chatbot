Nyah Phú Định - Ứng Dụng Tương Tác Sơ Đồ Phân Lô
===================================================

Thư mục này chứa ứng dụng và công cụ để bật/tắt hiển thị các lô đất (51 lô) và xuất hình ảnh tự động.

1. BẢN ĐỒ TƯƠNG TÁC (Chạy trực tiếp trên trình duyệt):
   - Mở file 'index.html' bằng cách double-click vào nó (mở bằng Chrome, Edge, Cốc Cốc, Safari, v.v.).
   - Bạn có thể bật/tắt từng lô đất bằng cách nhấn trực tiếp vào lô đất đó trên hình, hoặc sử dụng bảng điều khiển bên trái.
   - Bạn có thể chọn nhanh tất cả lô, tắt tất cả, hoặc chọn theo loại Nhà mẫu (Fusion, Fusion MT, Cosmo, Signature).
   - Bạn có thể tùy chỉnh Độ mờ (Opacity) của các ô bị tắt, chọn Màu viền và Độ dày viền của ô được bật.
   - Nút 'Xuất hình hiện tại (PNG)': Tải ngay hình ảnh phân lô hiện tại với đúng trạng thái bạn đang chọn (độ phân giải siêu cao 3508 x 2481).
   - Nút 'Tải Trọn Bộ 51 Hình (ZIP)': Hệ thống sẽ tự động chạy ngầm, tạo ra 51 tấm ảnh (mỗi ảnh nổi bật 1 lô, các lô còn lại bị mờ đi) và nén thành file ZIP để bạn tải về.

2. CÔNG CỤ XUẤT 51 HÌNH BẰNG PYTHON (Độ nét thiết kế gốc):
   - Nếu máy bạn có cài đặt Python và thư viện PyMuPDF (fitz), bạn có thể chạy file 'export_all_plots.py'.
   - File này sẽ xuất trực tiếp 51 hình PNG độ nét gốc từ file PDF gốc của bạn vào thư mục 'highlighted_plots'.
   - Lệnh chạy:
     python export_all_plots.py
   - (Bạn có thể cài đặt thư viện cần thiết bằng lệnh: pip install pymupdf)
