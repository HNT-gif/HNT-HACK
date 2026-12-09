
--==================================================
-- HNT OPTIMIZER V2
-- LocalScript | StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- Xóa giao diện cũ nếu chạy lại
local old = PlayerGui:FindFirstChild("HNT_Optimizer")
if old then
    old:Destroy()
end

local CONFIG = {
    Reduction = 50,
    PixelFont = true,
    AutoStart = true
}

local PIXEL_FONT = Enum.Font.Arcade

local originalEffects = {}
local originalLighting = {}
local originalFonts = {}
local effectList = {}
local processedEffects = {}

--==================================================
-- EFFECT MANAGER
--==================================================

local function isEffect(obj)
    return obj:IsA("ParticleEmitter")
        or obj:IsA("Trail")
        or obj:IsA("Beam")
        or obj:IsA("Smoke")
        or obj:IsA("Fire")
        or obj:IsA("Sparkles")
end

local function registerEffect(obj)
    if not isEffect(obj) or processedEffects[obj] then
        return
    end

    processedEffects[obj] = true
    originalEffects[obj] = obj.Enabled
    table.insert(effectList, obj)
end

local function applyEffects()
    local total = #effectList
    local removeCount = math.floor(
        total * CONFIG.Reduction / 100
    )

    for i, obj in ipairs(effectList) do
        if obj.Parent then
            if i <= removeCount then
                obj.Enabled = false
            else
                obj.Enabled = originalEffects[obj]
            end
        end
    end
end

-- Chỉ quét Workspace và Lighting một lần
local function initializeEffects()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        registerEffect(obj)
    end

    for _, obj in ipairs(Lighting:GetDescendants()) do
        registerEffect(obj)
    end

    applyEffects()
end

-- Không quét toàn bộ game khi có đối tượng mới
Workspace.DescendantAdded:Connect(function(obj)
    if isEffect(obj) then
        registerEffect(obj)

        local index = #effectList
        if index <= math.floor(
            #effectList * CONFIG.Reduction / 100
        ) then
            obj.Enabled = false
        end
    end
end)

Lighting.DescendantAdded:Connect(function(obj)
    if isEffect(obj) then
        registerEffect(obj)
        obj.Enabled = false
    end
end)

--==================================================
-- LIGHTING
--==================================================

local function optimizeLighting()
    local properties = {
        "GlobalShadows",
        "EnvironmentDiffuseScale",
        "EnvironmentSpecularScale"
    }

    for _, property in ipairs(properties) do
        originalLighting[property] = Lighting[property]
    end

    Lighting.GlobalShadows = false
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0

    for _, obj in ipairs(Lighting:GetDescendants()) do
        if obj:IsA("PostEffect") then
            originalLighting[obj] = obj.Enabled
            obj.Enabled = false
        end
    end
end

--==================================================
-- PIXEL FONT
--==================================================

local function applyFont(obj)
    if not CONFIG.PixelFont then
        return
    end

    if not (
        obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox")
    ) then
        return
    end

    if not originalFonts[obj] then
        originalFonts[obj] = {
            Font = obj.Font,
            TextScaled = obj.TextScaled,
            TextWrapped = obj.TextWrapped
        }
    end

    obj.Font = PIXEL_FONT
    obj.TextScaled = true
    obj.TextWrapped = true

    local constraint =
        obj:FindFirstChild("HNT_FontLimit")

    if not constraint then
        constraint = Instance.new(
            "UITextSizeConstraint"
        )

        constraint.Name = "HNT_FontLimit"
        constraint.MinTextSize = 8
        constraint.MaxTextSize = 24
        constraint.Parent = obj
    end
end

local function initializeFonts()
    for _, obj in ipairs(PlayerGui:GetDescendants()) do
        applyFont(obj)
    end
end

PlayerGui.DescendantAdded:Connect(function(obj)
    if CONFIG.PixelFont then
        applyFont(obj)
    end
end)

--==================================================
-- GUI
--==================================================

local GUI = Instance.new("ScreenGui")
GUI.Name = "HNT_Optimizer"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 100
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(280, 230)
Main.Position = UDim2.new(0.5, -140, 0.5, -115)
Main.BackgroundColor3 = Color3.fromRGB(20, 25, 30)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = GUI

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = Main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 200, 130)
stroke.Thickness = 1.5
stroke.Parent = Main

local function makeText(name, text, size, position)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = Color3.fromRGB(110, 255, 170)
    label.Font = PIXEL_FONT
    label.TextScaled = true
    label.Parent = Main

    local limit = Instance.new("UITextSizeConstraint")
    limit.MinTextSize = 9
    limit.MaxTextSize = 20
    limit.Parent = label

    return label
end

makeText(
    "Title",
    "HNT OPTIMIZER",
    UDim2.new(1, -60, 0, 38),
    UDim2.fromOffset(10, 5)
)

local Status = makeText(
    "Status",
    "SYSTEM: ACTIVE",
    UDim2.new(1, -20, 0, 22),
    UDim2.fromOffset(10, 195)
)

Status.TextColor3 = Color3.fromRGB(100, 220, 150)

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(35, 30)
Minimize.Position = UDim2.new(1, -42, 0, 8)
Minimize.Text = "-"
Minimize.Font = PIXEL_FONT
Minimize.TextScaled = true
Minimize.BackgroundColor3 = Color3.fromRGB(45, 55, 65)
Minimize.TextColor3 = Color3.new(1, 1, 1)
Minimize.Parent = Main

local minimizeCorner = Instance.new("UICorner")
minimizeCorner.CornerRadius = UDim.new(0, 6)
minimizeCorner.Parent = Minimize

--==================================================
-- OPTIONS
--==================================================

local buttons = {}
local percentages = {25, 50, 75}

local function updateOptions()
    for _, value in ipairs(percentages) do
        local button = buttons[value]
        local selected = CONFIG.Reduction == value

        button.Text =
            (selected and "[✓] " or "[ ] ")
            .. value .. "%"

        button.BackgroundColor3 = selected
            and Color3.fromRGB(35, 125, 75)
            or Color3.fromRGB(40, 48, 55)
    end
end

for i, value in ipairs(percentages) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -30, 0, 40)
    button.Position = UDim2.fromOffset(15, 48 + (i-1)*46)
    button.BackgroundColor3 = Color3.fromRGB(40, 48, 55)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = PIXEL_FONT
    button.TextScaled = true
    button.Parent = Main

    local limit = Instance.new("UITextSizeConstraint")
    limit.MinTextSize = 10
    limit.MaxTextSize = 17
    limit.Parent = button

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = button

    buttons[value] = button

    button.Activated:Connect(function()
        CONFIG.Reduction = value

        applyEffects()
        updateOptions()

        Status.Text = "REDUCTION: " .. value .. "%"
    end)
end

updateOptions()

--==================================================
-- MINIMIZE
--==================================================

local minimized = false

Minimize.Activated:Connect(function()
    minimized = not minimized

    Main.Size = minimized
        and UDim2.fromOffset(280, 45)
        or UDim2.fromOffset(280, 230)

    for _, button in pairs(buttons) do
        button.Visible = not minimized
    end

    Status.Visible = not minimized
    Minimize.Text = minimized and "+" or "-"
end)

--==================================================
-- DRAG SUPPORT - MOUSE + TOUCH
--==================================================

local UserInputService =
    game:GetService("UserInputService")

local dragging = false
local dragInput
local dragStart
local startPosition

Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then

        dragging = true
        dragStart = input.Position
        startPosition = Main.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

Main.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
    or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

--==================================================
-- AUTO START
--==================================================

if CONFIG.AutoStart then
    task.spawn(initializeEffects)
    optimizeLighting()
    initializeFonts()
end

print("[HNT] Optimizer V2 loaded")
