-- Universal Menu v3.0 - Part 2/4
-- Toggle Button, Combat Tab (Aimbot & Auto Clicker)

local V = getgenv().UMV3
if not V then error("Part 1 not loaded!") end

-- Create Toggle Button
local function CreateToggle()
    local sg = Instance.new("ScreenGui")
    sg.Name = "MenuToggle"
    sg.Parent = V.CoreGui or game:GetService("CoreGui")
    sg.ResetOnSpawn = false
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 60, 0, 60)
    btn.Position = UDim2.new(0, 10, 0, 10)
    btn.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    btn.Text = "Menu"
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.GothamBold
    btn.TextScaled = true
    btn.Parent = sg
    btn.Active = true
    btn.Draggable = true
    
    btn.MouseButton1Click:Connect(function()
        V.MenuOpen = not V.MenuOpen
        if V.MenuOpen then
            V.Rayfield:Notify({Title = "Menu", Content = "Use Combat tab for Aimbot", Duration = 3})
        end
    end)
    
    V.ToggleButton = btn
end

-- Key Helper
local function Key(str)
    local map = {
        MouseButton2 = Enum.UserInputType.MouseButton2,
        Q = Enum.KeyCode.Q, E = Enum.KeyCode.E, F = Enum.KeyCode.F,
        LeftControl = Enum.KeyCode.LeftControl, LeftShift = Enum.KeyCode.LeftShift,
        Space = Enum.KeyCode.Space
    }
    return map[str] or Enum.UserInputType.MouseButton2
end

-- Combat Tab
local Combat = V.Window:CreateTab("Combat", "rbxassetid://4483345998")

Combat:CreateToggle({
    Name = "Enable Aimbot",
    CurrentValue = false,
    Flag = "Aimbot",
    Callback = function(v)
        if V.AimbotEnv then 
            V.AimbotEnv.Settings.Enabled = v
            V.Notify("Aimbot", v and "ON" or "OFF", 3)
        end
    end
})

Combat:CreateDropdown({
    Name = "Body Part",
    Options = {"Head", "Torso", "HumanoidRootPart"},
    CurrentOption = "Head",
    Flag = "AimPart",
    Callback = function(o)
        if V.AimbotEnv then V.AimbotEnv.Settings.LockPart = o end
    end
})

Combat:CreateDropdown({
    Name = "Aim Mode",
    Options = {"Hold", "Toggle"},
    CurrentOption = "Hold",
    Flag = "AimMode",
    Callback = function(o)
        if V.AimbotEnv then V.AimbotEnv.Settings.Toggle = (o == "Toggle") end
    end
})

Combat:CreateDropdown({
    Name = "Keybind",
    Options = {"MouseButton2", "Q", "E", "F", "LeftControl", "LeftShift", "Space"},
    CurrentOption = "MouseButton2",
    Flag = "AimKey",
    Callback = function(o)
        if V.AimbotEnv then V.AimbotEnv.Settings.TriggerKey = Key(o) end
    end
})

Combat:CreateSlider({
    Name = "Smoothness",
    Range = {0, 1},
    Increment = 0.01,
    CurrentValue = 0,
    Flag = "AimSmooth",
    Callback = function(v)
        if V.AimbotEnv then V.AimbotEnv.Settings.Sensitivity = v end
    end
})

Combat:CreateSlider({
    Name = "FOV Radius",
    Range = {10, 300},
    Increment = 5,
    CurrentValue = 90,
    Flag = "AimFOV",
    Callback = function(v)
        if V.AimbotEnv then V.AimbotEnv.FOVSettings.Radius = v end
    end
})

Combat:CreateToggle({
    Name = "Show FOV",
    CurrentValue = true,
    Flag = "ShowFOV",
    Callback = function(v)
        if V.AimbotEnv then 
            V.AimbotEnv.FOVSettings.Visible = v 
            V.AimbotEnv.FOVSettings.Enabled = v 
        end
    end
})

Combat:CreateToggle({
    Name = "Team Check",
    CurrentValue = false,
    Flag = "AimTeam",
    Callback = function(v)
        if V.AimbotEnv then V.AimbotEnv.Settings.TeamCheck = v end
    end
})

-- Auto Clicker
V.Config.AutoClicker = false
V.Config.CPS = 10

local function Click()
    if V.NetworkModule then 
        pcall(function() V.NetworkModule:FireServer("Tap", true) end)
    else
        local r = game:GetService("ReplicatedStorage"):FindFirstChild("Tap", true)
        if r and r:IsA("RemoteEvent") then r:FireServer(true) end
    end
end

local function StartClicker()
    if V.Connections.Clicker then 
        pcall(function() task.cancel(V.Connections.Clicker) end) 
    end
    V.Connections.Clicker = task.spawn(function()
        while V.Config.AutoClicker do 
            Click() 
            task.wait(1 / V.Config.CPS) 
        end
    end)
end

Combat:CreateToggle({
    Name = "Auto Clicker",
    CurrentValue = false,
    Flag = "AutoClick",
    Callback = function(v)
        V.Config.AutoClicker = v
        V.Notify("Auto Clicker", v and "ON" or "OFF", 3)
        if v then 
            StartClicker() 
        else 
            if V.Connections.Clicker then 
                task.cancel(V.Connections.Clicker) 
            end 
        end
    end
})

Combat:CreateSlider({
    Name = "CPS",
    Range = {1, 100},
    Increment = 1,
    CurrentValue = 10,
    Flag = "CPS",
    Callback = function(v) 
        V.Config.CPS = v 
    end
})

-- Create Toggle Button
CreateToggle()

print("Part 2 Loaded - Combat Features")
