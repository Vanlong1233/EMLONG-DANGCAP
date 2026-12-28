# Kiến trúc

- src/shared gồm Schema, Rules, Selection và Scope. Các hàm lựa chọn dùng pixel và stud riêng. Luật chơi được máy chủ đọc từ bản module của máy chủ.
- src/client tạo màn hình sau khi có quyền và nhận hồ sơ qua Channel. Visuals lọc theo camera, đội, giới hạn và vật che. Tối đa 64 ứng viên mỗi đợt, tối đa 20 đợt mỗi giây. Frame vòng FOV cập nhật theo camera. Khung dựa trên 8 đỉnh bounding box. Các hiệu ứng được giữ theo Model và xóa khi không còn hợp lệ.
- src/server nhận tên kỹ năng, model đích và tên điểm ngắm. Target kiểm tra model, quan hệ đội, tag, Humanoid. Máy chủ lấy vị trí, kiểm tra tầm nhìn, năng lượng, hồi chiêu và tần suất tối đa 8 yêu cầu/giây. Projectile dùng Spherecast trên từng bước và hủy khi va chạm, hết tầm hoặc hết thời gian.
- Server không thể xác thực tuyệt đối vị trí tâm camera của client. Lựa chọn gần tâm là chức năng giao diện. Server chỉ quyết định mục tiêu có hợp lệ trong thế giới game hay không.
- Scope giải phóng kết nối và đối tượng khi đóng. Bộ lắng nghe M và quyền tồn tại để mở lại. Đóng UI không hủy đạn đã phóng.
- Bản 3.1 có sáu hành động độc lập và BindableFunction AimForSkill để nối kỹ năng game. Xem SKILLS.md.

