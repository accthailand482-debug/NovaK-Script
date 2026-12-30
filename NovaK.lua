--// ============================================================
--// NOVAK HUB — BLOX FRUITS (Loader-Compatible Edition)
--// Tự chứa hoàn toàn, không thư viện ngoài, tương thích mobile
--// ============================================================

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--// Lấy container an toàn cho mobile (Arceus X, Delta, Fluxus...)
local function GetParent()
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end

--// TẠO GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NovaK_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GetParent()

--// BIẾN TRẠNG THÁI
local NovaK = {
    AutoDungeon = false,
    AutoKey = false,
    AutoChest = false,
    AutoBoss = false,
    AutoV4 = false,
    AutoKen = false,
    AutoBuso = false,
}

--// NÚT NỔI MỞ MENU
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.new(0, 55, 0, 55)
ToggleBtn.Position = UDim2.new(1, -65, 0, 60)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
ToggleBtn.BackgroundTransparency = 0.1
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Text = "N"
ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
ToggleBtn.TextSize = 26
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Parent = ScreenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = ToggleBtn

--// KHUNG CHÍNH
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 260, 0, 380)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = MainFrame

--// TIÊU ĐỀ (kéo được bằng cảm ứng)
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 38)
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
Title.BorderSizePixel = 0
Title.Text = "NovaK"
Title.TextColor3 = Color3.fromRGB(0, 255, 150)
Title.TextSize = 20
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = Title

--// KÉO KHUNG
local dragging = false
local dragStart = nil
local startPos = nil

local function onInputBegan(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end

local function onInputChanged(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end

Title.InputBegan:Connect(onInputBegan)
game:GetService("UserInputService").InputChanged:Connect(onInputChanged)

--// NÚT MỞ/ĐÓNG MENU
local menuOpen = false
ToggleBtn.Activated:Connect(function()
    menuOpen = not menuOpen
    MainFrame.Visible = menuOpen
    ToggleBtn.Text = menuOpen and "X" or "N"
end)

--// HÀM TẠO NÚT TOGGLE
local function CreateToggle(name, yPos, callback)
    local Btn = Instance.new("TextButton")
    Btn.Name = name
    Btn.Size = UDim2.new(1, -20, 0, 40)
    Btn.Position = UDim2.new(0, 10, 0, yPos)
    Btn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    Btn.BorderSizePixel = 0
    Btn.Text = name .. "  •  OFF"
    Btn.TextColor3 = Color3.fromRGB(210, 210, 210)
    Btn.TextSize = 15
    Btn.Font = Enum.Font.Gotham
    Btn.Parent = MainFrame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = Btn

    local state = false
    Btn.Activated:Connect(function()
        state = not state
        Btn.Text = name .. "  •  " .. (state and "ON" or "OFF")
        Btn.BackgroundColor3 = state and Color3.fromRGB(0, 130, 90) or Color3.fromRGB(35, 35, 42)
        Btn.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(210, 210, 210)
        callback(state)
    end)
    return Btn
end

--// -------------------- TÍNH NĂNG --------------------

--// Auto Dungeon
CreateToggle("Auto Dungeon", 46, function(state)
    NovaK.AutoDungeon = state
    if state then
        task.spawn(function()
            while NovaK.AutoDungeon do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = LocalPlayer.Character.HumanoidRootPart
                    local found = false
                    for _, obj in pairs(workspace:GetDescendants()) do
                        if obj:IsA("Tool") and obj.Name:lower():find("key") then
                            hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                            found = true
                            task.wait(0.3)
                            break
                        elseif obj:IsA("Part") and obj.Name:lower():find("chest") then
                            hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                            found = true
                            task.wait(0.3)
                            break
                        end
                    end
                    if not found then
                        pcall(function()
                            ReplicatedStorage.Remotes.CommF_:InvokeServer("Dungeon", "Start")
                        end)
                    end
                end
                task.wait(0.5)
            end
        end)
    end
end)

--// Auto Key
CreateToggle("Auto Key", 90, function(state)
    NovaK.AutoKey = state
    if state then
        task.spawn(function()
            while NovaK.AutoKey do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = LocalPlayer.Character.HumanoidRootPart
                    for _, obj in pairs(workspace:GetDescendants()) do
                        if obj:IsA("Tool") and obj.Name:lower():find("key") then
                            hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                            task.wait(0.3)
                            break
                        end
                    end
                end
                task.wait(0.5)
            end
        end)
    end
end)

--// Auto Chest
CreateToggle("Auto Chest", 134, function(state)
    NovaK.AutoChest = state
    if state then
        task.spawn(function()
            while NovaK.AutoChest do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = LocalPlayer.Character.HumanoidRootPart
                    for _, obj in pairs(workspace:GetDescendants()) do
                        if obj:IsA("Part") and obj.Name:lower():find("chest") then
                            hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                            task.wait(0.3)
                            break
                        end
                    end
                end
                task.wait(0.5)
            end
        end)
    end
end)

--// Auto Boss
CreateToggle("Auto Boss", 178, function(state)
    NovaK.AutoBoss = state
    if state then
        task.spawn(function()
            while NovaK.AutoBoss do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = LocalPlayer.Character.HumanoidRootPart
                    for _, npc in pairs(workspace:GetDescendants()) do
                        if npc:IsA("Model") and npc:FindFirstChild("Humanoid") and npc.Name:lower():find("boss") then
                            local root = npc:FindFirstChild("HumanoidRootPart")
                            if root then
                                hrp.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0))
                                pcall(function()
                                    ReplicatedStorage.Remotes.CommF_:InvokeServer("Attack", npc.Name)
                                end)
                                break
                            end
                        end
                    end
                end
                task.wait(0.3)
            end
        end)
    end
end)

--// Auto V4
CreateToggle("Auto V4", 222, function(state)
    NovaK.AutoV4 = state
    if state then
        task.spawn(function()
            while NovaK.AutoV4 do
                pcall(function()
                    ReplicatedStorage.Remotes.CommE:FireServer("RaceV4", true)
                end)
                task.wait(1)
            end
        end)
    end
end)

--// Auto Ken
CreateToggle("Auto Ken", 266, function(state)
    NovaK.AutoKen = state
    if state then
        task.spawn(function()
            while NovaK.AutoKen do
                pcall(function()
                    ReplicatedStorage.Remotes.CommE:FireServer("Ken", true)
                end)
                task.wait(2)
            end
        end)
    end
end)

--// Auto Buso
CreateToggle("Auto Buso", 310, function(state)
    NovaK.AutoBuso = state
    if state then
        task.spawn(function()
            while NovaK.AutoBuso do
                pcall(function()
                    ReplicatedStorage.Remotes.CommE:FireServer("Buso", true)
                end)
                task.wait(2)
            end
        end)
    end
end)--// ============================================================
--// NOVAK HUB — BLOX FRUITS (Loader-Compatible Edition)
--// Tự chứa hoàn toàn, không thư viện ngoài, tương thích mobile
--// ============================================================

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--// Lấy container an toàn cho mobile (Arceus X, Delta, Fluxus...)
local function GetParent()
    if gethui then
        local ok, hui = pcall(gethui)
        if ok and hui then return hui end
    end
    local ok, cg = pcall(function() return game:GetService("CoreGui") end)
    if ok and cg then return cg end
    return LocalPlayer:WaitForChild("PlayerGui")
end

--// TẠO GUI
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "NovaK_GUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.IgnoreGuiInset = true
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = GetParent()

--// BIẾN TRẠNG THÁI
local NovaK = {
    AutoDungeon = false,
    AutoKey = false,
    AutoChest = false,
    AutoBoss = false,
    AutoV4 = false,
    AutoKen = false,
    AutoBuso = false,
}

--// NÚT NỔI MỞ MENU
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.new(0, 55, 0, 55)
ToggleBtn.Position = UDim2.new(1, -65, 0, 60)
ToggleBtn.BackgroundColor3 = Color3.fromRGB(25, 25, 30)
ToggleBtn.BackgroundTransparency = 0.1
ToggleBtn.BorderSizePixel = 0
ToggleBtn.Text = "N"
ToggleBtn.TextColor3 = Color3.fromRGB(0, 255, 150)
ToggleBtn.TextSize = 26
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.Parent = ScreenGui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = ToggleBtn

--// KHUNG CHÍNH
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 260, 0, 380)
MainFrame.Position = UDim2.new(0.5, -130, 0.5, -190)
MainFrame.BackgroundColor3 = Color3.fromRGB(18, 18, 22)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, 10)
mainCorner.Parent = MainFrame

--// TIÊU ĐỀ (kéo được bằng cảm ứng)
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 38)
Title.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
Title.BorderSizePixel = 0
Title.Text = "NovaK"
Title.TextColor3 = Color3.fromRGB(0, 255, 150)
Title.TextSize = 20
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, 10)
titleCorner.Parent = Title

--// KÉO KHUNG
local dragging = false
local dragStart = nil
local startPos = nil

local function onInputBegan(input)
    if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end

local function onInputChanged(input)
    if dragging and (input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseMovement) then
        local delta = input.Position - dragStart
        MainFrame.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end

Title.InputBegan:Connect(onInputBegan)
game:GetService("UserInputService").InputChanged:Connect(onInputChanged)

--// NÚT MỞ/ĐÓNG MENU
local menuOpen = false
ToggleBtn.Activated:Connect(function()
    menuOpen = not menuOpen
    MainFrame.Visible = menuOpen
    ToggleBtn.Text = menuOpen and "X" or "N"
end)

--// HÀM TẠO NÚT TOGGLE
local function CreateToggle(name, yPos, callback)
    local Btn = Instance.new("TextButton")
    Btn.Name = name
    Btn.Size = UDim2.new(1, -20, 0, 40)
    Btn.Position = UDim2.new(0, 10, 0, yPos)
    Btn.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
    Btn.BorderSizePixel = 0
    Btn.Text = name .. "  •  OFF"
    Btn.TextColor3 = Color3.fromRGB(210, 210, 210)
    Btn.TextSize = 15
    Btn.Font = Enum.Font.Gotham
    Btn.Parent = MainFrame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = Btn

    local state = false
    Btn.Activated:Connect(function()
        state = not state
        Btn.Text = name .. "  •  " .. (state and "ON" or "OFF")
        Btn.BackgroundColor3 = state and Color3.fromRGB(0, 130, 90) or Color3.fromRGB(35, 35, 42)
        Btn.TextColor3 = state and Color3.fromRGB(255, 255, 255) or Color3.fromRGB(210, 210, 210)
        callback(state)
    end)
    return Btn
end

--// -------------------- TÍNH NĂNG --------------------

--// Auto Dungeon
CreateToggle("Auto Dungeon", 46, function(state)
    NovaK.AutoDungeon = state
    if state then
        task.spawn(function()
            while NovaK.AutoDungeon do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = LocalPlayer.Character.HumanoidRootPart
                    local found = false
                    for _, obj in pairs(workspace:GetDescendants()) do
                        if obj:IsA("Tool") and obj.Name:lower():find("key") then
                            hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                            found = true
                            task.wait(0.3)
                            break
                        elseif obj:IsA("Part") and obj.Name:lower():find("chest") then
                            hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                            found = true
                            task.wait(0.3)
                            break
                        end
                    end
                    if not found then
                        pcall(function()
                            ReplicatedStorage.Remotes.CommF_:InvokeServer("Dungeon", "Start")
                        end)
                    end
                end
                task.wait(0.5)
            end
        end)
    end
end)

--// Auto Key
CreateToggle("Auto Key", 90, function(state)
    NovaK.AutoKey = state
    if state then
        task.spawn(function()
            while NovaK.AutoKey do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = LocalPlayer.Character.HumanoidRootPart
                    for _, obj in pairs(workspace:GetDescendants()) do
                        if obj:IsA("Tool") and obj.Name:lower():find("key") then
                            hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                            task.wait(0.3)
                            break
                        end
                    end
                end
                task.wait(0.5)
            end
        end)
    end
end)

--// Auto Chest
CreateToggle("Auto Chest", 134, function(state)
    NovaK.AutoChest = state
    if state then
        task.spawn(function()
            while NovaK.AutoChest do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = LocalPlayer.Character.HumanoidRootPart
                    for _, obj in pairs(workspace:GetDescendants()) do
                        if obj:IsA("Part") and obj.Name:lower():find("chest") then
                            hrp.CFrame = CFrame.new(obj.Position + Vector3.new(0, 3, 0))
                            task.wait(0.3)
                            break
                        end
                    end
                end
                task.wait(0.5)
            end
        end)
    end
end)

--// Auto Boss
CreateToggle("Auto Boss", 178, function(state)
    NovaK.AutoBoss = state
    if state then
        task.spawn(function()
            while NovaK.AutoBoss do
                if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    local hrp = LocalPlayer.Character.HumanoidRootPart
                    for _, npc in pairs(workspace:GetDescendants()) do
                        if npc:IsA("Model") and npc:FindFirstChild("Humanoid") and npc.Name:lower():find("boss") then
                            local root = npc:FindFirstChild("HumanoidRootPart")
                            if root then
                                hrp.CFrame = CFrame.new(root.Position + Vector3.new(0, 3, 0))
                                pcall(function()
                                    ReplicatedStorage.Remotes.CommF_:InvokeServer("Attack", npc.Name)
                                end)
                                break
                            end
                        end
                    end
                end
                task.wait(0.3)
            end
        end)
    end
end)

--// Auto V4
CreateToggle("Auto V4", 222, function(state)
    NovaK.AutoV4 = state
    if state then
        task.spawn(function()
            while NovaK.AutoV4 do
                pcall(function()
                    ReplicatedStorage.Remotes.CommE:FireServer("RaceV4", true)
                end)
                task.wait(1)
            end
        end)
    end
end)

--// Auto Ken
CreateToggle("Auto Ken", 266, function(state)
    NovaK.AutoKen = state
    if state then
        task.spawn(function()
            while NovaK.AutoKen do
                pcall(function()
                    ReplicatedStorage.Remotes.CommE:FireServer("Ken", true)
                end)
                task.wait(2)
            end
        end)
    end
end)

--// Auto Buso
CreateToggle("Auto Buso", 310, function(state)
    NovaK.AutoBuso = state
    if state then
        task.spawn(function()
            while NovaK.AutoBuso do
                pcall(function()
                    ReplicatedStorage.Remotes.CommE:FireServer("Buso", true)
                end)
                task.wait(2)
            end
        end)
    end
end)
