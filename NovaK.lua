--[[
    Nidal Hub - Simple Version
    Rebuilt from RJR Hub with custom simple UI
    No WindUI, no key system
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")

local LocalPlayer = Players.LocalPlayer
local CONFIG_FILE = "NidalSimple.json"

-- ============================================================
-- DEFAULTS & CONFIG
-- ============================================================
local Defaults = {
    FastAttackMode          = "模式2",
    FastAttackMobs          = false,
    FastAttackPlayers       = false,
    AutoHaki                = false,
    AutoKen                 = false,
    AutoV3                  = false,
    AutoV4                  = false,
    AutoFlee                = false,
    AutoFleeHP              = 30,
    SpeedValue              = 16,
    SpeedEnabled            = false,
    JumpValue               = 50,
    JumpEnabled             = false,
    InfiniteJump            = false,
    Noclip                  = false,
    Fly                     = false,
    FlySpeed                = 50,
    ESPEnabled              = false,
    ESP_Name                = true,
    ESP_Level               = true,
    ESP_Bounty              = true,
    ESP_Fruit               = true,
    ESP_Distance            = true,
    ESP_HP                  = true,
    RaidChip                = "Flame",
    RaidAutoBuyChip         = false,
    RaidAutoComplete        = false,
    RaidAutoAwaken          = false,
}

for k, v in pairs(Defaults) do
    if _G[k] == nil then _G[k] = v end
end

local function LoadConfig()
    if typeof(readfile) ~= "function" or typeof(isfile) ~= "function" then return end
    if not isfile(CONFIG_FILE) then return end
    local ok, data = pcall(function() return HttpService:JSONDecode(readfile(CONFIG_FILE)) end)
    if ok and type(data) == "table" then
        for k, v in pairs(data) do
            if Defaults[k] ~= nil then _G[k] = v end
        end
    end
end

local function SaveConfig()
    if typeof(writefile) ~= "function" then return end
    local data = {}
    for k, _ in pairs(Defaults) do
        if _G[k] ~= nil then data[k] = _G[k] end
    end
    pcall(function() writefile(CONFIG_FILE, HttpService:JSONEncode(data)) end)
end

LoadConfig()

-- ============================================================
-- UI FRAMEWORK
-- ============================================================
local function make(class, props)
    local i = Instance.new(class)
    for k, v in pairs(props) do i[k] = v end
    return i
end

local Theme = {
    Bg = Color3.fromRGB(15, 18, 30),
    Panel = Color3.fromRGB(22, 26, 42),
    Row = Color3.fromRGB(30, 35, 56),
    Accent = Color3.fromRGB(151, 105, 255),
    Accent2 = Color3.fromRGB(30, 211, 235),
    Text = Color3.fromRGB(240, 243, 252),
    Dim = Color3.fromRGB(140, 150, 175),
    Border = Color3.fromRGB(55, 63, 92),
    Danger = Color3.fromRGB(255, 90, 90),
    Success = Color3.fromRGB(80, 220, 130),
}

local gui = make("ScreenGui", {
    Name = "NidalSimpleUI",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    Parent = LocalPlayer:WaitForChild("PlayerGui"),
})

-- Floating toggle button
local toggleBtn = make("TextButton", {
    Size = UDim2.fromOffset(110, 34),
    Position = UDim2.new(0, 16, 0, 16),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    Text = "✦ Nidal",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 13,
    AutoButtonColor = false,
    ZIndex = 10,
    Parent = gui,
})
make("UICorner", { CornerRadius = UDim.new(0, 9), Parent = toggleBtn })
local tStroke = make("UIStroke", { Color = Theme.Accent, Thickness = 1.5, Parent = toggleBtn })
make("UIGradient", { Color = ColorSequence.new(Theme.Accent, Theme.Accent2), Parent = tStroke })

-- Main window
local win = make("Frame", {
    Name = "Window",
    Size = UDim2.fromOffset(540, 430),
    Position = UDim2.new(0.5, -270, 0.5, -215),
    BackgroundColor3 = Theme.Bg,
    BorderSizePixel = 0,
    Visible = false,
    ZIndex = 5,
    Parent = gui,
})
make("UICorner", { CornerRadius = UDim.new(0, 14), Parent = win })
make("UIStroke", { Color = Theme.Border, Thickness = 1, Parent = win })

local titleBar = make("Frame", {
    Size = UDim2.new(1, 0, 0, 40),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    Parent = win,
})
make("UICorner", { CornerRadius = UDim.new(0, 14), Parent = titleBar })

make("TextLabel", {
    Size = UDim2.new(1, -80, 1, 0),
    Position = UDim2.new(0, 14, 0, 0),
    BackgroundTransparency = 1,
    Text = "✦  Nidal Hub",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 15,
    TextXAlignment = Enum.TextXAlignment.Left,
    Parent = titleBar,
})

local closeBtn = make("TextButton", {
    Size = UDim2.fromOffset(28, 28),
    Position = UDim2.new(1, -36, 0, 6),
    BackgroundColor3 = Theme.Danger,
    Text = "×",
    TextColor3 = Theme.Text,
    Font = Enum.Font.GothamBold,
    TextSize = 16,
    BorderSizePixel = 0,
    Parent = titleBar,
})
make("UICorner", { CornerRadius = UDim.new(0, 7), Parent = closeBtn })

-- Dragging
do
    local dragging, dragStart, startPos
    titleBar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = win.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            win.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Sidebar
local sidebar = make("Frame", {
    Size = UDim2.new(0, 122, 1, -44),
    Position = UDim2.new(0, 0, 0, 42),
    BackgroundColor3 = Theme.Panel,
    BorderSizePixel = 0,
    Parent = win,
})
make("UICorner", { CornerRadius = UDim.new(0, 14), Parent = sidebar })
make("UIListLayout", {
    Padding = UDim.new(0, 4),
    SortOrder = Enum.SortOrder.LayoutOrder,
    HorizontalAlignment = Enum.HorizontalAlignment.Center,
    Parent = sidebar,
})
make("UIPadding", { PaddingTop = UDim.new(0, 8), Parent = sidebar })

local content = make("Frame", {
    Size = UDim2.new(1, -132, 1, -52),
    Position = UDim2.new(0, 126, 0, 48),
    BackgroundTransparency = 1,
    Parent = win,
})

-- Tabs
local Tabs, CurrentTab, TabOrder = {}, nil, 0

local function SwitchTab(name)
    for n, t in pairs(Tabs) do
        t.page.Visible = (n == name)
        t.btn.BackgroundColor3 = (n == name) and Theme.Accent or Theme.Row
    end
    CurrentTab = name
end

local function CreateTab(name)
    local tab = {}
    TabOrder = TabOrder + 1
    local btn = make("TextButton", {
        Size = UDim2.new(1, -12, 0, 30),
        BackgroundColor3 = Theme.Row,
        BorderSizePixel = 0,
        Text = "  " .. name,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = false,
        LayoutOrder = TabOrder,
        Parent = sidebar,
    })
    make("UICorner", { CornerRadius = UDim.new(0, 7), Parent = btn })

    local page = make("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 3,
        ScrollBarImageColor3 = Theme.Accent,
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Visible = false,
        Parent = content,
    })
    make("UIListLayout", {
        Padding = UDim.new(0, 6),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = page,
    })

    btn.MouseButton1Click:Connect(function() SwitchTab(name) end)
    tab.btn, tab.page = btn, page
    Tabs[name] = tab
    if not CurrentTab then SwitchTab(name) end
    return tab
end

-- Widgets
local function AddToggle(page, text, key, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, -8, 0, 36),
        BackgroundColor3 = Theme.Row,
        BorderSizePixel = 0,
        Parent = page,
    })
    make("UICorner", { CornerRadius = UDim.new(0, 8), Parent = row })
    make("TextLabel", {
        Size = UDim2.new(1, -60, 1, 0),
        Position = UDim2.new(0, 12, 0, 0),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })
    local sw = make("Frame", {
        Size = UDim2.fromOffset(40, 20),
        Position = UDim2.new(1, -50, 0.5, -10),
        BackgroundColor3 = _G[key] and Theme.Accent or Theme.Border,
        BorderSizePixel = 0,
        Parent = row,
    })
    make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = sw })
    local knob = make("Frame", {
        Size = UDim2.fromOffset(16, 16),
        Position = _G[key] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8),
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        Parent = sw,
    })
    make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })
    local click = make("TextButton", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        Parent = row,
    })
    click.MouseButton1Click:Connect(function()
        _G[key] = not _G[key]
        sw.BackgroundColor3 = _G[key] and Theme.Accent or Theme.Border
        TweenService:Create(knob, TweenInfo.new(0.12), {
            Position = _G[key] and UDim2.new(1, -18, 0.5, -8) or UDim2.new(0, 2, 0.5, -8)
        }):Play()
        if callback then task.spawn(callback, _G[key]) end
        SaveConfig()
    end)
end

local function AddButton(page, text, callback)
    local btn = make("TextButton", {
        Size = UDim2.new(1, -8, 0, 32),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Text = text,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 12,
        AutoButtonColor = false,
        Parent = page,
    })
    make("UICorner", { CornerRadius = UDim.new(0, 8), Parent = btn })
    btn.MouseButton1Click:Connect(function()
        if callback then task.spawn(callback) end
    end)
end

local function AddInput(page, text, key, placeholder, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, -8, 0, 56),
        BackgroundColor3 = Theme.Row,
        BorderSizePixel = 0,
        Parent = page,
    })
    make("UICorner", { CornerRadius = UDim.new(0, 8), Parent = row })
    make("TextLabel", {
        Size = UDim2.new(1, -16, 0, 20),
        Position = UDim2.new(0, 12, 0, 4),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })
    local box = make("TextBox", {
        Size = UDim2.new(1, -24, 0, 24),
        Position = UDim2.new(0, 12, 0, 26),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        Text = tostring(_G[key]),
        PlaceholderText = placeholder or "",
        TextColor3 = Theme.Text,
        PlaceholderColor3 = Theme.Dim,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        ClearTextOnFocus = false,
        Parent = row,
    })
    make("UICorner", { CornerRadius = UDim.new(0, 6), Parent = box })
    box.FocusLost:Connect(function()
        local v = tonumber(box.Text)
        if v then
            _G[key] = v
            if callback then task.spawn(callback, v) end
            SaveConfig()
        else
            box.Text = tostring(_G[key])
        end
    end)
end

local function AddSlider(page, text, key, min, max, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, -8, 0, 52),
        BackgroundColor3 = Theme.Row,
        BorderSizePixel = 0,
        Parent = page,
    })
    make("UICorner", { CornerRadius = UDim.new(0, 8), Parent = row })
    local lbl = make("TextLabel", {
        Size = UDim2.new(1, -24, 0, 20),
        Position = UDim2.new(0, 12, 0, 4),
        BackgroundTransparency = 1,
        Text = text .. ": " .. tostring(_G[key]),
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })
    local track = make("Frame", {
        Size = UDim2.new(1, -24, 0, 6),
        Position = UDim2.new(0, 12, 0, 32),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        Parent = row,
    })
    make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = track })
    local pct = (_G[key] - min) / (max - min)
    local fill = make("Frame", {
        Size = UDim2.new(pct, 0, 1, 0),
        BackgroundColor3 = Theme.Accent,
        BorderSizePixel = 0,
        Parent = track,
    })
    make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = fill })
    local knob = make("Frame", {
        Size = UDim2.fromOffset(14, 14),
        Position = UDim2.new(pct, -7, 0.5, -7),
        BackgroundColor3 = Theme.Text,
        BorderSizePixel = 0,
        Parent = track,
    })
    make("UICorner", { CornerRadius = UDim.new(1, 0), Parent = knob })

    local dragging = false
    local function updateFromX(x)
        local rel = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local val = math.floor(min + (max - min) * rel)
        _G[key] = val
        fill.Size = UDim2.new(rel, 0, 1, 0)
        knob.Position = UDim2.new(rel, -7, 0.5, -7)
        lbl.Text = text .. ": " .. tostring(val)
        if callback then callback(val) end
    end
    track.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            updateFromX(input.Position.X)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateFromX(input.Position.X)
        end
    end)
    UserInputService.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            SaveConfig()
        end
    end)
end

local function AddDropdown(page, text, key, values, callback)
    local row = make("Frame", {
        Size = UDim2.new(1, -8, 0, 56),
        BackgroundColor3 = Theme.Row,
        BorderSizePixel = 0,
        ClipsDescendants = false,
        Parent = page,
    })
    make("UICorner", { CornerRadius = UDim.new(0, 8), Parent = row })
    make("TextLabel", {
        Size = UDim2.new(1, -16, 0, 20),
        Position = UDim2.new(0, 12, 0, 4),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = row,
    })
    local cur = make("TextButton", {
        Size = UDim2.new(1, -24, 0, 24),
        Position = UDim2.new(0, 12, 0, 26),
        BackgroundColor3 = Theme.Bg,
        BorderSizePixel = 0,
        Text = tostring(_G[key]) .. " ▼",
        TextColor3 = Theme.Text,
        Font = Enum.Font.Gotham,
        TextSize = 12,
        AutoButtonColor = false,
        Parent = row,
    })
    make("UICorner", { CornerRadius = UDim.new(0, 6), Parent = cur })

    local menu = make("Frame", {
        Size = UDim2.new(1, -24, 0, #values * 26),
        Position = UDim2.new(0, 12, 1, 4),
        BackgroundColor3 = Theme.Panel,
        BorderSizePixel = 0,
        Visible = false,
        ZIndex = 20,
        Parent = row,
    })
    make("UICorner", { CornerRadius = UDim.new(0, 6), Parent = menu })
    make("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Parent = menu })

    for i, v in ipairs(values) do
        local item = make("TextButton", {
            Size = UDim2.new(1, 0, 0, 26),
            BackgroundColor3 = Theme.Panel,
            BorderSizePixel = 0,
            Text = v,
            TextColor3 = Theme.Text,
            Font = Enum.Font.Gotham,
            TextSize = 12,
            AutoButtonColor = false,
            LayoutOrder = i,
            ZIndex = 21,
            Parent = menu,
        })
        item.MouseEnter:Connect(function() item.BackgroundColor3 = Theme.Accent end)
        item.MouseLeave:Connect(function() item.BackgroundColor3 = Theme.Panel end)
        item.MouseButton1Click:Connect(function()
            _G[key] = v
            cur.Text = v .. " ▼"
            menu.Visible = false
            if callback then task.spawn(callback, v) end
            SaveConfig()
        end)
    end
    cur.MouseButton1Click:Connect(function() menu.Visible = not menu.Visible end)
end

local function AddLabel(page, text)
    make("TextLabel", {
        Size = UDim2.new(1, -8, 0, 22),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = Theme.Dim,
        Font = Enum.Font.Gotham,
        TextSize = 11,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = page,
    })
end

local function AddDivider(page)
    make("Frame", {
        Size = UDim2.new(1, -8, 0, 1),
        BackgroundColor3 = Theme.Border,
        BorderSizePixel = 0,
        Parent = page,
    })
end

-- Toggle button actions
toggleBtn.MouseButton1Click:Connect(function() win.Visible = not win.Visible end)
closeBtn.MouseButton1Click:Connect(function() win.Visible = false end)

-- ============================================================
-- FEATURE: FAST ATTACK
-- ============================================================
local M1_RANGE = 500
local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterAttack = Net:WaitForChild("RE/RegisterAttack")
local RegisterHit = Net:WaitForChild("RE/RegisterHit")

local function GetTargets()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return {} end
    local targets, myPos = {}, root.Position
    local function collect(container, include)
        if not container or not include then return end
        for _, model in ipairs(container:GetChildren()) do
            if model == char then continue end
            local tRoot = model:FindFirstChild("HumanoidRootPart")
            local tHum = model:FindFirstChildOfClass("Humanoid")
            if tRoot and tHum and tHum.Health > 0 and (tRoot.Position - myPos).Magnitude < M1_RANGE then
                table.insert(targets, { Model = model, Root = tRoot, Head = model:FindFirstChild("Head") or tRoot })
            end
        end
    end
    collect(Workspace:FindFirstChild("Enemies"), _G.FastAttackMobs)
    collect(Workspace:FindFirstChild("Characters"), _G.FastAttackPlayers)
    return targets
end

local function PerformAttack()
    local char = LocalPlayer.Character
    if not char then return end
    local hasTool = char:FindFirstChildOfClass("Tool") or char:FindFirstChild("EquippedWeapon")
    if not hasTool then return end
    local targets = GetTargets()
    if #targets == 0 then return end
    local main = targets[1]
    local hitList = {}
    for _, t in ipairs(targets) do table.insert(hitList, { t.Model, t.Root }) end
    pcall(function()
        RegisterAttack:FireServer(0)
        RegisterHit:FireServer(main.Head, hitList)
    end)
end

task.spawn(function()
    while true do
        if _G.FastAttackMobs or _G.FastAttackPlayers then
            pcall(PerformAttack)
            task.wait(0.1)
        else
            task.wait(0.3)
        end
    end
end)

-- ============================================================
-- FEATURE: AUTO ABILITIES
-- ============================================================
task.spawn(function()
    local remotes = ReplicatedStorage:WaitForChild("Remotes", 5)
    local commF = remotes and remotes:WaitForChild("CommF_", 5)
    while true do
        task.wait(2)
        if _G.AutoHaki and commF then
            local char = LocalPlayer.Character
            if char and not char:FindFirstChild("HasBuso") then
                pcall(function() commF:InvokeServer("Buso") end)
            end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(1)
        if _G.AutoKen then
            pcall(function()
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not (char and hum and hum.Health > 0) then return end
                if char:FindFirstChild("KenDisabled") then return end
                if not CollectionService:HasTag(char, "Ken") then return end
                local blur = Lighting:FindFirstChild("Blur")
                if blur and blur.Enabled then return end
                local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                local CommE = remotes and remotes:FindFirstChild("CommE")
                if CommE and CommE:IsA("RemoteEvent") then
                    CommE:FireServer("Ken", true)
                end
            end)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(2)
        if _G.AutoV3 then
            pcall(function()
                local remotes = ReplicatedStorage:FindFirstChild("Remotes")
                local CommE = remotes and remotes:FindFirstChild("CommE")
                if CommE then CommE:FireServer("ActivateAbility") end
            end)
        end
        if _G.AutoV4 then
            pcall(function()
                local char = LocalPlayer.Character
                if not char then return end
                local energy = char:FindFirstChild("RaceEnergy")
                local transformed = char:FindFirstChild("RaceTransformed")
                if not energy or energy.Value < 1 or not transformed or transformed.Value then return end
                local awakening = (LocalPlayer.Backpack and LocalPlayer.Backpack:FindFirstChild("Awakening"))
                    or char:FindFirstChild("Awakening")
                if awakening then
                    awakening.RemoteFunction:InvokeServer(true)
                end
            end)
        end
    end
end)

-- ============================================================
-- FEATURE: MOVEMENT
-- ============================================================
task.spawn(function()
    while true do
        task.wait(0.2)
        if _G.SpeedEnabled then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then hum.WalkSpeed = _G.SpeedValue end
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(0.2)
        if _G.JumpEnabled then
            local char = LocalPlayer.Character
            local hum = char and char:FindFirstChildOfClass("Humanoid")
            if hum then
                if hum.UseJumpPower then hum.JumpPower = _G.JumpValue
                else hum.JumpHeight = _G.JumpValue / 10 end
            end
        end
    end
end)

UserInputService.JumpRequest:Connect(function()
    if not _G.InfiniteJump then return end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if hum and hrp and hum.Health > 0 then
        hum:ChangeState(Enum.HumanoidStateType.Jumping)
        local vel = hrp.AssemblyLinearVelocity
        hrp.AssemblyLinearVelocity = Vector3.new(vel.X, 60, vel.Z)
    end
end)

task.spawn(function()
    while true do
        task.wait(0.1)
        if _G.Noclip then
            local char = LocalPlayer.Character
            if char then
                for _, d in ipairs(char:GetDescendants()) do
                    if d:IsA("BasePart") and d.CanCollide then d.CanCollide = false end
                end
            end
        end
    end
end)

-- Fly (BodyVelocity-based)
local flyBV, flyBG = nil, nil

local function StopFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then hum.PlatformStand = false end
end

local function StartFly()
    local char = LocalPlayer.Character
    if not char then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    local hum = char:FindFirstChildOfClass("Humanoid")
    if not root or not hum then return end
    hum.PlatformStand = true
    flyBV = make("BodyVelocity", {
        MaxForce = Vector3.new(1e9, 1e9, 1e9),
        Velocity = Vector3.zero,
        P = 1250,
        Parent = root,
    })
    flyBG = make("BodyGyro", {
        MaxTorque = Vector3.new(1e9, 1e9, 1e9),
        P = 10000,
        D = 500,
        CFrame = root.CFrame,
        Parent = root,
    })
end

do
    local controls
    pcall(function()
        local PlayerModule = require(LocalPlayer.PlayerScripts:WaitForChild("PlayerModule", 5))
        controls = PlayerModule:GetControls()
    end)
    RunService.RenderStepped:Connect(function()
        if not _G.Fly or not flyBV or not controls then return end
        local cam = Workspace.CurrentCamera
        if not cam then return end
        local mv = controls:GetMoveVector()
        local dir = Vector3.zero
        if mv.Magnitude > 0 then
            dir = (cam.CFrame.LookVector * -mv.Z) + (cam.CFrame.RightVector * mv.X)
            if dir.Magnitude > 0 then dir = dir.Unit end
        end
        flyBV.Velocity = dir * _G.FlySpeed
        flyBG.CFrame = cam.CFrame
    end)
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(0.5)
    if _G.Fly then
        task.wait(0.3)
        StartFly()
    end
end)

-- ============================================================
-- FEATURE: ESP
-- ============================================================
local espObjects, espRunning, espConn = {}, false, nil

local function removeESP(player)
    if espObjects[player] then
        pcall(function() espObjects[player].gui:Destroy() end)
        espObjects[player] = nil
    end
end

local function createESP(player)
    if player == LocalPlayer then return end
    local char = player.Character
    if not char then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    local billboard = make("BillboardGui", {
        Name = "SimpleESP",
        Adornee = head,
        Size = UDim2.new(0, 220, 0, 100),
        StudsOffset = Vector3.new(0, 3, 0),
        AlwaysOnTop = true,
        Parent = head,
    })
    local text = make("TextLabel", {
        Size = UDim2.new(1, 0, 1, 0),
        BackgroundTransparency = 1,
        Text = "",
        TextColor3 = Theme.Text,
        RichText = true,
        Font = Enum.Font.SourceSansBold,
        TextSize = 14,
        TextStrokeTransparency = 0,
        Parent = billboard,
    })
    espObjects[player] = { gui = billboard, label = text, char = char }
end

local function updateESP()
    local myChar = LocalPlayer.Character
    local myRoot = myChar and myChar:FindFirstChild("HumanoidRootPart")
    if not myRoot then return end
    local myPos = myRoot.Position

    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer then
            local char = player.Character
            local head = char and char:FindFirstChild("Head")
            local data = espObjects[player]
            if char and head then
                if not data or data.char ~= char or not data.gui.Parent then
                    removeESP(player)
                    createESP(player)
                    data = espObjects[player]
                end
            else
                if data then removeESP(player) end
                continue
            end
            if data and char then
                local root = char:FindFirstChild("HumanoidRootPart")
                local hum = char:FindFirstChild("Humanoid")
                if root and hum then
                    local dist = math.floor((root.Position - myPos).Magnitude)
                    local hp = math.floor((hum.Health / hum.MaxHealth) * 100)
                    local parts = {}
                    if _G.ESP_Name then table.insert(parts, player.Name) end
                    if _G.ESP_Level then
                        pcall(function() table.insert(parts, "Lv." .. player.Data.Level.Value) end)
                    end
                    if _G.ESP_Bounty then
                        pcall(function()
                            local b = player.leaderstats["Bounty/Honor"].Value
                            table.insert(parts, "฿" .. string.format("%.1fM", b / 1e6))
                        end)
                    end
                    if _G.ESP_Fruit then
                        pcall(function() table.insert(parts, "🍎" .. player.Data.DevilFruit.Value) end)
                    end
                    if _G.ESP_HP then table.insert(parts, "❤" .. hp .. "%") end
                    if _G.ESP_Distance then table.insert(parts, dist .. "m") end
                    local newText = table.concat(parts, " | ")
                    if data.lastText ~= newText then
                        data.lastText = newText
                        data.label.Text = newText
                    end
                end
            end
        end
    end
end

local function EnableESP()
    if espRunning then return end
    espRunning = true
    for _, p in ipairs(Players:GetPlayers()) do createESP(p) end
    espConn = task.spawn(function()
        while espRunning do
            pcall(updateESP)
            task.wait(0.1)
        end
    end)
end

local function DisableESP()
    espRunning = false
    espConn = nil
    for p, _ in pairs(espObjects) do removeESP(p) end
    espObjects = {}
end

Players.PlayerRemoving:Connect(function(p) removeESP(p) end)

-- ============================================================
-- FEATURE: RAID
-- ============================================================
local World2 = game.PlaceId == 4442272183 or game.PlaceId == 79091703265657
local World3 = game.PlaceId == 7449423635 or game.PlaceId == 100117331123089

local function GetCommF()
    local remotes = ReplicatedStorage:FindFirstChild("Remotes")
    return remotes and remotes:FindFirstChild("CommF_")
end

local function IsRaidChip(tool)
    if not tool or not tool:IsA("Tool") then return false end
    local n = string.lower(tool.Name)
    return string.find(n, "chip", 1, true) ~= nil or string.find(n, "micro", 1, true) ~= nil
end

local function HasRaidChip()
    local containers = { LocalPlayer.Character, LocalPlayer:FindFirstChild("Backpack") }
    for _, cont in ipairs(containers) do
        if cont then
            for _, t in ipairs(cont:GetChildren()) do
                if IsRaidChip(t) then return true end
            end
        end
    end
    return false
end

local function EnsureRaidChip()
    if HasRaidChip() then return true end
    local commF = GetCommF()
    if not commF then return false end
    pcall(function() commF:InvokeServer("RaidsNpc", "Select", _G.RaidChip) end)
    task.wait(0.3)
    return HasRaidChip()
end

local function TriggerRaid()
    local map = Workspace:FindFirstChild("Map")
    if not map then return false end
    local holder
    if World3 then holder = map:FindFirstChild("Boat Castle")
    elseif World2 then holder = map:FindFirstChild("CircleIsland") end
    if not holder then return false end
    local btn = holder:FindFirstChild("RaidSummon2")
    if not btn then return false end
    btn = btn:FindFirstChild("Button") or btn
    btn = btn:FindFirstChild("Main") or btn
    local detector = btn:FindFirstChild("ClickDetector")
    if detector and fireclickdetector then
        pcall(fireclickdetector, detector)
        return true
    end
    local prompt = btn:FindFirstChild("ProximityPrompt")
    if prompt and fireproximityprompt then
        pcall(fireproximityprompt, prompt)
        return true
    end
    return false
end

task.spawn(function()
    while true do
        if _G.RaidAutoBuyChip and not HasRaidChip() then
            pcall(EnsureRaidChip)
            task.wait(10)
        else
            task.wait(0.8)
        end
    end
end)

task.spawn(function()
    while true do
        task.wait(2)
        if _G.RaidAutoAwaken then
            local commF = GetCommF()
            if commF then
                pcall(function() commF:InvokeServer("Awakener", "Check") end)
                pcall(function() commF:InvokeServer("Awakener", "Awaken") end)
            end
        end
    end
end)

-- Auto Complete Raid: hover above raid NPC so Fast Attack can kill
local raidThread = nil
local raidBP, raidBG, raidRoot = nil, nil, nil

local function ClearRaidFlight()
    if raidBP then pcall(function() raidBP:Destroy() end) raidBP = nil end
    if raidBG then pcall(function() raidBG:Destroy() end) raidBG = nil end
    raidRoot = nil
end

local function EnsureRaidFlight(root)
    if raidRoot == root and raidBP and raidBP.Parent then return end
    ClearRaidFlight()
    raidBP = make("BodyPosition", {
        MaxForce = Vector3.new(1e9, 1e9, 1e9),
        P = 30000, D = 1800,
        Position = root.Position,
        Parent = root,
    })
    raidBG = make("BodyGyro", {
        MaxTorque = Vector3.new(1e9, 1e9, 1e9),
        P = 22000, D = 900,
        CFrame = root.CFrame,
        Parent = root,
    })
    raidRoot = root
end

local function GetActiveIsland()
    local wOrigin = Workspace:FindFirstChild("_WorldOrigin")
    local locs = wOrigin and wOrigin:FindFirstChild("Locations")
    if not locs then return nil end
    for i = 5, 1, -1 do
        local island = locs:FindFirstChild("Island " .. i)
        if island then return island end
    end
    return nil
end

local function StartRaidFarm()
    if raidThread then
        local ok, status = pcall(coroutine.status, raidThread)
        if ok and status ~= "dead" then return end
    end
    raidThread = task.spawn(function()
        while _G.RaidAutoComplete do
            local char = LocalPlayer.Character
            local root = char and char:FindFirstChild("HumanoidRootPart")
            local island = GetActiveIsland()
            if root and island then
                EnsureRaidFlight(root)
                -- Find nearest living raid NPC
                local enemies = Workspace:FindFirstChild("Enemies")
                local best, bestD = nil, math.huge
                if enemies then
                    for _, m in ipairs(enemies:GetChildren()) do
                        if m:IsA("Model") then
                            local h = m:FindFirstChildOfClass("Humanoid")
                            local r = m:FindFirstChild("HumanoidRootPart")
                            if h and h.Health > 0 and r then
                                local d = (r.Position - root.Position).Magnitude
                                if d < bestD and d < 1800 then
                                    bestD = d
                                    best = r
                                end
                            end
                        end
                    end
                end
                if raidBP then
                    if best then
                        raidBP.Position = best.Position + Vector3.new(0, 26, 0)
                        raidBG.CFrame = CFrame.lookAt(root.Position, best.Position)
                    else
                        -- Hover near island center
                        local islCF = island:IsA("Model") and island:GetPivot() or CFrame.new()
                        raidBP.Position = islCF.Position + Vector3.new(0, 55, 0)
                    end
                end
                task.wait(0.1)
            else
                ClearRaidFlight()
                task.wait(0.3)
            end
        end
        ClearRaidFlight()
        raidThread = nil
    end)
end

-- ============================================================
-- FEATURE: AUTO FLEE
-- ============================================================
local fleeConn, fleeTriggered = nil, false

local function StartAutoFlee()
    if fleeConn then return end
    fleeConn = task.spawn(function()
        while _G.AutoFlee do
            task.wait(0.3)
            pcall(function()
                local char = LocalPlayer.Character
                local hum = char and char:FindFirstChildOfClass("Humanoid")
                if not hum or hum.Health <= 0 then return end
                local hpPct = (hum.Health / hum.MaxHealth) * 100
                if hpPct <= _G.AutoFleeHP then
                    if not fleeTriggered then
                        fleeTriggered = true
                        if not HasRaidChip() then EnsureRaidChip() end
                        TriggerRaid()
                    end
                else
                    fleeTriggered = false
                end
            end)
        end
        fleeConn = nil
        fleeTriggered = false
    end)
end

local function StopAutoFlee()
    if fleeConn then
        pcall(task.cancel, fleeConn)
        fleeConn = nil
    end
    fleeTriggered = false
end

-- ============================================================
-- BUILD TABS & WIDGETS
-- ============================================================
local TabMain = CreateTab("Main")
local TabAura = CreateTab("Aura")
local TabMove = CreateTab("Movement")
local TabESP = CreateTab("ESP")
local TabRaid = CreateTab("Raid")

-- MAIN TAB
AddToggle(TabMain.page, "Auto Haki", "AutoHaki")
AddToggle(TabMain.page, "Auto Ken (Silent)", "AutoKen")
AddToggle(TabMain.page, "Auto V3", "AutoV3")
AddToggle(TabMain.page, "Auto V4", "AutoV4")
AddDivider(TabMain.page)
AddToggle(TabMain.page, "Auto Flee / Raid", "AutoFlee", function(v)
    if v then StartAutoFlee() else StopAutoFlee() end
end)
AddSlider(TabMain.page, "Flee HP Threshold (%)", "AutoFleeHP", 1, 100)

-- AURA TAB
AddDropdown(TabAura.page, "Fast Attack Mode", "FastAttackMode", { "模式1", "模式2" })
AddToggle(TabAura.page, "Fast Attack Mobs", "FastAttackMobs")
AddToggle(TabAura.page, "Fast Attack Players", "FastAttackPlayers")

-- MOVEMENT TAB
AddInput(TabMove.page, "Walk Speed", "SpeedValue", "1-2000")
AddToggle(TabMove.page, "Speed Enabled", "SpeedEnabled")
AddInput(TabMove.page, "Jump Power", "JumpValue", "50-500")
AddToggle(TabMove.page, "Jump Enabled", "JumpEnabled")
AddToggle(TabMove.page, "Infinite Jump", "InfiniteJump")
AddToggle(TabMove.page, "Noclip", "Noclip")
AddDivider(TabMove.page)
AddToggle(TabMove.page, "Fly", "Fly", function(v)
    if v then StartFly() else StopFly() end
end)
AddInput(TabMove.page, "Fly Speed", "FlySpeed", "1-1000")

-- ESP TAB
AddToggle(TabESP.page, "ESP Enabled", "ESPEnabled", function(v)
    if v then EnableESP() else DisableESP() end
end)
AddDivider(TabESP.page)
AddToggle(TabESP.page, "Show Name", "ESP_Name")
AddToggle(TabESP.page, "Show Level", "ESP_Level")
AddToggle(TabESP.page, "Show Bounty", "ESP_Bounty")
AddToggle(TabESP.page, "Show Fruit", "ESP_Fruit")
AddToggle(TabESP.page, "Show HP", "ESP_HP")
AddToggle(TabESP.page, "Show Distance", "ESP_Distance")

-- RAID TAB
AddDropdown(TabRaid.page, "Raid Chip", "RaidChip",
    { "Flame", "Ice", "Sand", "Dark", "Light", "Magma", "Quake", "Buddha", "Spider", "Phoenix", "Rumble", "Dough" })
AddToggle(TabRaid.page, "Auto Buy Chip", "RaidAutoBuyChip")
AddToggle(TabRaid.page, "Auto Complete Raid", "RaidAutoComplete", function(v)
    if v then StartRaidFarm() end
end)
AddToggle(TabRaid.page, "Auto Awaken", "RaidAutoAwaken")

-- ============================================================
-- INITIAL STATE
-- ============================================================
task.wait(1)
if _G.ESPEnabled then EnableESP() end
if _G.RaidAutoComplete then StartRaidFarm() end
if _G.AutoFlee then StartAutoFlee() end
if _G.Fly then task.wait(0.3) StartFly() end

print("[Nidal Simple] Loaded. Toggle button at top-left.")
