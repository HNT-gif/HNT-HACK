
--==================================================
-- HNT OPTIMIZER V7
-- LocalScript | StarterPlayerScripts
-- Android + PC
-- Local visual optimization only
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--==================================================
-- CONFIGURATION
--==================================================

local CONFIG = {
    DefaultLevel = 25,

    Levels = {
        [25] = {
            Effects = 0.25,
            Parts = 0.10
        },

        [50] = {
            Effects = 0.50,
            Parts = 0.20
        },

        [75] = {
            Effects = 0.75,
            Parts = 0.30
        }
    },

    ScanYield = 400,
    ApplyYield = 150
}

local GREEN = Color3.fromRGB(45, 220, 135)
local DARK = Color3.fromRGB(12, 19, 19)
local PANEL = Color3.fromRGB(19, 30, 29)
local SECONDARY = Color3.fromRGB(29, 43, 40)
local WHITE = Color3.fromRGB(235, 245, 240)
local MUTED = Color3.fromRGB(145, 170, 157)

local selectedLevel = CONFIG.DefaultLevel
local savedLevel = CONFIG.DefaultLevel

local active = false
local busy = false

local effectStates = {}
local partStates = {}

local effectCount = 0
local partCount = 0
local nonCollidableCount = 0
local collidableCount = 0

--==================================================
-- PROTECTION SYSTEM
--==================================================

local function isProtected(inst)

    local current = inst

    while current and current ~= game do

        if Player.Character and
            current == Player.Character then
            return true
        end

        if current:IsA("Tool") then
            return true
        end

        if current:IsA("Model") then

            if current:FindFirstChildOfClass("Humanoid") then
                return true
            end

            if current:FindFirstChildOfClass("AnimationController") then
                return true
            end
        end

        current = current.Parent
    end

    return false
end

--==================================================
-- EFFECT DETECTION
--==================================================

local function isVisualEffect(inst)

    return
        inst:IsA("ParticleEmitter")
        or inst:IsA("Trail")
        or inst:IsA("Beam")
        or inst:IsA("Smoke")
        or inst:IsA("Fire")
        or inst:IsA("Sparkles")
        or inst:IsA("Highlight")
        or inst:IsA("PostEffect")
        or inst:IsA("Atmosphere")
        or inst:IsA("Clouds")
end

--==================================================
-- TARGET COLLECTION
-- One scan per activation
--==================================================

local function collectTargets()

    local effects = {}
    local parts = {}

    local seen = {}

    local function scan(root)

        if not root then
            return
        end

        local descendants = root:GetDescendants()

        for i, inst in ipairs(descendants) do

            if not seen[inst] then

                seen[inst] = true

                if not isProtected(inst) then

                    if isVisualEffect(inst) then

                        table.insert(effects, inst)

                    elseif inst:IsA("BasePart")
                        and inst.Transparency < 1
                        and inst.LocalTransparencyModifier < 0.999 then

                        table.insert(parts, inst)

                    end
                end
            end

            if i % CONFIG.ScanYield == 0 then
                task.wait()
            end
        end
    end

    scan(workspace)
    scan(Lighting)
    scan(workspace.CurrentCamera)

    return effects, parts
end

--==================================================
-- EFFECT STATE MANAGEMENT
--==================================================

local function hideEffect(inst)

    local state

    local ok = pcall(function()

        if inst:IsA("Atmosphere") then

            state = {
                Type = "Atmosphere",
                Density = inst.Density,
                Haze = inst.Haze,
                Glare = inst.Glare
            }

            inst.Density = 0
            inst.Haze = 0
            inst.Glare = 0

        elseif inst:IsA("Clouds") then

            state = {
                Type = "Clouds",
                Cover = inst.Cover,
                Density = inst.Density
            }

            inst.Cover = 0
            inst.Density = 0

        else

            state = {
                Type = "Enabled",
                Enabled = inst.Enabled
            }

            inst.Enabled = false

        end

    end)

    if ok and state then

        table.insert(effectStates, {
            Object = inst,
            State = state
        })

        return true
    end

    return false
end

--==================================================
-- PART STATE MANAGEMENT
--==================================================

local function hidePart(part)

    local original

    local ok = pcall(function()

        original = part.LocalTransparencyModifier

        part.LocalTransparencyModifier = 1

    end)

    if ok then

        table.insert(partStates, {
            Object = part,
            Transparency = original
        })

        if part.CanCollide then
            collidableCount += 1
        else
            nonCollidableCount += 1
        end

        return true
    end

    return false
end

--==================================================
-- RESTORE SYSTEM
--==================================================

local function restoreAll()

    for _, entry in ipairs(effectStates) do

        pcall(function()

            local obj = entry.Object
            local state = entry.State

            if not obj.Parent then
                return
            end

            if state.Type == "Atmosphere" then

                obj.Density = state.Density
                obj.Haze = state.Haze
                obj.Glare = state.Glare

            elseif state.Type == "Clouds" then

                obj.Cover = state.Cover
                obj.Density = state.Density

            else

                obj.Enabled = state.Enabled

            end

        end)
    end

    for _, entry in ipairs(partStates) do

        pcall(function()

            if entry.Object.Parent then

                entry.Object.LocalTransparencyModifier =
                    entry.Transparency

            end

        end)
    end

    table.clear(effectStates)
    table.clear(partStates)

    effectCount = 0
    partCount = 0

    nonCollidableCount = 0
    collidableCount = 0

    active = false
end

--==================================================
-- UI CREATION
--==================================================

local oldGui = PlayerGui:FindFirstChild("HNT_Optimizer_V7")

if oldGui then
    oldGui:Destroy()
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "HNT_Optimizer_V7"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 100
GUI.Parent = PlayerGui

--==================================================
-- MAIN DASHBOARD
--==================================================

local Main = Instance.new("Frame")

Main.Name = "Dashboard"
Main.Size = UDim2.fromOffset(320, 330)
Main.Position = UDim2.new(0.5, -160, 0.5, -165)
Main.BackgroundColor3 = DARK
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = GUI

Instance.new("UICorner", Main).CornerRadius =
    UDim.new(0, 13)

local MainStroke = Instance.new("UIStroke")
MainStroke.Color = GREEN
MainStroke.Transparency = 0.35
MainStroke.Thickness = 1.4
MainStroke.Parent = Main

--==================================================
-- HEADER
--==================================================

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 48)
Header.BackgroundColor3 = PANEL
Header.BorderSizePixel = 0
Header.Parent = Main

Instance.new("UICorner", Header).CornerRadius =
    UDim.new(0, 13)

local HeaderTitle = Instance.new("TextLabel")
HeaderTitle.Size = UDim2.new(1, -90, 1, 0)
HeaderTitle.Position = UDim2.fromOffset(13, 0)
HeaderTitle.BackgroundTransparency = 1
HeaderTitle.Text = "HNT  |  OPTIMIZER V7"
HeaderTitle.TextColor3 = GREEN
HeaderTitle.Font = Enum.Font.GothamBold
HeaderTitle.TextSize = 15
HeaderTitle.TextXAlignment = Enum.TextXAlignment.Left
HeaderTitle.Parent = Header

local Minimize = Instance.new("TextButton")
Minimize.Size = UDim2.fromOffset(35, 32)
Minimize.Position = UDim2.new(1, -43, 0, 8)
Minimize.BackgroundColor3 = SECONDARY
Minimize.Text = "—"
Minimize.TextColor3 = WHITE
Minimize.Font = Enum.Font.GothamBold
Minimize.TextSize = 20
Minimize.Parent = Header

Instance.new("UICorner", Minimize).CornerRadius =
    UDim.new(0, 8)

--==================================================
-- DRAG SYSTEM
--==================================================

local function makeDraggable(object, dragArea)

    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    dragArea.InputBegan:Connect(function(input)

        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = object.Position

            input.Changed:Connect(function()

                if input.UserInputState ==
                    Enum.UserInputState.End then

                    dragging = false
                end

            end)
        end
    end)

    dragArea.InputChanged:Connect(function(input)

        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then

            dragInput = input
        end
    end)

    UIS.InputChanged:Connect(function(input)

        if dragging and input == dragInput then

            local delta = input.Position - dragStart

            object.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(Main, Header)

--==================================================
-- FLOATING HNT AVATAR
--==================================================

local Avatar = Instance.new("TextButton")

Avatar.Name = "HNT_Avatar"
Avatar.Size = UDim2.fromOffset(54, 54)
Avatar.Position = UDim2.new(0.85, 0, 0.5, 0)
Avatar.BackgroundColor3 = DARK
Avatar.Text = "HNT"
Avatar.TextColor3 = GREEN
Avatar.Font = Enum.Font.GothamBlack
Avatar.TextSize = 17
Avatar.Visible = false
Avatar.Parent = GUI

Instance.new("UICorner", Avatar).CornerRadius =
    UDim.new(1, 0)

local AvatarStroke = Instance.new("UIStroke")
AvatarStroke.Color = GREEN
AvatarStroke.Thickness = 2
AvatarStroke.Parent = Avatar

makeDraggable(Avatar, Avatar)

Minimize.MouseButton1Click:Connect(function()

    Main.Visible = false
    Avatar.Visible = true

end)

Avatar.MouseButton1Click:Connect(function()

    Main.Visible = true
    Avatar.Visible = false

end)

--==================================================
-- UI COMPONENT HELPERS
--==================================================

local function createLabel(text, position, size)

    local label = Instance.new("TextLabel")

    label.Size = size
    label.Position = position
    label.BackgroundTransparency = 1
    label.Text = text
    label.TextColor3 = WHITE
    label.Font = Enum.Font.GothamMedium
    label.TextSize = 12
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = Main

    return label
end

local function createButton(text, position, size, color)

    local button = Instance.new("TextButton")

    button.Size = size
    button.Position = position
    button.BackgroundColor3 = color or SECONDARY
    button.BorderSizePixel = 0
    button.Text = text
    button.TextColor3 = WHITE
    button.Font = Enum.Font.GothamBold
    button.TextSize = 12
    button.AutoButtonColor = true
    button.Parent = Main

    Instance.new("UICorner", button).CornerRadius =
        UDim.new(0, 8)

    return button
end

--==================================================
-- OPTIMIZATION LEVELS
--==================================================

createLabel(
    "MỨC TỐI ƯU",
    UDim2.fromOffset(14, 59),
    UDim2.fromOffset(150, 20)
)

local levelButtons = {}

local levels = {25, 50, 75}

for i, level in ipairs(levels) do

    local button = createButton(
        level .. "%",
        UDim2.fromOffset(14 + (i - 1) * 101, 84),
        UDim2.fromOffset(92, 38),
        SECONDARY
    )

    levelButtons[level] = button

    button.MouseButton1Click:Connect(function()

        if busy then
            return
        end

        selectedLevel = level

        for _, value in ipairs(levels) do

            levelButtons[value].BackgroundColor3 =
                value == selectedLevel and GREEN or SECONDARY

            levelButtons[value].TextColor3 =
                value == selectedLevel and DARK or WHITE
        end

    end)
end

--==================================================
-- CONFIGURATION
--==================================================

createLabel(
    "QUẢN LÝ CẤU HÌNH",
    UDim2.fromOffset(14, 135),
    UDim2.fromOffset(200, 18)
)

local SaveButton = createButton(
    "LƯU MỨC",
    UDim2.fromOffset(14, 158),
    UDim2.fromOffset(140, 32),
    SECONDARY
)

local LoadButton = createButton(
    "TẢI MỨC",
    UDim2.fromOffset(166, 158),
    UDim2.fromOffset(140, 32),
    SECONDARY
)

SaveButton.MouseButton1Click:Connect(function()

    if busy then return end

    savedLevel = selectedLevel

    SaveButton.Text = "ĐÃ LƯU"

    task.delay(1.2, function()

        if SaveButton.Parent then
            SaveButton.Text = "LƯU MỨC"
        end

    end)
end)

LoadButton.MouseButton1Click:Connect(function()

    if busy then return end

    selectedLevel = savedLevel

    for _, level in ipairs(levels) do

        levelButtons[level].BackgroundColor3 =
            level == selectedLevel and GREEN or SECONDARY

        levelButtons[level].TextColor3 =
            level == selectedLevel and DARK or WHITE
    end

end)

--==================================================
-- STATUS
--==================================================

local Status = createLabel(
    "Trạng thái: Chưa kích hoạt",
    UDim2.fromOffset(14, 202),
    UDim2.fromOffset(292, 20)
)

local Statistics = createLabel(
    "Hiệu ứng: 0  |  Khối: 0",
    UDim2.fromOffset(14, 224),
    UDim2.fromOffset(292, 18)
)

local PartStatistics = createLabel(
    "Không va chạm: 0  |  Có va chạm: 0",
    UDim2.fromOffset(14, 243),
    UDim2.fromOffset(292, 18)
)

local ConfigStatus = createLabel(
    "Cấu hình: Phiên hiện tại",
    UDim2.fromOffset(14, 262),
    UDim2.fromOffset(292, 18)
)

Status.TextColor3 = GREEN
Statistics.TextColor3 = MUTED
PartStatistics.TextColor3 = MUTED
ConfigStatus.TextColor3 = MUTED

--==================================================
-- MAIN ACTION BUTTONS
--==================================================

local Activate = createButton(
    "KÍCH HOẠT TỐI ƯU",
    UDim2.fromOffset(14, 286),
    UDim2.fromOffset(178, 34),
    GREEN
)

Activate.TextColor3 = DARK

local Restore = createButton(
    "KHÔI PHỤC",
    UDim2.fromOffset(200, 286),
    UDim2.fromOffset(106, 34),
    SECONDARY
)

--==================================================
-- UPDATE STATISTICS
--==================================================

local function updateStatistics()

    Statistics.Text = string.format(
        "Hiệu ứng: %d  |  Khối: %d",
        effectCount,
        partCount
    )

    PartStatistics.Text = string.format(
        "Không va chạm: %d  |  Có va chạm: %d",
        nonCollidableCount,
        collidableCount
    )
end

--==================================================
-- APPLY OPTIMIZATION
--==================================================

local function applyOptimization()

    if busy then return end

    busy = true

    task.spawn(function()

        local success, err = pcall(function()

            -- Restore previous preset first.
            if active then
                restoreAll()
            end

            effectCount = 0
            partCount = 0

            nonCollidableCount = 0
            collidableCount = 0

            Status.Text = "Trạng thái: Đang quét..."
            Status.TextColor3 = GREEN

            local settings = CONFIG.Levels[selectedLevel]

            local effects, parts = collectTargets()

            -- Calculate exact target counts.
            local effectTarget = math.floor(
                #effects * settings.Effects + 0.5
            )

            local partTarget = math.floor(
                #parts * settings.Parts + 0.5
            )

            Status.Text = "Trạng thái: Đang tối ưu..."

            -- Hide selected effects.
            for i = 1, effectTarget do

                if effects[i] and hideEffect(effects[i]) then
                    effectCount += 1
                end

                if i % CONFIG.ApplyYield == 0 then
                    updateStatistics()
                    task.wait()
                end
            end

            -- Prioritize non-collidable parts.
            table.sort(parts, function(a, b)

                if a.CanCollide ~= b.CanCollide then
                    return a.CanCollide == false
                end

                return false
            end)

            -- Hide selected parts.
            -- No CanCollide modification.
            for i = 1, partTarget do

                if parts[i] and hidePart(parts[i]) then
                    partCount += 1
                end

                if i % CONFIG.ApplyYield == 0 then
                    updateStatistics()
                    task.wait()
                end
            end

            active = true

            updateStatistics()

            Status.Text = string.format(
                "Trạng thái: Đang hoạt động [%d%%]",
                selectedLevel
            )

            Status.TextColor3 = GREEN

        end)

        if not success then

            warn("[HNT Optimizer V7]", err)

            Status.Text = "Lỗi khi tối ưu - Đang khôi phục"

            restoreAll()
            updateStatistics()

        end

        busy = false

    end)
end

--==================================================
-- RESTORE BUTTON
--==================================================

local function restoreOptimization()

    if busy then return end

    busy = true

    task.spawn(function()

        Status.Text = "Trạng thái: Đang khôi phục..."

        restoreAll()

        updateStatistics()

        Status.Text = "Trạng thái: Đã khôi phục"
        Status.TextColor3 = GREEN

        busy = false

    end)
end

Activate.MouseButton1Click:Connect(function()
    applyOptimization()
end)

Restore.MouseButton1Click:Connect(function()
    restoreOptimization()
end)

--==================================================
-- INITIALIZE
--==================================================

for _, level in ipairs(levels) do

    levelButtons[level].BackgroundColor3 =
        level == selectedLevel and GREEN or SECONDARY

    levelButtons[level].TextColor3 =
        level == selectedLevel and DARK or WHITE
end

updateStatistics()

ConfigStatus.Text = "Cấu hình: Phiên hiện tại"

print("================================")
print("HNT OPTIMIZER V7")
print("Initialization successful")
print("Platform: Android + PC")
print("Mode: Local visual optimization")
print("================================")
