local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local lPlayer = Players.LocalPlayer
local Workspace = game:GetService("Workspace")

-- Налаштування
local espEnabled = false
local auraEnabled = false
local auraRadius = 20

local function getPlayers()
    local targets = {}
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            table.insert(targets, p.Character)
        end
    end
    return targets
end

-- ESP через Highlight (найбільш стабільний метод)
local function toggleESP()
    espEnabled = not espEnabled
    if not espEnabled then
        for _, m in pairs(Workspace:GetDescendants()) do
            if m:IsA("Highlight") and m.Name == "KrazorESP" then m:Destroy() end
        end
        return
    end
    
    task.spawn(function()
        while espEnabled do
            for _, char in pairs(getPlayers()) do
                if not char:FindFirstChild("KrazorESP") then
                    local h = Instance.new("Highlight")
                    h.Name = "KrazorESP"
                    h.FillColor = Color3.fromRGB(255, 0, 0)
                    h.Parent = char
                end
            end
            task.wait(1)
        end
    end)
end

-- Аура (працює по натисканню клавіші)
local function toggleAura()
    auraEnabled = not auraEnabled
    print("Aura: " .. tostring(auraEnabled))
end

-- Головний цикл Кіллаури
RunService.RenderStepped:Connect(function()
    if auraEnabled and lPlayer.Character and lPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local myHrp = lPlayer.Character.HumanoidRootPart
        local tool = lPlayer.Character:FindFirstChildOfClass("Tool")
        
        for _, char in pairs(getPlayers()) do
            if (myHrp.Position - char.HumanoidRootPart.Position).Magnitude <= auraRadius then
                if tool and tool:FindFirstChild("Handle") then
                    tool:Activate()
                    firetouchinterest(tool.Handle, char.HumanoidRootPart, 0)
                    firetouchinterest(tool.Handle, char.HumanoidRootPart, 1)
                end
            end
        end
    end
end)

-- УПРАВЛІННЯ (Клавіші)
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.F1 then toggleESP() end       -- F1 для ESP
    if input.KeyCode == Enum.KeyCode.F2 then toggleAura() end      -- F2 для Кіллаури
end)

print("Krazor Loaded! Press F1 for ESP, F2 for KillAura.")
