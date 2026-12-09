
--[[
    HNT OPTIMIZER V5
    LocalScript
    StarterPlayer > StarterPlayerScripts

    Mức tối ưu: 25% / 50% / 75%
    - Ẩn hiệu ứng hình ảnh
    - Ẩn khối trang trí được đánh dấu
    - Khôi phục trạng thái ban đầu
    - Menu kéo thả trên điện thoại
    - Thu nhỏ thành avatar HNT
]]

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CollectionService = game:GetService("CollectionService")
local UserInputService = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local TAG_NAME = "HNT_Decorative"
local FOLDER_NAME = "HNT_Decorations"

local selectedPercent = 50
local optimized = false
local busy = false

local effectStates = {}
local decorationStates = {}

local function safeGet(object, property)
    local success, value = pcall(function()
        return object[property]
    end)

    if success then
        return value
    end

    return nil
end

local function safeSet(object, property, value)
    pcall(function()
        object[property] = value
    end)
end

local function isEffect(object)
    return object:IsA("ParticleEmitter")
        or object:IsA("Trail")
        or object:IsA("Beam")
        or object:IsA("Smoke")
        or object:IsA("Fire")
        or object:IsA("Sparkles")
        or object:IsA("Highlight")
        or object:IsA("PostEffect")
        or object:IsA("Explosion")
        or object:IsA("Atmosphere")
        or object:IsA("Clouds")
end

local function isDecoration(object)
    if object:IsA("BasePart") then
        return true
    end

    if object:IsA("Decal") or object:IsA("Texture") then
        return true
    end

    return false
end

local function saveEffect(object)
    if effectStates[object] then
        return
    end

    local state = {
        class = object.ClassName
    }

    if object:IsA("Atmosphere") then
        state.Density = safeGet(object, "Density")
        state.Haze = safeGet(object, "Haze")
        state.Glare = safeGet(object, "Glare")

    elseif object:IsA("Clouds") then
        state.Cover = safeGet(object, "Cover")
        state.Density = safeGet(object, "Density")

    elseif object:IsA("Explosion") then
        state.Visible = safeGet(object, "Visible")

    else
        state.Enabled = safeGet(object, "Enabled")
    end

    effectStates[object] = state
end

local function disableEffect(object)
    saveEffect(object)

    if object:IsA("Atmosphere") then
        safeSet(object, "Density", 0)
        safeSet(object, "Haze", 0)
        safeSet(object, "Glare", 0)

    elseif object:IsA("Clouds") then
        safeSet(object, "Cover", 0)
        safeSet(object, "Density", 0)

    elseif object:IsA("Explosion") then
        safeSet(object, "Visible", false)

    else
        safeSet(object, "Enabled", false)
    end
end

local function restoreEffects()
    for object, state in pairs(effectStates) do
        if object and object.Parent then
            if state.class == "Atmosphere" then
                safeSet(object, "Density", state.Density)
                safeSet(object, "Haze", state.Haze)
                safeSet(object, "Glare", state.Glare)

            elseif state.class == "Clouds" then
                safeSet(object, "Cover", state.Cover)
                safeSet(object, "Density", state.Density)

            elseif state.class == "Explosion" then
                safeSet(object, "Visible", state.Visible)

            else
                safeSet(object, "Enabled", state.Enabled)
            end
        end
    end

    table.clear(effectStates)
end

local function saveDecoration(object)
    if decorationStates[object] then
        return
    end

    local state = {}

    if object:IsA("BasePart") then
        state.LocalTransparencyModifier =
            object.LocalTransparencyModifier

        state.CastShadow = object.CastShadow

    elseif object:IsA("Decal") or object:IsA("Texture") then
        state.Transparency = object.Transparency
    end

    decorationStates[object] = state
end

local function hideDecoration(object)
    saveDecoration(object)

    if object:IsA("BasePart") then
        object.LocalTransparencyModifier = 1
        object.CastShadow = false

    elseif object:IsA("Decal") or object:IsA("Texture") then
        object.Transparency = 1
    end
end

local function restoreDecorations()
    for object, state in pairs(decorationStates) do
        if object and object.Parent then
            if object:IsA("BasePart") then
                if state.LocalTransparencyModifier ~= nil then
                    object.LocalTransparencyModifier =
                        state.LocalTransparencyModifier
                end

                if state.CastShadow ~= nil then
                    object.CastShadow = state.CastShadow
                end

            elseif object:IsA("Decal") or object:IsA("Texture") then
                if state.Transparency ~= nil then
                    object.Transparency = state.Transparency
                end
            end
        end
    end

    table.clear(decorationStates)
end

local function shuffle(list)
    for i = #list, 2, -1 do
        local j = math.random(1, i)
        list[i], list[j] = list[j], list[i]
    end
end

local function chooseItems(list, percent, callback)
    if #list == 0 then
        return 0
    end

    shuffle(list)

    local amount = math.floor(#list * percent / 100 + 0.5)
    amount = math.clamp(amount, 0, #list)

    for i = 1, amount do
        callback(list[i])

        if i % 100 == 0 then
            task.wait()
        end
    end

    return amount
end

local function collectEffects()
    local found = {}
    local seen = {}

    local function add(object)
        if not seen[object] and isEffect(object) then
            seen[object] = true
            table.insert(found, object)
        end
    end

    for _, object in ipairs(Workspace:GetDescendants()) do
        add(object)
    end

    for _, object in ipairs(Lighting:GetDescendants()) do
        add(object)
    end

    return found
end

local function collectDecorations()
    local found = {}
    local seen = {}

    local function add(object)
        if not seen[object] and isDecoration(object) then
            seen[object] = true
            table.insert(found, object)
        end
    end

    -- Các đối tượng được gắn tag HNT_Decorative
    for _, object in ipairs(CollectionService:GetTagged(TAG_NAME)) do
        add(object)

        for _, child in ipairs(object:GetDescendants()) do
            add(child)
        end
    end

    -- Các đối tượng trong Workspace.HNT_Decorations
    local folder = Workspace:FindFirstChild(FOLDER_NAME)

    if folder then
        for _, object in ipairs(folder:GetDescendants()) do
            add(object)
        end
    end

    return found
end

local function restoreAll()
    restoreEffects()
    restoreDecorations()
    optimized = false
end

local function optimize()
    if busy then
        return
    end

    busy = true

    restoreAll()

    local effects = collectEffects()
    local decorations = collectDecorations()

    local hiddenEffects = chooseItems(
        effects,
        selectedPercent,
        disableEffect
    )

    local hiddenDecorations = chooseItems(
        decorations,
        selectedPercent,
        hideDecoration
    )

    optimized = true
    busy = false

    return hiddenEffects, hiddenDecorations,
        #effects, #decorations
end

-- GUI
local oldGui = PlayerGui:FindFirstChild("HNTOPTIMIZER_V5")
if oldGui then
    oldGui:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "HNTOPTIMIZER_V5"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.Parent = PlayerGui

local function make(class, properties, parent)
    local object = Instance.new(class)

    for key, value in pairs(properties) do
        object[key] = value
    end

    object.Parent = parent
    return object
end

local Main = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(310, 340),
    Position = UDim2.new(0.5, -155, 0.5, -170),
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

local Title = make("TextLabel", {
    Size = UDim2.new(1, -90, 1, 0),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "HNT OPTIMIZER V5",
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
    TextSize = 20,
    Font = Enum.Font.Arcade
}, Header)

make("UICorner", {
    CornerRadius = UDim.new(0, 8)
}, Minimize)

local Info = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 36),
    Position = UDim2.fromOffset(12, 56),
    BackgroundTransparency = 1,
    Text = "CHỌN MỨC TỐI ƯU",
    TextColor3 = Color3.fromRGB(220, 230, 225),
    TextSize = 14,
    Font = Enum.Font.Arcade
}, Main)

local levelButtons = {}

local function updateLevels()
    for percent, button in pairs(levelButtons) do
        button.BackgroundColor3 =
            percent == selectedPercent
            and Color3.fromRGB(0, 135, 90)
            or Color3.fromRGB(30, 42, 43)
    end
end

for index, percent in ipairs({25, 50, 75}) do
    local button = make("TextButton", {
        Size = UDim2.fromOffset(82, 38),
        Position = UDim2.fromOffset(20 + (index - 1) * 94, 98),
        BackgroundColor3 = Color3.fromRGB(30, 42, 43),
        Text = percent .. "%",
        TextColor3 = Color3.new(1, 1, 1),
        TextSize = 15,
        Font = Enum.Font.Arcade
    }, Main)

    make("UICorner", {
        CornerRadius = UDim.new(0, 8)
    }, button)

    levelButtons[percent] = button

    button.Activated:Connect(function()
        selectedPercent = percent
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

local OptimizeButton = createButton(
    "BAT DAU TOI UU",
    154,
    Color3.fromRGB(0, 125, 85)
)

local RestoreButton = createButton(
    "KHOI PHUC",
    205,
    Color3.fromRGB(95, 65, 35)
)

local Status = make("TextLabel", {
    Size = UDim2.new(1, -24, 0, 58),
    Position = UDim2.fromOffset(12, 264),
    BackgroundTransparency = 1,
    Text = "Sẵn sàng",
    TextColor3 = Color3.fromRGB(160, 220, 190),
    TextSize = 12,
    Font = Enum.Font.Arcade,
    TextWrapped = true
}, Main)

OptimizeButton.Activated:Connect(function()
    if busy then
        return
    end

    Status.Text = "Đang tối ưu..."
    OptimizeButton.Text = "DANG XU LY"

    task.spawn(function()
        local a, b, totalA, totalB = optimize()

        if a then
            Status.Text = string.format(
                "Da tat %d/%d hieu ung\nDa an %d/%d khoi trang tri",
                a, totalA, b, totalB
            )
        else
            Status.Text = "Khong the toi uu"
        end

        OptimizeButton.Text = "BAT DAU TOI UU"
    end)
end)

RestoreButton.Activated:Connect(function()
    if busy then
        return
    end

    restoreAll()
    Status.Text = "Da khoi phuc trang thai ban dau"
end)

-- Avatar thu nhỏ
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

-- Kéo thả menu bằng chuột hoặc cảm ứng
local function makeDraggable(frame, handle)
    local dragging = false
    local dragStart
    local startPosition
    local activeInput

    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            activeInput = input
            dragStart = input.Position
            startPosition = frame.Position
        end
    end)

    UserInputService.InputChanged:Connect(function(input)
        if not dragging then
            return
        end

        if input == activeInput
            or input.UserInputType == Enum.UserInputType.MouseMovement then

            local delta = input.Position - dragStart

            frame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    UserInputService.InputEnded:Connect(function(input)
        if input == activeInput
            or input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then

            dragging = false
            activeInput = nil
        end
    end)
end

makeDraggable(Main, Header)
makeDraggable(Avatar, Avatar)

print("[HNT] Optimizer V5 loaded")
