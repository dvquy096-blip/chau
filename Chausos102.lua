-- Dịch vụ hệ thống của Roblox
local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

-- Khởi tạo Giao diện (GUI)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "CustomLoaderGUI"
-- Tự động chèn vào PlayerGui của người chơi
screenGui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

-- Tạo Khung nền (Frame) cho Menu
local mainFrame = Instance.new("Frame")
mainFrame.Name = "MainFrame"
mainFrame.Size = UDim2.new(0, 200, 0, 100)
mainFrame.Position = UDim2.new(0.5, -100, 0.4, -50) -- Căn chính giữa màn hình
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true -- Cho phép người chơi di chuột để kéo thả Menu
mainFrame.Parent = screenGui

-- Bo góc cho Khung nền
local frameCorner = Instance.new("UICorner")
frameCorner.CornerRadius = UDim.new(0, 8)
frameCorner.Parent = mainFrame

-- Tạo Tiêu đề Menu (TextLabel)
local titleLabel = Instance.new("TextLabel")
titleLabel.Name = "TitleLabel"
titleLabel.Size = UDim2.new(1, 0, 0, 30)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "HỆ THỐNG MENU"
titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
titleLabel.TextSize = 14
titleLabel.Font = Enum.Font.SourceSansBold
titleLabel.Parent = mainFrame

-- Tạo Nút bấm kích hoạt (TextButton)
local actionButton = Instance.new("TextButton")
actionButton.Name = "ActionButton"
actionButton.Size = UDim2.new(0, 160, 0, 40)
actionButton.Position = UDim2.new(0.5, -80, 0.5, -10)
actionButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255) -- Màu xanh dương
actionButton.BorderSizePixel = 0
actionButton.Text = "KÍCH HOẠT SCRIPT"
actionButton.TextColor3 = Color3.fromRGB(255, 255, 255)
actionButton.TextSize = 14
actionButton.Font = Enum.Font.SourceSansBold
actionButton.Parent = mainFrame

-- Bo góc cho Nút bấm
local buttonCorner = Instance.new("UICorner")
buttonCorner.CornerRadius = UDim.new(0, 6)
buttonCorner.Parent = actionButton

-- Trạng thái kiểm soát để tránh người chơi bấm liên tục (Spam)
local isLoaded = false

-- Xử lý sự kiện khi click vào nút bấm
actionButton.MouseButton1Click:Connect(function()
	if isLoaded then 
		actionButton.Text = "ĐÃ KÍCH HOẠT TRƯỚC ĐÓ!"
		task.wait(1.5)
		actionButton.Text = "KÍCH HOẠT SCRIPT"
		return 
	end
	
	actionButton.Text = "ĐANG TẢI..."
	actionButton.BackgroundColor3 = Color3.fromRGB(100, 100, 100)

	-- Sử dụng pcall (Protected Call) để thực thi an toàn, không làm crash toàn bộ GUI nếu link lỗi
	local success, errorMessage = pcall(function()
		loadstring(game:HttpGet("https://githubusercontent.com"))()
	end)

	if success then
		isLoaded = true
		actionButton.Text = "TẢI THÀNH CÔNG!"
		actionButton.BackgroundColor3 = Color3.fromRGB(46, 204, 113) -- Đổi sang màu xanh lá
	else
		isLoaded = false
		actionButton.Text = "LỖI TẢI SCRIPT!"
		actionButton.BackgroundColor3 = Color3.fromRGB(231, 76, 60) -- Đổi sang màu đỏ
		warn("Lỗi thực thi mã nguồn: ", errorMessage)
		
		-- Khôi phục lại nút sau 2 giây để người dùng thử lại
		task.wait(2)
		actionButton.Text = "KÍCH HOẠT SCRIPT"
		actionButton.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
	end
end)
