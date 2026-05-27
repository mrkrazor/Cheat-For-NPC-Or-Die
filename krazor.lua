local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local lPlayer = Players.LocalPlayer
local workspace = game:GetService("Workspace")

local screenGui = Instance.new("ScreenGui", lPlayer:WaitForChild("PlayerGui"))
screenGui.Name = "KrazorNPCCore_" .. math.random(1000, 9999)
screenGui.ResetOnSpawn = false

local function roundCorners(instance, radius)
    local uiCorner = Instance.new("UICorner")
    uiCorner.CornerRadius = UDim.new(0, radius)
    uiCorner.Parent = instance
end

local mainFrame = Instance.new("Frame", screenGui)
mainFrame.Size = UDim2.new(0, 240, 0, 360)
mainFrame.Position = UDim2.new(0.05, 0, 0.25, 0)
mainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 20)
mainFrame.BorderSizePixel = 0
mainFrame.Active = true
mainFrame.Draggable = true
roundCorners(mainFrame, 12)

local bgImage = Instance.new("ImageLabel", mainFrame)
bgImage.Size = UDim2.new(1, 0, 1, 0)
bgImage.Position = UDim2.new(0, 0, 0, 0)
bgImage.Image = "rbxassetid://13474921616"
bgImage.ImageColor3 = Color3.fromRGB(130, 130, 180)
bgImage.BackgroundTransparency = 1
bgImage.ZIndex = 0
roundCorners(bgImage, 12)

local topBar = Instance.new("Frame", mainFrame)
topBar.Size = UDim2.new(1, 0, 0, 35)
topBar.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
topBar.BorderSizePixel = 0
topBar.ZIndex = 2
roundCorners(topBar, 12)

local topBarMask = Instance.new("Frame", topBar)
topBarMask.Size = UDim2.new(1, 0, 0, 10)
topBarMask.Position = UDim2.new(0, 0, 1, -10)
topBarMask.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
topBarMask.BorderSizePixel = 0
topBarMask.ZIndex = 2

local logo = Instance.new("ImageLabel", topBar)
logo.Size = UDim2.new(0, 24, 0, 24)
logo.Position = UDim2.new(0, 8, 0, 5.5)
logo.Image = "rbxassetid://78943629949344"
logo.BackgroundTransparency = 1
logo.ZIndex = 3

local title = Instance.new("TextLabel", topBar)
title.Size = UDim2.new(1, -45, 1, 0)
title.Position = UDim2.new(0, 40, 0, 0)
title.Text = "KRAZOR // NPC or Die Core"
title.TextColor3 = Color3.fromRGB(220, 220, 255)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Font = Enum.Font.Code
title.TextSize = 13
title.BackgroundTransparency = 1
title.ZIndex = 3

local container = Instance.new("ScrollingFrame", mainFrame)
container.Size = UDim2.new(1, -16, 1, -45)
container.Position = UDim2.new(0, 8, 0, 40)
container.BackgroundTransparency = 1
container.BorderSizePixel = 0
container.CanvasSize = UDim2.new(0, 0, 0, 380)
container.ScrollBarThickness = 4
container.ZIndex = 2

local noclip = false
local espPlayers = false
local espSheriff = false
local autoAim = false
local killAura = false
local auraRadius = 15

local function createButton(text, yPos, parent)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(1, 0, 0, 35)
    btn.Position = UDim2.new(0, 0, 0, yPos)
    btn.Text = text .. ": OFF"
    btn.BackgroundColor3 = Color3.fromRGB(25, 25, 35)
    btn.TextColor3 = Color3.fromRGB(255, 100, 100)
    btn.Font = Enum.Font.Code
    btn.TextSize = 12
    btn.ZIndex = 2
    roundCorners(btn, 6)
    return btn
end

local function updateButtonVisual(btn, state, text)
    if state then
        btn.Text = text .. ": ACTIVE"
        btn.TextColor3 = Color3.fromRGB(100, 255, 100)
    else
        btn.Text = text .. ": OFF"
        btn.TextColor3 = Color3.fromRGB(255, 100, 100)
    end
end

local function applyESP()
    cleanESP()
    if not (espPlayers or espSheriff) then return end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
            local isSheriff = p.Backpack:FindFirstChild("Gun") or p.Character:FindFirstChild("Gun") or p.Character:FindFirstChild("Revolver")
            if (isSheriff and espSheriff) or (not isSheriff and espPlayers) then
                local box = Instance.new("BoxHandleAdornment")
                box.Size = p.Character:GetExtentsSize() + Vector3.new(0.5, 0.5, 0.5)
                box.Color3 = isSheriff and Color3.fromRGB(100, 150, 255) or Color3.fromRGB(255, 255, 255)
                box.AlwaysOnTop = true
                box.ZIndex = 5
                box.Translucency = 0.5
                box.Adornee = p.Character.HumanoidRootPart
                box.Parent = p.Character.HumanoidRootPart
                table.insert(espObjects, box)
                local billboard = Instance.new("BillboardGui")
                billboard.Size = UDim2.new(0, 100, 0, 30)
                billboard.AlwaysOnTop = true
                billboard.StudsOffset = Vector3.new(0, 3, 0)
                billboard.Adornee = p.Character.HumanoidRootPart
                local label = Instance.new("TextLabel", billboard)
                label.Size = UDim2.new(1, 0, 1, 0)
                label.BackgroundTransparency = 1
                label.Text = isSheriff and "[SHERIFF] " .. p.Name or "[HUMAN] " .. p.Name
                label.TextColor3 = isSheriff and Color3.fromRGB(120, 170, 255) or Color3.fromRGB(255, 255, 255)
                label.Font = Enum.Font.Code
                label.TextSize = 10
                billboard.Parent = p.Character.HumanoidRootPart
                table.insert(espObjects, billboard)
            end
        end
    end
end

local noclipBtn = createButton("NOCLIP", 0, container)
local espPlayersBtn = createButton("ESP HUMANS", 42, container)
local espSheriffBtn = createButton("ESP SHERIFF", 84, container)
local autoAimBtn = createButton("AUTO AIM", 126, container)
local killAuraBtn = createButton("KILL AURA", 168, container)

local radiusLabel = Instance.new("TextLabel", container)
radiusLabel.Size = UDim2.new(1, 0, 0, 20)
radiusLabel.Position = UDim2.new(0, 0, 0, 209)
radiusLabel.Text = "AURA RADIUS: " .. auraRadius .. " Studs"
radiusLabel.TextColor3 = Color3.fromRGB(200, 200, 255)
radiusLabel.Font = Enum.Font.Code
radiusLabel.TextSize = 12
radiusLabel.BackgroundTransparency = 1
radiusLabel.ZIndex = 2

local radiusDown = Instance.new("TextButton", container)
radiusDown.Size = UDim2.new(0.48, 0, 0, 30)
radiusDown.Position = UDim2.new(0, 0, 0, 235)
radiusDown.Text = "[ - ] RADIUS"
radiusDown.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
radiusDown.TextColor3 = Color3.fromRGB(230, 230, 230)
radiusDown.Font = Enum.Font.Code
radiusDown.TextSize = 11
radiusDown.ZIndex = 2
roundCorners(radiusDown, 6)

local radiusUp = Instance.new("TextButton", container)
radiusUp.Size = UDim2.new(0.48, 0, 0, 30)
radiusUp.Position = UDim2.new(0.52, 0, 0, 235)
radiusUp.Text = "[ + ] RADIUS"
radiusUp.BackgroundColor3 = Color3.fromRGB(30, 30, 45)
radiusUp.TextColor3 = Color3.fromRGB(230, 230, 230)
radiusUp.Font = Enum.Font.Code
radiusUp.TextSize = 11
radiusUp.ZIndex = 2
roundCorners(radiusUp, 6)

local espObjects = {}

function cleanESP()
    for _, obj in pairs(espObjects) do
        if obj then obj:Destroy() end
    end
    espObjects = {}
end

RunService.Stepped:Connect(function()
    if noclip and lPlayer.Character then
        for _, part in pairs(lPlayer.Character:GetChildren()) do
            if part:IsA("BasePart") then part.CanCollide = false end
        end
    end
end)

noclipBtn.MouseButton1Click:Connect(function()
    noclip = not noclip
    updateButtonVisual(noclipBtn, noclip, "NOCLIP")
    if not noclip and lPlayer.Character then
        for _, part in pairs(lPlayer.Character:GetChildren()) do
            if part:IsA("BasePart") then part.CanCollide = true end
        end
    end
end)

espPlayersBtn.MouseButton1Click:Connect(function()
    espPlayers = not espPlayers
    updateButtonVisual(espPlayersBtn, espPlayers, "ESP HUMANS")
    if not espPlayers then cleanESP() end
end)

espSheriffBtn.MouseButton1Click:Connect(function()
    espSheriff = not espSheriff
    updateButtonVisual(espSheriffBtn, espSheriff, "ESP SHERIFF")
    if not espSheriff then cleanESP() end
end)

autoAimBtn.MouseButton1Click:Connect(function()
    autoAim = not autoAim
    updateButtonVisual(autoAimBtn, autoAim, "AUTO AIM")
end)

killAuraBtn.MouseButton1Click:Connect(function()
    killAura = not killAura
    updateButtonVisual(killAuraBtn, killAura, "KILL AURA")
end)

radiusUp.MouseButton1Click:Connect(function()
    auraRadius = math.min(auraRadius + 5, 100)
    radiusLabel.Text = "AURA RADIUS: " .. auraRadius .. " Studs"
end)

radiusDown.MouseButton1Click:Connect(function()
    auraRadius = math.max(auraRadius - 5, 5)
    radiusLabel.Text = "AURA RADIUS: " .. auraRadius .. " Studs"
end)

RunService.RenderStepped:Connect(function()
    if (espPlayers or espSheriff) and math.random(1, 10) == 1 then applyESP() end
    if lPlayer.Character and lPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local hrp = lPlayer.Character.HumanoidRootPart
        local camera = workspace.CurrentCamera
        if killAura or autoAim then
            local targetPlayer = nil
            local shortestDist = math.huge
            for _, p in pairs(Players:GetPlayers()) do
                if p ~= lPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") and p.Character:FindFirstChildOfClass("Humanoid") and p.Character:FindFirstChildOfClass("Humanoid").Health > 0 then
                    local dist = (hrp.Position - p.Character.HumanoidRootPart.Position).Magnitude
                    if dist < shortestDist then
                        shortestDist = dist
                        targetPlayer = p
                    end
                end
            end
            if targetPlayer then
                if killAura and shortestDist <= auraRadius then
                    local tool = lPlayer.Character:FindFirstChildOfClass("Tool")
                    if tool and tool:FindFirstChild("Handle") then
                        tool:Activate()
                        firetouchinterest(tool.Handle, targetPlayer.Character.HumanoidRootPart, 0)
                        firetouchinterest(tool.Handle, targetPlayer.Character.HumanoidRootPart, 1)
                    end
                end
                if autoAim and camera then
                    camera.CFrame = CFrame.new(camera.CFrame.Position, targetPlayer.Character.HumanoidRootPart.Position)
                end
            end
        end
    end
end)
