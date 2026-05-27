local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local lPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local espEnabled = false
local auraEnabled = false
local auraRadius = 25

-- Створення меню (Drawing API)
local menu = Drawing.new("Square")
menu.Size = Vector2.new(200, 150)
menu.Position = Vector2.new(100, 100)
menu.Color = Color3.fromRGB(20, 20, 30)
menu.Filled = true
menu.Transparency = 0.9
menu.Visible = true

local title = Drawing.new("Text")
title.Text = "KRAZOR // COSMIC"
title.Position = Vector2.new(105, 105)
title.Color = Color3.fromRGB(200, 200, 255)
title.Size = 18
title.Visible = true

local espBtn = Drawing.new("Text")
espBtn.Text = "[F1] ESP: OFF"
espBtn.Position = Vector2.new(105, 130)
espBtn.Color = Color3.fromRGB(255, 100, 100)
espBtn.Visible = true

local auraBtn = Drawing.new("Text")
auraBtn.Text = "[F2] AURA: OFF"
auraBtn.Position = Vector2.new(105, 150)
auraBtn.Color = Color3.fromRGB(255, 100, 100)
auraBtn.Visible = true

-- Логіка ESP через Drawing
local espLines = {}

local function toggleESP()
    espEnabled = not espEnabled
    espBtn.Text = espEnabled and "[F1] ESP: ON" or "[F1] ESP: OFF"
    espBtn.Color = espEnabled and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
end

local function toggleAura()
    auraEnabled = not auraEnabled
    auraBtn.Text = auraEnabled and "[F2] AURA: ON" or "[F2] AURA: OFF"
    auraBtn.Color = auraEnabled and Color3.fromRGB(100, 255, 100) or Color3.fromRGB(255, 100, 100)
end

-- Обробка натискань
UserInputService.InputBegan:Connect(function(input, gpe)
    if gpe then return end
    if input.KeyCode == Enum.KeyCode.F1 then toggleESP() end
    if input.KeyCode == Enum.KeyCode.F2 then toggleAura() end
end)

-- Малювання ESP-квадратів (завжди поверх всього)
RunService.RenderStepped:Connect(function()
    for _, line in pairs(espLines) do line:Remove() end
    espLines = {}
    
    if espEnabled then
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= lPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local vector, onScreen = Camera:WorldToViewportPoint(p.Character.HumanoidRootPart.Position)
                if onScreen then
                    local line = Drawing.new("Square")
                    line.Position = Vector2.new(vector.X - 25, vector.Y - 25)
                    line.Size = Vector2.new(50, 50)
                    line.Color = Color3.fromRGB(100, 200, 255)
                    line.Thickness = 2
                    line.Filled = false
                    line.Visible = true
                    table.insert(espLines, line)
                end
            end
        end
    end
end)

-- Кіллаура
RunService.RenderStepped:Connect(function()
    if auraEnabled and lPlayer.Character and lPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local myHrp = lPlayer.Character.HumanoidRootPart
        local tool = lPlayer.Character:FindFirstChildOfClass("Tool")
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= lPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                if (myHrp.Position - p.Character.HumanoidRootPart.Position).Magnitude <= auraRadius then
                    if tool and tool:FindFirstChild("Handle") then
                        tool:Activate()
                        firetouchinterest(tool.Handle, p.Character.HumanoidRootPart, 0)
                        firetouchinterest(tool.Handle, p.Character.HumanoidRootPart, 1)
                    end
                end
            end
        end
    end
end)
