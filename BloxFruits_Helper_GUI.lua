-- Blox Fruits Helper GUI (manual companion)
-- Safe companion interface: does not automate combat, movement, quests, or dungeon actions.
-- Intended for a Roblox Studio LocalScript in StarterPlayerScripts.
-- It can also be adapted as a personal checklist outside the game.

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("BloxFruitsHelper")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "BloxFruitsHelper"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Size = UDim2.fromOffset(270, 310)
frame.Position = UDim2.new(0, 18, 0.35, 0)
frame.BackgroundColor3 = Color3.fromRGB(17, 23, 36)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 12)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(55, 117, 190)
stroke.Thickness = 1.5
stroke.Parent = frame

local function label(text, size, pos, height, color)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Size = UDim2.new(1, -20, 0, height or 25)
    l.Position = pos
    l.Font = Enum.Font.GothamSemibold
    l.Text = text
    l.TextSize = size
    l.TextColor3 = color or Color3.fromRGB(235, 242, 255)
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = frame
    return l
end

label("BLOX FRUITS  •  HELPER", 15, UDim2.fromOffset(12, 10), 26, Color3.fromRGB(112, 183, 255))
label("Manual farming & dungeon checklist", 10, UDim2.fromOffset(12, 36), 18, Color3.fromRGB(160, 176, 198))

local status = label("Status: Ready", 12, UDim2.fromOffset(12, 62), 22, Color3.fromRGB(135, 224, 177))

local tasks = {
    "Check level and choose a suitable quest",
    "Travel to the quest area",
    "Defeat enemies manually",
    "Collect drops / rewards",
    "For Lair: check team and requirements",
    "Complete each room manually",
    "Claim rewards and restock items"
}
local checks = {}

local function makeCheck(text, y)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -24, 0, 28)
    b.Position = UDim2.fromOffset(12, y)
    b.BackgroundColor3 = Color3.fromRGB(29, 42, 62)
    b.BorderSizePixel = 0
    b.Text = "□  " .. text
    b.TextColor3 = Color3.fromRGB(224, 233, 246)
    b.TextSize = 10
    b.Font = Enum.Font.Gotham
    b.TextXAlignment = Enum.TextXAlignment.Left
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
    local done = false
    b.MouseButton1Click:Connect(function()
        done = not done
        b.Text = (done and "☑  " or "□  ") .. text
        b.BackgroundColor3 = done and Color3.fromRGB(35, 83, 72) or Color3.fromRGB(29, 42, 62)
        local n = 0
        for _, v in ipairs(checks) do if v() then n += 1 end end
        status.Text = ("Checklist: %d/%d complete"):format(n, #checks)
    end)
    table.insert(checks, function() return done end)
end

for i, task in ipairs(tasks) do
    makeCheck(task, 91 + (i - 1) * 30)
end

local reset = Instance.new("TextButton")
reset.Size = UDim2.fromOffset(112, 27)
reset.Position = UDim2.new(0, 12, 1, -34)
reset.BackgroundColor3 = Color3.fromRGB(43, 91, 145)
reset.Text = "Reset checklist"
reset.TextColor3 = Color3.new(1, 1, 1)
reset.TextSize = 11
reset.Font = Enum.Font.GothamBold
reset.Parent = frame
Instance.new("UICorner", reset).CornerRadius = UDim.new(0, 6)
reset.MouseButton1Click:Connect(function()
    for _, child in ipairs(frame:GetChildren()) do
        if child:IsA("TextButton") and child ~= reset then
            child.Text = "□  " .. child.Text:gsub("^[□☑]%s+", "")
            child.BackgroundColor3 = Color3.fromRGB(29, 42, 62)
        end
    end
    for i = 1, #checks do checks[i] = checks[i] end
    status.Text = "Status: Checklist reset"
end)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(112, 27)
close.Position = UDim2.new(1, -124, 1, -34)
close.BackgroundColor3 = Color3.fromRGB(130, 54, 65)
close.Text = "Close"
close.TextColor3 = Color3.new(1, 1, 1)
close.TextSize = 11
close.Font = Enum.Font.GothamBold
close.Parent = frame
Instance.new("UICorner", close).CornerRadius = UDim.new(0, 6)
close.MouseButton1Click:Connect(function() gui:Destroy() end)

-- Drag the panel on touch or mouse.
local UserInputService = game:GetService("UserInputService")
local dragging, dragStart, startPos
frame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)
