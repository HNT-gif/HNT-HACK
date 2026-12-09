
--==================================================
-- HNT PERFORMANCE OPTIMIZER
-- Roblox LocalScript - StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local SETTINGS = {
    Reduction = 50,
    PixelFont = true
}

local PIXEL_FONT = Enum.Font.Arcade

--==================================================
-- GUI
--==================================================

local GUI = Instance.new("ScreenGui")
GUI.Name = "HNT_Optimizer"
GUI.ResetOnSpawn = false
GUI.Parent = PlayerGui

local Main = Instance.new("Frame")
Main.Name = "Main"
Main.Size = UDim2.new(0.78, 0, 0, 225)
Main.Position = UDim2.new(0.5, 0, 0.5, 0)
Main.AnchorPoint = Vector2.new(0.5, 0.5)
Main.BackgroundColor3 = Color3.fromRGB(20, 25, 30)
Main.BorderSizePixel = 0
Main.Parent = GUI

local SizeLimit = Instance.new("UISizeConstraint")
SizeLimit.MinSize = Vector2.new(240, 225)
SizeLimit.MaxSize = Vector2.new(360, 225)
SizeLimit.Parent = Main

local Corner = Instance.new("UICorner")
Corner.CornerRadius = UDim.new(0, 10)
Corner.Parent = Main

local Stroke = Instance.new("UIStroke")
Stroke.Color = Color3.fromRGB(70, 180, 120)
Stroke.Thickness = 1.5
Stroke.Parent = Main

--==================================================
-- TITLE
--==================================================

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, -45, 0, 40)
Title.Position = UDim2.fromOffset(12, 5)
Title.BackgroundTransparency = 1
Title.Text = "HNT OPTIMIZER"
Title.TextColor3 = Color3.fromRGB(100, 255, 170)
Title.Font = PIXEL_FONT
Title.TextScaled = true
Title.Parent = Main

local TitleConstraint = Instance.new("UITextSizeConstraint")
TitleConstraint.MinTextSize = 10
TitleConstraint.MaxTextSize = 20
TitleConstraint.Parent = Title

--==================================================
-- CLOSE / MINIMIZE
--==================================================

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(32, 32)
Minimize.Position = UDim2.new(1, -38, 0, 8)
Minimize.Text = "-"
Minimize.Font = PIXEL_FONT
Minimize.TextScaled = true
Minimize.TextColor3 = Color3.new(1, 1, 1)
Minimize.BackgroundColor3 = Color3.fromRGB(45, 55, 65)
Minimize.Parent = Main

local minimized = false

Minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    Main.Size = minimized
        and UDim2.new(0.78, 0, 0, 45)
        or UDim2.new(0.78, 0, 0, 225)
    Minimize.Text = minimized and "+" or "-"
end)

--==================================================
-- EFFECT OPTIMIZATION
--==================================================

local effectClasses = {
    ParticleEmitter = true,
    Trail = true,
    Beam = true,
    Smoke = true,
    Fire = true,
    Sparkles = true
}

local originalStates = {}

local function isEffect(obj)
    return effectClasses[obj.ClassName] == true
end

local function optimizeEffects()
    local effects = {}

    for _, obj in ipairs(game:GetDescendants()) do
        if isEffect(obj) then
            table.insert(effects, obj)
        end
    end

    local total = #effects
    local percentage = SETTINGS.Reduction / 100
    local disabled = 0

    for i, obj in ipairs(effects) do
        if originalStates[obj] == nil then
            originalStates[obj] = obj.Enabled
        end

        local shouldDisable =
            math.floor(i * percentage) >
            math.floor((i - 1) * percentage)

        if shouldDisable then
            obj.Enabled = false
            disabled += 1
        else
            obj.Enabled = originalStates[obj]
        end
    end

    print("[HNT] Effects:", disabled, "/", total)
end

--==================================================
-- LIGHTING OPTIMIZATION
--==================================================

local function optimizeLighting()
    Lighting.GlobalShadows = false
    Lighting.EnvironmentDiffuseScale = 0
    Lighting.EnvironmentSpecularScale = 0

    for _, obj in ipairs(Lighting:GetDescendants()) do
        if obj:IsA("PostEffect") then
            obj.Enabled = false
        end
    end
end

--==================================================
-- PIXEL FONT AUTO FIT
--==================================================

local function applyFont(obj)
    if not SETTINGS.PixelFont then
        return
    end

    if obj:IsA("TextLabel")
    or obj:IsA("TextButton")
    or obj:IsA("TextBox") then

        obj.Font = PIXEL_FONT
        obj.TextScaled = true
        obj.TextWrapped = true

        local constraint = obj:FindFirstChildOfClass(
            "UITextSizeConstraint"
        )

        if not constraint then
            constraint = Instance.new("UITextSizeConstraint")
            constraint.Parent = obj
        end

        constraint.MinTextSize = 8
        constraint.MaxTextSize = 24
    end
end

local function applyAllFonts()
    for _, obj in ipairs(game:GetDescendants()) do
        applyFont(obj)
    end
end

--==================================================
-- MENU OPTIONS
--==================================================

local options = {25, 50, 75}
local buttons = {}

local function createOption(value, y)
    local button = Instance.new("TextButton")

    button.Size = UDim2.new(1, -30, 0, 38)
    button.Position = UDim2.fromOffset(15, y)
    button.BackgroundColor3 = Color3.fromRGB(35, 45, 50)
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = PIXEL_FONT
    button.TextScaled = true
    button.Parent = Main

    local constraint = Instance.new("UITextSizeConstraint")
    constraint.MinTextSize = 10
    constraint.MaxTextSize = 17
    constraint.Parent = button

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 6)
    corner.Parent = button

    buttons[value] = button

    button.MouseButton1Click:Connect(function()
        SETTINGS.Reduction = value

        optimizeEffects()

        for _, percentage in ipairs(options) do
            local selected = percentage == value
            buttons[percentage].Text =
                (selected and "[✓] " or "[ ] ")
                .. percentage .. "%"

            buttons[percentage].BackgroundColor3 =
                selected
                and Color3.fromRGB(35, 115, 75)
                or Color3.fromRGB(35, 45, 50)
        end
    end)

    return button
end

createOption(25, 55)
createOption(50, 99)
createOption(75, 143)

--==================================================
-- INITIALIZE
--==================================================

optimizeEffects()
optimizeLighting()
applyAllFonts()

for _, percentage in ipairs(options) do
    buttons[percentage].Text =
        (percentage == SETTINGS.Reduction and "[✓] " or "[ ] ")
        .. percentage .. "%"

    if percentage == SETTINGS.Reduction then
        buttons[percentage].BackgroundColor3 =
            Color3.fromRGB(35, 115, 75)
    end
end

-- Apply to newly created effects and UI.
game.DescendantAdded:Connect(function(obj)
    if isEffect(obj) then
        task.defer(optimizeEffects)
    end

    if SETTINGS.PixelFont then
        applyFont(obj)
    end
end)

print("[HNT] Optimizer successfully loaded")
