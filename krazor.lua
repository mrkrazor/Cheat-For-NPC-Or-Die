local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local lPlayer = Players.LocalPlayer
local workspace = game:GetService("Workspace")

local screenGui = Instance.new("ScreenGui", lPlayer:WaitForChild("PlayerGui"))
screenGui.Name = "KrazorNPCCore_" .. math.random(1000, 9999)
screenGui.ResetOnSpawn = false

-- ... (тут залишається твій код інтерфейсу: mainFrame, кнопки, тощо) ...
-- Я скорочую відповідь, щоб ти міг легко скопіювати логіку ESP/Aura

local highlightObjects = {}

local function createHighlight(model)
    local h = Instance.new("Highlight")
    h.FillTransparency = 0.5
    h.OutlineTransparency = 0
    h.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    h.Parent = model
    return h
end

local function applyHighlightSystem()
    if not (espPlayers or espSheriff) then return end
    
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= lPlayer and p.Character then
            local char = p.Character
            local isSheriff = p.Backpack:FindFirstChild("Gun") or char:FindFirstChild("Gun") or char:FindFirstChild("Revolver")
            
            if (isSheriff and espSheriff) or (not isSheriff and espPlayers) then
                if not char:FindFirstChild("KrazorHighlight") then
                    local h = createHighlight(char)
                    h.Name = "KrazorHighlight"
                    h.FillColor = isSheriff and Color3.fromRGB(255, 50, 50) or Color3.fromRGB(50, 255, 50)
                    h.OutlineColor = Color3.fromRGB(255, 255, 255)
                    table.insert(highlightObjects, h)
                end
            end
        end
    end
end

-- Очистка хайлайтів
RunService.RenderStepped:Connect(function()
    if not (espPlayers or espSheriff) then
        for _, h in pairs(workspace:GetDescendants()) do
            if h.Name == "KrazorHighlight" then h:Destroy() end
        end
        highlightObjects = {}
    end
end)

-- Рендер хайлайтів
RunService.RenderStepped:Connect(function()
    if (espPlayers or espSheriff) and math.random(1, 3) == 1 then
        applyHighlightSystem()
    end
end)

-- АВТО-АЙМ: Пошук по HumanoidRootPart
RunService.RenderStepped:Connect(function()
    if (autoAim or killAura) and lPlayer.Character and lPlayer.Character:FindFirstChild("HumanoidRootPart") then
        local myHrp = lPlayer.Character.HumanoidRootPart
        local closest = nil
        local dist = math.huge
        
        for _, p in pairs(Players:GetPlayers()) do
            if p ~= lPlayer and p.Character and p.Character:FindFirstChild("HumanoidRootPart") then
                local d = (myHrp.Position - p.Character.HumanoidRootPart.Position).Magnitude
                if d < dist then
                    dist = d
                    closest = p.Character.HumanoidRootPart
                end
            end
        end
        
        if closest and dist <= auraRadius then
            if autoAim then
                workspace.CurrentCamera.CFrame = CFrame.new(workspace.CurrentCamera.CFrame.Position, closest.Position)
            end
            if killAura then
                local tool = lPlayer.Character:FindFirstChildOfClass("Tool")
                if tool and tool:FindFirstChild("Handle") then
                    tool:Activate()
                    firetouchinterest(tool.Handle, closest, 0)
                    firetouchinterest(tool.Handle, closest, 1)
                end
            end
        end
    end
end)
