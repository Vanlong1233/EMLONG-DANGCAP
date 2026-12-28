# Gắn kỹ năng của game vào EMLONG 3.1

## Bộ mẫu

Mở EMLONG-DANGCAP.rbxlx, bấm Play và Áp dụng. Nhấn M thu gọn. Z/X/C/V/F dùng năm đạn thẳng khác nhau. Chuột trái đánh thường trong 22 stud. Thiết bị cảm ứng có nút riêng. Không cần bật ESP hay dùng Q. Trong tab Kỹ năng, Chỉ hướng chỉ điều khiển phần minh họa.

| Phím | Tên | Sát thương | Tầm (stud) | Hồi (giây) | Năng lượng |
|---|---|---:|---:|---:|---:|
| Z | Xung lam | 20 | 180 | 1,2 | 12 |
| X | Tia tím | 15 | 200 | 0,8 | 9 |
| C | Cầu băng | 28 | 140 | 2,4 | 18 |
| V | Sao băng | 40 | 165 | 4 | 26 |
| F | Chớp bạc | 18 | 240 | 1,5 | 10 |
| M1 | Đánh thường | 10 | 22 | 0,42 | 0 |

Bộ mẫu dùng src/shared/Rules.luau làm danh mục. Chỉ kỹ năng có mode="Straight" và damage là số hữu hạn lớn hơn 0 được chọn mục tiêu. Mỗi lần bấm, bộ chọn tính lại danh sách theo camera, FOV và tầm riêng của chiêu. Tầm cài đặt chung vẫn là giới hạn trên. Tăng lên 240 stud để tận dụng toàn bộ tầm F. Không dự đoán vị trí tương lai. Mục tiêu có thể né.

## Khi game có sẵn điều khiển

Đặt thuộc tính Boolean ExternalControls = true trên ReplicatedStorage.Emlong trước khi chạy. Việc này tắt các nút và phím mẫu. Gắn hàm sau vào đoạn chuẩn bị bắn của LocalScript của game. Lấy bảng skill từ danh mục kỹ năng của game. Nếu không có mục tiêu, giữ hướng gốc. Skill không gây sát thương vẫn hoạt động theo logic cũ.

```luau
local function directionForSkill(skill, origin, original)
    local pg = game.Players.LocalPlayer:FindFirstChildOfClass("PlayerGui")
    local gui = pg and pg:FindFirstChild("EmlongDashboard")
    local query = gui and gui:FindFirstChild("AimForSkill")
    if not query then return original end
    local model, point = query:Invoke(skill)
    if not model or not point or not point:IsDescendantOf(model) then return original end
    local target = if point:IsA("Attachment") then point.WorldPosition else point.Position
    local delta = target - origin
    if delta.Magnitude < 0.001 or delta.Magnitude > skill.range then return original end
    return delta.Unit
end
```

Dữ liệu ví dụ cho một chiêu gây sát thương là `{mode="Straight", damage=20, range=180}`. Truyền kết quả directionForSkill vào luồng bắn hiện có. Máy chủ game phải tính lại sát thương, tầm, hồi chiêu và va chạm. Không nhận kết quả trúng do máy khách cung cấp. Các loại hồi máu, buff, dịch chuyển và kỹ năng chưa khai báo giữ nguyên hành vi. Đây là tích hợp cho game có source. Không tự dò hay sửa kỹ năng ở game khác.
