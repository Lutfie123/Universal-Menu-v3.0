-- Universal Menu v3.0 - Part 3/4
-- Visuals Tab & Player Tab

local V = getgenv().UMV3
if not V then error("Part 1 not loaded!") end

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

-- Visuals Tab
local Visuals = V.Window:CreateTab("Visuals", "rbxassetid://4483345998")

Visuals:CreateToggle({
    Name = "Fullbright",
    CurrentValue = false,
    Flag = "Fullbright",
    Callback = function(v)
        Lighting.Brightness = v and 2 or 1
        Lighting.GlobalShadows = not v
        Lighting.FogEnd = v and 100000 or 1000
    end
})

Visuals:CreateToggle({
    Name = "Night Mode",
    CurrentValue = false,
    Flag = "Night",
    Callback = function(v)
        Lighting.ClockTime = v and 0 or 14
    end
})

Visuals:CreateToggle({
    Name = "No Fog",
    CurrentValue = false,
    Flag = "NoFog",
    Callback = function(v)
        Lighting.FogEnd = v and 100000 or 1000
    end
})

-- Player Tab
local Player = V.Window:CreateTab("Player", "rbxassetid://4483345998")

Player:CreateSlider({
    Name = "Walkspeed",
    Range = {16, 200},
    Increment = 1,
    CurrentValue = 16,
    Flag = "Speed",
    Callback = function(v)
        local h = V.LocalPlayer.Character and V.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then h.WalkSpeed = v end
    end
})

Player:CreateSlider({
    Name = "Jump Power",
    Range = {50, 200},
    Increment = 1,
    CurrentValue = 50,
    Flag = "Jump",
    Callback = function(v)
        local h = V.LocalPlayer.Character and V.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then h.JumpPower = v end
    end
})

Player:CreateSlider({
    Name = "Gravity",
    Range = {0, 200},
    Increment = 1,
    CurrentValue = 196.2,
    Flag = "Gravity",
    Callback = function(v)
        Workspace.Gravity = v
    end
})

Player:CreateSlider({
    Name = "FOV",
    Range = {70, 120},
    Increment = 1,
    CurrentValue = 70,
    Flag = "FOV",
    Callback = function(v)
        V.Camera.FieldOfView = v
    end
})

-- Fly
V.Config.Fly = false
V.Config.FlySpeed = 50
local flyConn

Player:CreateToggle({
    Name = "Fly",
    CurrentValue = false,
    Flag = "Fly",
    Callback = function(v)
        V.Config.Fly = v
        V.Notify("Fly", v and "ON (WASD+Space/Shift)" or "OFF", 3)
        if v then
            flyConn = RunService.RenderStepped:Connect(function()
                if not V.Config.Fly then return end
                local c = V.LocalPlayer.Character
                if not c then return end
                local r = c:FindFirstChild("HumanoidRootPart")
                if not r then return end
                local d = Vector3.zero
                local cf = V.Camera.CFrame
                if UserInputService:IsKeyDown(Enum.KeyCode.W) then d = d + cf.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.S) then d = d - cf.LookVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.A) then d = d - cf.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.D) then d = d + cf.RightVector end
                if UserInputService:IsKeyDown(Enum.KeyCode.Space) then d = d + Vector3.new(0, 1, 0) end
                if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then d = d - Vector3.new(0, 1, 0) end
                r.Velocity = d.Magnitude > 0 and d.Unit * V.Config.FlySpeed or Vector3.zero
            end)
        else
            if flyConn then flyConn:Disconnect() flyConn = nil end
        end
    end
})

Player:CreateSlider({
    Name = "Fly Speed",
    Range = {10, 200},
    Increment = 5,
    CurrentValue = 50,
    Flag = "FlySpeed",
    Callback = function(v) 
        V.Config.FlySpeed = v 
    end
})

-- Noclip
V.Config.Noclip = false
local noclipConn

Player:CreateToggle({
    Name = "Noclip",
    CurrentValue = false,
    Flag = "Noclip",
    Callback = function(v)
        V.Config.Noclip = v
        V.Notify("Noclip", v and "ON" or "OFF", 3)
        if v then
            noclipConn = RunService.Stepped:Connect(function()
                if not V.Config.Noclip then return end
                local c = V.LocalPlayer.Character
                if c then 
                    for _, p in ipairs(c:GetDescendants()) do 
                        if p:IsA("BasePart") then p.CanCollide = false end 
                    end 
                end
            end)
        else
            if noclipConn then noclipConn:Disconnect() noclipConn = nil end
        end
    end
})

-- Infinite Jump
V.Config.InfJump = false

Player:CreateToggle({
    Name = "Infinite Jump",
    CurrentValue = false,
    Flag = "InfJump",
    Callback = function(v) 
        V.Config.InfJump = v 
    end
})

UserInputService.JumpRequest:Connect(function()
    if V.Config.InfJump then
        local h = V.LocalPlayer.Character and V.LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if h then h:ChangeState(Enum.HumanoidStateType.Jumping) end
    end
end)

-- Player Teleport
local plrs = {}
local selected = ""

for _, p in ipairs(Players:GetPlayers()) do 
    if p ~= V.LocalPlayer then table.insert(plrs, p.Name) end 
end

local plrDropdown = Player:CreateDropdown({
    Name = "Select Player",
    Options = plrs,
    CurrentOption = "",
    Flag = "SelPlr",
    Callback = function(o) 
        selected = o 
    end
})

Players.PlayerAdded:Connect(function(p)
    task.wait(0.5)
    local newPlrs = {}
    for _, pl in ipairs(Players:GetPlayers()) do 
        if pl ~= V.LocalPlayer then table.insert(newPlrs, pl.Name) end 
    end
    plrDropdown:Refresh(newPlrs, true)
end)

Players.PlayerRemoving:Connect(function()
    task.wait(0.5)
    local newPlrs = {}
    for _, pl in ipairs(Players:GetPlayers()) do 
        if pl ~= V.LocalPlayer then table.insert(newPlrs, pl.Name) end 
    end
    plrDropdown:Refresh(newPlrs, true)
end)

Player:CreateButton({
    Name = "Teleport to Player",
    Callback = function()
        if selected ~= "" then
            local t = Players:FindFirstChild(selected)
            if t and t.Character and t.Character:FindFirstChild("HumanoidRootPart") 
               and V.LocalPlayer.Character and V.LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                V.LocalPlayer.Character.HumanoidRootPart.CFrame = t.Character.HumanoidRootPart.CFrame
                V.Notify("TP", "Teleported to " .. selected, 3)
            end
        end
    end
})

print("Part 3 Loaded - Visuals & Player")
