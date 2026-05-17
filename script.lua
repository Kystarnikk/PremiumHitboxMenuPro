-- ==========================================
-- ПРЕМИУМ ХИТБОКС МЕНЕДЖЕР V5 (PRO EDITION)
-- ==========================================

local CoreGui = (gethui and gethui()) or game:GetService("CoreGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")

local LocalPlayer = Players.LocalPlayer

-- Удаление старой версии
local menuName = "PremiumHitboxMenuPro"
if CoreGui:FindFirstChild(menuName) then
    CoreGui[menuName]:Destroy()
end

local Config = {
    Enabled = false,
    PlayerHitboxSize = 25,
    PlayerHitboxTransp = 0.6,
    BallAuraSize = 10,
    BallCoreSize = 2
}

-- Цветовая палитра "Premium Cyberpunk"
local Theme = {
    Background = Color3.fromRGB(15, 15, 20),
    Surface = Color3.fromRGB(25, 25, 30),
    SurfaceHover = Color3.fromRGB(35, 35, 42),
    Text = Color3.fromRGB(240, 240, 240),
    TextDim = Color3.fromRGB(150, 150, 160),
    Accent1 = Color3.fromRGB(170, 85, 255), -- Фиолетовый
    Accent2 = Color3.fromRGB(85, 170, 255), -- Голубой
    Stroke = Color3.fromRGB(45, 45, 55)
}

local folderConnection = nil

-- ==========================================
-- 1. СОЗДАНИЕ ИНТЕРФЕЙСА (UI HUB)
-- ==========================================
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = menuName
ScreenGui.Parent = CoreGui
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.ResetOnSpawn = false

-- Тень/Свечение вокруг меню
local GlowFrame = Instance.new("Frame")
GlowFrame.Name = "Glow"
GlowFrame.Size = UDim2.new(0, 320, 0, 420)
GlowFrame.Position = UDim2.new(0.5, -160, 0.5, -210)
GlowFrame.BackgroundColor3 = Theme.Accent1
GlowFrame.BackgroundTransparency = 0.8
GlowFrame.BorderSizePixel = 0
GlowFrame.Parent = ScreenGui

local GlowCorner = Instance.new("UICorner")
GlowCorner.CornerRadius = UDim.new(0, 14)
GlowCorner.Parent = GlowFrame

local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Size = UDim2.new(0, 300, 0, 400)
MainFrame.Position = UDim2.new(0.5, -150, 0.5, -200)
MainFrame.BackgroundColor3 = Theme.Background
MainFrame.BackgroundTransparency = 0.05
MainFrame.BorderSizePixel = 0
MainFrame.Active = true
MainFrame.Parent = ScreenGui

local UICorner = Instance.new("UICorner")
UICorner.CornerRadius = UDim.new(0, 12)
UICorner.Parent = MainFrame

local UIStroke = Instance.new("UIStroke")
UIStroke.Color = Theme.Stroke
UIStroke.Thickness = 1.5
UIStroke.Parent = MainFrame

-- Анимация переливания тени
task.spawn(function()
    while task.wait() do
        local hue = tick() % 5 / 5
        GlowFrame.BackgroundColor3 = Color3.fromHSV(hue, 0.6, 1)
    end
end)

-- Заголовок
local TitleFrame = Instance.new("Frame")
TitleFrame.Size = UDim2.new(1, 0, 0, 50)
TitleFrame.BackgroundTransparency = 1
TitleFrame.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -20, 1, 0)
Title.Position = UDim2.new(0, 20, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "HITBOX MANAGER PRO"
Title.TextColor3 = Color3.fromRGB(255, 255, 255)
Title.Font = Enum.Font.GothamBlack
Title.TextSize = 16
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleFrame

-- Градиент для текста заголовка
local TitleGradient = Instance.new("UIGradient")
TitleGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Theme.Accent1),
    ColorSequenceKeypoint.new(1, Theme.Accent2)
}
TitleGradient.Parent = Title

local Divider = Instance.new("Frame")
Divider.Size = UDim2.new(1, 0, 0, 1)
Divider.Position = UDim2.new(0, 0, 1, 0)
Divider.BackgroundColor3 = Theme.Stroke
Divider.BorderSizePixel = 0
Divider.Parent = TitleFrame

local DividerGradient = Instance.new("UIGradient")
DividerGradient.Color = ColorSequence.new{
    ColorSequenceKeypoint.new(0, Theme.Background),
    ColorSequenceKeypoint.new(0.5, Theme.Accent1),
    ColorSequenceKeypoint.new(1, Theme.Background)
}
DividerGradient.Parent = Divider

-- Контейнер для скролла
local ScrollFrame = Instance.new("ScrollingFrame")
ScrollFrame.Size = UDim2.new(1, 0, 1, -60)
ScrollFrame.Position = UDim2.new(0, 0, 0, 55)
ScrollFrame.BackgroundTransparency = 1
ScrollFrame.BorderSizePixel = 0
ScrollFrame.ScrollBarThickness = 2
ScrollFrame.ScrollBarImageColor3 = Theme.Accent1
ScrollFrame.Parent = MainFrame

local UIListLayout = Instance.new("UIListLayout")
UIListLayout.Padding = UDim.new(0, 8)
UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Parent = ScrollFrame

local UIPadding = Instance.new("UIPadding")
UIPadding.PaddingTop = UDim.new(0, 5)
UIPadding.PaddingBottom = UDim.new(0, 15)
UIPadding.Parent = ScrollFrame

-- ПЕРЕТАСКИВАНИЕ (DRAG)
local dragging, dragInput, mousePos, framePos

TitleFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        mousePos = input.Position
        framePos = MainFrame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

TitleFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if input == dragInput and dragging then
        local delta = input.Position - mousePos
        MainFrame.Position = UDim2.new(framePos.X.Scale, framePos.X.Offset + delta.X, framePos.Y.Scale, framePos.Y.Offset + delta.Y)
        GlowFrame.Position = UDim2.new(framePos.X.Scale, framePos.X.Offset + delta.X - 10, framePos.Y.Scale, framePos.Y.Offset + delta.Y - 10)
    end
end)

-- ==========================================
-- 2. ЛОГИКА ИГРОКА И МЯЧЕЙ
-- ==========================================
local function updatePlayerHitbox()
    local char = LocalPlayer.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end

    if Config.Enabled then
        local hb = char:FindFirstChild("PremiumPlayerHitbox")
        if not hb then
            hb = Instance.new("Part")
            hb.Name = "PremiumPlayerHitbox"
            hb.Shape = Enum.PartType.Ball
            hb.Massless = true
            hb.CanCollide = false
            hb.Transparency = 1
            hb.CFrame = hrp.CFrame
            hb.Parent = char

            local weld = Instance.new("WeldConstraint")
            weld.Part0 = hrp
            weld.Part1 = hb
            weld.Parent = hb

            local visual = Instance.new("SphereHandleAdornment")
            visual.Name = "Visual"
            visual.AlwaysOnTop = true
            visual.ZIndex = 4
            visual.Color3 = Theme.Accent2 -- Неоновый голубой
            visual.Adornee = hb
            visual.Parent = hb
        end
        hb.Size = Vector3.new(Config.PlayerHitboxSize, Config.PlayerHitboxSize, Config.PlayerHitboxSize)
        hb.Visual.Radius = Config.PlayerHitboxSize / 2
        hb.Visual.Transparency = Config.PlayerHitboxTransp
    else
        local hb = char:FindFirstChild("PremiumPlayerHitbox")
        if hb then hb:Destroy() end
    end
end

LocalPlayer.CharacterAdded:Connect(function()
    task.wait(1)
    updatePlayerHitbox()
end)

local function updateBalls()
    local folder = Workspace:FindFirstChild("Balls")
    if not folder then return end

    for _, ball in ipairs(folder:GetChildren()) do
        if ball:IsA("BasePart") then
            if Config.Enabled then
                local aura = ball:FindFirstChild("VisualAura")
                if not aura then
                    aura = Instance.new("SphereHandleAdornment")
                    aura.Name = "VisualAura"
                    aura.AlwaysOnTop = true
                    aura.ZIndex = 3
                    aura.Color3 = Theme.Accent1 -- Неоновый фиолетовый
                    aura.Transparency = 0.5
                    aura.Adornee = ball
                    aura.Parent = ball
                end
                aura.Radius = Config.BallAuraSize

                local core = ball:FindFirstChild("VisualCore")
                if not core then
                    core = Instance.new("SphereHandleAdornment")
                    core.Name = "VisualCore"
                    core.AlwaysOnTop = true
                    core.ZIndex = 5
                    core.Color3 = Color3.fromRGB(255, 255, 255)
                    core.Transparency = 0.1
                    core.Adornee = ball
                    core.Parent = ball
                end
                core.Radius = Config.BallCoreSize
            else
                local aura = ball:FindFirstChild("VisualAura")
                if aura then aura:Destroy() end
                local core = ball:FindFirstChild("VisualCore")
                if core then core:Destroy() end
            end
        end
    end
end

local function UpdateAll()
    updatePlayerHitbox()
    updateBalls()
end

-- ==========================================
-- 3. СОЗДАНИЕ ЭЛЕМЕНТОВ МЕНЮ (С АНИМАЦИЯМИ)
-- ==========================================
local function CreateToggle(text, configKey)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -30, 0, 42)
    Frame.BackgroundColor3 = Theme.Surface
    Frame.Parent = ScrollFrame
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", Frame).Color = Theme.Stroke

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -70, 1, 0)
    Label.Position = UDim2.new(0, 15, 0, 0)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Theme.Text
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 14
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local ToggleBG = Instance.new("Frame")
    ToggleBG.Size = UDim2.new(0, 44, 0, 24)
    ToggleBG.Position = UDim2.new(1, -55, 0.5, -12)
    ToggleBG.BackgroundColor3 = Config[configKey] and Theme.Accent1 or Theme.Background
    ToggleBG.Parent = Frame
    Instance.new("UICorner", ToggleBG).CornerRadius = UDim.new(1, 0)
    local TbgStroke = Instance.new("UIStroke", ToggleBG)
    TbgStroke.Color = Theme.Stroke

    local Circle = Instance.new("Frame")
    Circle.Size = UDim2.new(0, 18, 0, 18)
    Circle.Position = Config[configKey] and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)
    Circle.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Circle.Parent = ToggleBG
    Instance.new("UICorner", Circle).CornerRadius = UDim.new(1, 0)

    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, 0, 1, 0)
    Button.BackgroundTransparency = 1
    Button.Text = ""
    Button.Parent = Frame

    -- Анимация наведения
    Button.MouseEnter:Connect(function()
        TweenService:Create(Frame, TweenInfo.new(0.2), {BackgroundColor3 = Theme.SurfaceHover}):Play()
    end)
    Button.MouseLeave:Connect(function()
        TweenService:Create(Frame, TweenInfo.new(0.2), {BackgroundColor3 = Theme.Surface}):Play()
    end)

    Button.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        
        local twInfo = TweenInfo.new(0.4, Enum.EasingStyle.Exponential, Enum.EasingDirection.Out)
        TweenService:Create(ToggleBG, twInfo, {BackgroundColor3 = Config[configKey] and Theme.Accent1 or Theme.Background}):Play()
        TweenService:Create(Circle, twInfo, {Position = Config[configKey] and UDim2.new(1, -21, 0.5, -9) or UDim2.new(0, 3, 0.5, -9)}):Play()
        TweenService:Create(TbgStroke, twInfo, {Color = Config[configKey] and Theme.Accent1 or Theme.Stroke}):Play()

        if configKey == "Enabled" then
            local folder = Workspace:FindFirstChild("Balls")
            if Config.Enabled and folder then
                folderConnection = folder.ChildAdded:Connect(function()
                    task.wait(0.05)
                    updateBalls()
                end)
            else
                if folderConnection then
                    folderConnection:Disconnect()
                    folderConnection = nil
                end
            end
        end
        UpdateAll()
    end)
end

local function CreateSlider(text, configKey, min, max, isDecimal)
    local Frame = Instance.new("Frame")
    Frame.Size = UDim2.new(1, -30, 0, 55)
    Frame.BackgroundColor3 = Theme.Surface
    Frame.Parent = ScrollFrame
    Instance.new("UICorner", Frame).CornerRadius = UDim.new(0, 8)
    Instance.new("UIStroke", Frame).Color = Theme.Stroke

    local Label = Instance.new("TextLabel")
    Label.Size = UDim2.new(1, -30, 0, 25)
    Label.Position = UDim2.new(0, 15, 0, 5)
    Label.BackgroundTransparency = 1
    Label.Text = text
    Label.TextColor3 = Theme.Text
    Label.Font = Enum.Font.GothamMedium
    Label.TextSize = 13
    Label.TextXAlignment = Enum.TextXAlignment.Left
    Label.Parent = Frame

    local ValueLabel = Instance.new("TextLabel")
    ValueLabel.Size = UDim2.new(0, 50, 0, 25)
    ValueLabel.Position = UDim2.new(1, -65, 0, 5)
    ValueLabel.BackgroundTransparency = 1
    ValueLabel.Text = tostring(Config[configKey])
    ValueLabel.TextColor3 = Theme.Accent2
    ValueLabel.Font = Enum.Font.GothamBold
    ValueLabel.TextSize = 13
    ValueLabel.TextXAlignment = Enum.TextXAlignment.Right
    ValueLabel.Parent = Frame

    local SliderBG = Instance.new("Frame")
    SliderBG.Size = UDim2.new(1, -30, 0, 6)
    SliderBG.Position = UDim2.new(0, 15, 0, 36)
    SliderBG.BackgroundColor3 = Theme.Background
    SliderBG.Parent = Frame
    Instance.new("UICorner", SliderBG).CornerRadius = UDim.new(1, 0)
    Instance.new("UIStroke", SliderBG).Color = Theme.Stroke

    local Fill = Instance.new("Frame")
    local percent = (Config[configKey] - min) / (max - min)
    Fill.Size = UDim2.new(percent, 0, 1, 0)
    Fill.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Fill.Parent = SliderBG
    Instance.new("UICorner", Fill).CornerRadius = UDim.new(1, 0)

    -- Градиент для заполнения ползунка
    local FillGradient = Instance.new("UIGradient")
    FillGradient.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, Theme.Accent1),
        ColorSequenceKeypoint.new(1, Theme.Accent2)
    }
    FillGradient.Parent = Fill

    local Knob = Instance.new("Frame")
    Knob.Size = UDim2.new(0, 14, 0, 14)
    Knob.Position = UDim2.new(1, -7, 0.5, -7)
    Knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    Knob.Parent = Fill
    Instance.new("UICorner", Knob).CornerRadius = UDim.new(1, 0)

    local Button = Instance.new("TextButton")
    Button.Size = UDim2.new(1, 0, 1, 20)
    Button.Position = UDim2.new(0, 0, 0, -10)
    Button.BackgroundTransparency = 1
    Button.Text = ""
    Button.Parent = SliderBG

    -- Анимация наведения для ползунка
    Button.MouseEnter:Connect(function()
        TweenService:Create(Frame, TweenInfo.new(0.2), {BackgroundColor3 = Theme.SurfaceHover}):Play()
        TweenService:Create(Knob, TweenInfo.new(0.2), {Size = UDim2.new(0, 18, 0, 18), Position = UDim2.new(1, -9, 0.5, -9)}):Play()
    end)
    Button.MouseLeave:Connect(function()
        TweenService:Create(Frame, TweenInfo.new(0.2), {BackgroundColor3 = Theme.Surface}):Play()
        TweenService:Create(Knob, TweenInfo.new(0.2), {Size = UDim2.new(0, 14, 0, 14), Position = UDim2.new(1, -7, 0.5, -7)}):Play()
    end)

    local draggingSlider = false

    local function updateSlider(input)
        local pos = math.clamp(input.Position.X - SliderBG.AbsolutePosition.X, 0, SliderBG.AbsoluteSize.X)
        local scale = pos / SliderBG.AbsoluteSize.X
        
        TweenService:Create(Fill, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Size = UDim2.new(scale, 0, 1, 0)}):Play()
        
        local val = min + ((max - min) * scale)
        if not isDecimal then val = math.floor(val) else val = math.floor(val * 100) / 100 end
        
        Config[configKey] = val
        ValueLabel.Text = tostring(val)
        UpdateAll()
    end

    Button.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = true
            updateSlider(input)
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            draggingSlider = false
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if draggingSlider and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            updateSlider(input)
        end
    end)
end

-- ==========================================
-- 4. ИНИЦИАЛИЗАЦИЯ ИНТЕРФЕЙСА
-- ==========================================
CreateToggle("Enable Mod", "Enabled")
CreateSlider("Player Hitbox Size", "PlayerHitboxSize", 5, 100, false)
CreateSlider("Player Hitbox Transp", "PlayerHitboxTransp", 0, 1, true)
CreateSlider("Ball Aura Size", "BallAuraSize", 1, 15, false)
CreateSlider("Ball Core Size", "BallCoreSize", 1, 15, false)

ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 20)
UIListLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    ScrollFrame.CanvasSize = UDim2.new(0, 0, 0, UIListLayout.AbsoluteContentSize.Y + 20)
end)