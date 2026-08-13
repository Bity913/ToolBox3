-- ============================================
--  TOOLBOX × OBSIDIAN UI
--  Fling Things and People - All in One
--  v3.0 (Obsidian Edition)
--  Owner: Big
-- ============================================

-- ========== LOADING MESSAGE ==========
print("ToolBox Loading...")
print("💎👑💎 OWNER by Big")

-- ========== VARIABLES ==========
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
local Humanoid = Character:WaitForChild("Humanoid")
local RootPart = Character:WaitForChild("HumanoidRootPart")
local Mouse = LocalPlayer:GetMouse()

local Settings = {
    Speed = 16,
    JumpPower = 50,
    InfiniteJump = false,
    FOV = 70,
    AntiKick = false,
    KickEnabled = false,
    SpamActive = false,
    SpamInterval = 0.1
}

local SpamKickConnection = nil
local OwnerTarget = nil
local SelectedObject = nil
local InfiniteJumpConnection = nil
local AntiKickConnection = nil

-- ========== CORE FUNCTIONS ==========

local function SetSpeed(v)
    if Humanoid then
        Humanoid.WalkSpeed = v
        Settings.Speed = v
    end
end

local function SetJumpPower(v)
    if Humanoid then
        Humanoid.JumpPower = v
        Settings.JumpPower = v
    end
end

local function ToggleInfiniteJump(state)
    Settings.InfiniteJump = state
    if InfiniteJumpConnection then
        InfiniteJumpConnection:Disconnect()
        InfiniteJumpConnection = nil
    end
    if state then
        InfiniteJumpConnection = Humanoid:GetPropertyChangedSignal("Jump"):Connect(function()
            if Humanoid.Jump then
                task.wait(0.05)
                Humanoid:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end)
    end
end

local function SetFOV(v)
    local Cam = workspace.CurrentCamera
    if Cam then
        Cam.FieldOfView = v
        Settings.FOV = v
    end
end

local function KickPlayer(Target)
    if not Target or not Target.Character then return end
    local TR = Target.Character:FindFirstChild("HumanoidRootPart")
    if TR then
        TR.AssemblyLinearVelocity = Vector3.new(
            math.random(-150, 150),
            math.random(100, 250),
            math.random(-150, 150)
        )
        local Dir = (TR.Position - RootPart.Position).Unit
        TR.AssemblyLinearVelocity = Dir * 200 + Vector3.new(0, 100, 0)
    end
end

local function ToggleAntiKick(state)
    Settings.AntiKick = state
    if AntiKickConnection then
        AntiKickConnection:Disconnect()
        AntiKickConnection = nil
    end
    if state then
        AntiKickConnection = RunService.Heartbeat:Connect(function()
            if not Settings.AntiKick then
                AntiKickConnection:Disconnect()
                AntiKickConnection = nil
                return
            end
            if RootPart and RootPart.AssemblyLinearVelocity.Magnitude > 50 then
                RootPart.AssemblyLinearVelocity = RootPart.AssemblyLinearVelocity * 0.1
            end
        end)
    end
end

-- ========== SET OWNER ==========

local function GetObjectFromMouse()
    local target = Mouse.Target
    if target then
        local model = target
        while model.Parent and not model:IsA("Model") do
            model = model.Parent
        end
        return model or target
    end
    return nil
end

local function SetObjectOwner(Object, NewOwner)
    if not Object then return false end
    if Object:IsA("BasePart") then
        pcall(function() Object:SetNetworkOwner(NewOwner) end)
        return true
    end
    if Object:IsA("Model") then
        for _, child in ipairs(Object:GetDescendants()) do
            if child:IsA("BasePart") then
                pcall(function() child:SetNetworkOwner(NewOwner) end)
            end
        end
        return true
    end
    if Object:IsA("Tool") and Object.Parent then
        pcall(function() Object:SetNetworkOwner(NewOwner) end)
        return true
    end
    return false
end

local function GetPlayerByName(name)
    return Players:FindFirstChild(name)
end

-- ========== BLOB COMBO ==========

local function FindBlobman()
    for _, v in ipairs(workspace:GetDescendants()) do
        if v:IsA("Model") and v.Name:lower():find("blob") then
            return v
        end
    end
    return nil
end

local function FlingToBlob(Target)
    if not Target or not Target.Character then return end
    local TR = Target.Character:FindFirstChild("HumanoidRootPart")
    local Blob = FindBlobman()
    if not TR or not Blob then
        warn("[ToolBox] Target or Blob not found")
        return
    end
    local BlobPos = Blob:FindFirstChild("HumanoidRootPart") and Blob.HumanoidRootPart.Position or Blob.PrimaryPart.Position
    local Dir = (BlobPos - TR.Position).Unit
    TR.AssemblyLinearVelocity = Dir * 180 + Vector3.new(0, 200, 0)
    task.wait(0.3)
    if TR then
        TR.AssemblyLinearVelocity = Vector3.new(0, -50, 0)
        TR.CFrame = CFrame.new(BlobPos + Vector3.new(0, 5, 0))
    end
    print("[ToolBox] " .. Target.Name .. " -> Blob Success!")
end

local function GetNearestPlayer()
    local nearest, shortestDist = nil, math.huge
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local tr = player.Character:FindFirstChild("HumanoidRootPart")
            if tr then
                local dist = (RootPart.Position - tr.Position).Magnitude
                if dist < shortestDist then
                    shortestDist = dist
                    nearest = player
                end
            end
        end
    end
    return nearest
end

-- ========== SPAM KICK ==========

local function KickAllPlayers()
    for _, player in ipairs(Players:GetPlayers()) do
        if player ~= LocalPlayer and player.Character then
            local root = player.Character:FindFirstChild("HumanoidRootPart")
            if root then
                root.AssemblyLinearVelocity = Vector3.new(
                    math.random(-300, 300),
                    math.random(100, 400),
                    math.random(-300, 300)
                )
            end
        end
    end
end

local function StartSpamKick(interval)
    if SpamKickConnection then
        SpamKickConnection:Disconnect()
        SpamKickConnection = nil
    end
    Settings.SpamActive = true
    SpamKickConnection = RunService.Heartbeat:Connect(function()
        if not Settings.SpamActive then
            SpamKickConnection:Disconnect()
            SpamKickConnection = nil
            return
        end
        KickAllPlayers()
        task.wait(interval or 0.1)
    end)
    print("[ToolBox] Spam Kick Started!")
end

local function StopSpamKick()
    Settings.SpamActive = false
    if SpamKickConnection then
        SpamKickConnection:Disconnect()
        SpamKickConnection = nil
    end
    print("[ToolBox] Spam Kick Stopped")
end

local function ExecuteTabCombo()
    local target = GetNearestPlayer()
    if not target then
        print("[ToolBox] No target nearby")
        return
    end
    FlingToBlob(target)
end

-- ========== KEY INPUT ==========
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Tab then
        ExecuteTabCombo()
    end
end)

-- ========== MOBILE SUPPORT ==========
if UserInputService.TouchEnabled then
    local MobileBtn = Instance.new("TextButton")
    MobileBtn.Size = UDim2.new(0, 60, 0, 60)
    MobileBtn.Position = UDim2.new(0.85, 0, 0.5, 0)
    MobileBtn.BackgroundColor3 = Color3.fromRGB(100, 200, 255)
    MobileBtn.Text = "COMBO"
    MobileBtn.TextSize = 14
    MobileBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    MobileBtn.BorderSizePixel = 0
    MobileBtn.Parent = LocalPlayer.PlayerGui
    MobileBtn.MouseButton1Click:Connect(ExecuteTabCombo)
    print("[ToolBox] Mobile Mode Active")
end

-- ========== UI CREATE (OBSIDIAN STYLE) ==========

local function CreateUI()
    local ScreenGui = Instance.new("ScreenGui")
    ScreenGui.Name = "ToolBox"
    ScreenGui.Parent = LocalPlayer.PlayerGui

    local MainFrame = Instance.new("Frame")
    MainFrame.Size = UDim2.new(0, 340, 0, 650)
    MainFrame.Position = UDim2.new(0.5, -170, 0.5, -325)
    MainFrame.BackgroundColor3 = Color3.fromRGB(14, 14, 19)
    MainFrame.BackgroundTransparency = 0.08
    MainFrame.BorderSizePixel = 0
    MainFrame.ClipsDescendants = true
    MainFrame.Parent = ScreenGui

    -- Shadow
    local Shadow = Instance.new("Frame")
    Shadow.Size = UDim2.new(1, 12, 1, 12)
    Shadow.Position = UDim2.new(0, -6, 0, -6)
    Shadow.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    Shadow.BackgroundTransparency = 0.8
    Shadow.BorderSizePixel = 0
    Shadow.Parent = MainFrame

    -- Title
    local Title = Instance.new("TextLabel")
    Title.Size = UDim2.new(1, 0, 0, 44)
    Title.BackgroundColor3 = Color3.fromRGB(24, 24, 30)
    Title.Text = "TOOLBOX"
    Title.TextColor3 = Color3.fromRGB(200, 180, 255)
    Title.TextSize = 19
    Title.Font = Enum.Font.GothamBold
    Title.Parent = MainFrame

    -- Draggable
    local Draggable = Instance.new("Frame")
    Draggable.Size = UDim2.new(1, 0, 0, 44)
    Draggable.BackgroundTransparency = 1
    Draggable.Parent = MainFrame
    local dragging, dragStart, startPos
    Draggable.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = MainFrame.Position
        end
    end)
    Draggable.InputEnded:Connect(function() dragging = false end)
    Draggable.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            MainFrame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    -- Close
    local CloseBtn = Instance.new("TextButton")
    CloseBtn.Size = UDim2.new(0, 30, 0, 30)
    CloseBtn.Position = UDim2.new(1, -38, 0, 7)
    CloseBtn.BackgroundTransparency = 1
    CloseBtn.Text = "X"
    CloseBtn.TextColor3 = Color3.fromRGB(180, 180, 180)
    CloseBtn.TextSize = 16
    CloseBtn.Font = Enum.Font.GothamBold
    CloseBtn.Parent = MainFrame
    CloseBtn.MouseButton1Click:Connect(function() ScreenGui:Destroy() end)

    -- ====== UI HELPERS ======
    local function CreateSlider(text, min, max, default, callback, yPos)
        local container = Instance.new("Frame")
        container.Size = UDim2.new(1, -24, 0, 48)
        container.Position = UDim2.new(0, 12, 0, yPos)
        container.BackgroundTransparency = 1
        container.Parent = MainFrame

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.6, 0, 0, 18)
        label.BackgroundTransparency = 1
        label.Text = text .. ": " .. tostring(default)
        label.TextColor3 = Color3.fromRGB(210, 210, 225)
        label.TextSize = 12
        label.Font = Enum.Font.GothamMedium
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = container

        local slider = Instance.new("Frame")
        slider.Size = UDim2.new(1, 0, 0, 5)
        slider.Position = UDim2.new(0, 0, 0.5, 6)
        slider.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
        slider.BorderSizePixel = 0
        slider.Parent = container

        local fill = Instance.new("Frame")
        fill.Size = UDim2.new((default - min) / (max - min), 0, 1, 0)
        fill.BackgroundColor3 = Color3.fromRGB(150, 120, 255)
        fill.BorderSizePixel = 0
        fill.Parent = slider

        local function update(input)
            local pos = math.clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
            local value = math.round((pos * (max - min) + min) * 10) / 10
            fill.Size = UDim2.new(pos, 0, 1, 0)
            label.Text = text .. ": " .. tostring(value)
            callback(value)
        end

        slider.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then update(input) end
        end)
        slider.InputChanged:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseMovement then update(input) end
        end)
        return container
    end

    local function CreateToggle(text, default, callback, yPos)
        local container = Instance.new("Frame")
        container.Size = UDim2.new(1, -24, 0, 34)
        container.Position = UDim2.new(0, 12, 0, yPos)
        container.BackgroundTransparency = 1
        container.Parent = MainFrame

        local label = Instance.new("TextLabel")
        label.Size = UDim2.new(0.7, 0, 0, 34)
        label.BackgroundTransparency = 1
        label.Text = text
        label.TextColor3 = Color3.fromRGB(210, 210, 225)
        label.TextSize = 12
        label.Font = Enum.Font.GothamMedium
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.Parent = container

        local toggleBtn = Instance.new("Frame")
        toggleBtn.Size = UDim2.new(0, 38, 0, 20)
        toggleBtn.Position = UDim2.new(0.85, 0, 0.5, -10)
        toggleBtn.BackgroundColor3 = default and Color3.fromRGB(150, 120, 255) or Color3.fromRGB(45, 45, 55)
        toggleBtn.BorderSizePixel = 0
        toggleBtn.Parent = container

        local circle = Instance.new("Frame")
        circle.Size = UDim2.new(0, 16, 0, 16)
        circle.Position = default and UDim2.new(0, 20, 0, 2) or UDim2.new(0, 2, 0, 2)
        circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
        circle.BorderSizePixel = 0
        circle.Parent = toggleBtn

        local toggled = default
        toggleBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 then
                toggled = not toggled
                toggleBtn.BackgroundColor3 = toggled and Color3.fromRGB(150, 120, 255) or Color3.fromRGB(45, 45, 55)
                circle.Position = toggled and UDim2.new(0, 20, 0, 2) or UDim2.new(0, 2, 0, 2)
                callback(toggled)
            end
        end)
        return container
    end

    -- ====== UI LAYOUT ======
    local Y = 52

    CreateSlider("Speed", 10, 100, Settings.Speed, function(v) SetSpeed(v) end, Y)
    Y = Y + 52
    CreateSlider("Jump Power", 30, 200, Settings.JumpPower, function(v) SetJumpPower(v) end, Y)
    Y = Y + 52
    CreateSlider("FOV", 1, 120, Settings.FOV, function(v) SetFOV(v) end, Y)
    Y = Y + 52

    CreateToggle("Infinite Jump", false, function(v) ToggleInfiniteJump(v) end, Y)
    Y = Y + 38
    CreateToggle("Anti-Kick", false, function(v) ToggleAntiKick(v) end, Y)
    Y = Y + 38
    CreateToggle("Kick Mode", false, function(v)
        Settings.KickEnabled = v
        if v then
            Mouse.Button1Down:Connect(function()
                if not Settings.KickEnabled then return end
                local target = Mouse.Target
                if target then
                    local player = Players:GetPlayerFromCharacter(target.Parent)
                    if player and player ~= LocalPlayer then KickPlayer(player) end
                end
            end)
        end
    end, Y)
    Y = Y + 38

    -- Divider
    local Div = Instance.new("Frame")
    Div.Size = UDim2.new(0.9, 0, 0, 1.5)
    Div.Position = UDim2.new(0.05, 0, 0, Y)
    Div.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    Div.BorderSizePixel = 0
    Div.Parent = MainFrame
    Y = Y + 14

    local SecTitle = Instance.new("TextLabel")
    SecTitle.Size = UDim2.new(1, -24, 0, 18)
    SecTitle.Position = UDim2.new(0, 12, 0, Y)
    SecTitle.BackgroundTransparency = 1
    SecTitle.Text = "SET OWNER"
    SecTitle.TextColor3 = Color3.fromRGB(255, 200, 100)
    SecTitle.TextSize = 13
    SecTitle.Font = Enum.Font.GothamBold
    SecTitle.TextXAlignment = Enum.TextXAlignment.Left
    SecTitle.Parent = MainFrame
    Y = Y + 22

    -- SetOwner UI
    local SelectBtn = Instance.new("TextButton")
    SelectBtn.Size = UDim2.new(0.44, -6, 0, 28)
    SelectBtn.Position = UDim2.new(0, 12, 0, Y)
    SelectBtn.BackgroundColor3 = Color3.fromRGB(35, 35, 48)
    SelectBtn.Text = "Select Object"
    SelectBtn.TextColor3 = Color3.fromRGB(210, 210, 225)
    SelectBtn.TextSize = 11
    SelectBtn.Font = Enum.Font.GothamMedium
    SelectBtn.BorderSizePixel = 0
    SelectBtn.Parent = MainFrame

    local SelLabel = Instance.new("TextLabel")
    SelLabel.Size = UDim2.new(0.44, -6, 0, 28)
    SelLabel.Position = UDim2.new(0.52, 0, 0, Y)
    SelLabel.BackgroundColor3 = Color3.fromRGB(25, 25, 38)
    SelLabel.Text = "None"
    SelLabel.TextColor3 = Color3.fromRGB(180, 180, 190)
    SelLabel.TextSize = 10
    SelLabel.Font = Enum.Font.GothamMedium
    SelLabel.TextXAlignment = Enum.TextXAlignment.Center
    SelLabel.BorderSizePixel = 0
    SelLabel.Parent = MainFrame

    SelectBtn.MouseButton1Click:Connect(function()
        local obj = GetObjectFromMouse()
        SelectedObject = obj
        SelLabel.Text = obj and obj.Name or "None"
    end)

    Y = Y + 34

    local SetBtn = Instance.new("TextButton")
    SetBtn.Size = UDim2.new(0.9, 0, 0, 30)
    SetBtn.Position = UDim2.new(0.05, 0, 0, Y)
    SetBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 50)
    SetBtn.Text = "SET OWNER"
    SetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    SetBtn.TextSize = 13
    SetBtn.Font = Enum.Font.GothamBold
    SetBtn.BorderSizePixel = 0
    SetBtn.Parent = MainFrame

    SetBtn.MouseButton1Click:Connect(function()
        if not SelectedObject then
            print("[ToolBox] Select an object first!")
            return
        end
        local success = SetObjectOwner(SelectedObject, LocalPlayer)
        print(success and "[ToolBox] Owner changed!" or "[ToolBox] Failed!")
        SetBtn.BackgroundColor3 = success and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(200, 0, 0)
        task.wait(0.5)
        SetBtn.BackgroundColor3 = Color3.fromRGB(200, 150, 50)
    end)

    Y = Y + 38

    -- Divider 2
    local Div2 = Instance.new("Frame")
    Div2.Size = UDim2.new(0.9, 0, 0, 1.5)
    Div2.Position = UDim2.new(0.05, 0, 0, Y)
    Div2.BackgroundColor3 = Color3.fromRGB(50, 50, 70)
    Div2.BorderSizePixel = 0
    Div2.Parent = MainFrame
    Y = Y + 14

    local SpamTitle = Instance.new("TextLabel")
    SpamTitle.Size = UDim2.new(1, -24, 0, 18)
    SpamTitle.Position = UDim2.new(0, 12, 0, Y)
    SpamTitle.BackgroundTransparency = 1
    SpamTitle.Text = "SPAM LOOP KICK"
    SpamTitle.TextColor3 = Color3.fromRGB(255, 100, 100)
    SpamTitle.TextSize = 13
    SpamTitle.Font = Enum.Font.GothamBold
    SpamTitle.TextXAlignment = Enum.TextXAlignment.Left
    SpamTitle.Parent = MainFrame
    Y = Y + 22

    local StartSpam = Instance.new("TextButton")
    StartSpam.Size = UDim2.new(0.44, -6, 0, 30)
    StartSpam.Position = UDim2.new(0, 12, 0, Y)
    StartSpam.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
    StartSpam.Text = "START"
    StartSpam.TextColor3 = Color3.fromRGB(255, 255, 255)
    StartSpam.TextSize = 12
    StartSpam.Font = Enum.Font.GothamBold
    StartSpam.BorderSizePixel = 0
    StartSpam.Parent = MainFrame

    local StopSpam = Instance.new("TextButton")
    StopSpam.Size = UDim2.new(0.44, -6, 0, 30)
    StopSpam.Position = UDim2.new(0.52, 0, 0, Y)
    StopSpam.BackgroundColor3 = Color3.fromRGB(45, 45, 55)
    StopSpam.Text = "STOP"
    StopSpam.TextColor3 = Color3.fromRGB(255, 255, 255)
    StopSpam.TextSize = 12
    StopSpam.Font = Enum.Font.GothamBold
    StopSpam.BorderSizePixel = 0
    StopSpam.Parent = MainFrame

    Y = Y + 36

    CreateSlider("Interval", 0.05, 1, 0.1, function(v) Settings.SpamInterval = v end, Y)
    Y = Y + 48

    StartSpam.MouseButton1Click:Connect(function()
        if Settings.SpamActive then
            print("[ToolBox] Already running!")
            return
        end
        StartSpamKick(Settings.SpamInterval)
        StartSpam.BackgroundColor3 = Color3.fromRGB(255, 80, 80)
        StartSpam.Text = "RUNNING..."
    end)

    StopSpam.MouseButton1Click:Connect(function()
        StopSpamKick()
        StartSpam.BackgroundColor3 = Color3.fromRGB(180, 30, 30)
        StartSpam.Text = "START"
    end)

    -- Footer
    local Footer = Instance.new("TextLabel")
    Footer.Size = UDim2.new(1, 0, 0, 22)
    Footer.Position = UDim2.new(0, 0, 1, -22)
    Footer.BackgroundColor3 = Color3.fromRGB(20, 20, 28)
    Footer.Text = "Tab: Auto Combo  |  X Close"
    Footer.TextColor3 = Color3.fromRGB(130, 130, 160)
    Footer.TextSize = 10
    Footer.Font = Enum.Font.GothamMedium
    Footer.Parent = MainFrame
end

-- ========== EXECUTE ==========
CreateUI()
SetFOV(Settings.FOV)

LocalPlayer.CharacterAdded:Connect(function(newChar)
    Character = newChar
    Humanoid = Character:WaitForChild("Humanoid")
    RootPart = Character:WaitForChild("HumanoidRootPart")
    SetSpeed(Settings.Speed)
    SetJumpPower(Settings.JumpPower)
    SetFOV(Settings.FOV)
end)

print("ToolBox Loaded Successfully!")
print("💎👑💎 OWNER by Big")