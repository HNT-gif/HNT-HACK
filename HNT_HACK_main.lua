
--========================================================
-- HNT OPTIMIZER V8
-- COMPLETE DASHBOARD
-- LocalScript / StarterPlayerScripts
-- Android + PC
--========================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local Lighting = game:GetService("Lighting")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

--========================================================
-- CONFIG
--========================================================

local CONFIG = {
    DefaultLevel = 25,
    ScanBatch = 300,
    ApplyBatch = 150,
    SupportCheckInterval = 0.05,

    Levels = {
        [25] = 0.25,
        [50] = 0.50,
        [75] = 0.75
    }
}

local COLORS = {
    Background = Color3.fromRGB(11, 17, 17),
    Panel = Color3.fromRGB(19, 29, 27),
    Button = Color3.fromRGB(31, 45, 41),
    Green = Color3.fromRGB(55, 225, 143),
    White = Color3.fromRGB(235, 245, 240),
    Gray = Color3.fromRGB(140, 165, 151),
    Red = Color3.fromRGB(225, 90, 90)
}

local selectedLevel = CONFIG.DefaultLevel
local savedLevel = CONFIG.DefaultLevel

local active = false
local busy = false

local effectStates = {}
local partStates = {}
local hiddenParts = {}

local effectCount = 0
local partCount = 0
local supportPart = nil

local supportTimer = 0

--========================================================
-- GUI CLEANUP
--========================================================

local old = PlayerGui:FindFirstChild("HNT_Optimizer_V8")

if old then
    old:Destroy()
end

local GUI = Instance.new("ScreenGui")
GUI.Name = "HNT_Optimizer_V8"
GUI.ResetOnSpawn = false
GUI.IgnoreGuiInset = true
GUI.DisplayOrder = 100
GUI.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
GUI.Parent = PlayerGui

--========================================================
-- UI HELPERS
--========================================================

local function corner(object, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 9)
    c.Parent = object
    return c
end

local function stroke(object, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Transparency = 0.35
    s.Parent = object
    return s
end

local function label(parent, text, position, size, color, textSize)
    local l = Instance.new("TextLabel")
    l.BackgroundTransparency = 1
    l.Position = position
    l.Size = size
    l.Text = text
    l.TextColor3 = color or COLORS.White
    l.Font = Enum.Font.GothamMedium
    l.TextSize = textSize or 12
    l.TextXAlignment = Enum.TextXAlignment.Left
    l.Parent = parent
    return l
end

local function button(parent, text, position, size, color)
    local b = Instance.new("TextButton")
    b.Position = position
    b.Size = size
    b.BackgroundColor3 = color or COLORS.Button
    b.BorderSizePixel = 0
    b.Text = text
    b.TextColor3 = COLORS.White
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true
    b.Parent = parent

    corner(b, 8)

    return b
end

--========================================================
-- DASHBOARD
--========================================================

local Main = Instance.new("Frame")
Main.Name = "Dashboard"
Main.Size = UDim2.fromOffset(320, 350)
Main.Position = UDim2.new(0.5, -160, 0.5, -175)
Main.BackgroundColor3 = COLORS.Background
Main.BorderSizePixel = 0
Main.Active = true
Main.Parent = GUI

corner(Main, 13)
stroke(Main, COLORS.Green, 1.4)

-- Header

local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 49)
Header.BackgroundColor3 = COLORS.Panel
Header.BorderSizePixel = 0
Header.Parent = Main

corner(Header, 13)

label(
    Header,
    "HNT  |  OPTIMIZER V8",
    UDim2.fromOffset(13, 0),
    UDim2.fromOffset(220, 49),
    COLORS.Green,
    15
).Font = Enum.Font.GothamBold

local Minimize = button(
    Header,
    "—",
    UDim2.new(1, -43, 0, 8),
    UDim2.fromOffset(34, 32)
)

--========================================================
-- DRAG SYSTEM
--========================================================

local function makeDraggable(object, dragArea)

    local dragging = false
    local dragStart
    local startPosition
    local moved = false

    dragArea.InputBegan:Connect(function(input)

        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            moved = false

            dragStart = input.Position
            startPosition = object.AbsolutePosition

        end
    end)

    UIS.InputChanged:Connect(function(input)

        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then

            local delta = input.Position - dragStart

            if math.abs(delta.X) + math.abs(delta.Y) > 4 then
                moved = true
            end

            if moved then

                local camera = workspace.CurrentCamera
                if not camera then return end

                local viewport = camera.ViewportSize
                local size = object.AbsoluteSize

                local x = math.clamp(
                    startPosition.X + delta.X,
                    0,
                    viewport.X - size.X
                )

                local y = math.clamp(
                    startPosition.Y + delta.Y,
                    0,
                    viewport.Y - size.Y
                )

                object.Position = UDim2.fromOffset(x, y)
            end
        end
    end)

    UIS.InputEnded:Connect(function(input)

        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = false
        end
    end)
end

makeDraggable(Main, Header)

--========================================================
-- FLOATING AVATAR
--========================================================

local Avatar = Instance.new("TextButton")
Avatar.Name = "HNT_FloatingAvatar"
Avatar.Size = UDim2.fromOffset(53, 53)
Avatar.Position = UDim2.new(0.84, 0, 0.5, 0)
Avatar.BackgroundColor3 = COLORS.Background
Avatar.Text = "HNT"
Avatar.TextColor3 = COLORS.Green
Avatar.Font = Enum.Font.GothamBlack
Avatar.TextSize = 17
Avatar.Visible = false
Avatar.Parent = GUI

corner(Avatar, 30)
stroke(Avatar, COLORS.Green, 2)

makeDraggable(Avatar, Avatar)

Minimize.Activated:Connect(function()
    Main.Visible = false
    Avatar.Visible = true
end)

Avatar.Activated:Connect(function()
    Main.Visible = true
    Avatar.Visible = false
end)

--========================================================
-- LEVEL SELECTION
--========================================================

label(
    Main,
    "MỨC TỐI ƯU",
    UDim2.fromOffset(14, 58),
    UDim2.fromOffset(200, 20),
    COLORS.Gray,
    12
)

local levelButtons = {}

for i, level in ipairs({25, 50, 75}) do

    local b = button(
        Main,
        level .. "%",
        UDim2.fromOffset(14 + (i - 1) * 101, 83),
        UDim2.fromOffset(92, 37)
    )

    levelButtons[level] = b

    b.Activated:Connect(function()

        if busy then return end

        selectedLevel = level

        for _, v in ipairs({25, 50, 75}) do

            local selected = v == selectedLevel

            levelButtons[v].BackgroundColor3 =
                selected and COLORS.Green or COLORS.Button

            levelButtons[v].TextColor3 =
                selected and COLORS.Background or COLORS.White
        end
    end)
end

--========================================================
-- CONFIGURATION
--========================================================

label(
    Main,
    "QUẢN LÝ CẤU HÌNH",
    UDim2.fromOffset(14, 132),
    UDim2.fromOffset(200, 20),
    COLORS.Gray
)

local Save = button(
    Main,
    "LƯU MỨC",
    UDim2.fromOffset(14, 155),
    UDim2.fromOffset(140, 31)
)

local Load = button(
    Main,
    "TẢI MỨC",
    UDim2.fromOffset(166, 155),
    UDim2.fromOffset(140, 31)
)

Save.Activated:Connect(function()

    if busy then return end

    savedLevel = selectedLevel

    Save.Text = "ĐÃ LƯU"

    task.delay(1, function()
        if Save.Parent then
            Save.Text = "LƯU MỨC"
        end
    end)
end)

Load.Activated:Connect(function()

    if busy then return end

    selectedLevel = savedLevel

    for _, v in ipairs({25, 50, 75}) do

        local selected = v == selectedLevel

        levelButtons[v].BackgroundColor3 =
            selected and COLORS.Green or COLORS.Button

        levelButtons[v].TextColor3 =
            selected and COLORS.Background or COLORS.White
    end
end)

--========================================================
-- STATISTICS
--========================================================

local Status = label(
    Main,
    "Trạng thái: Sẵn sàng",
    UDim2.fromOffset(14, 198),
    UDim2.fromOffset(292, 20),
    COLORS.Green
)

local EffectStats = label(
    Main,
    "Hiệu ứng đã ẩn: 0",
    UDim2.fromOffset(14, 222),
    UDim2.fromOffset(292, 18),
    COLORS.Gray
)

local PartStats = label(
    Main,
    "Khối đã ẩn: 0",
    UDim2.fromOffset(14, 243),
    UDim2.fromOffset(292, 18),
    COLORS.Gray
)

local CollisionStats = label(
    Main,
    "Va chạm tạm thời: 0",
    UDim2.fromOffset(14, 264),
    UDim2.fromOffset(292, 18),
    COLORS.Gray
)

local ConfigStats = label(
    Main,
    "Cấu hình: Phiên hiện tại",
    UDim2.fromOffset(14, 285),
    UDim2.fromOffset(292, 18),
    COLORS.Gray
)

local function updateStats()

    EffectStats.Text =
        "Hiệu ứng đã ẩn: " .. effectCount

    PartStats.Text =
        "Khối đã ẩn: " .. partCount

    local collisionCount = 0

    for _, record in pairs(partStates) do
        if record.Object.Parent and record.Object.CanCollide then
            collisionCount += 1
        end
    end

    CollisionStats.Text =
        "Khối đang giữ va chạm: " .. collisionCount
end

--========================================================
-- PROTECTION
--========================================================

local function isProtected(inst)

    local current = inst

    while current and current ~= game do

        if current:IsA("Tool") then
            return true
        end

        if current:IsA("Model") then

            if current:FindFirstChildOfClass("Humanoid")
                or current:FindFirstChildOfClass("AnimationController") then

                return true
            end
        end

        current = current.Parent
    end

    return false
end

--========================================================
-- EFFECT DETECTION
--========================================================

local function isEffect(inst)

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

--========================================================
-- COLLECT TARGETS
--========================================================

local function collectTargets()

    local effects = {}
    local parts = {}
    local seen = {}

    local roots = {
        workspace,
        Lighting
    }

    for _, root in ipairs(roots) do

        local descendants = root:GetDescendants()

        for i, obj in ipairs(descendants) do

            if not seen[obj] then

                seen[obj] = true

                if not isProtected(obj) then

                    if isEffect(obj) then

                        table.insert(effects, obj)

                    elseif obj:IsA("BasePart")
                        and obj.Transparency < 1
                        and obj.LocalTransparencyModifier < 0.999 then

                        table.insert(parts, obj)

                    end
                end
            end

            if i % CONFIG.ScanBatch == 0 then
                task.wait()
            end
        end
    end

    return effects, parts
end

--========================================================
-- RANDOM SELECTION
-- No collision priority
--========================================================

local function shuffle(list)

    local random = Random.new()

    for i = #list, 2, -1 do

        local j = random:NextInteger(1, i)

        list[i], list[j] = list[j], list[i]
    end
end

--========================================================
-- DETECT CURRENT SUPPORT
--========================================================

local function getSupportPart()

    local character = Player.Character
    if not character then return nil end

    local humanoid = character:FindFirstChildOfClass("Humanoid")
    local root = character:FindFirstChild("HumanoidRootPart")

    if not humanoid or not root then
        return nil
    end

    local params = RaycastParams.new()
    params.FilterType = Enum.RaycastFilterType.Exclude
    params.FilterDescendantsInstances = {character}
    params.IgnoreWater = true

    local result = workspace:Raycast(
        root.Position,
        Vector3.new(0, -8, 0),
        params
    )

    if result and result.Instance:IsA("BasePart") then
        return result.Instance
    end

    return nil
end

--========================================================
-- HIDE EFFECT
--========================================================

local function hideEffect(obj)

    local state

    local success = pcall(function()

        if obj:IsA("Atmosphere") then

            state = {
                Type = "Atmosphere",
                Density = obj.Density,
                Haze = obj.Haze,
                Glare = obj.Glare
            }

            obj.Density = 0
            obj.Haze = 0
            obj.Glare = 0

        elseif obj:IsA("Clouds") then

            state = {
                Type = "Clouds",
                Cover = obj.Cover,
                Density = obj.Density
            }

            obj.Cover = 0
            obj.Density = 0

        else

            state = {
                Type = "Enabled",
                Enabled = obj.Enabled
            }

            obj.Enabled = false
        end
    end)

    if success and state then

        table.insert(effectStates, {
            Object = obj,
            State = state
        })

        return true
    end

    return false
end

--========================================================
-- HIDE PART
--========================================================

local function hidePart(part)

    local state

    local success = pcall(function()

        state = {
            Transparency = part.LocalTransparencyModifier,
            CanCollide = part.CanCollide,
            CanTouch = part.CanTouch,
            CanQuery = part.CanQuery
        }

        -- Hide locally.
        part.LocalTransparencyModifier = 1

        -- Disable physical contact for hidden parts.
        -- Support surfaces are handled separately.
        part.CanCollide = false
        part.CanTouch = false

    end)

    if success and state then

        partStates[part] = {
            Object = part,
            State = state
        }

        table.insert(hiddenParts, part)

        return true
    end

    return false
end

--========================================================
-- SUPPORT SURFACE MANAGEMENT
--========================================================

local function updateSupport()

    if not active then return end

    local newSupport = getSupportPart()

    if newSupport == supportPart then
        return
    end

    -- Release previous support.
    if supportPart then

        local oldRecord = partStates[supportPart]

        if oldRecord and supportPart.Parent then

            pcall(function()

                supportPart.CanCollide =
                    oldRecord.State.CanCollide

                supportPart.CanTouch =
                    oldRecord.State.CanTouch

            end)
        end
    end

    supportPart = nil

    -- Enable collision only on the current support.
    if newSupport then

        local record = partStates[newSupport]

        if record and newSupport.Parent then

            pcall(function()

                newSupport.CanCollide =
                    record.State.CanCollide

                newSupport.CanTouch =
                    record.State.CanTouch

            end)

            supportPart = newSupport
        end
    end
end

-- Check support surfaces without rescanning Workspace.
local supportConnection = RunService.Heartbeat:Connect(function(dt)

    if not active then return end

    supportTimer += dt

    if supportTimer >= CONFIG.SupportCheckInterval then

        supportTimer = 0

        pcall(updateSupport)

    end
end)

--========================================================
-- RESTORE
--========================================================

local function restoreAll()

    active = false
    supportPart = nil

    -- Restore effects.
    for _, entry in ipairs(effectStates) do

        pcall(function()

            local obj = entry.Object
            local state = entry.State

            if not obj.Parent then return end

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

    -- Restore parts.
    for part, record in pairs(partStates) do

        pcall(function()

            if not part.Parent then return end

            local state = record.State

            part.LocalTransparencyModifier =
                state.Transparency

            part.CanCollide = state.CanCollide
            part.CanTouch = state.CanTouch
            part.CanQuery = state.CanQuery

        end)
    end

    table.clear(effectStates)
    table.clear(partStates)
    table.clear(hiddenParts)

    effectCount = 0
    partCount = 0
    supportTimer = 0

    updateStats()
end

--========================================================
-- APPLY OPTIMIZATION
--========================================================

local function applyOptimization()

    if busy then return end

    busy = true

    task.spawn(function()

        local success, err = pcall(function()

            -- Restore previous configuration first.
            if active then
                restoreAll()
            end

            effectCount = 0
            partCount = 0

            Status.Text = "Trạng thái: Đang quét..."
            Status.TextColor3 = COLORS.Green

            -- Capture current support before changing collisions.
            local initialSupport = getSupportPart()

            -- Collect all eligible objects once.
            local effects, parts = collectTargets()

            -- Shuffle both groups independently.
            shuffle(effects)
            shuffle(parts)

            local percentage = CONFIG.Levels[selectedLevel]

            -- Mandatory percentages.
            local effectTarget = math.floor(
                #effects * percentage + 0.5
            )

            local partTarget = math.floor(
                #parts * percentage + 0.5
            )

            Status.Text = "Trạng thái: Đang tối ưu..."

            -- Effects.
            for i = 1, effectTarget do

                if effects[i] and hideEffect(effects[i]) then
                    effectCount += 1
                end

                if i % CONFIG.ApplyBatch == 0 then
                    updateStats()
                    task.wait()
                end
            end

            -- Parts.
            for i = 1, partTarget do

                local part = parts[i]

                if part and part.Parent then

                    if hidePart(part) then
                        partCount += 1
                    end
                end

                if i % CONFIG.ApplyBatch == 0 then
                    updateStats()
                    task.wait()
                end
            end

            -- Keep current floor collision if it was selected.
            if initialSupport and partStates[initialSupport] then

                local record = partStates[initialSupport]

                pcall(function()

                    initialSupport.CanCollide =
                        record.State.CanCollide

                    initialSupport.CanTouch =
                        record.State.CanTouch

                end)

                supportPart = initialSupport
            end

            active = true

            updateStats()

            Status.Text = string.format(
                "Trạng thái: Đang hoạt động %d%%",
                selectedLevel
            )

            Status.TextColor3 = COLORS.Green

        end)

        if not success then

            warn("[HNT V8]", err)

            restoreAll()

            Status.Text = "Lỗi - Đã khôi phục"
            Status.TextColor3 = COLORS.Red

        end

        busy = false

    end)
end

--========================================================
-- MAIN ACTION BUTTONS
--========================================================

local Activate = button(
    Main,
    "KÍCH HOẠT TỐI ƯU",
    UDim2.fromOffset(14, 310),
    UDim2.fromOffset(178, 32),
    COLORS.Green
)

Activate.TextColor3 = COLORS.Background

local Restore = button(
    Main,
    "KHÔI PHỤC",
    UDim2.fromOffset(200, 310),
    UDim2.fromOffset(106, 32)
)

Activate.Activated:Connect(function()
    applyOptimization()
end)

Restore.Activated:Connect(function()

    if busy then return end

    busy = true

    task.spawn(function()

        Status.Text = "Trạng thái: Đang khôi phục..."

        restoreAll()

        Status.Text = "Trạng thái: Đã khôi phục"
        Status.TextColor3 = COLORS.Green

        busy = false
    end)
end)

--========================================================
-- INITIALIZE
--========================================================

for _, level in ipairs({25, 50, 75}) do

    local selected = level == selectedLevel

    levelButtons[level].BackgroundColor3 =
        selected and COLORS.Green or COLORS.Button

    levelButtons[level].TextColor3 =
        selected and COLORS.Background or COLORS.White
end

updateStats()

print("[HNT Optimizer V8] Initialized successfully")
print("[HNT Optimizer V8] Android + PC")
print("[HNT Optimizer V8] Local optimization ready")
