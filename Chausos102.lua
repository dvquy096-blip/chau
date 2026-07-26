-- Dịch vụ hệ thống của Roblox
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local Players = game:GetService("Players")

-- Cấu hình giả lập (Bạn cần tạo các Folder này trong Workspace để code hoạt động)
local MonstersFolder = Workspace:FindFirstChild("Monsters") or Instance.new("Folder", Workspace)
MonstersFolder.Name = "Monsters"

local FruitsFolder = Workspace:FindFirstChild("Fruits") or Instance.new("Folder", Workspace)
FruitsFolder.Name = "Fruits"

---------------------------------------------------------
-- 1. CHỨC NĂNG ESP: LÀM NỔI BẬT VẬT THỂ (XUYÊN TƯỜNG)
---------------------------------------------------------
local function ApplyESP(object, color)
	if not object:FindFirstChild("ESPHighlight") then
		local highlight = Instance.new("Highlight")
		highlight.Name = "ESPHighlight"
		highlight.FillColor = color
		highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
		highlight.FillTransparency = 0.5
		highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop -- Nhìn xuyên vật cản
		highlight.Parent = object
	end
end

-- Tự động bật ESP khi có Trái cây hoặc Quái vật mới xuất hiện trong Folder
MonstersFolder.ChildAdded:Connect(function(monster)
	ApplyESP(monster, Color3.fromRGB(255, 0, 0)) -- Màu đỏ cho quái vật
end)

FruitsFolder.ChildAdded:Connect(function(fruit)
	ApplyESP(fruit, Color3.fromRGB(0, 255, 0)) -- Màu xanh lá cho trái cây
end)


---------------------------------------------------------
-- 2. CHỨC NĂNG TÌM ĐỐI TƯỢNG GẦN NHẤT (LOGIC FARM/PICKUP)
---------------------------------------------------------
local function GetClosestTarget(character, folder)
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart then return nil end

	local closestTarget = nil
	local maxDistance = math.huge -- Khởi tạo khoảng cách vô hạn

	for _, target in ipairs(folder:GetChildren()) do
		local targetRoot = target:FindFirstChild("HumanoidRootPart") or target:IsA("BasePart") and target
		if targetRoot then
			local distance = (rootPart.Position - targetRoot.Position).Magnitude
			if distance < maxDistance then
				maxDistance = distance
				closestTarget = targetRoot
			end
		end
	end
	return closestTarget
end


---------------------------------------------------------
-- 3. CHỨC NĂNG DI CHUYỂN MƯỢT MÀ (TWEEN MOVEMENT)
---------------------------------------------------------
local function TeleportToTarget(character, targetPart, speed)
	local rootPart = character:FindFirstChild("HumanoidRootPart")
	if not rootPart or not targetPart then return end

	local distance = (rootPart.Position - targetPart.Position).Magnitude
	local duration = distance / speed -- Tính thời gian di chuyển dựa trên tốc độ mong muốn

	local tweenInfo = TweenInfo.new(
		duration,
		Enum.EasingStyle.Linear, -- Di chuyển đều
		Enum.EasingDirection.Out
	)

	-- Chỉ thay đổi tọa độ CFrame để đưa nhân vật tới đích
	local tween = TweenService:Create(rootPart, tweenInfo, {CFrame = targetPart.CFrame})
	tween:Play()
	tween.Completed:Wait() -- Chờ cho đến khi nhân vật di chuyển tới nơi hoàn tất
end


---------------------------------------------------------
-- 4. VÒNG LẶP ĐIỀU KHIỂN CHÍNH (VẬN HÀNH THỬ NGHIỆM)
---------------------------------------------------------
-- Hàm này sẽ chạy liên tục để quét tìm trái cây trước, sau đó tới quái vật
local function StartAutomation(player)
	local character = player.Character or player.CharacterAdded:Wait()
	
	while task.wait(1) do
		local humanoid = character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then break end

		-- Ưu tiên 1: Kiểm tra xem có Trái cây trong Folder không để đi nhặt
		local closestFruit = GetClosestTarget(character, FruitsFolder)
		if closestFruit then
			print("Phát hiện vật phẩm! Đang di chuyển đến nhặt...")
			TeleportToTarget(character, closestFruit, 50) -- Tốc độ 50 studs/s
			task.wait(0.5)
			
		else
			-- Ưu tiên 2: Nếu không có trái cây, tìm quái vật gần nhất để "farm"
			local closestMonster = GetClosestTarget(character, MonstersFolder)
			if closestMonster then
				print("Đang tiếp cận mục tiêu farm: " .. closestMonster.Parent.Name)
				TeleportToTarget(character, closestMonster, 40)
				
				-- Tại đây bạn có thể thêm logic kích hoạt công cụ (Tool/Weapon) để tấn công
				task.wait(2) -- Giả lập thời gian xử lý quái vật
			end
		end
	end
end

-- Kích hoạt thử nghiệm khi có người chơi tham gia vào Server game của bạn
Players.PlayerAdded:Connect(function(player)
	player.CharacterAdded:Connect(function(character)
		task.wait(3) -- Chờ nhân vật tải xong hoàn toàn
		StartAutomation(player)
	end)
end)
