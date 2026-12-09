
--==================================================
-- HNT OPTIMIZER V3
-- LocalScript - StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- CONFIG
--==================================================

local CONFIG = {
    Reduction = 50,
    Enabled = false,
    PixelFont = true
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
-- ORIGINAL STATES
--==================================================

local effects = {}
local effectStates = {}
local lightingStates = {}
local fontStates = {}

local function isEffect(obj)
    return obj:IsA("ParticleEmitter")
        or obj:IsA("Trail")
        or obj:IsA("Beam")
        or obj:IsA("Smoke")
        or obj:IsA("Fire")
        or obj:IsA("Sparkles")
end

local function registerEffect(obj)
    if not isEffect(obj) or effectStates[obj] ~= nil then
        return
    end

    effectStates[obj] = obj.Enabled
    table.insert(effects, obj)
end

local function scanEffects()
    for _, obj in ipairs(workspace:GetDescendants()) do
        registerEffect(obj)
    end

    for _, obj in ipairs(Lighting:GetDescendants()) do
        registerEffect(obj)
    end
end

--==================================================
-- EFFECT CONTROL
--==================================================

local function applyEffects()
    local total = #effects
    local target = math.floor(
        total * CONFIG.Reduction / 100 + 0.5
    )

    local disabled = 0

    for i, obj in ipairs(effects) do
        if obj.Parent then
            local shouldDisable = i <= target

            if shouldDisable then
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
-- LIGHTING CONTROL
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
    for property, value in pairs(lightingStates) do
        if typeof(property) == "string" then
            Lighting[property] = value
        elseif property.Parent then
            property.Enabled = value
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

    local constraint = obj:FindFirstChild("HNT_FontLimit")

    if not constraint then
        constraint = Instance.new("UITextSizeConstraint")
        constraint.Name = "HNT_FontLimit"
        constraint.MinTextSize = 8
        constraint.MaxTextSize = 24
        constraint.Parent = obj
    end
end

local function restoreFonts()
    for obj, state in pairs(fontStates) do
        if obj.Parent then
            obj.Font = state.Font
            obj.TextScaled = state.TextScaled
            obj.TextWrapped = state.TextWrapped

            local constraint = obj:FindFirstChild("HNT_FontLimit")
            if constraint then
                constraint:Destroy()
            end
        end
    end

    table.clear(fontStates)
end

--==================================================
-- OPTIMIZER
--==================================================

local function enableOptimizer()
    scanEffects()

    local disabled, total = applyEffects()

    optimizeLighting()

    CONFIG.Enabled = true

    return disabled, total
end

local function disableOptimizer()
    restoreEffects()
    restoreLighting()

    CONFIG.Enabled = false
end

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
Main.Size = UDim2.fromOffset(285, 285)
Main.Position = UDim2.new(0.5, -142, 0.5, -142)
Main.BackgroundColor3 = Color3.fromRGB(19, 24, 30)
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = GUI

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MinSize = Vector2.new(250, 285)
sizeLimit.MaxSize = Vector2.new(350, 285)
sizeLimit.Parent = Main

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = Main

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(65, 200, 130)
stroke.Thickness = 1.5
stroke.Parent = Main

local function createText(name, text, y, height, color)
    local label = Instance.new("TextLabel")
    label.Name = name
    label.Size = UDim2.new(1, -20, 0, height)
    label.Position = UDim2.fromOffset(10, y)
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = color or Color3.new(1, 1, 1)
    label.Font = PIXEL_FONT
    label.TextScaled = true
    label.Parent = Main

    local limit = Instance.new("UITextSizeConstraint")
    limit.MinTextSize = 9
    limit.MaxTextSize = 19
    limit.Parent = label

    return label
end

local Title = createText(
    "Title",
    "HNT OPTIMIZER",
    5,
    35,
    Color3.fromRGB(100, 255, 170)
)

local Status = createText(
    "Status",
    "STATUS: CHUA BAT",
    42,
    25,
    Color3.fromRGB(255, 200, 100)
)

--==================================================
-- OPTIONS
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

for i, value in ipairs(percentages) do
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -30, 0, 35)
    button.Position = UDim2.fromOffset(15, 73 + (i - 1) * 40)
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
            local disabled, total = applyEffects()
            Status.Text = string.format(
                "DANG BAT: %d%% (%d/%d)",
                value, disabled, total
            )
        else
            Status.Text = "DA CHON: " .. value .. "%"
        end
    end)
end

updateOptions()

--==================================================
-- ENABLE / DISABLE
--==================================================

local function createActionButton(name, text, y, color)
    local button = Instance.new("TextButton")
    button.Name = name
    button.Size = UDim2.new(1, -30, 0, 35)
    button.Position = UDim2.fromOffset(15, y)
    button.BackgroundColor3 = color
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Text = text
    button.Font = PIXEL_FONT
    button.TextScaled = true
    button.Parent = Main

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = button

    return button
end

local EnableButton = createActionButton(
    "Enable",
    "BAT TOI UU",
    197,
    Color3.fromRGB(30, 145, 85)
)

local DisableButton = createActionButton(
    "Disable",
    "TAT TOI UU",
    238,
    Color3.fromRGB(150, 55, 55)
)

EnableButton.Activated:Connect(function()
    local disabled, total = enableOptimizer()

    Status.Text = string.format(
        "DANG BAT: %d%% (%d/%d)",
        CONFIG.Reduction, disabled, total
    )
end)

DisableButton.Activated:Connect(function()
    disableOptimizer()

    Status.Text = "STATUS: DA TAT"
end)

--==================================================
-- NEW EFFECTS
--==================================================

workspace.DescendantAdded:Connect(function(obj)
    if isEffect(obj) then
        registerEffect(obj)

        if CONFIG.Enabled then
            task.defer(applyEffects)
        end
    end
end)

Lighting.DescendantAdded:Connect(function(obj)
    if isEffect(obj) then
        registerEffect(obj)

        if CONFIG.Enabled then
            task.defer(applyEffects)
        end
    end

    if CONFIG.Enabled and obj:IsA("PostEffect") then
        lightingStates[obj] = obj.Enabled
        obj.Enabled = false
    end
end)

--==================================================
-- FONT INITIALIZATION
--==================================================

local function applyAllFonts()
    for _, obj in ipairs(PlayerGui:GetDescendants()) do
        applyFont(obj)
    end
end

applyAllFonts()

PlayerGui.DescendantAdded:Connect(function(obj)
    applyFont(obj)
end)

--==================================================
-- DRAG TOUCH SUPPORT
--==================================================

local dragging = false
local dragStart
local startPosition

Main.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = Main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = input.Position - dragStart

        Main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

print("[HNT] Optimizer loaded - waiting for manual activation")
