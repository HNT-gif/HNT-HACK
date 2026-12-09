
--==================================================
-- HNT OPTIMIZER V4
-- LocalScript - StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- CONFIGURATION
--==================================================

local CONFIG = {
    Reduction = 50,
    Enabled = false,
    PixelFont = true,
    HideDecorations = true
}

local PIXEL_FONT = Enum.Font.Arcade

--==================================================
-- CLEAN OLD GUI
--==================================================

local old = PlayerGui:FindFirstChild("HNT_Optimizer")

if old then
    old:Destroy()
end

--==================================================
-- STORAGE
--==================================================

local effects = {}
local effectStates = {}

local decorations = {}
local decorationStates = {}

local lightingStates = {}
local fontStates = {}

local scanning = false
local minimized = false

local function isEffect(obj)
    return obj:IsA("ParticleEmitter")
        or obj:IsA("Trail")
        or obj:IsA("Beam")
        or obj:IsA("Smoke")
        or obj:IsA("Fire")
        or obj:IsA("Sparkles")
end

--==================================================
-- CHARACTER PROTECTION
--==================================================

local function isProtected(obj)
    local current = obj

    while current and current ~= Workspace do
        if current:IsA("Model") then
            if current:FindFirstChildOfClass("Humanoid") then
                return true
            end
        end

        if current:IsA("Tool") then
            return true
        end

        current = current.Parent
    end

    return false
end

--==================================================
-- EFFECT REGISTRATION
--==================================================

local function registerEffect(obj)
    if not isEffect(obj) then return end
    if effectStates[obj] ~= nil then return end

    effectStates[obj] = obj.Enabled
    table.insert(effects, obj)
end

--==================================================
-- DECORATION DETECTION
--==================================================

local function hasInteraction(obj)
    for _, child in ipairs(obj:GetChildren()) do
        if child:IsA("ClickDetector")
        or child:IsA("ProximityPrompt")
        or child:IsA("Script")
        or child:IsA("LocalScript") then
            return true
        end
    end

    return false
end

local function isDecoration(obj)
    if not obj:IsA("BasePart") then
        return false
    end

    if obj:IsA("Terrain")
    or obj:IsA("SpawnLocation")
    or obj:IsA("Seat")
    or obj:IsA("VehicleSeat") then
        return false
    end

    if not obj.Anchored then
        return false
    end

    -- Chỉ chọn khối không có va chạm.
    if obj.CanCollide then
        return false
    end

    -- Bảo vệ nhân vật và vật phẩm.
    if isProtected(obj) then
        return false
    end

    if hasInteraction(obj) then
        return false
    end

    -- Chỉ chọn khối trang trí tương đối nhỏ.
    local size = obj.Size

    if size.Magnitude > 5 then
        return false
    end

    if size.Magnitude < 0.15 then
        return false
    end

    return true
end

local function registerDecoration(obj)
    if not CONFIG.HideDecorations then return end
    if decorationStates[obj] ~= nil then return end
    if not isDecoration(obj) then return end

    decorationStates[obj] = {
        Transparency = obj.LocalTransparencyModifier,
        CastShadow = obj.CastShadow
    }

    table.insert(decorations, obj)
end

--==================================================
-- SCAN WORLD
--==================================================

local function scanWorld()
    if scanning then return end

    scanning = true

    local descendants = Workspace:GetDescendants()

    for i, obj in ipairs(descendants) do
        registerEffect(obj)
        registerDecoration(obj)

        -- Chia nhỏ công việc để hạn chế giật.
        if i % 300 == 0 then
            task.wait()
        end
    end

    for _, obj in ipairs(Lighting:GetDescendants()) do
        registerEffect(obj)
    end

    scanning = false
end

--==================================================
-- EFFECT OPTIMIZATION
--==================================================

local function applyEffects()
    local total = #effects

    local target = math.floor(
        total * CONFIG.Reduction / 100 + 0.5
    )

    local disabled = 0

    for i, obj in ipairs(effects) do
        if obj.Parent then
            if i <= target then
                obj.Enabled = false
                disabled += 1
            else
                obj.Enabled = effectStates[obj]
            end
        end
    end

    return disabled, total
end

local function restoreEffects()
    for obj, original in pairs(effectStates) do
        if obj.Parent then
            obj.Enabled = original
        end
    end
end

--==================================================
-- DECORATION OPTIMIZATION
--==================================================

local function applyDecorations()
    if not CONFIG.HideDecorations then
        return 0, #decorations
    end

    local total = #decorations

    local target = math.floor(
        total * CONFIG.Reduction / 100 + 0.5
    )

    local hidden = 0

    for i, obj in ipairs(decorations) do
        if obj.Parent then
            if i <= target then
                obj.LocalTransparencyModifier = 1
                obj.CastShadow = false
                hidden += 1
            else
                local original = decorationStates[obj]

                obj.LocalTransparencyModifier =
                    original.Transparency

                obj.CastShadow = original.CastShadow
            end
        end
    end

    return hidden, total
end

local function restoreDecorations()
    for obj, original in pairs(decorationStates) do
        if obj.Parent then
            obj.LocalTransparencyModifier =
                original.Transparency

            obj.CastShadow = original.CastShadow
        end
    end
end

--==================================================
-- LIGHTING OPTIMIZATION
--==================================================

local function optimizeLighting()
    local properties = {
        "GlobalShadows",
        "EnvironmentDiffuseScale",
        "EnvironmentSpecularScale"
    }

    for _, property in ipairs(properties) do
        if lightingStates[property] == nil then
            lightingStates[property] = Lighting[property]
        end
    end

    Lighting.GlobalShadows = false
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0

    for _, obj in ipairs(Lighting:GetDescendants()) do
        if obj:IsA("PostEffect") then
            if lightingStates[obj] == nil then
                lightingStates[obj] = obj.Enabled
            end

            obj.Enabled = false
        end
    end
end

local function restoreLighting()
    for key, value in pairs(lightingStates) do
        if typeof(key) == "string" then
            Lighting[key] = value
        elseif key.Parent then
            key.Enabled = value
        end
    end
end

--==================================================
-- PIXEL FONT
--==================================================

local function applyFont(obj)
    if not CONFIG.PixelFont then return end

    if not (
        obj:IsA("TextLabel")
        or obj:IsA("TextButton")
        or obj:IsA("TextBox")
    ) then
        return
    end

    if not fontStates[obj] then
        fontStates[obj] = {
            Font = obj.Font,
            TextScaled = obj.TextScaled,
            TextWrapped = obj.TextWrapped
        }
    end

    obj.Font = PIXEL_FONT
    obj.TextScaled = true
    obj.TextWrapped = true

    local limit = obj:FindFirstChild("HNT_FontLimit")

    if not limit then
        limit = Instance.new("UITextSizeConstraint")
        limit.Name = "HNT_FontLimit"
        limit.MinTextSize = 8
        limit.MaxTextSize = 24
        limit.Parent = obj
    end
end

local function restoreFonts()
    for obj, original in pairs(fontStates) do
        if obj.Parent then
            obj.Font = original.Font
            obj.TextScaled = original.TextScaled
            obj.TextWrapped = original.TextWrapped

            local limit = obj:FindFirstChild("HNT_FontLimit")

            if limit then
                limit:Destroy()
            end
        end
    end

    table.clear(fontStates)
end

local function initializeFonts()
    for _, obj in ipairs(PlayerGui:GetDescendants()) do
        applyFont(obj)
    end
end

--==================================================
-- MAIN GUI
--==================================================

local GUI = Instance.new("ScreenGui")
GUI.Name = "HNT_Optimizer"
GUI.ResetOnSpawn = false
GUI.DisplayOrder = 100
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Size = UDim2.fromOffset(300, 375)
Main.Position = UDim2.new(0.5, -150, 0.5, -187)
Main.BackgroundColor3 = Color3.fromRGB(18, 23, 29)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = GUI

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 12)
corner.Parent = Main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(55, 205, 130)
stroke.Thickness = 1.5
stroke.Parent = Main

local function textLabel(name, text, y, height, color)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = UDim2.new(1, -20, 0, height)
    label.Position = UDim2.fromOffset(10, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color
    label.Font = PIXEL_FONT
    label.TextScaled = true
    label.Parent = Main

    local constraint = Instance.new("UITextSizeConstraint")
    constraint.MinTextSize = 9
    constraint.MaxTextSize = 20
    constraint.Parent = label

    return label
end

local Title = textLabel(
    "Title",
    "HNT OPTIMIZER",
    7,
    35,
    Color3.fromRGB(100, 255, 170)
)

local Status = textLabel(
    "Status",
    "STATUS: OFF",
    43,
    23,
    Color3.fromRGB(255, 195, 100)
)

local Counter = textLabel(
    "Counter",
    "EFFECTS: 0 | BLOCKS: 0",
    68,
    20,
    Color3.fromRGB(170, 200, 190)
)

--==================================================
-- MINIMIZE TO HNT AVATAR
--==================================================

local Avatar = Instance.new("TextButton")
Avatar.Name = "HNT_Avatar"
Avatar.Size = UDim2.fromOffset(55, 55)
Avatar.Position = UDim2.new(0, 15, 0.45, 0)
Avatar.BackgroundColor3 = Color3.fromRGB(20, 35, 29)
Avatar.Text = "HNT"
Avatar.TextColor3 = Color3.fromRGB(100, 255, 160)
Avatar.Font = PIXEL_FONT
Avatar.TextScaled = true
Avatar.Visible = false
Avatar.Parent = GUI

local avatarCorner = Instance.new("UICorner")
avatarCorner.CornerRadius = UDim.new(1, 0)
avatarCorner.Parent = Avatar

local avatarStroke = Instance.new("UIStroke")
avatarStroke.Color = Color3.fromRGB(60, 230, 135)
avatarStroke.Thickness = 2
avatarStroke.Parent = Avatar

local function minimizeMenu()
    minimized = true
    Main.Visible = false
    Avatar.Visible = true
end

local function openMenu()
    minimized = false
    Main.Visible = true
    Avatar.Visible = false
end

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(35, 30)
Minimize.Position = UDim2.new(1, -43, 0, 8)
Minimize.Text = "X"
Minimize.Font = PIXEL_FONT
Minimize.TextScaled = true
Minimize.TextColor3 = Color3.new(1, 1, 1)
Minimize.BackgroundColor3 = Color3.fromRGB(120, 50, 50)
Minimize.Parent = Main

Minimize.Activated:Connect(minimizeMenu)
Avatar.Activated:Connect(openMenu)

--==================================================
-- DRAG SYSTEM
--==================================================

local dragTarget
local dragStart
local startPosition
local dragging = false

local function startDrag(input)
    dragging = true
    dragTarget = input
    dragStart = input.Position
    startPosition = Main.Position
end

Title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        startDrag(input)
    end
end)

UIS.InputChanged:Connect(function(input)
    if not dragging then return end

    if input == dragTarget
    or input.UserInputType == Enum.UserInputType.MouseMovement then

        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

--==================================================
-- REDUCTION OPTIONS
--==================================================

local buttons = {}
local percentages = {25, 50, 75}

local function updateOptions()
    for _, value in ipairs(percentages) do
        local button = buttons[value]
        local selected = CONFIG.Reduction == value

        button.Text = (selected and "[✓] " or "[ ] ")
            .. value .. "%"

        button.BackgroundColor3 = selected
            and Color3.fromRGB(35, 115, 75)
            or Color3.fromRGB(40, 48, 55)
    end
end

local function refreshStatus()
    if not CONFIG.Enabled then
        Status.Text = "STATUS: OFF"
        return
    end

    local disabled, total = applyEffects()
    local hidden, blockTotal = applyDecorations()

    Status.Text = "OPTIMIZER: ON"

    Counter.Text = string.format(
        "FX: %d/%d | BLOCK: %d/%d",
        disabled, total, hidden, blockTotal
    )
end

for i, value in ipairs(percentages) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -30, 0, 34)
    button.Position = UDim2.fromOffset(15, 96 + (i - 1) * 38)
    button.BackgroundColor3 = Color3.fromRGB(40, 48, 55)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = PIXEL_FONT
    button.TextScaled = true
    button.Parent = Main

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = button

    buttons[value] = button

    button.Activated:Connect(function()
        CONFIG.Reduction = value
        updateOptions()

        if CONFIG.Enabled then
            refreshStatus()
        else
            Status.Text = "SELECTED: " .. value .. "%"
        end
    end)
end

updateOptions()

--==================================================
-- BLOCK TOGGLE
--==================================================

local BlockToggle = Instance.new("TextButton")
BlockToggle.Size = UDim2.new(1, -30, 0, 32)
BlockToggle.Position = UDim2.fromOffset(15, 213)
BlockToggle.BackgroundColor3 = Color3.fromRGB(45, 65, 75)
BlockToggle.TextColor3 = Color3.new(1, 1, 1)
BlockToggle.Font = PIXEL_FONT
BlockToggle.TextScaled = true
BlockToggle.Parent = Main

local function updateBlockToggle()
    BlockToggle.Text = CONFIG.HideDecorations
        and "BLOCK OPTIMIZER: ON"
        or "BLOCK OPTIMIZER: OFF"
end

updateBlockToggle()

BlockToggle.Activated:Connect(function()
    CONFIG.HideDecorations = not CONFIG.HideDecorations
    updateBlockToggle()

    if CONFIG.Enabled then
        refreshStatus()
    end
end)

--==================================================
-- PIXEL FONT TOGGLE
--==================================================

local FontToggle = Instance.new("TextButton")
FontToggle.Size = UDim2.new(1, -30, 0, 32)
FontToggle.Position = UDim2.fromOffset(15, 250)
FontToggle.BackgroundColor3 = Color3.fromRGB(45, 65, 75)
FontToggle.TextColor3 = Color3.new(1, 1, 1)
FontToggle.Font = PIXEL_FONT
FontToggle.TextScaled = true
FontToggle.Text = "PIXEL FONT: ON"
FontToggle.Parent = Main

FontToggle.Activated:Connect(function()
    CONFIG.PixelFont = not CONFIG.PixelFont

    if CONFIG.PixelFont then
        initializeFonts()
    else
        restoreFonts()
    end

    FontToggle.Text = CONFIG.PixelFont
        and "PIXEL FONT: ON"
        or "PIXEL FONT: OFF"
end)

--==================================================
-- ENABLE / DISABLE
--==================================================

local Enable = Instance.new("TextButton")
Enable.Size = UDim2.new(0.46, 0, 0, 38)
Enable.Position = UDim2.fromOffset(15, 294)
Enable.BackgroundColor3 = Color3.fromRGB(30, 145, 80)
Enable.Text = "BAT"
Enable.TextColor3 = Color3.new(1, 1, 1)
Enable.Font = PIXEL_FONT
Enable.TextScaled = true
Enable.Parent = Main

local Disable = Instance.new("TextButton")
Disable.Size = UDim2.new(0.46, 0, 0, 38)
Disable.Position = UDim2.new(0.54, -1, 0, 294)
Disable.BackgroundColor3 = Color3.fromRGB(150, 55, 55)
Disable.Text = "TAT"
Disable.TextColor3 = Color3.new(1, 1, 1)
Disable.Font = PIXEL_FONT
Disable.TextScaled = true
Disable.Parent = Main

Enable.Activated:Connect(function()
    if CONFIG.Enabled then return end

    Status.Text = "SCANNING..."

    task.spawn(function()
        scanWorld()

        local disabled, total = applyEffects()
        local hidden, blockTotal = applyDecorations()

        optimizeLighting()

        CONFIG.Enabled = true

        Status.Text = "OPTIMIZER: ON"

        Counter.Text = string.format(
            "FX: %d/%d | BLOCK: %d/%d",
            disabled, total, hidden, blockTotal
        )
    end)
end)

Disable.Activated:Connect(function()
    if not CONFIG.Enabled then return end

    restoreEffects()
    restoreDecorations()
    restoreLighting()

    CONFIG.Enabled = false

    Status.Text = "STATUS: OFF"
    Counter.Text = "OPTIMIZER: DISABLED"
end)

--==================================================
-- NEW OBJECTS
--==================================================

Workspace.DescendantAdded:Connect(function(obj)
    if not CONFIG.Enabled then return end

    task.defer(function()
        if not CONFIG.Enabled then return end

        registerEffect(obj)
        registerDecoration(obj)

        if isEffect(obj) then
            applyEffects()
        elseif decorationStates[obj] then
            applyDecorations()
        end
    end)
end)

Lighting.DescendantAdded:Connect(function(obj)
    if not CONFIG.Enabled then return end

    task.defer(function()
        if not CONFIG.Enabled then return end

        registerEffect(obj)

        if isEffect(obj) then
            applyEffects()
        end

        if obj:IsA("PostEffect") then
            lightingStates[obj] = obj.Enabled
            obj.Enabled = false
        end
    end)
end)

PlayerGui.DescendantAdded:Connect(function(obj)
    if CONFIG.PixelFont then
        applyFont(obj)
    end
end)

--==================================================
-- INITIALIZE
--==================================================

initializeFonts()

Status.Text = "STATUS: OFF"
Counter.Text = "READY - SELECT 25/50/75"

print("[HNT] OPTIMIZER V4 READY")
print("[HNT] Manual activation required")
