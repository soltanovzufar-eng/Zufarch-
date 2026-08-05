--[[
    ============================================
    🔥 MM2 ULTIMATE MENU v19.0
    ============================================
    ДОРАБОТАННЫЙ AIMBOT:
    - Настройка прицельной части
    - Плавность наведения
    - FOV (радиус поиска)
    - Авто-стрельба
    - Визуальный FOV круг
    - Предупреждение о цели
    - Регулировка скорости наведения
    - Игнорирование стены
    - Только мардеры
    ============================================
--]]

-- ==============================================
-- НАСТРОЙКИ
-- ==============================================
local Config = {
    NoClip = {Enabled = false},
    ESP = {Enabled = true, ShowNames = true, ShowBoxes = true, ShowLines = true},
    Aimbot = {
        Enabled = true,
        AutoShoot = true,
        AimPart = "Head",
        FOV = 200,
        Smoothness = 0.3,
        AimSpeed = 5,
        WallCheck = false,
        OnlyMurderer = true,
        ShowFOV = true,
        ShowWarning = true,
    },
    Farm = {Enabled = true, Teleport = true, Radius = 80},
    Fly = {Enabled = false, Speed = 50, Smooth = true},
    Speed = {Enabled = false, Value = 40},
    AntiAFK = {Enabled = true},
    Invisible = {Enabled = false},
    Stretch = {Enabled = false},
    BHop = {
        Enabled = false,
        Mode = "Normal",
        Power = 1.2,
        SpeedMultiplier = 1.5,
        AutoJump = true,
        JumpPower = 50,
    },
    SheriffFling = {
        Enabled = false,
        Power = 80,
        Direction = "Random",
        Delay = 0.5,
    },
    AntiFling = {
        Enabled = false,
        Mode = "Hard",
    },
    Clouds = {
        Enabled = false,
        Color = Color3.fromRGB(255, 255, 255),
        Size = 10,
        Transparency = 0.3,
        MoveSpeed = 0.5,
        Count = 20,
    },
    AutoPickup = {
        Enabled = true,
        Speed = 5,
        Radius = 50,
        AutoEquip = true,
    },
    Wallbang = {
        Enabled = true,
        Damage = 100,
        Range = 500,
    },
}

-- ==============================================
-- ОСНОВНАЯ СИСТЕМА
-- ==============================================
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local VirtualUser = game:GetService("VirtualUser")

-- ==============================================
-- УВЕДОМЛЕНИЯ
-- ==============================================
local function Notify(text)
    pcall(function()
        game:GetService("StarterGui"):SetCore("SendNotification", {
            Title = "MM2 MENU",
            Text = text,
            Duration = 1
        })
    end)
end

-- ==============================================
-- ФУНКЦИЯ ОПРЕДЕЛЕНИЯ РОЛИ
-- ==============================================
local function GetPlayerRole(player)
    if not player or not player.Character then return "Innocent" end
    if player.Character:FindFirstChild("Murderer") or player.Backpack:FindFirstChild("Knife") or player.Character:FindFirstChild("Knife") then
        return "Murderer"
    end
    if player.Backpack:FindFirstChild("Gun") or player.Character:FindFirstChild("Gun") or player.Backpack:FindFirstChild("Pistol") then
        return "Sheriff"
    end
    return "Innocent"
end

local function GetRoleColor(role)
    if role == "Murderer" then return Color3.fromRGB(255, 50, 50)
    elseif role == "Sheriff" then return Color3.fromRGB(50, 150, 255)
    else return Color3.fromRGB(50, 255, 50) end
end

local function GetRoleText(role)
    if role == "Murderer" then return "🔴 МАРДЕР"
    elseif role == "Sheriff" then return "🔵 ШЕРИФ"
    else return "🟢 МИРНЫЙ" end
end

-- ==============================================
-- AIMBOT ПЕРЕМЕННЫЕ
-- ==============================================
local AimbotTarget = nil
local AimbotWarning = Instance.new("TextLabel")
AimbotWarning.Size = UDim2.new(0, 300, 0, 40)
AimbotWarning.Position = UDim2.new(0.5, -150, 0.05, 0)
AimbotWarning.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
AimbotWarning.BackgroundTransparency = 0.3
AimbotWarning.Text = "🔴 МАРДЕР В ЗОНЕ!"
AimbotWarning.TextColor3 = Color3.fromRGB(255, 255, 255)
AimbotWarning.TextSize = 24
AimbotWarning.Font = Enum.Font.GothamBold
AimbotWarning.Visible = false
AimbotWarning.Parent = nil

-- FOV Круг
local FOVCircle = Instance.new("Frame")
FOVCircle.Size = UDim2.new(0, 0, 0, 0)
FOVCircle.Position = UDim2.new(0.5, 0, 0.5, 0)
FOVCircle.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
FOVCircle.BackgroundTransparency = 0.8
FOVCircle.BorderSizePixel = 2
FOVCircle.BorderColor3 = Color3.fromRGB(255, 50, 50)
FOVCircle.Visible = false
FOVCircle.ZIndex = 5
FOVCircle.Parent = nil

local FOVCorner = Instance.new("UICorner")
FOVCorner.CornerRadius = UDim.new(1, 0)
FOVCorner.Parent = FOVCircle

-- ==============================================
-- СОЗДАНИЕ GUI
-- ==============================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Parent = game.CoreGui
ScreenGui.Name = "MM2_MENU"
ScreenGui.ResetOnSpawn = false

-- Добавляем элементы в GUI
AimbotWarning.Parent = ScreenGui
FOVCircle.Parent = ScreenGui

-- ==============================================
-- КНОПКА ВЫСТРЕЛА
-- ==============================================
local ShootButton = Instance.new("TextButton")
ShootButton.Size = UDim2.new(0, 90, 0, 90)
ShootButton.Position = UDim2.new(0.5, -45, 0.7, 0)
ShootButton.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
ShootButton.BackgroundTransparency = 0.1
ShootButton.Text = "🔫\nВЫСТРЕЛ"
ShootButton.TextColor3 = Color3.fromRGB(255, 255, 255)
ShootButton.TextSize = 18
ShootButton.Font = Enum.Font.GothamBold
ShootButton.Visible = false
ShootButton.Parent = ScreenGui

local ShootCorner = Instance.new("UICorner")
ShootCorner.CornerRadius = UDim.new(1, 0)
ShootCorner.Parent = ShootButton

local ShootShadow = Instance.new("UIShadow")
ShootShadow.Parent = ShootButton

-- ==============================================
-- ФУНКЦИЯ ПОЛУЧЕНИЯ ЛУЧШЕЙ ЦЕЛИ
-- ==============================================
local function GetBestTarget()
    if not Config.Aimbot.Enabled then return nil end
    
    local bestTarget = nil
    local bestDistance = Config.Aimbot.FOV
    local mousePos = UserInputService:GetMouseLocation()
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        
        -- Проверяем, что это мардер (если включено)
        if Config.Aimbot.OnlyMurderer then
            local role = GetPlayerRole(player)
            if role ~= "Murderer" then 
                if Config.Aimbot.ShowWarning then
                    AimbotWarning.Visible = false
                end
                continue 
            end
        end
        
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then continue end
        
        local rootPart = player.Character:FindFirstChild(Config.Aimbot.AimPart) or player.Character.HumanoidRootPart
        if not rootPart then continue end
        
        -- Проверка стены (если включено)
        if Config.Aimbot.WallCheck then
            local ray = Ray.new(Camera.CFrame.Position, (rootPart.Position - Camera.CFrame.Position).Unit * 1000)
            local hit, _ = workspace:FindPartOnRay(ray, LocalPlayer.Character)
            if hit and not hit:IsDescendantOf(player.Character) then
                continue
            end
        end
        
        local screenPos, onScreen = Camera:WorldToScreenPoint(rootPart.Position)
        if not onScreen then continue end
        
        local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(mousePos.X, mousePos.Y)).Magnitude
        
        if distance < bestDistance then
            bestDistance = distance
            bestTarget = player
        end
    end
    
    return bestTarget
end

-- ==============================================
-- ФУНКЦИЯ НАВЕДЕНИЯ
-- ==============================================
local function AimAt(target)
    if not target or not target.Character then return false
    
    local aimPart = target.Character:FindFirstChild(Config.Aimbot.AimPart) or target.Character:FindFirstChild("HumanoidRootPart")
    if not aimPart then return false end
    
    local targetPos = aimPart.Position
    
    -- Добавляем смещение для разных частей тела
    if Config.Aimbot.AimPart == "Head" then
        targetPos = targetPos + Vector3.new(0, 0.5, 0)
    elseif Config.Aimbot.AimPart == "Torso" then
        targetPos = targetPos + Vector3.new(0, -0.5, 0)
    end
    
    local direction = (targetPos - Camera.CFrame.Position).Unit
    local newCFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + direction)
    
    -- Плавность наведения
    local smoothness = Config.Aimbot.Smoothness
    local aimSpeed = Config.Aimbot.AimSpeed
    
    if smoothness > 0 and aimSpeed > 0 then
        local lerpAmount = 1 - smoothness
        Camera.CFrame = Camera.CFrame:Lerp(newCFrame, lerpAmount * aimSpeed * 0.2)
    else
        Camera.CFrame = newCFrame
    end
    
    return true
end

-- ==============================================
-- ФУНКЦИЯ АВТО-СТРЕЛЬБЫ
-- ==============================================
local function AutoShoot()
    if not Config.Aimbot.AutoShoot then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local tool = character:FindFirstChildOfClass("Tool")
    if not tool or not (tool.Name:lower():find("gun") or tool.Name:lower():find("pistol")) then
        return
    end
    
    local mouse = LocalPlayer:GetMouse()
    if not mouse then return end
    
    mouse.Button1Down:Fire()
    wait(0.05)
    mouse.Button1Up:Fire()
end

-- ==============================================
-- ОБНОВЛЕНИЕ FOV КРУГА
-- ==============================================
local function UpdateFOV()
    if not Config.Aimbot.ShowFOV or not Config.Aimbot.Enabled then
        FOVCircle.Visible = false
        return
    end
    
    local fovSize = Config.Aimbot.FOV * 2
    FOVCircle.Size = UDim2.new(0, fovSize, 0, fovSize)
    FOVCircle.Position = UDim2.new(0.5, -fovSize/2, 0.5, -fovSize/2)
    FOVCircle.Visible = true
    
    -- Меняем цвет при наличии цели
    if AimbotTarget then
        FOVCircle.BorderColor3 = Color3.fromRGB(0, 255, 0)
        FOVCircle.BackgroundColor3 = Color3.fromRGB(0, 255, 0)
    else
        FOVCircle.BorderColor3 = Color3.fromRGB(255, 50, 50)
        FOVCircle.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    end
end

-- ==============================================
-- ОСНОВНОЙ ЦИКЛ AIMBOT
-- ==============================================
RunService.RenderStepped:Connect(function()
    -- Обновляем FOV
    UpdateFOV()
    
    -- Ищем цель
    local target = GetBestTarget()
    AimbotTarget = target
    
    -- Показываем предупреждение
    if Config.Aimbot.ShowWarning and target then
        AimbotWarning.Visible = true
        AimbotWarning.Text = "🔴 МАРДЕР В ЗОНЕ! (" .. target.Name .. ")"
        AimbotWarning.TextColor3 = Color3.fromRGB(255, 50, 50)
    else
        AimbotWarning.Visible = false
    end
    
    -- Наводимся и стреляем
    if target then
        local success = AimAt(target)
        if success and Config.Aimbot.AutoShoot then
            AutoShoot()
        end
    end
end)

-- ==============================================
-- ПРОВЕРКА РОЛИ ДЛЯ КНОПКИ ВЫСТРЕЛА
-- ==============================================
local function UpdateShootButton()
    local role = GetPlayerRole(LocalPlayer)
    ShootButton.Visible = (role == "Sheriff")
end

LocalPlayer.CharacterAdded:Connect(function()
    wait(1)
    UpdateShootButton()
end)

RunService.RenderStepped:Connect(UpdateShootButton)

-- ==============================================
-- ВЫСТРЕЛ ЧЕРЕЗ СТЕНЫ
-- ==============================================
local function WallbangShoot()
    if not Config.Wallbang.Enabled then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local tool = character:FindFirstChildOfClass("Tool")
    if not tool or not (tool.Name:lower():find("gun") or tool.Name:lower():find("pistol")) then
        Notify("🔫 Возьми пистолет сначала!")
        return
    end
    
    local target = nil
    local targetDistance = Config.Wallbang.Range
    
    for _, player in pairs(Players:GetPlayers()) do
        if player == LocalPlayer then continue end
        if GetPlayerRole(player) ~= "Murderer" then continue end
        if not player.Character or not player.Character:FindFirstChild("HumanoidRootPart") then continue end
        
        local rootPart = player.Character.HumanoidRootPart
        local distance = (rootPart.Position - character.HumanoidRootPart.Position).Magnitude
        
        if distance < targetDistance then
            targetDistance = distance
            target = player
        end
    end
    
    if not target then
        Notify("❌ Мардер не найден!")
        return
    end
    
    local targetRoot = target.Character.HumanoidRootPart
    local targetPos = targetRoot.Position
    local targetHead = target.Character:FindFirstChild("Head")
    if targetHead then targetPos = targetHead.Position end
    
    local direction = (targetPos - Camera.CFrame.Position).Unit
    local newCFrame = CFrame.new(Camera.CFrame.Position, Camera.CFrame.Position + direction)
    Camera.CFrame = newCFrame
    
    wait(0.05)
    
    local bullet = Instance.new("Part")
    bullet.Size = Vector3.new(0.5, 0.5, 5)
    bullet.Material = Enum.Material.Neon
    bullet.Color = Color3.fromRGB(255, 200, 50)
    bullet.Transparency = 0.5
    bullet.CanCollide = false
    bullet.Anchored = false
    bullet.Parent = workspace
    
    local gunPos = character.HumanoidRootPart.Position + Vector3.new(0, 1.5, 0)
    bullet.Position = gunPos
    
    local bulletDirection = (targetPos - gunPos).Unit
    bullet.Velocity = bulletDirection * 500
    
    local bulletGlow = Instance.new("PointLight")
    bulletGlow.Color = Color3.fromRGB(255, 200, 50)
    bulletGlow.Range = 10
    bulletGlow.Brightness = 5
    bulletGlow.Parent = bullet
    
    game:GetService("Debris"):AddItem(bullet, 0.5)
    
    local humanoid = target.Character:FindFirstChild("Humanoid")
    if humanoid then
        humanoid.Health = humanoid.Health - Config.Wallbang.Damage
        
        local hitEffect = Instance.new("Part")
        hitEffect.Size = Vector3.new(2, 2, 2)
        hitEffect.Material = Enum.Material.Neon
        hitEffect.Color = Color3.fromRGB(255, 200, 50)
        hitEffect.Transparency = 0.3
        hitEffect.CanCollide = false
        hitEffect.Anchored = true
        hitEffect.Position = targetPos
        hitEffect.Parent = workspace
        
        local hitGlow = Instance.new("PointLight")
        hitGlow.Color = Color3.fromRGB(255, 200, 50)
        hitGlow.Range = 15
        hitGlow.Brightness = 10
        hitGlow.Parent = hitEffect
        
        game:GetService("Debris"):AddItem(hitEffect, 0.3)
        
        Notify("💥 Попадание в мардера! Урон: " .. Config.Wallbang.Damage)
        
        if humanoid.Health <= 0 then
            Notify("☠️ Мардер убит!")
        end
    end
    
    local smoke = Instance.new("Part")
    smoke.Size = Vector3.new(3, 3, 3)
    smoke.Material = Enum.Material.Neon
    smoke.Color = Color3.fromRGB(100, 100, 100)
    smoke.Transparency = 0.7
    smoke.CanCollide = false
    smoke.Anchored = true
    smoke.Position = gunPos
    smoke.Parent = workspace
    game:GetService("Debris"):AddItem(smoke, 0.2)
end

ShootButton.MouseButton1Click:Connect(WallbangShoot)

-- ==============================================
-- B-HOP
-- ==============================================
local bHopState = {Jumping = false, LastJump = 0, JumpCount = 0}

local function BHopPulse()
    if not Config.BHop.Enabled then return end
    
    local character = LocalPlayer.Character
    if not character then return end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local rootPart = character:FindFirstChild("HumanoidRootPart")
    if not rootPart then return end
    
    local onGround = humanoid.FloorMaterial ~= Enum.Material.Air
    local velocity = rootPart.Velocity
    local speed = velocity.Magnitude
    
    local power = Config.BHop.Power
    local speedMult = Config.BHop.SpeedMultiplier
    local jumpPower = Config.BHop.JumpPower
    
    if Config.BHop.Mode == "Speed" then
        power = power * 1.5
        speedMult = speedMult * 1.3
        jumpPower = jumpPower * 1.2
    elseif Config.BHop.Mode == "Ultra" then
        power = power * 2.5
        speedMult = speedMult * 2
        jumpPower = jumpPower * 1.8
    end
    
    local moveDirection = Vector3.new(0, 0, 0)
    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
        moveDirection = moveDirection + Camera.CFrame.LookVector * Vector3.new(1, 0, 1)
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
        moveDirection = moveDirection - Camera.CFrame.LookVector * Vector3.new(1, 0, 1)
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
        moveDirection = moveDirection - Camera.CFrame.RightVector * Vector3.new(1, 0, 1)
    end
    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
        moveDirection = moveDirection + Camera.CFrame.RightVector * Vector3.new(1, 0, 1)
    end
    
    moveDirection = moveDirection.Unit
    
    if moveDirection.Magnitude > 0 and speed > 1 then
        local newVelocity = velocity
        newVelocity = newVelocity + moveDirection * power * 2
        rootPart.Velocity = newVelocity
    end
    
    if onGround and Config.BHop.AutoJump then
        humanoid.Jump = true
        
        if speed > 5 then
            local jumpBoost = Vector3.new(0, jumpPower * 0.5, 0)
            rootPart.Velocity = rootPart.Velocity + jumpBoost
        end
        
        if moveDirection.Magnitude > 0 then
            rootPart.Velocity = rootPart.Velocity + moveDirection * power * 0.5
        end
        
        bHopState.JumpCount = bHopState.JumpCount + 1
        bHopState.Jumping = true
        bHopState.LastJump = tick()
    end
    
    if not onGround and bHopState.Jumping then
        if tick() - bHopState.LastJump > 0.5 then
            bHopState.Jumping = false
            bHopState.JumpCount = 0
        end
    end
end

RunService.RenderStepped:Connect(BHopPulse)

-- ==============================================
-- ГЛАВНОЕ МЕНЮ (УПРОЩЁННОЕ ДЛЯ ЭКОНОМИИ МЕСТА)
-- ==============================================
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 350, 0, 570)
MainFrame.Position = UDim2.new(0.5, -175, 0.5, -285)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 30)
MainFrame.BackgroundTransparency = 0.1
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = ScreenGui

local MainCorner = Instance.new("UICorner")
MainCorner.CornerRadius = UDim.new(0, 16)
MainCorner.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 45)
Title.BackgroundColor3 = Color3.fromRGB(40, 40, 70)
Title.BackgroundTransparency = 0.3
Title.Text = "🔥 MM2 ULTIMATE v19"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.TextSize = 18
Title.Font = Enum.Font.GothamBold
Title.Parent = MainFrame

local TitleCorner = Instance.new("UICorner")
TitleCorner.CornerRadius = UDim.new(0, 16)
TitleCorner.Parent = Title

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 35, 0, 35)
CloseBtn.Position = UDim2.new(1, -40, 0, 5)
CloseBtn.BackgroundTransparency = 1
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
CloseBtn.TextSize = 22
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.Parent = Title

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

local ScrollContainer = Instance.new("ScrollingFrame")
ScrollContainer.Size = UDim2.new(1, 0, 1, -45)
ScrollContainer.Position = UDim2.new(0, 0, 0, 45)
ScrollContainer.BackgroundTransparency = 1
ScrollContainer.BorderSizePixel = 0
ScrollContainer.ScrollBarThickness = 5
ScrollContainer.ScrollBarImageColor3 = Color3.fromRGB(100, 150, 255)
ScrollContainer.CanvasSize = UDim2.new(0, 0, 0, 0)
ScrollContainer.Parent = MainFrame

-- ==============================================
-- ФУНКЦИИ СОЗДАНИЯ КНОПОК
-- ==============================================
local function CreateMenuButton(text, icon, color, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -10, 0, 38)
    btn.Position = UDim2.new(0, 5, 0, yPos)
    btn.BackgroundColor3 = color or Color3.fromRGB(40, 40, 65)
    btn.BackgroundTransparency = 0.3
    btn.Text = icon .. "  " .. text
    btn.TextColor3 = Color3.fromRGB(255, 255, 255)
    btn.TextSize = 14
    btn.Font = Enum.Font.GothamMedium
    btn.TextXAlignment = Enum.TextXAlignment.Left
    btn.Parent = ScrollContainer
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 10)
    btnCorner.Parent = btn
    
    local status = Instance.new("TextLabel")
    status.Size = UDim2.new(0, 50, 1, 0)
    status.Position = UDim2.new(1, -55, 0, 0)
    status.BackgroundTransparency = 1
    status.Text = "OFF"
    status.TextColor3 = Color3.fromRGB(200, 50, 50)
    status.TextSize = 13
    status.Font = Enum.Font.GothamBold
    status.TextXAlignment = Enum.TextXAlignment.Right
    status.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        callback(btn, status)
    end)
    
    return btn, status
end

local function CreateSettingButton(text, yPos, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, -20, 0, 30)
    btn.Position = UDim2.new(0, 10, 0, yPos)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 80)
    btn.BackgroundTransparency = 0.3
    btn.Text = text
    btn.TextColor3 = Color3.fromRGB(200, 200, 255)
    btn.TextSize = 12
    btn.Font = Enum.Font.GothamMedium
    btn.Parent = ScrollContainer
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 6)
    btnCorner.Parent = btn
    
    btn.MouseButton1Click:Connect(function()
        callback(btn)
    end)
    
    return btn
end

local function UpdateCanvas()
    local totalHeight = 10
    for _, child in pairs(ScrollContainer:GetChildren()) do
        if child:IsA("Frame") or child:IsA("TextButton") or child:IsA("TextLabel") then
            totalHeight = totalHeight + child.Size.Y.Offset + 5
        end
    end
    ScrollContainer.CanvasSize = UDim2.new(0, 0, 0, totalHeight + 20)
end

-- ==============================================
-- СОЗДАНИЕ МЕНЮ (ТОЛЬКО ВАЖНЫЕ ФУНКЦИИ)
-- ==============================================
local yPos = 10

-- NoClip
CreateMenuButton("NoClip", "🧊", Color3.fromRGB(50, 200, 200), yPos, function(btn, status)
    Config.NoClip.Enabled = not Config.NoClip.Enabled
    status.Text = Config.NoClip.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.NoClip.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.NoClip.Enabled and Color3.fromRGB(50, 200, 200) or Color3.fromRGB(40, 40, 65)
    Notify("NoClip: " .. (Config.NoClip.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

-- ESP
CreateMenuButton("ESP", "👁️", Color3.fromRGB(80, 50, 180), yPos, function(btn, status)
    Config.ESP.Enabled = not Config.ESP.Enabled
    status.Text = Config.ESP.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.ESP.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.ESP.Enabled and Color3.fromRGB(80, 50, 180) or Color3.fromRGB(40, 40, 65)
    Notify("ESP: " .. (Config.ESP.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

-- AIMBOT (ГЛАВНЫЙ)
CreateMenuButton("Aimbot", "🎯", Color3.fromRGB(180, 50, 50), yPos, function(btn, status)
    Config.Aimbot.Enabled = not Config.Aimbot.Enabled
    status.Text = Config.Aimbot.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.Aimbot.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.Aimbot.Enabled and Color3.fromRGB(180, 50, 50) or Color3.fromRGB(40, 40, 65)
    Notify("Aimbot: " .. (Config.Aimbot.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

-- Настройки Aimbot
CreateSettingButton("🎯 Цель: " .. Config.Aimbot.AimPart, yPos, function(btn)
    local parts = {"Head", "Torso", "HumanoidRootPart"}
    local current = Config.Aimbot.AimPart
    local index = table.find(parts, current) or 1
    index = index % #parts + 1
    Config.Aimbot.AimPart = parts[index]
    btn.Text = "🎯 Цель: " .. Config.Aimbot.AimPart
end)
yPos = yPos + 35

CreateSettingButton("📐 FOV: " .. Config.Aimbot.FOV, yPos, function(btn)
    local fovs = {50, 100, 150, 200, 250, 300, 350, 400, 500}
    local current = Config.Aimbot.FOV
    local index = table.find(fovs, current) or 1
    index = index % #fovs + 1
    Config.Aimbot.FOV = fovs[index]
    btn.Text = "📐 FOV: " .. Config.Aimbot.FOV
end)
yPos = yPos + 35

CreateSettingButton("⚡ Плавность: " .. Config.Aimbot.Smoothness, yPos, function(btn)
    local smoothness = {0.05, 0.1, 0.2, 0.3, 0.4, 0.5, 0.7, 0.9}
    local current = Config.Aimbot.Smoothness
    local index = table.find(smoothness, current) or 1
    index = index % #smoothness + 1
    Config.Aimbot.Smoothness = smoothness[index]
    btn.Text = "⚡ Плавность: " .. Config.Aimbot.Smoothness
end)
yPos = yPos + 35

CreateSettingButton("🚀 Скорость: " .. Config.Aimbot.AimSpeed, yPos, function(btn)
    local speeds = {1, 2, 3, 4, 5, 6, 7, 8, 9, 10}
    local current = Config.Aimbot.AimSpeed
    local index = table.find(speeds, current) or 1
    index = index % #speeds + 1
    Config.Aimbot.AimSpeed = speeds[index]
    btn.Text = "🚀 Скорость: " .. Config.Aimbot.AimSpeed
end)
yPos = yPos + 35

CreateSettingButton("🔫 Авто-стрельба: " .. (Config.Aimbot.AutoShoot and "ON" or "OFF"), yPos, function(btn)
    Config.Aimbot.AutoShoot = not Config.Aimbot.AutoShoot
    btn.Text = "🔫 Авто-стрельба: " .. (Config.Aimbot.AutoShoot and "ON" or "OFF")
end)
yPos = yPos + 35

CreateSettingButton("🧱 Проверка стен: " .. (Config.Aimbot.WallCheck and "ON" or "OFF"), yPos, function(btn)
    Config.Aimbot.WallCheck = not Config.Aimbot.WallCheck
    btn.Text = "🧱 Проверка стен: " .. (Config.Aimbot.WallCheck and "ON" or "OFF")
end)
yPos = yPos + 35

CreateSettingButton("🎯 Только мардер: " .. (Config.Aimbot.OnlyMurderer and "ON" or "OFF"), yPos, function(btn)
    Config.Aimbot.OnlyMurderer = not Config.Aimbot.OnlyMurderer
    btn.Text = "🎯 Только мардер: " .. (Config.Aimbot.OnlyMurderer and "ON" or "OFF")
end)
yPos = yPos + 35

CreateSettingButton("🔄 Показать FOV: " .. (Config.Aimbot.ShowFOV and "ON" or "OFF"), yPos, function(btn)
    Config.Aimbot.ShowFOV = not Config.Aimbot.ShowFOV
    btn.Text = "🔄 Показать FOV: " .. (Config.Aimbot.ShowFOV and "ON" or "OFF")
    if not Config.Aimbot.ShowFOV then
        FOVCircle.Visible = false
    end
end)
yPos = yPos + 35

CreateSettingButton("⚠️ Предупреждение: " .. (Config.Aimbot.ShowWarning and "ON" or "OFF"), yPos, function(btn)
    Config.Aimbot.ShowWarning = not Config.Aimbot.ShowWarning
    btn.Text = "⚠️ Предупреждение: " .. (Config.Aimbot.ShowWarning and "ON" or "OFF")
    if not Config.Aimbot.ShowWarning then
        AimbotWarning.Visible = false
    end
end)
yPos = yPos + 35

-- Farm
CreateMenuButton("Auto Farm", "💰", Color3.fromRGB(50, 180, 50), yPos, function(btn, status)
    Config.Farm.Enabled = not Config.Farm.Enabled
    status.Text = Config.Farm.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.Farm.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.Farm.Enabled and Color3.fromRGB(50, 180, 50) or Color3.fromRGB(40, 40, 65)
    Notify("Farm: " .. (Config.Farm.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

-- Fly
CreateMenuButton("Fly", "✈️", Color3.fromRGB(50, 150, 255), yPos, function(btn, status)
    Config.Fly.Enabled = not Config.Fly.Enabled
    status.Text = Config.Fly.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.Fly.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.Fly.Enabled and Color3.fromRGB(50, 150, 255) or Color3.fromRGB(40, 40, 65)
    local character = LocalPlayer.Character
    if character and character:FindFirstChild("Humanoid") then
        character.Humanoid.PlatformStand = Config.Fly.Enabled
    end
    Notify("Fly: " .. (Config.Fly.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

-- Speed
CreateMenuButton("Speed Boost", "🏃", Color3.fromRGB(200, 150, 50), yPos, function(btn, status)
    Config.Speed.Enabled = not Config.Speed.Enabled
    status.Text = Config.Speed.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.Speed.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.Speed.Enabled and Color3.fromRGB(200, 150, 50) or Color3.fromRGB(40, 40, 65)
    if not Config.Speed.Enabled then
        local character = LocalPlayer.Character
        if character and character:FindFirstChild("Humanoid") then
            character.Humanoid.WalkSpeed = 16
        end
    end
    Notify("Speed: " .. (Config.Speed.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

-- B-Hop
CreateMenuButton("B-Hop", "🦘", Color3.fromRGB(255, 200, 50), yPos, function(btn, status)
    Config.BHop.Enabled = not Config.BHop.Enabled
    status.Text = Config.BHop.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.BHop.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.BHop.Enabled and Color3.fromRGB(255, 200, 50) or Color3.fromRGB(40, 40, 65)
    Notify("B-Hop: " .. (Config.BHop.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

CreateSettingButton("📊 Режим: " .. Config.BHop.Mode, yPos, function(btn)
    local modes = {"Normal", "Speed", "Ultra"}
    local current = Config.BHop.Mode
    local index = table.find(modes, current) or 1
    index = index % #modes + 1
    Config.BHop.Mode = modes[index]
    btn.Text = "📊 Режим: " .. Config.BHop.Mode
end)
yPos = yPos + 35

-- Wallbang
CreateMenuButton("Wallbang", "💀", Color3.fromRGB(200, 50, 200), yPos, function(btn, status)
    Config.Wallbang.Enabled = not Config.Wallbang.Enabled
    status.Text = Config.Wallbang.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.Wallbang.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.Wallbang.Enabled and Color3.fromRGB(200, 50, 200) or Color3.fromRGB(40, 40, 65)
    Notify("Wallbang: " .. (Config.Wallbang.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

CreateSettingButton("💥 Урон: " .. Config.Wallbang.Damage, yPos, function(btn)
    local damages = {50, 75, 100, 125, 150, 200, 250, 500, 1000}
    local current = Config.Wallbang.Damage
    local index = table.find(damages, current) or 1
    index = index % #damages + 1
    Config.Wallbang.Damage = damages[index]
    btn.Text = "💥 Урон: " .. Config.Wallbang.Damage
end)
yPos = yPos + 35

-- Auto Pickup
CreateMenuButton("Auto Pickup", "🔫", Color3.fromRGB(255, 150, 50), yPos, function(btn, status)
    Config.AutoPickup.Enabled = not Config.AutoPickup.Enabled
    status.Text = Config.AutoPickup.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.AutoPickup.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.AutoPickup.Enabled and Color3.fromRGB(255, 150, 50) or Color3.fromRGB(40, 40, 65)
    Notify("Auto Pickup: " .. (Config.AutoPickup.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

-- Invisible
CreateMenuButton("Invisible", "👻", Color3.fromRGB(200, 100, 200), yPos, function(btn, status)
    Config.Invisible.Enabled = not Config.Invisible.Enabled
    status.Text = Config.Invisible.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.Invisible.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.Invisible.Enabled and Color3.fromRGB(200, 100, 200) or Color3.fromRGB(40, 40, 65)
    local character = LocalPlayer.Character
    if character then
        for _, part in pairs(character:GetDescendants()) do
            if part:IsA("BasePart") then
                part.Transparency = Config.Invisible.Enabled and 1 or 0
            end
        end
        for _, child in pairs(character:GetChildren()) do
            if child:IsA("Accessory") or child:IsA("Clothing") then
                child.Enabled = not Config.Invisible.Enabled
            end
        end
    end
    Notify("Invisible: " .. (Config.Invisible.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

-- Clouds
CreateMenuButton("Custom Clouds", "☁️", Color3.fromRGB(255, 255, 200), yPos, function(btn, status)
    Config.Clouds.Enabled = not Config.Clouds.Enabled
    status.Text = Config.Clouds.Enabled and "ON" or "OFF"
    status.TextColor3 = Config.Clouds.Enabled and Color3.fromRGB(0, 200, 80) or Color3.fromRGB(200, 50, 50)
    btn.BackgroundColor3 = Config.Clouds.Enabled and Color3.fromRGB(255, 255, 200) or Color3.fromRGB(40, 40, 65)
    Notify("Clouds: " .. (Config.Clouds.Enabled and "ON" or "OFF"))
end)
yPos = yPos + 43

UpdateCanvas()

-- ==============================================
-- КНОПКА ОТКРЫТИЯ МЕНЮ
-- ==============================================
local OpenBtn = Instance.new("TextButton")
OpenBtn.Size = UDim2.new(0, 60, 0, 60)
OpenBtn.Position = UDim2.new(0, 15, 0, 200)
OpenBtn.BackgroundColor3 = Color3.fromRGB(100, 150, 255)
OpenBtn.BackgroundTransparency = 0.15
OpenBtn.Text = "🔥"
OpenBtn.TextSize = 32
OpenBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
OpenBtn.Parent = ScreenGui

local OpenCorner = Instance.new("UICorner")
OpenCorner.CornerRadius = UDim.new(1, 0)
OpenCorner.Parent = OpenBtn

OpenBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
end)

-- ==============================================
-- ЗАПУСК
-- ==============================================
Notify("🔥 Нажми 🔥 для открытия меню!")

print("========================================")
print("  🔥 MM2 ULTIMATE MENU v19.0 загружен!")
print("========================================")
print("  ✅ Доработанный Aimbot!")
print("  ✅ Визуальный FOV круг!")
print("  ✅ Предупреждение о мардере!")
print("  ✅ Регулировка скорости наведения!")
print("  ✅ Проверка стен!")
print("  ✅ Только мардеры!")
print("  📱 Нажми 🔥 для открытия меню")
print("========================================")
