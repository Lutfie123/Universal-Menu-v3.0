-- Universal Menu v3.0 - Part 1/4
-- Services, Variables, and Aimbot Module

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")
local HttpService = game:GetService("HttpService")

-- Global variables for cross-part access
getgenv().UMV3 = {
    LocalPlayer = Players.LocalPlayer,
    Camera = Workspace.CurrentCamera,
    Rayfield = nil,
    Window = nil,
    ToggleButton = nil,
    MenuOpen = false,
    Connections = {},
    Config = {},
    NetworkModule = nil,
    AimbotEnv = nil
}

local V = getgenv().UMV3

-- Network Module for Auto Clicker
pcall(function()
    local mods = ReplicatedStorage:WaitForChild("Modules", 3)
    if mods then
        local net = mods:FindFirstChild("Network")
        if net then V.NetworkModule = require(net) end
    end
end)

-- Notify Function
function V.Notify(title, text, duration)
    duration = duration or 4
    pcall(function()
        if V.Rayfield then
            V.Rayfield:Notify({Title = title, Content = text, Duration = duration})
        else
            StarterGui:SetCore("SendNotification", {Title = title, Text = text, Duration = duration})
        end
    end)
end

-- Cleanup Function
function V.Cleanup()
    for _, conn in pairs(V.Connections) do
        pcall(function()
            if typeof(conn) == "RBXScriptConnection" then conn:Disconnect()
            elseif type(conn) == "thread" then task.cancel(conn) end
        end)
    end
    pcall(function() if V.ToggleButton then V.ToggleButton:Destroy() end end)
    pcall(function() if V.Window then V.Window:Destroy() end end)
    pcall(function() if V.Rayfield then V.Rayfield:Destroy() end end)
    pcall(function()
        if V.AimbotEnv then V.AimbotEnv:Exit() end
    end)
end

-- Load Rayfield
local success, RayfieldLib = pcall(function()
    return loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
end)

if not success then
    V.Notify("Error", "Failed to load Rayfield!", 10)
    return
end

V.Rayfield = RayfieldLib
V.Window = V.Rayfield:CreateWindow({
    Name = "Universal Menu v3.0",
    LoadingTitle = "Loading...",
    LoadingSubtitle = "Universal Mod Menu",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "UniversalMenu",
        FileName = "Config_v3"
    },
    KeySystem = false
})

-- Aimbot Module (Compact)
local aimbotCode = [[
local game,Players,RunService,UserInputService,TweenService,LocalPlayer,Camera=
game,game:GetService("Players"),game:GetService("RunService"),game:GetService("UserInputService"),
game:GetService("TweenService"),game:GetService("Players").LocalPlayer,workspace.CurrentCamera

if getgenv().ExunysDeveloperAimbot and getgenv().ExunysDeveloperAimbot.Exit then
    getgenv().ExunysDeveloperAimbot:Exit()
end

getgenv().ExunysDeveloperAimbot={
    Settings={Enabled=false,TeamCheck=false,AliveCheck=true,WallCheck=false,
    Sensitivity=0,Sensitivity2=3.5,LockMode=1,LockPart="Head",
    TriggerKey=Enum.UserInputType.MouseButton2,Toggle=false},
    FOVSettings={Enabled=true,Visible=true,Radius=90,Thickness=1,
    Color=Color3.fromRGB(255,255,255),LockedColor=Color3.fromRGB(255,150,150)},
    FOVCircle=Drawing.new("Circle"),FOVCircleOutline=Drawing.new("Circle"),
    Blacklisted={},Running=false,Locked=nil
}

local E=getgenv().ExunysDeveloperAimbot
E.FOVCircle.Visible=false;E.FOVCircleOutline.Visible=false

local function GetClosest()
    local d=E.FOVSettings.Radius
    for _,p in next,Players:GetPlayers()do
        if p~=LocalPlayer and not table.find(E.Blacklisted,p.Name)then
            local c,h,part=p.Character,c and c:FindFirstChildOfClass("Humanoid"),c and c:FindFirstChild(E.Settings.LockPart)
            if h and part and h.Health>0 then
                if E.Settings.TeamCheck and p.TeamColor==LocalPlayer.TeamColor then continue end
                local v,s=Camera:WorldToViewportPoint(part.Position)
                if s then
                    local m=(UserInputService:GetMouseLocation()-Vector2.new(v.X,v.Y)).Magnitude
                    if m<d then d,E.Locked=m,p end
                end
            end
        end
    end
end

function E.Load()
    local orig=UserInputService.MouseDeltaSensitivity
    E.Connections={Render=RunService.RenderStepped:Connect(function()
        local f=E.FOVSettings
        if f.Enabled and E.Settings.Enabled then
            for k,v in next,f do if k~="Color"then pcall(function()E.FOVCircle[k]=v;E.FOVCircleOutline[k]=v end)end end
            E.FOVCircle.Color=E.Locked and f.LockedColor or f.Color
            E.FOVCircleOutline.Color=f.OutlineColor or Color3.new(0,0,0)
            E.FOVCircleOutline.Thickness=(f.Thickness or 1)+1
            local m=UserInputService:GetMouseLocation()
            E.FOVCircle.Position=m;E.FOVCircleOutline.Position=m
        else E.FOVCircle.Visible=false;E.FOVCircleOutline.Visible=false end
        
        if E.Running and E.Settings.Enabled then
            GetClosest()
            if E.Locked then
                local pos=Camera:WorldToViewportPoint(E.Locked.Character[E.Settings.LockPart].Position)
                if E.Settings.LockMode==2 then
                    local mm=UserInputService:GetMouseLocation()
                    if mousemoverel then mousemoverel((pos.X-mm.X)/E.Settings.Sensitivity2,(pos.Y-mm.Y)/E.Settings.Sensitivity2)end
                else
                    if E.Settings.Sensitivity>0 then
                        TweenService:Create(Camera,TweenInfo.new(E.Settings.Sensitivity,Enum.EasingStyle.Sine),{CFrame=CFrame.new(Camera.CFrame.Position,E.Locked.Character[E.Settings.LockPart].Position)}):Play()
                    else Camera.CFrame=CFrame.new(Camera.CFrame.Position,E.Locked.Character[E.Settings.LockPart].Position)end
                    UserInputService.MouseDeltaSensitivity=0
                end
            else UserInputService.MouseDeltaSensitivity=orig end
        end
    end),
    InputBegan=UserInputService.InputBegan:Connect(function(i)
        if E.Settings.Toggle then
            if i.UserInputType==E.Settings.TriggerKey or i.KeyCode==E.Settings.TriggerKey then
                E.Running=not E.Running;if not E.Running then E.Locked=nil;UserInputService.MouseDeltaSensitivity=orig end
            end
        else if i.UserInputType==E.Settings.TriggerKey or i.KeyCode==E.Settings.TriggerKey then E.Running=true end end
    end),
    InputEnded=UserInputService.InputEnded:Connect(function(i)
        if not E.Settings.Toggle then
            if i.UserInputType==E.Settings.TriggerKey or i.KeyCode==E.Settings.TriggerKey then
                E.Running=false;E.Locked=nil;UserInputService.MouseDeltaSensitivity=orig
            end
        end
    end)}
end

function E:Exit()
    for _,c in next,self.Connections or{}do pcall(function()c:Disconnect()end)end
    pcall(function()self.FOVCircle:Remove()end)
    pcall(function()self.FOVCircleOutline:Remove()end)
    getgenv().ExunysDeveloperAimbot=nil
end

return E
]]

pcall(function()
    local a=loadstring(aimbotCode)()
    a.Load()
    V.AimbotEnv=a
end)

print("Part 1 Loaded - Core Systems")
