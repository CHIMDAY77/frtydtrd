-- Dịch vụ
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local CoreGui = game:GetService("CoreGui")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

-- Cấu hình ESP
local Settings = {
    ESP_Players = false,
    ESP_Monster = false,
    ESP_Coins = false,
    MonsterPath = "Map.Lab.Interaction.MonsterB.Hitbox",
    CoinFolder = "Coins",
    -- Cấu hình màu sắc cho Player ESP (Style Oxen Hub)
    Color_Team = Color3.fromRGB(0, 255, 0),
    Color_Enemy = Color3.fromRGB(255, 0, 0),
    ShowName = true,
    ShowBox = true
}

-- Quản lý UI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FragidDuskMobileGUI_OxenMix"
pcall(function() ScreenGui.Parent = CoreGui end)

------------------------------------------------------
-- [PHẦN 1] HÀM HỖ TRỢ ESP NGƯỜI CHƠI (OXEN HUB STYLE)
------------------------------------------------------

local function IsTeam(player)
    if player.Team and LocalPlayer.Team then
        return player.Team == LocalPlayer.Team
    end
    return false
end

-- Logic tạo khung ESP (Code Oxen Hub)
local function CreatePlayerESP(char)
    local root = char:WaitForChild("HumanoidRootPart", 1)
    if not root then return end
    
    -- Xóa cũ nếu tồn tại
    if root:FindFirstChild("MobESP") then
        root.MobESP:Destroy()
    end
    
    -- Tạo Container
    local bb = Instance.new("BillboardGui")
    bb.Name = "MobESP"
    bb.Adornee = root
    bb.Size = UDim2.new(4, 0, 5.5, 0)
    bb.AlwaysOnTop = true
    bb.Parent = root
    
    -- Tạo Khung (Box)
    local frame = Instance.new("Frame", bb)
    frame.Name = "ESPFrame"
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundTransparency = 1
    
    local stroke = Instance.new("UIStroke", frame)
    stroke.Name = "ESPStroke"
    stroke.Thickness = 1.5
    stroke.Transparency = 0
    stroke.LineJoinMode = Enum.LineJoinMode.Miter
    
    -- Tạo Chữ (Name/Dist)
    local txt = Instance.new("TextLabel", bb)
    txt.Name = "ESPText"
    txt.Size = UDim2.new(1, 0, 0, 20)
    txt.Position = UDim2.new(0, 0, -0.25, 0)
    txt.BackgroundTransparency = 1
    txt.TextColor3 = Color3.new(1, 1, 1)
    txt.TextStrokeTransparency = 0
    txt.TextSize = 12 -- Tăng size chữ một chút cho mobile dễ đọc
    txt.Font = Enum.Font.GothamBold
    
    bb.Enabled = false 
end

-- Logic cập nhật ESP (Code Oxen Hub - Đã chỉnh sửa để dùng Settings nội bộ)
local function UpdatePlayerESP(player, char, dist, isEnemy)
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    
    local bb = root:FindFirstChild("MobESP")
    if not bb then 
        CreatePlayerESP(char)
        return 
    end
    
    -- Kiểm tra Master Switch
    if not Settings.ESP_Players then
        bb.Enabled = false
        return
    end
    
    bb.Enabled = true
    
    local txt = bb:FindFirstChild("ESPText")
    local frame = bb:FindFirstChild("ESPFrame")
    local stroke = frame and frame:FindFirstChild("ESPStroke")
    
    -- Xác định màu sắc
    local color = Settings.Color_Team
    if isEnemy then
        color = Settings.Color_Enemy
    end
    
    -- Cập nhật thuộc tính
    if txt then
        txt.Visible = Settings.ShowName
        txt.Text = string.format("%s\n[%dm]", player.Name, math.floor(dist))
        txt.TextColor3 = color
    end
    
    if stroke then
        stroke.Enabled = Settings.ShowBox
        stroke.Color = color
    end
end

------------------------------------------------------
-- [PHẦN 2] HÀM HỖ TRỢ ESP VẬT PHẨM (MONSTER/COIN - GIỮ NGUYÊN)
------------------------------------------------------
local ESP_Storage = Instance.new("Folder", CoreGui)
ESP_Storage.Name = "ESP_Item_Storage"

local function CreateItemESP(targetPart, text, color, showDist)
    if not targetPart then return end
    local existing = ESP_Storage:FindFirstChild(targetPart:GetDebugId())
    if existing then return existing end

    local box = Instance.new("Highlight")
    box.Name = targetPart:GetDebugId()
    box.Parent = ESP_Storage
    box.Adornee = targetPart
    box.FillColor = color
    box.OutlineColor = Color3.new(1,1,1)
    box.FillTransparency = 0.5
    box.OutlineTransparency = 0

    local bill = Instance.new("BillboardGui")
    bill.Parent = box
    bill.Adornee = targetPart
    bill.Size = UDim2.new(0, 100, 0, 50)
    bill.StudsOffset = Vector3.new(0, 3, 0)
    bill.AlwaysOnTop = true

    local label = Instance.new("TextLabel")
    label.Parent = bill
    label.Size = UDim2.new(1, 0, 1, 0)
    label.BackgroundTransparency = 1
    label.TextColor3 = color
    label.TextStrokeTransparency = 0
    label.Font = Enum.Font.Bold
    label.TextScaled = false
    label.TextSize = 14
    
    task.spawn(function()
        while targetPart and targetPart.Parent and box.Parent do
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                local dist = (LocalPlayer.Character.HumanoidRootPart.Position - targetPart.Position).Magnitude
                if showDist then
                    label.Text = text .. "\n[" .. math.floor(dist) .. "m]"
                else
                    label.Text = text
                end
            end
            task.wait(0.1)
        end
        box:Destroy()
    end)
    return box
end

------------------------------------------------------
-- [PHẦN 3] UI MOBILE (GIỮ NGUYÊN)
------------------------------------------------------
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Parent = ScreenGui
ToggleBtn.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
ToggleBtn.Position = UDim2.new(0.1, 0, 0.2, 0)
ToggleBtn.Size = UDim2.new(0, 50, 0, 50)
ToggleBtn.Font = Enum.Font.FredokaOne
ToggleBtn.Text = "MENU"
ToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ToggleBtn.TextSize = 14
ToggleBtn.AutoButtonColor = true
ToggleBtn.Style = Enum.ButtonStyle.RobloxRoundDefaultButton

-- Draggable Logic
local dragging, dragInput, dragStart, startPos
local function update(input)
    local delta = input.Position - dragStart
    ToggleBtn.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
end
ToggleBtn.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = ToggleBtn.Position
        input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
    end
end)
ToggleBtn.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then if dragging then update(input) end end
end)

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = ScreenGui
MainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
MainFrame.BorderSizePixel = 0
MainFrame.Position = UDim2.new(0.25, 0, 0.2, 0)
MainFrame.Size = UDim2.new(0, 200, 0, 220)
MainFrame.Visible = false 
MainFrame.Active = true

local Title = Instance.new("TextLabel")
Title.Parent = MainFrame
Title.BackgroundColor3 = Color3.fromRGB(0, 170, 255)
Title.Size = UDim2.new(1, 0, 0, 30)
Title.Font = Enum.Font.FredokaOne
Title.Text = "FRAGID DUSK"
Title.TextColor3 = Color3.WHITE
Title.TextSize = 18

local PaddingFrame = Instance.new("Frame")
PaddingFrame.Parent = MainFrame
PaddingFrame.BackgroundTransparency = 1
PaddingFrame.Position = UDim2.new(0, 10, 0, 40)
PaddingFrame.Size = UDim2.new(1, -20, 1, -40)

local ListLayout = Instance.new("UIListLayout")
ListLayout.Parent = PaddingFrame
ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
ListLayout.Padding = UDim.new(0, 10)

local function createButton(text, callback)
    local btn = Instance.new("TextButton")
    btn.Parent = PaddingFrame
    btn.Size = UDim2.new(1, 0, 0, 40)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.Font = Enum.Font.SourceSansBold
    btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(255, 100, 100)
    btn.TextSize = 18
    btn.AutoButtonColor = true
    
    local enabled = false
    btn.MouseButton1Click:Connect(function()
        enabled = not enabled
        if enabled then
            btn.Text = text .. ": ON"
            btn.TextColor3 = Color3.fromRGB(100, 255, 100)
        else
            btn.Text = text .. ": OFF"
            btn.TextColor3 = Color3.fromRGB(255, 100, 100)
        end
        callback(enabled)
    end)
end

ToggleBtn.MouseButton1Click:Connect(function() MainFrame.Visible = not MainFrame.Visible end)

-- NÚT 1: ESP PLAYERS (SỬ DỤNG LOGIC MỚI)
createButton("ESP Players", function(state)
    Settings.ESP_Players = state
    if not state then
        -- Tắt hết ESP Player khi bấm OFF
        for _, p in pairs(Players:GetPlayers()) do
            if p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character.HumanoidRootPart:FindFirstChild("MobESP") then
                p.Character.HumanoidRootPart.MobESP.Enabled = false
            end
        end
    end
end)

-- NÚT 2: ESP MONSTER
createButton("ESP Monster", function(state)
    Settings.ESP_Monster = state
    if not state then
        for _, v in pairs(ESP_Storage:GetChildren()) do
            if v:GetAttribute("Type") == "Monster" then v:Destroy() end
        end
    end
end)

-- NÚT 3: ESP COINS
createButton("ESP Coins", function(state)
    Settings.ESP_Coins = state
    if not state then
        for _, v in pairs(ESP_Storage:GetChildren()) do
            if v:GetAttribute("Type") == "Coin" then v:Destroy() end
        end
    end
end)

------------------------------------------------------
-- [PHẦN 4] MAIN LOOP (KẾT HỢP LOGIC)
------------------------------------------------------
RunService.RenderStepped:Connect(function()
    -- 1. Xử lý ESP Player (LOGIC OXEN HUB)
    if Settings.ESP_Players then
        for _, player in pairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                local char = player.Character
                if char then
                    local root = char:FindFirstChild("HumanoidRootPart")
                    local hum = char:FindFirstChild("Humanoid")
                    
                    if root and hum and hum.Health > 0 then
                        local dist = 9999
                        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                            dist = (root.Position - LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
                        end
                        
                        local isEnemy = not IsTeam(player)
                        
                        -- Gọi hàm UpdateESP từ đoạn code bạn cung cấp
                        UpdatePlayerESP(player, char, dist, isEnemy)
                    end
                end
            end
        end
    end

    -- 2. Xử lý ESP Monster (LOGIC CŨ)
    if Settings.ESP_Monster then
        local success, hitbox = pcall(function()
            return Workspace.Map.Lab.Interaction.MonsterB.Hitbox
        end)
        if success and hitbox then
            local esp = CreateItemESP(hitbox, "MONSTER!!!", Color3.fromRGB(255, 0, 0), true)
            if esp then esp:SetAttribute("Type", "Monster") end
        end
    end

    -- 3. Xử lý ESP Coins (LOGIC CŨ)
    if Settings.ESP_Coins then
        local coinFolder = Workspace:FindFirstChild(Settings.CoinFolder)
        if coinFolder then
            for _, coin in pairs(coinFolder:GetChildren()) do
                if coin.Name == "Money" and coin:FindFirstChild("Base") then
                    local esp = CreateItemESP(coin.Base, "Coin", Color3.fromRGB(255, 255, 0), false)
                    if esp then esp:SetAttribute("Type", "Coin") end
                end
            end
        end
    end
end)

-- Hook sự kiện khi người chơi mới vào (Để tạo ESP khung sẵn)
Players.PlayerAdded:Connect(function(p)
    p.CharacterAdded:Connect(function(c)
        task.wait(1)
        CreatePlayerESP(c)
    end)
end)

print("Script OxenHub Mix Mobile Loaded!")
