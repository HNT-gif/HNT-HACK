
--==================================================
-- HNT OPTIMIZER V8.1
-- LocalScript - StarterPlayer > StarterPlayerScripts
--==================================================

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local UIS = game:GetService("UserInputService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

-- CONFIG
local ACCESS_PASSWORD = "VietNam87"

local currentPercent = 25
local savedPercent = 25
local isOptimized = false
local isUnlocked = false

local hiddenEffects = {}
local hiddenParts = {}
local originalEffects = {}
local originalParts = {}

local effectCount = 0
local partCount = 0

--==================================================
-- GUI HELPERS
--==================================================

local function create(className, props, parent)
    local obj = Instance.new(className)

    for key, value in pairs(props or {}) do
        obj[key] = value
    end

    obj.Parent = parent
    return obj
end

local function corner(parent, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius or 10)
    }, parent)
end

local function stroke(parent, color, thickness)
    create("UIStroke", {
        Color = color or Color3.fromRGB(35, 190, 115),
        Thickness = thickness or 1
    }, parent)
end

local function label(parent, text, size, position, textSize)
    return create("TextLabel", {
        BackgroundTransparency = 1,
        Text = text,
        Size = size,
        Position = position,
        Font = Enum.Font.GothamBold,
        TextSize = textSize or 14,
        TextColor3 = Color3.fromRGB(235, 245, 240),
        TextXAlignment = Enum.TextXAlignment.Center
    }, parent)
end

local function makeButton(parent, text, size, position)
    local button = create("TextButton", {
        Size = size,
        Position = position,
        BackgroundColor3 = Color3.fromRGB(25, 65, 48),
        Text = text,
        TextColor3 = Color3.fromRGB(235, 255, 245),
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        AutoButtonColor = true
    }, parent)

    corner(button, 8)
    return button
end

--==================================================
-- SCREEN GUI
--==================================================

local ScreenGui = create("ScreenGui", {
    Name = "HNT_Optimizer_V81",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, PlayerGui)

--==================================================
-- MAIN DASHBOARD
--==================================================

local Main = create("Frame", {
    Name = "Dashboard",
    Size = UDim2.fromOffset(320, 350),
    Position = UDim2.new(0.5, -160, 0.5, -175),
    BackgroundColor3 = Color3.fromRGB(12, 20, 17),
    BorderSizePixel = 0,
    Visible = false
}, ScreenGui)

corner(Main, 14)
stroke(Main)

local Header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = Color3.fromRGB(18, 42, 31),
    BorderSizePixel = 0
}, Main)

corner(Header, 14)

label(Header, "HNT OPTIMIZER", UDim2.new(1, -60, 1, 0),
    UDim2.fromOffset(10, 0), 17)

local Minimize = makeButton(
    Header, "—", UDim2.fromOffset(35, 30),
    UDim2.new(1, -43, 0, 9)
)

local Description = label(
    Main,
    "TỐI ƯU HIỆU NĂNG",
    UDim2.new(1, 0, 0, 25),
    UDim2.fromOffset(0, 54),
    12
)
Description.TextColor3 = Color3.fromRGB(115, 210, 155)

label(
    Main,
    "Chọn mức tối ưu",
    UDim2.new(1, -20, 0, 25),
    UDim2.fromOffset(10, 87),
    13
)

local levelButtons = {}

local levels = {25, 50, 75}

for i, percent in ipairs(levels) do
    local button = makeButton(
        Main,
        percent .. "%",
        UDim2.fromOffset(85, 38),
        UDim2.fromOffset(20 + (i - 1) * 95, 119)
    )

    levelButtons[percent] = button

    button.Activated:Connect(function()
        currentPercent = percent

        for value, otherButton in pairs(levelButtons) do
            otherButton.BackgroundColor3 =
                value == percent
                and Color3.fromRGB(25, 145, 85)
                or Color3.fromRGB(25, 65, 48)
        end

        Description.Text = "ĐÃ CHỌN MỨC " .. percent .. "%"
    end)
end

levelButtons[25].BackgroundColor3 = Color3.fromRGB(25, 145, 85)

local Status = label(
    Main,
    "Trạng thái: Chưa tối ưu",
    UDim2.new(1, -20, 0, 25),
    UDim2.fromOffset(10, 166),
    12
)

local Stats = label(
    Main,
    "Hiệu ứng: 0 | Khối: 0",
    UDim2.new(1, -20, 0, 25),
    UDim2.fromOffset(10, 192),
    11
)

local Activate = makeButton(
    Main,
    "BẬT TỐI ƯU",
    UDim2.new(1, -40, 0, 39),
    UDim2.fromOffset(20, 228)
)

Activate.BackgroundColor3 = Color3.fromRGB(20, 125, 75)

local Restore = makeButton(
    Main,
    "KHÔI PHỤC",
    UDim2.new(1, -40, 0, 35),
    UDim2.fromOffset(20, 274)
)

local Save = makeButton(
    Main,
    "LƯU",
    UDim2.fromOffset(130, 28),
    UDim2.fromOffset(20, 316)
)

local Load = makeButton(
    Main,
    "TẢI",
    UDim2.fromOffset(130, 28),
    UDim2.fromOffset(170, 316)
)

--==================================================
-- FLOATING AVATAR
--==================================================

local Avatar = create("TextButton", {
    Name = "HNT_Avatar",
    Size = UDim2.fromOffset(55, 55),
    Position = UDim2.new(0, 20, 0.5, 0),
    BackgroundColor3 = Color3.fromRGB(13, 40, 28),
    Text = "HNT",
    TextColor3 = Color3.fromRGB(100, 255, 165),
    Font = Enum.Font.GothamBlack,
    TextSize = 15,
    Visible = false
}, ScreenGui)

corner(Avatar, 50)
stroke(Avatar, Color3.fromRGB(45, 220, 125), 2)

Minimize.Activated:Connect(function()
    Main.Visible = false
    Avatar.Visible = true
end)

Avatar.Activated:Connect(function()
    Avatar.Visible = false
    Main.Visible = true
end)

--==================================================
-- DRAG SUPPORT
--==================================================

local function makeDraggable(frame, dragArea)
    local dragging = false
    local dragInput
    local dragStart
    local startPosition

    dragArea.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

            dragging = true
            dragStart = input.Position
            startPosition = frame.Position

            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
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
        if dragging and (
            input == dragInput
            or input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch
        ) then
            local delta = input.Position - dragStart

            frame.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)
end

makeDraggable(Main, Header)
makeDraggable(Avatar, Avatar)

--==================================================
-- PASSWORD SCREEN
--==================================================

local Lock = create("Frame", {
    Name = "PasswordScreen",
    Size = UDim2.fromOffset(300, 220),
    Position = UDim2.new(0.5, -150, 0.5, -110),
    BackgroundColor3 = Color3.fromRGB(10, 18, 14),
    BorderSizePixel = 0,
    Visible = true
}, ScreenGui)

corner(Lock, 15)
stroke(Lock, Color3.fromRGB(35, 190, 115), 1.5)

label(
    Lock,
    "HNT",
    UDim2.new(1, 0, 0, 45),
    UDim2.fromOffset(0, 24),
    27
)

label(
    Lock,
    "FIX LAG",
    UDim2.new(1, 0, 0, 25),
    UDim2.fromOffset(0, 67),
    15
)

local PasswordBox = create("TextBox", {
    Size = UDim2.new(1, -40, 0, 38),
    Position = UDim2.fromOffset(20, 108),
    BackgroundColor3 = Color3.fromRGB(25, 38, 31),
    Text = "",
    PlaceholderText = "NHẬP MẬT MÃ",
    PlaceholderColor3 = Color3.fromRGB(150, 165, 155),
    TextColor3 = Color3.fromRGB(255, 255, 255),
    Font = Enum.Font.Gotham,
    TextSize = 13,
    ClearTextOnFocus = false
}, Lock)

corner(PasswordBox, 8)

local Confirm = makeButton(
    Lock,
    "XÁC NHẬN",
    UDim2.new(1, -40, 0, 35),
    UDim2.fromOffset(20, 155)
)

local PasswordMessage = label(
    Lock,
    "",
    UDim2.new(1, -20, 0, 20),
    UDim2.fromOffset(10, 190),
    11
)

local function checkPassword()
    if isUnlocked then
        return
    end

    if PasswordBox.Text == ACCESS_PASSWORD then
        isUnlocked = true
        Lock.Visible = false
        Main.Visible = true
        PasswordMessage.Text = ""
        PasswordBox.Text = ""
    else
        PasswordMessage.Text = "MẬT MÃ KHÔNG ĐÚNG"
        PasswordMessage.TextColor3 = Color3.fromRGB(255, 90, 90)
        PasswordBox.Text = ""
    end
end

Confirm.Activated:Connect(checkPassword)

PasswordBox.FocusLost:Connect(function(enterPressed)
    if enterPressed then
        checkPassword()
    end
end)

--==================================================
-- PROTECTION CHECK
--==================================================

local function isProtected(obj)
    local current = obj

    while current and current ~= game do
        if Player.Character and current == Player.Character then
            return true
        end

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

--==================================================
-- EFFECT DETECTION
--==================================================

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

local function collectObjects()
    local effects = {}
    local parts = {}
    local seen = {}

    local containers = {
        Workspace,
        Lighting
    }

    for _, container in ipairs(containers) do
        local descendants = container:GetDescendants()

        for i, obj in ipairs(descendants) do
            if not seen[obj] and not isProtected(obj) then
                seen[obj] = true

                if isEffect(obj) then
                    table.insert(effects, obj)

                elseif obj:IsA("BasePart") then
                    table.insert(parts, obj)
                end
            end

            if i % 500 == 0 then
                task.wait()
            end
        end
    end

    return effects, parts
end

--==================================================
-- RANDOM SELECTION
--==================================================

local function chooseObjects(source, amount)
    local result = {}
    local pool = table.clone(source)

    amount = math.clamp(amount, 0, #pool)

    for i = 1, amount do
        local index = math.random(i, #pool)

        pool[i], pool[index] = pool[index], pool[i]
        table.insert(result, pool[i])
    end

    return result
end

--==================================================
-- EFFECT BACKUP / HIDE / RESTORE
--==================================================

local function hideEffect(obj)
    if not obj or not obj.Parent then
        return
    end

    if obj:IsA("Atmosphere") then
        if not originalEffects[obj] then
            originalEffects[obj] = {
                Type = "Atmosphere",
                Density = obj.Density,
                Haze = obj.Haze,
                Glare = obj.Glare
            }
        end

        obj.Density = 0
        obj.Haze = 0
        obj.Glare = 0

    elseif obj:IsA("Clouds") then
        if not originalEffects[obj] then
            originalEffects[obj] = {
                Type = "Clouds",
                Cover = obj.Cover,
                Density = obj.Density
            }
        end

        obj.Cover = 0
        obj.Density = 0

    elseif obj:IsA("PostEffect")
    or obj:IsA("ParticleEmitter")
    or obj:IsA("Trail")
    or obj:IsA("Beam")
    or obj:IsA("Smoke")
    or obj:IsA("Fire")
    or obj:IsA("Sparkles")
    or obj:IsA("Highlight") then

        if originalEffects[obj] == nil then
            originalEffects[obj] = {
                Type = "Enabled",
                Value = obj.Enabled
            }
        end

        obj.Enabled = false
    end

    hiddenEffects[obj] = true
end

local function hidePart(obj)
    if not obj or not obj.Parent then
        return
    end

    if originalParts[obj] == nil then
        originalParts[obj] = obj.LocalTransparencyModifier
    end

    obj.LocalTransparencyModifier = 1
    hiddenParts[obj] = true
end

local function restoreAll()
    for obj, data in pairs(originalEffects) do
        if obj and obj.Parent then
            pcall(function()
                if data.Type == "Atmosphere" then
                    obj.Density = data.Density
                    obj.Haze = data.Haze
                    obj.Glare = data.Glare

                elseif data.Type == "Clouds" then
                    obj.Cover = data.Cover
                    obj.Density = data.Density

                elseif data.Type == "Enabled" then
                    obj.Enabled = data.Value
                end
            end)
        end
    end

    for obj, transparency in pairs(originalParts) do
        if obj and obj.Parent then
            pcall(function()
                obj.LocalTransparencyModifier = transparency
            end)
        end
    end

    table.clear(hiddenEffects)
    table.clear(hiddenParts)
    table.clear(originalEffects)
    table.clear(originalParts)

    effectCount = 0
    partCount = 0
    isOptimized = false

    Stats.Text = "Hiệu ứng: 0 | Khối: 0"
    Status.Text = "Trạng thái: Đã khôi phục"
    Activate.Text = "BẬT TỐI ƯU"
end

--==================================================
-- OPTIMIZE
--==================================================

local function optimize()
    if isOptimized then
        restoreAll()
    end

    Status.Text = "Đang quét..."
    Activate.Text = "ĐANG XỬ LÝ"

    local effects, parts = collectObjects()

    local effectAmount = math.floor(#effects * currentPercent / 100 + 0.5)
    local partAmount = math.floor(#parts * currentPercent / 100 + 0.5)

    local selectedEffects = chooseObjects(effects, effectAmount)
    local selectedParts = chooseObjects(parts, partAmount)

    for i, obj in ipairs(selectedEffects) do
        pcall(function()
            hideEffect(obj)
        end)

        if i % 100 == 0 then
            task.wait()
        end
    end

    for i, obj in ipairs(selectedParts) do
        pcall(function()
            hidePart(obj)
        end)

        if i % 100 == 0 then
            task.wait()
        end
    end

    effectCount = #hiddenEffects
    partCount = #hiddenParts

    isOptimized = true

    Stats.Text = "Hiệu ứng: " .. effectCount
        .. " | Khối: " .. partCount

    Status.Text = "Đã tối ưu " .. currentPercent .. "%"
    Activate.Text = "TỐI ƯU LẠI"
end

--==================================================
-- BUTTON EVENTS
--==================================================

Activate.Activated:Connect(function()
    if not isUnlocked then
        return
    end

    task.spawn(optimize)
end)

Restore.Activated:Connect(function()
    if not isUnlocked then
        return
    end

    restoreAll()
end)

Save.Activated:Connect(function()
    savedPercent = currentPercent
    Status.Text = "Đã lưu mức " .. savedPercent .. "%"
end)

Load.Activated:Connect(function()
    currentPercent = savedPercent

    for value, button in pairs(levelButtons) do
        button.BackgroundColor3 =
            value == currentPercent
            and Color3.fromRGB(25, 145, 85)
            or Color3.fromRGB(25, 65, 48)
    end

    Status.Text = "Đã tải mức " .. currentPercent .. "%"
end)

--==================================================
-- RESPAWN PROTECTION
--==================================================

Player.CharacterAdded:Connect(function()
    -- Không tự động quét hoặc ẩn nhân vật mới.
    -- Nhân vật luôn được bảo vệ khỏi hệ thống tối ưu.
end)

--==================================================
-- END V8.1
--==================================================
