# EMLONG DANGCAP HIHI

Bộ hỗ trợ ngắm kỹ năng bằng Luau cho game Roblox do bạn quản trị. Phiên bản 3.1.0 thử nghiệm. Giao diện tiếng Việt, Cyberpunk Glass, gradient xanh dương–tím và 7 tab.

## Thử nhanh

Mở **EMLONG-DANGCAP.rbxlx** bằng Roblox Studio và nhấn Play. Chọn thiết kế rồi nhấn **Áp dụng**. Bản đồ có 5 bia, bia hồi sinh sau 3 giây. Nhấn **M** để thu gọn và hướng camera về bia. Nhấn **Z, X, C, V, F** để dùng chiêu hoặc **chuột trái** đánh thường. Trên thiết bị cảm ứng có nút riêng. Dấu **−** giữ nguyên các lựa chọn khi thu gọn. Dấu **×** đóng và xóa lớp hiển thị. Nhấn M để mở lại theo cài đặt đã lưu.

## Thêm vào game

Nhập **EMLONG.rbxm** vào Workspace khi đang ở chế độ Edit của Studio. Đảm bảo ModuleScript có tên EMLONG. Chạy trong Command Bar:

```luau
require(workspace.EMLONG).Install()
```

Bộ cài kiểm tra cả ba thư mục trước khi chép. Nếu đã có thư mục trùng tên, quá trình dừng. Bản cài chuyển module gốc sang ServerStorage. Không cần bật HTTP hoặc LoadStringEnabled. Xem [hướng dẫn cài](docs/INSTALLATION.md) để cấp quyền, bật PvP và build bằng Rojo.

## Cách chơi

- Chọn theo khoảng cách 2D tới tâm viewport. Bật khóa để giữ mục tiêu khi vẫn hợp lệ. Đường vàng nối tâm với mục tiêu, bật thêm Hướng từ nhân vật để minh họa đường bắn.
- [Danh mục chiêu và tích hợp game có sẵn](docs/SKILLS.md). Đạn đi thẳng theo hướng lúc bắn, có thể bị né hoặc chặn. Chỉ chiêu đạn thẳng có sát thương dương được hỗ trợ ngắm.
- Tab Người chơi bật viền, tên và khung. ESP mặc định tắt. Người chơi thông thường phải có tầm nhìn. Tab Cấu hình lưu hoặc xuất bản JSON.
- Bản demo cấp quyền cho người vào sân tập. Dùng bộ cài cho game thật để giữ chính sách quyền riêng.

[Thiết kế ngoại tuyến](design/index.html) · [Cấu hình](docs/CONFIGURATION.md) · [Kiến trúc](docs/ARCHITECTURE.md) · [Kiểm thử](docs/TESTING.md) · [Khắc phục lỗi](docs/TROUBLESHOOTING.md) · [Lịch sử](CHANGELOG.md)


