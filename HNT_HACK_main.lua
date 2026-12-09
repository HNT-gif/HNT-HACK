
--==================================================
-- HNT OPTIMIZER V6
-- LocalScript: StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local TAG = "HNT_Decorative"
local FOLDER = "HNT_Decorations"

local LEVELS = {
    [25] = {effect = 25, blocks = 25, collision = 15},
    [50] = {effect = 50, blocks = 50, collision = 20},
    [75] = {effect = 75, blocks = 75, collision = 25},
}

local selected = 50
local optimized = false
local busy = false

local effectStates = {}
local blockStates = {}

local function safeSet(object, property, value)
    pcall(function()
        object[property] = value
    end)
end

local function safeGet(object, property)
    local ok, value = pcall(function()
        return object[property]
    end)
    return ok and value or nil
end

local function isEffect(obj)
    return obj:IsA("ParticleEmitter")
        or obj:IsA("Trail")
        or obj:IsA("Beam")
        or obj:IsA("Smoke")
        or obj:IsA("Fire")
        or obj:IsA("Sparkles")
        or obj:IsA("Highlight")
        or obj:IsA("PostEffect")
        or obj:IsA("Atmosphere")
        or obj:IsA("Clouds")
end

local function isSafeBlock(obj)
    if not obj:IsA("BasePart") then
        return false
    end

    if obj:IsA("Terrain") then
        return false
    end

    if Player.Character and obj:IsDescendantOf(Player.Character) then
        return false
    end

    if obj:FindFirstAncestorOfClass("Tool") then
        return false
    end

    if obj:FindFirstAncestorOfClass("Model") then
        local model = obj:FindFirstAncestorOfClass("Model")
        if model:FindFirstChildOfClass("Humanoid") then
            return false
        end
    end

    return true
end

local function saveEffect(obj)
    if effectStates[obj] ~= nil then
        return
    end

    local state = {
        class = obj.ClassName
    }

    if obj:IsA("Atmosphere") then
        state.Density = safeGet(obj, "Density")
        state.Haze = safeGet(obj, "Haze")
        state.Glare = safeGet(obj, "Glare")

    elseif obj:IsA("Clouds") then
        state.Cover = safeGet(obj, "Cover")
        state.Density = safeGet(obj, "Density")

    else
        state.Enabled = safeGet(obj, "Enabled")
    end

    effectStates[obj] = state
end

local function hideEffect(obj)
    saveEffect(obj)

    if obj:IsA("Atmosphere") then
        safeSet(obj, "Density", 0)
        safeSet(obj, "Haze", 0)
        safeSet(obj, "Glare", 0)

    elseif obj:IsA("Clouds") then
        safeSet(obj, "Cover", 0)
        safeSet(obj, "Density", 0)

    else
        safeSet(obj, "Enabled", false)
    end
end

local function restoreEffects()
    for obj, state in pairs(effectStates) do
        if obj and obj.Parent then
            if state.class == "Atmosphere" then
                safeSet(obj, "Density", state.Density)
                safeSet(obj, "Haze", state.Haze)
                safeSet(obj, "Glare", state.Glare)

            elseif state.class == "Clouds" then
                safeSet(obj, "Cover", state.Cover)
                safeSet(obj, "Density", state.Density)

            else
                safeSet(obj, "Enabled", state.Enabled)
            end
        end
    end

    table.clear(effectStates)
end

local function saveBlock(obj)
    if blockStates[obj] ~= nil then
        return
    end

    blockStates[obj] = {
        transparency = obj.LocalTransparencyModifier,
        shadow = obj.CastShadow
    }
end

local function hideBlock(obj)
    saveBlock(obj)
    obj.LocalTransparencyModifier = 1
    obj.CastShadow = false
end

local function restoreBlocks()
    for obj, state in pairs(blockStates) do
        if obj and obj.Parent then
            safeSet(obj, "LocalTransparencyModifier", state.transparency)
            safeSet(obj, "CastShadow", state.shadow)
        end
    end

    table.clear(blockStates)
end

local function shuffle(list)
    for i = #list, 2, -1 do
        local j = math.random(1, i)
        list[i], list[j] = list[j], list[i]
    end
end

local function getEffects()
    local list = {}
    local seen = {}

    local function add(obj)
        if not seen[obj] and isEffect(obj) then
            seen[obj] = true
            table.insert(list, obj)
        end
    end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        add(obj)
    end

    for _, obj in ipairs(Lighting:GetDescendants()) do
        add(obj)
    end

    return list
end

local function getBlocks()
    local nonCollision = {}
    local collision = {}
    local seen = {}

    local function add(obj)
        if seen[obj] or not isSafeBlock(obj) then
            return
        end

        seen[obj] = true

        if obj.CanCollide then
            table.insert(collision, obj)
        else
            table.insert(nonCollision, obj)
        end
    end

    for _, obj in ipairs(CollectionService:GetTagged(TAG)) do
        add(obj)
        for _, child in ipairs(obj:GetDescendants()) do
            add(child)
        end
    end

    local folder = Workspace:FindFirstChild(FOLDER)
    if folder then
        for _, obj in ipairs(folder:GetDescendants()) do
            add(obj)
        end
    end

    return nonCollision, collision
end

local function restoreAll()
    restoreEffects()
    restoreBlocks()
    optimized = false
end

local function applyLevel()
    if busy then
        return nil
    end

    busy = true
    restoreAll()

    local config = LEVELS[selected]
    local effects = getEffects()
    local nonCollision, collision = getBlocks()

    shuffle(effects)
    shuffle(nonCollision)
    shuffle(collision)

    local effectCount = math.floor(#effects * config.effect / 100 + 0.5)
    local blockCount = math.floor(
        (#nonCollision + #collision) * config.blocks / 100 + 0.5
    )

    local collisionCount = math.floor(
        #collision * config.collision / 100 + 0.5
    )

    -- Ưu tiên khối không va chạm.
    local nonCount = math.min(blockCount, #nonCollision)
    local actualCollision = math.min(
        collisionCount,
        blockCount - nonCount
    )

    for i = 1, effectCount do
        if effects[i] and effects[i].Parent then
            hideEffect(effects[i])
        end

        if i % 100 == 0 then
            task.wait()
        end
    end

    for i = 1, nonCount do
        if nonCollision[i] and nonCollision[i].Parent then
            hideBlock(nonCollision[i])
        end

        if i % 100 == 0 then
            task.wait()
        end
    end

    for i = 1, actualCollision do
        if collision[i] and collision[i].Parent then
            hideBlock(collision[i])
        end

        if i % 100 == 0 then
            task.wait()
        end
    end

    optimized = true
    busy = false

    return effectCount, #effects, nonCount, actualCollision,
        #nonCollision, #collision
end

--==================================================
-- GUI
--==================================================

local old = PlayerGui:FindFirstChild("HNT_V6")
if old then
    old:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "HNT_V6"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.Parent = PlayerGui

local function make(class, props, parent)
    local obj = Instance.new(class)

    for key, value in pairs(props) do
        obj[key] = value
    end

    obj.Parent = parent
    return obj
end

local Main = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(320, 355),
    Position = UDim2.new(0.5, -160, 0.5, -177),
    BackgroundColor3 = Color3.fromRGB(13, 19, 23),
    BorderSizePixel = 0,
    Active = true
}, Gui)

make("UICorner", {
    CornerRadius = UDim.new(0, 14)
}, Main)

make("UIStroke", {
    Color = Color3.fromRGB(0, 220, 150),
    Thickness = 1.5
}, Main)

local Header = make("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = Color3.fromRGB(17, 39, 34),
    BorderSizePixel = 0
}, Main)

make("UICorner", {
    CornerRadius = UDim.new(0, 14)
}, Header)

make("TextLabel", {
    Size = UDim2.new(1, -60, 1, 0),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "HNT OPTIMIZER V6",
    TextColor3 = Color3.fromRGB(0, 255, 170),
    TextSize = 17,
    Font = Enum.Font.Arcade,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Minimize = make("TextButton", {
    Size = UDim2.fromOffset(34, 30),
    Position = UDim2.new(1, -42, 0, 9),
    BackgroundColor3 = Color3.fromRGB(25, 65, 53),
    Text = "—",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 20
}, Header)

make("UICorner", {
    CornerRadius = UDim.new(0, 8)
}, Minimize)

make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 30),
    Position = UDim2.fromOffset(10, 55),
    BackgroundTransparency = 1,
    Text = "CHON MUC TOI UU",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.Arcade
}, Main)

local levelButtons = {}

local function updateLevels()
    for value, button in pairs(levelButtons) do
        button.BackgroundColor3 =
            value == selected
            and Color3.fromRGB(0, 135, 90)
            or Color3.fromRGB(30, 42, 43)
    end
end

for index, value in ipairs({25, 50, 75}) do
    local button = make("TextButton", {
        Size = UDim2.fromOffset(82, 38),
        Position = UDim2.fromOffset(25 + (index - 1) * 96, 91),
        BackgroundColor3 = Color3.fromRGB(30, 42, 43),
        Text = value .. "%",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 15,
        Font = Enum.Font.Arcade
    }, Main)

    make("UICorner", {
        CornerRadius = UDim.new(0, 8)
    }, button)

    levelButtons[value] = button

    button.Activated:Connect(function()
        if busy then return end
        selected = value
        updateLevels()
    end)
end

updateLevels()

local function createButton(text, y, color)
    local button = make("TextButton", {
        Size = UDim2.new(1, -40, 0, 43),
        Position = UDim2.fromOffset(20, y),
        BackgroundColor3 = color,
        Text = text,
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 14,
        Font = Enum.Font.Arcade
    }, Main)

    make("UICorner", {
        CornerRadius = UDim.new(0, 9)
    }, button)

    return button
end

local Apply = createButton(
    "BAT DAU TOI UU",
    145,
    Color3.fromRGB(0, 125, 85)
)

local Restore = createButton(
    "KHOI PHUC",
    196,
    Color3.fromRGB(95, 65, 35)
)

local Status = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 95),
    Position = UDim2.fromOffset(12, 250),
    BackgroundTransparency = 1,
    Text = "San sang",
    TextColor3 = Color3.fromRGB(160, 220, 190),
    TextSize = 12,
    Font = Enum.Font.Arcade,
    TextWrapped = true
}, Main)

Apply.Activated:Connect(function()
    if busy then return end

    Apply.Text = "DANG XU LY..."
    Status.Text = "Dang toi uu..."

    task.spawn(function()
        local a, totalA, b, c, totalB, totalC = applyLevel()

        if a then
            Status.Text = string.format(
                "Hieu ung: %d/%d\nKhong va cham: %d/%d\nCo va cham: %d/%d",
                a, totalA, b, totalB, c, totalC
            )
        else
            Status.Text = "Khong the toi uu"
        end

        Apply.Text = "BAT DAU TOI UU"
    end)
end)

Restore.Activated:Connect(function()
    if busy then return end

    restoreAll()
    Status.Text = "Da khoi phuc trang thai ban dau"
end)

-- Avatar
local Avatar = make("TextButton", {
    Name = "HNTAvatar",
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(0, 15, 0.5, -26),
    BackgroundColor3 = Color3.fromRGB(0, 85, 60),
    Text = "HNT",
    TextColor3 = Color3.fromRGB(0, 255, 170),
    TextSize = 16,
    Font = Enum.Font.Arcade,
    Visible = false,
    Active = true
}, Gui)

make("UICorner", {
    CornerRadius = UDim.new(1, 0)
}, Avatar)

make("UIStroke", {
    Color = Color3.fromRGB(0, 255, 170),
    Thickness = 2
}, Avatar)

Minimize.Activated:Connect(function()
    Main.Visible = false
    Avatar.Visible = true
end)

Avatar.Activated:Connect(function()
    Main.Visible = true
    Avatar.Visible = false
end)

-- Kéo thả trên Android / PC
local function draggable(frame, handle)
    local dragging = false
    local startInput
    local startPosition

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            startInput = input
            startPosition = frame.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then return end

        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then

            local delta = input.Position - startInput.Position

            frame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input == startInput
            or input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            startInput = nil
        end
    end)
end

draggable(Main, Header)
draggable(Avatar, Avatar)

print("[HNT] Optimizer V6 loaded")
