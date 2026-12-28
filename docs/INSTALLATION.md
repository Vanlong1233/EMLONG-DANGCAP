# Cài đặt và kiểm soát quyền

Lưu bản dự phòng place. Dùng tệp cài như README hoặc đồng bộ default.project.json qua Rojo trong bản sao thử nghiệm. Không đồng bộ demo.project.json vào bản đồ đang vận hành. Dùng một cách cài để tránh nhân đôi script.

Trong Studio mọi người chơi thử được cấp quyền. Ở game đã phát hành, chỉ chủ game cá nhân được tự cấp. Với game nhóm hoặc danh sách quản trị viên, thêm Script sau vào ServerScriptService, thay 123456 bằng UserId được cấp phép.

```luau
local Players = game:GetService("Players")
local admins = {[123456] = true}
local function authorize(player)
    if admins[player.UserId] then player:SetAttribute("EmlongAllowed", true) end
end
Players.PlayerAdded:Connect(authorize)
for _, player in Players:GetPlayers() do authorize(player) end
```

Đặt thuộc tính Boolean **EmlongPvP** trên Workspace thành true trước khi khởi động máy chủ nếu game cho phép đấu người chơi. Studio bật PvP khi thử nghiệm. Game phát hành mặc định tắt PvP. Đồng đội không nhận sát thương từ Xung lam. Gắn tag EmlongDummy cho NPC luyện tập có Humanoid và HumanoidRootPart. Người quan sát có thêm EmlongSpectator=true không được bắn. Thu hồi quyền bằng EmlongAllowed=false từ máy chủ.

## Build từ source

Cần Rojo 7.8, Luau CLI, Lune, StyLua và Selene. Từ thư mục gốc chạy:

```sh
mkdir build
rojo build demo.project.json -o build/EMLONG-DANGCAP.rbxlx
rojo build installer.project.json -o build/EMLONG.rbxm
luau tests/run.luau
lune run tests/package.luau
stylua --check src demo installer tests
selene src demo installer
```

Kiểm thử bản sao riêng bằng Start Server với ít nhất hai người trước khi Publish to Roblox. Kiểm tra quyền trên máy chủ mới. Gỡ bằng cách xóa đúng ba thư mục Emlong, EmlongClient, EmlongServer đã cài và module EMLONG trong ServerStorage.
