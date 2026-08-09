--[[
    Roblox Triggerbot with Movable Click Zone
    - Blue circle = where clicks happen (movable)
    - Detection = center of screen (crosshair)
    - When player in crosshair -> clicks at blue circle position
--]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local LocalPlayer = Players.LocalPlayer

-- Configuration
local CONFIG = {
    ClickInterval = 0.001, -- 1ms spam clicking
    DetectionRadius = 10,
    UIColor = Color3.fromRGB(35, 35, 35),
    AccentColor = Color3.fromRGB(0, 170, 255),
    EnabledColor = Color3.fromRGB(0, 255, 100),
    DisabledColor = Color3.fromRGB(255, 50, 50),
    ClickZoneColor = Color3.fromRGB(0, 170, 255) -- Blue circle
}

-- State
local State = {
    Enabled = false,
    ClickZoneLocked = false,
    IsDraggingUI = false,
    IsDraggingZone = false,
    DragStart = nil,
    StartPos = nil,
    LastClick = 0,
    ClickZonePosition = Vector2.new(500, 500) -- Default click position
}

-- Create ScreenGui
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TriggerbotUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- CLICK ZONE (the movable circle where clicks happen)
local ClickZone = Instance.new("Frame")
ClickZone.Name = "ClickZone"
ClickZone.Size = UDim2.new(0, 40, 0, 40)
ClickZone.Position = UDim2.new(0, State.ClickZonePosition.X - 20, 0, State.ClickZonePosition.Y - 20)
ClickZone.BackgroundColor3 = CONFIG.ClickZoneColor
ClickZone.BackgroundTransparency = 0.3
ClickZone.BorderSizePixel = 0
ClickZone.Active = true
ClickZone.ZIndex = 100
ClickZone.Parent = ScreenGui

local ZoneCorner = Instance.new("UICorner")
ZoneCorner.CornerRadius = UDim.new(1, 0) -- Full circle
ZoneCorner.Parent = ClickZone

-- Inner dot showing exact click point
local ZoneDot = Instance.new("Frame")
ZoneDot.Size = UDim2.new(0, 8, 0, 8)
ZoneDot.Position = UDim2.new(0.5, -4, 0.5, -4)
ZoneDot.BackgroundColor3 = Color3.new(1, 1, 1)
ZoneDot.BorderSizePixel = 0
ZoneDot.ZIndex = 101
ZoneDot.Parent = ClickZone

local ZoneDotCorner = Instance.new("UICorner")
ZoneDotCorner.CornerRadius = UDim.new(1, 0)
ZoneDotCorner.Parent = ZoneDot

-- Lock indicator on click zone
local LockIndicator = Instance.new("TextLabel")
LockIndicator.Size = UDim2.new(1, 0, 0, 15)
LockIndicator.Position = UDim2.new(0, 0, 1, 5)
LockIndicator.BackgroundTransparency = 1
LockIndicator.Text = "UNLOCKED"
LockIndicator.TextColor3 = Color3.fromRGB(255, 255, 0)
LockIndicator.TextSize = 10
LockIndicator.Font = Enum.Font.GothamBold
LockIndicator.ZIndex = 102
LockIndicator.Parent = ClickZone

-- UI PANEL
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainPanel"
MainFrame.Size = UDim2.new(0, 220, 0, 160)
MainFrame.Position = UDim2.new(0, 50, 0, 50)
MainFrame.BackgroundColor3 = CONFIG.UIColor
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.ZIndex = 50
MainFrame.Parent = ScreenGui

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 8)
Corner.Parent = MainFrame

local Stroke = Instance.new("UIStroke")
Stroke.Color = CONFIG.AccentColor
Stroke.Thickness = 2
Stroke.Parent = MainFrame

-- Title
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 30)
Title.BackgroundTransparency = 1
Title.Text = "Triggerbot"
Title.TextColor3 = Color3.new(1, 1, 1)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

-- Status
local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(1, 0, 0, 20)
StatusLabel.Position = UDim2.new(0, 0, 0, 30)
StatusLabel.BackgroundTransparency = 1
StatusLabel.Text = "Move blue circle to click spot"
StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
StatusLabel.TextSize = 11
StatusLabel.Font = Enum.Font.Gotham
StatusLabel.Parent = MainFrame

-- Toggle Button
local ToggleBtn = Instance.new("TextButton")
ToggleBtn.Name = "ToggleBtn"
ToggleBtn.Size = UDim2.new(0.9, 0, 0, 40)
ToggleBtn.Position = UDim2.new(0.05, 0, 0, 55)
ToggleBtn.BackgroundColor3 = CONFIG.DisabledColor
ToggleBtn.Text = "OFF"
ToggleBtn.TextColor3 = Color3.new(1, 1, 1)
ToggleBtn.TextSize = 16
ToggleBtn.Font = Enum.Font.GothamBold
ToggleBtn.ZIndex = 51
ToggleBtn.Parent = MainFrame

local ToggleCorner = Instance.new("UICorner")
ToggleCorner.CornerRadius = UDim.new(0, 6)
ToggleCorner.Parent = ToggleBtn

-- Lock Zone Button
local LockBtn = Instance.new("TextButton")
LockBtn.Name = "LockBtn"
LockBtn.Size = UDim2.new(0.9, 0, 0, 35)
LockBtn.Position = UDim2.new(0.05, 0, 0, 100)
LockBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
LockBtn.Text = "Lock Click Zone"
LockBtn.TextColor3 = Color3.new(1, 1, 1)
LockBtn.TextSize = 14
LockBtn.Font = Enum.Font.GothamSemibold
LockBtn.ZIndex = 51
LockBtn.Parent = MainFrame

local LockCorner = Instance.new("UICorner")
LockCorner.CornerRadius = UDim.new(0, 6)
LockCorner.Parent = LockBtn

-- Position display
local PosLabel = Instance.new("TextLabel")
PosLabel.Size = UDim2.new(1, 0, 0, 20)
PosLabel.Position = UDim2.new(0, 0, 1, -20)
PosLabel.BackgroundTransparency = 1
PosLabel.Text = "X: 500, Y: 500"
PosLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
PosLabel.TextSize = 10
PosLabel.Font = Enum.Font.Gotham
PosLabel.Parent = MainFrame

-- Crosshair (center screen - detection zone)
local Crosshair = Instance.new("Frame")
Crosshair.Name = "Crosshair"
Crosshair.Size = UDim2.new(0, 6, 0, 6)
Crosshair.Position = UDim2.new(0.5, -3, 0.5, -3)
Crosshair.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
Crosshair.BorderSizePixel = 0
Crosshair.ZIndex = 90
Crosshair.Parent = ScreenGui

local CrosshairCorner = Instance.new("UICorner")
CrosshairCorner.CornerRadius = UDim.new(1, 0)
CrosshairCorner.Parent = Crosshair

-- Label for crosshair
local DetectLabel = Instance.new("TextLabel")
DetectLabel.Size = UDim2.new(0, 100, 0, 15)
DetectLabel.Position = UDim2.new(0.5, -50, 0.5, 10)
DetectLabel.BackgroundTransparency = 1
DetectLabel.Text = "DETECT"
DetectLabel.TextColor3 = Color3.fromRGB(255, 50, 50)
DetectLabel.TextSize = 9
DetectLabel.Font = Enum.Font.GothamBold
DetectLabel.ZIndex = 91
DetectLabel.Parent = ScreenGui

-- Functions

-- Check if player is at center of screen (detection)
local function IsPlayerAtCenter()
    local camera = workspace.CurrentCamera
    local screenSize = camera.ViewportSize
    local center = Vector2.new(screenSize.X / 2, screenSize.Y / 2)
    
    local ray = camera:ViewportPointToRay(center.X, center.Y)
    
    local raycastParams = RaycastParams.new()
    raycastParams.FilterDescendantsInstances = {LocalPlayer.Character}
    raycastParams.FilterType = Enum.RaycastFilterType.Blacklist
    
    local result = workspace:Raycast(ray.Origin, ray.Direction * 1000, raycastParams)
    
    if result then
        local hitModel = result.Instance:FindFirstAncestorOfClass("Model")
        if hitModel then
            local hitPlayer = Players:GetPlayerFromCharacter(hitModel)
            return hitPlayer ~= nil
        end
    end
    
    return false
end

-- Click at the selected click zone position
local function ClickAtZone()
    local vim = game:GetService("VirtualInputManager")
    vim:SendMouseButtonEvent(State.ClickZonePosition.X, State.ClickZonePosition.Y, 0, true, game, 0)
    vim:SendMouseButtonEvent(State.ClickZonePosition.X, State.ClickZonePosition.Y, 0, false, game, 0)
end

-- Update click zone position
local function UpdateClickZonePosition()
    ClickZone.Position = UDim2.new(0, State.ClickZonePosition.X - 20, 0, State.ClickZonePosition.Y - 20)
    PosLabel.Text = string.format("X: %d, Y: %d", State.ClickZonePosition.X, State.ClickZonePosition.Y)
end

-- Button Handlers

ToggleBtn.MouseButton1Click:Connect(function()
    State.Enabled = not State.Enabled
    
    if State.Enabled then
        ToggleBtn.BackgroundColor3 = CONFIG.EnabledColor
        ToggleBtn.Text = "ON - ACTIVE"
        StatusLabel.Text = "Player detected = clicking zone"
        StatusLabel.TextColor3 = CONFIG.EnabledColor
        Crosshair.Visible = true
        DetectLabel.Visible = true
        
        -- Pulse animation
        TweenService:Create(ToggleBtn, TweenInfo.new(0.15), {Size = UDim2.new(0.85, 0, 0, 40)}):Play()
        wait(0.15)
        TweenService:Create(ToggleBtn, TweenInfo.new(0.15), {Size = UDim2.new(0.9, 0, 0, 40)}):Play()
    else
        ToggleBtn.BackgroundColor3 = CONFIG.DisabledColor
        ToggleBtn.Text = "OFF"
        StatusLabel.Text = "Move blue circle to click spot"
        StatusLabel.TextColor3 = Color3.fromRGB(200, 200, 200)
        Crosshair.Visible = false
        DetectLabel.Visible = false
    end
end)

LockBtn.MouseButton1Click:Connect(function()
    State.ClickZoneLocked = not State.ClickZoneLocked
    
    if State.ClickZoneLocked then
        LockBtn.BackgroundColor3 = CONFIG.AccentColor
        LockBtn.Text = "Zone Locked"
        LockIndicator.Text = "LOCKED"
        LockIndicator.TextColor3 = Color3.fromRGB(0, 255, 100)
        StatusLabel.Text = "Click zone locked!"
        
        -- Visual feedback - zone gets more opaque when locked
        TweenService:Create(ClickZone, TweenInfo.new(0.2), {BackgroundTransparency = 0.1}):Play()
    else
        LockBtn.BackgroundColor3 = Color3.fromRGB(100, 100, 100)
        LockBtn.Text = "Lock Click Zone"
        LockIndicator.Text = "UNLOCKED"
        LockIndicator.TextColor3 = Color3.fromRGB(255, 255, 0)
        StatusLabel.Text = "Zone unlocked - move it now"
        
        TweenService:Create(ClickZone, TweenInfo.new(0.2), {BackgroundTransparency = 0.3}):Play()
    end
end)

-- Drag Click Zone
ClickZone.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or 
       input.UserInputType == Enum.UserInputType.Touch then
        if not State.ClickZoneLocked then
            State.IsDraggingZone = true
            State.DragStart = input.Position
            State.StartPos = State.ClickZonePosition
            
            -- Visual feedback
            TweenService:Create(ClickZone, TweenInfo.new(0.1), {Size = UDim2.new(0, 50, 0, 50)}):Play()
            ClickZone.Position = UDim2.new(0, State.ClickZonePosition.X - 25, 0, State.ClickZonePosition.Y - 25)
        end
    end
end)

ClickZone.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or 
       input.UserInputType == Enum.UserInputType.Touch then
        if State.IsDraggingZone then
            State.IsDraggingZone = false
            
            -- Return to normal size
            TweenService:Create(ClickZone, TweenInfo.new(0.1), {Size = UDim2.new(0, 40, 0, 40)}):Play()
            UpdateClickZonePosition()
        end
    end
end)

-- Drag UI Panel
MainFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        State.IsDraggingUI = true
        State.DragStart = input.Position
        State.StartPos = MainFrame.Position
    end
end)

MainFrame.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        State.IsDraggingUI = false
    end
end)

-- Input changed handler
UserInputService.InputChanged:Connect(function(input)
    -- Drag click zone
    if State.IsDraggingZone and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - State.DragStart
        State.ClickZonePosition = Vector2.new(
            math.clamp(State.StartPos.X + delta.X, 20, workspace.CurrentCamera.ViewportSize.X - 20),
            math.clamp(State.StartPos.Y + delta.Y, 20, workspace.CurrentCamera.ViewportSize.Y - 20)
        )
        ClickZone.Position = UDim2.new(0, State.ClickZonePosition.X - 25, 0, State.ClickZonePosition.Y - 25)
        PosLabel.Text = string.format("X: %d, Y: %d", State.ClickZonePosition.X, State.ClickZonePosition.Y)
    end
    
    -- Drag UI
    if State.IsDraggingUI and input.UserInputType == Enum.UserInputType.MouseMovement then
        local delta = input.Position - State.DragStart
        MainFrame.Position = UDim2.new(
            State.StartPos.X.Scale, 
            State.StartPos.X.Offset + delta.X,
            State.StartPos.Y.Scale, 
            State.StartPos.Y.Offset + delta.Y
        )
    end
end)

-- Main loop
RunService.RenderStepped:Connect(function()
    -- Keep crosshair centered
    Crosshair.Position = UDim2.new(0.5, -3, 0.5, -3)
    DetectLabel.Position = UDim2.new(0.5, -50, 0.5, 10)
    
    if not State.Enabled then return end
    
    local currentTime = tick()
    
    if IsPlayerAtCenter() then
        -- Spam click at the selected zone
        if currentTime - State.LastClick >= CONFIG.ClickInterval then
            ClickAtZone()
            State.LastClick = currentTime
            
            -- Visual feedback - flash the click zone
            TweenService:Create(ZoneDot, TweenInfo.new(0.05), {BackgroundColor3 = Color3.fromRGB(0, 255, 0)}):Play()
            delay(0.05, function()
                TweenService:Create(ZoneDot, TweenInfo.new(0.05), {BackgroundColor3 = Color3.new(1, 1, 1)}):Play()
            end)
        end
    end
end)

-- Hide/show crosshair based on enabled state
Crosshair.Visible = false
DetectLabel.Visible = false

print("Triggerbot loaded!")
print("1. Move the BLUE CIRCLE to where you want clicks")
print("2. Click 'Lock Click Zone' to freeze it")
print("3. Click 'OFF' to start")
print("4. When red dot (center) sees a player, it clicks the blue circle")
