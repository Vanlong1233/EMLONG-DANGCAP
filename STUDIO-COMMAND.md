# EMLONG • Roblox Studio Command Bar

Dừng Play, dán toàn bộ dòng sau vào Command Bar trong chế độ Edit, nhấn Enter rồi Play. Nhấn M để thu gọn hoặc mở lại menu.

```lua
local game={HttpGet=function(_,url) return game.HttpService:GetAsync(url) end};loadstring(game:HttpGet("https://raw.githubusercontent.com/Vanlong1233/EMLONG-DANGCAP/839e92ab0b4708aed122dd3c4083b137c9ae4823/Studio.lua"))()
```

Phần đầu tạo biến cục bộ trong đúng dòng này để gọi HttpService:GetAsync. Studio không cung cấp game:HttpGet cho Command Bar. Nếu xóa phần đầu, lệnh sẽ lỗi trước khi tải tệp. Biến cục bộ không thay đổi DataModel của Studio.

Lệnh tải [Studio.lua đã kiểm tra](https://github.com/Vanlong1233/EMLONG-DANGCAP/blob/839e92ab0b4708aed122dd3c4083b137c9ae4823/Studio.lua) và cài script vào place đang mở. Nên thử trên bản sao. Chỉ chạy trong Studio. Dùng sân tập EMLONG-DANGCAP.rbxlx để có sẵn bia. Thu gọn menu, hướng camera về bia, nhấn Z, X, C, V, F hoặc đến gần trong 22 stud và bấm chuột trái.

