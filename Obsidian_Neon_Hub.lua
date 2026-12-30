local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local RANGE = 800
local COOLDOWN = 0.05
local HITS_PER_CYCLE = 3
local TOGGLE_KEY = Enum.KeyCode.F

local Net = ReplicatedStorage:WaitForChild("Modules"):WaitForChild("Net")
local RegisterAttack = Net:WaitForChild("RE/RegisterAttack")
local RegisterHit = Net:WaitForChild("RE/RegisterHit")

local active = true

local function GetTargets()
    local char = LocalPlayer.Character
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return {} end
    local targets, myPos = {}, root.Position

    local function scan(folder)
        if not folder then return end
        for _, m in ipairs(folder:GetChildren()) do
            if m ~= char then
                local r = m:FindFirstChild("HumanoidRootPart")
                local h = m:FindFirstChildOfClass("Humanoid")
                if r and h and h.Health > 0 and (r.Position - myPos).Magnitude <= RANGE then
                    table.insert(targets, { Model = m, Root = r, Head = m:FindFirstChild("Head") or r })
                end
            end
        end
    end

    scan(workspace:FindFirstChild("Enemies"))
    scan(workspace:FindFirstChild("Characters"))
    return targets
end

local function Attack()
    local char = LocalPlayer.Character
    if not char then return end
    local tool = char:FindFirstChildOfClass("Tool")
    if not tool then return end

    local targets = GetTargets()
    if #targets == 0 then return end

    local main = targets[1]
    local hitList = {}
    for _, t in ipairs(targets) do
        table.insert(hitList, { t.Model, t.Root })
    end

    for _ = 1, HITS_PER_CYCLE do
        pcall(function()
            RegisterAttack:FireServer(0)
            RegisterHit:FireServer(main.Head, hitList)
        end)
    end

    if tool.ToolTip == "Blox Fruit" then
        local lc = tool:FindFirstChild("LeftClickRemote")
        if lc then
            local dir = (main.Root.Position - char:GetPivot().Position).Unit
            pcall(function() lc:FireServer(dir, 1, true) end)
        end
    end
end

task.spawn(function()
    while true do
        if active then pcall(Attack) end
        task.wait(COOLDOWN)
    end
end)

UserInputService.InputBegan:Connect(function(input)
    if input.KeyCode == TOGGLE_KEY then
        active = not active
    end
end)
