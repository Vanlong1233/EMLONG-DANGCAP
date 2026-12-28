# Báo cáo kiểm thử 3.0.0

Đã chạy trên máy phát triển:

- Luau CLI đạt 40 kiểm tra trong tests/run.luau. Bao gồm bộ lọc, chọn gần tâm, hòa điểm, khóa, đổi FOV, cấu hình, di trú, điều kiện từ chối kỹ năng, giới hạn tần suất, bước bay và dọn Scope.
- Selene 0 lỗi, 0 cảnh báo cho src, demo và installer. StyLua đạt kiểm tra định dạng.
- Rojo build thành công hai gói. Lune đọc lại cả hai, so khớp mã các module và biên dịch 23 bản script bên trong. Đây là phép kiểm tra cấu trúc.
- Chromium chạy bảng HTML ở chiều rộng 1280 và 375 px. Đã thử đổi phong cách, lưu, tải lại, hủy, thu gọn, mở lại và từ chối HEX sai.

Chưa chạy được phiên Roblox Studio hay máy chủ đã phát hành. Chưa đo FPS, bộ nhớ hoặc độ trễ. Chưa xác nhận hiệu ứng, va chạm, đồng bộ và lưu thật trong engine.

## Quy trình kiểm thử tiếp

1. Play Solo, dùng Q với từng bia. Kiểm tra bia sau vật cản. Di chuyển ngang và chờ hồi sinh.
2. Bật ESP, đổi điểm ngắm, thu gọn, khôi phục, đóng và nhấn M mười lần. Kiểm tra chỉ có một EmlongDashboard và không còn Visuals khi đóng.
3. Start Server và hai client. Thử cùng đội và khác đội, chết, hồi sinh, thoát, khóa và thu hồi quyền.
4. Thử máy chủ riêng với tài khoản có quyền và không quyền. Kiểm tra lưu lại sau khi vào phiên mới. Chỉ thử public khi chủ game cho phép.
