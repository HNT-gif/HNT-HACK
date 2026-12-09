
--==================================================
-- HNT AURORA | COMPLETE UI FRAMEWORK
-- Roblox Lua | Client-side interface
--==================================================

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local HttpService = game:GetService("HttpService")
local RunService = game:GetService("RunService")

local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")

local CONFIG_FILE = "HNT_AURORA_CONFIG.json"

local Config = {
    Farm = false,
    AutoQuest = true,
    AutoEquip = true,
    AutoAttack = true,
    FlyHeight = 25,
    AttackSpeed = 0.35,
    AttackRange = 20,
    AvatarVisible = true,
    DashboardVisible = true
}

-- CONFIG SAVE / LOAD
local function saveConfig()
    if writefile then
        pcall(function()
            writefile(CONFIG_FILE, HttpService:JSONEncode(Config))
        end)
    end
end

local function loadConfig()
    if readfile and isfile then
        pcall(function()
            if isfile(CONFIG_FILE) then
                local data = HttpService:JSONDecode(readfile(CONFIG_FILE))
                for k, v in pairs(data) do
                    if Config[k] ~= nil then
                        Config[k] = v
                    end
                end
            end
        end)
    end
end

loadConfig()

-- THEME
local GREEN = Color3.fromRGB(35, 255, 150)
local BLUE = Color3.fromRGB(35, 170, 255)
local DARK = Color3.fromRGB(12, 17, 24)
local PANEL = Color3.fromRGB(19, 27, 37)
local WHITE = Color3.fromRGB(235, 245, 255)

-- GUI
local Gui = Instance.new("ScreenGui")
Gui.Name = "HNTAurora"
Gui.ResetOnSpawn = false
Gui.IgnoreGuiInset = true
Gui.Parent = PlayerGui

local function create(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local Scale = create("UIScale", {}, nil)

local Dashboard = create("Frame", {
    Name = "Dashboard",
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.75, 0.68),
    BackgroundColor3 = DARK,
    BorderSizePixel = 0
}, Gui)

create("UICorner", {CornerRadius = UDim.new(0, 14)}, Dashboard)
create("UIStroke", {Color = GREEN, Thickness = 1.5}, Dashboard)

local function updateSize()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local viewport = camera.ViewportSize
    Dashboard.Size = UDim2.fromOffset(
        viewport.X * 0.75,
        viewport.Y * 0.68
    )
end

updateSize()
workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(updateSize)

-- TITLE BAR
local Header = create("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0
}, Dashboard)

create("UICorner", {CornerRadius = UDim.new(0, 14)}, Header)

create("TextLabel", {
    Position = UDim2.fromOffset(15, 0),
    Size = UDim2.new(0.7, 0, 1, 0),
    BackgroundTransparency = 1,
    Text = "HNT AURORA",
    TextColor3 = GREEN,
    TextSize = 20,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, Header)

local Close = create("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.fromOffset(32, 32),
    BackgroundColor3 = Color3.fromRGB(170, 55, 65),
    Text = "×",
    TextColor3 = WHITE,
    TextSize = 22,
    Font = Enum.Font.GothamBold
}, Header)

create("UICorner", {CornerRadius = UDim.new(0, 8)}, Close)

-- DRAG
local dragging, dragStart, startPos

Header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = Dashboard.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        Dashboard.Position = UDim2.new(
            startPos.X.Scale,
            startPos.X.Offset + delta.X,
            startPos.Y.Scale,
            startPos.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
    or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

Close.MouseButton1Click:Connect(function()
    Dashboard.Visible = false
end)

-- SIDEBAR
local Sidebar = create("Frame", {
    Position = UDim2.fromOffset(0, 48),
    Size = UDim2.new(0, 125, 1, -48),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0
}, Dashboard)

local Content = create("ScrollingFrame", {
    Position = UDim2.new(0, 135, 0, 58),
    Size = UDim2.new(1, -145, 1, -68),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    CanvasSize = UDim2.new()
}, Dashboard)

local ContentLayout = create("UIListLayout", {
    Padding = UDim.new(0, 9),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Content)

ContentLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    Content.CanvasSize = UDim2.fromOffset(0, ContentLayout.AbsoluteContentSize.Y + 15)
end)

local Pages = {}
local CurrentPage

local function clearPage()
    for _, item in ipairs(Content:GetChildren()) do
        if item:IsA("GuiObject") then
            item:Destroy()
        end
    end
end

local function newPage(name)
    local page = {}
    Pages[name] = page
    return page
end

local function openPage(name)
    clearPage()
    CurrentPage = name

    for _, item in ipairs(Pages[name] or {}) do
        item()
    end
end

local function tab(name)
    local button = create("TextButton", {
        Size = UDim2.new(1, -12, 0, 38),
        Position = UDim2.fromOffset(6, 0),
        BackgroundColor3 = DARK,
        Text = name,
        TextColor3 = WHITE,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold
    }, Sidebar)

    create("UICorner", {CornerRadius = UDim.new(0, 8)}, button)

    button.MouseButton1Click:Connect(function()
        openPage(name)
    end)
end

local SideLayout = create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, Sidebar)

local function label(text)
    create("TextLabel", {
        Size = UDim2.new(1, -8, 0, 32),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = WHITE,
        TextSize = 14,
        Font = Enum.Font.GothamSemibold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, Content)
end

local function toggle(text, key)
    local button = create("TextButton", {
        Size = UDim2.new(1, -8, 0, 40),
        BackgroundColor3 = Config[key] and Color3.fromRGB(20, 100, 65) or PANEL,
        TextColor3 = WHITE,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        Text = text .. ": " .. (tostring(Config[key]))
    }, Content)

    create("UICorner", {CornerRadius = UDim.new(0, 8)}, button)

    button.MouseButton1Click:Connect(function()
        Config[key] = not Config[key]
        button.Text = text .. ": " .. tostring(Config[key])
        button.BackgroundColor3 = Config[key] and Color3.fromRGB(20, 100, 65) or PANEL
        saveConfig()
    end)
end

local function slider(text, key, minimum, maximum)
    local holder = create("Frame", {
        Size = UDim2.new(1, -8, 0, 65),
        BackgroundColor3 = PANEL
    }, Content)

    create("UICorner", {CornerRadius = UDim.new(0, 8)}, holder)

    local valueLabel = create("TextLabel", {
        Position = UDim2.fromOffset(10, 3),
        Size = UDim2.new(1, -20, 0, 25),
        BackgroundTransparency = 1,
        TextColor3 = WHITE,
        TextXAlignment = Enum.TextXAlignment.Left,
        Text = text .. ": " .. tostring(Config[key])
    }, holder)

    local bar = create("TextButton", {
        Position = UDim2.fromOffset(10, 38),
        Size = UDim2.new(1, -20, 0, 12),
        BackgroundColor3 = Color3.fromRGB(55, 70, 85),
        Text = ""
    }, holder)

    local fill = create("Frame", {
        Size = UDim2.fromScale(
            (Config[key] - minimum) / (maximum - minimum), 1
        ),
        BackgroundColor3 = GREEN
    }, bar)

    local function setValue(x)
        local ratio = math.clamp(
            (x - bar.AbsolutePosition.X) / bar.AbsoluteSize.X, 0, 1
        )
        Config[key] = math.floor(minimum + ratio * (maximum - minimum))
        fill.Size = UDim2.fromScale(ratio, 1)
        valueLabel.Text = text .. ": " .. tostring(Config[key])
        saveConfig()
    end

    bar.MouseButton1Down:Connect(function()
        setValue(UIS:GetMouseLocation().X)
    end)

    bar.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch then
            setValue(input.Position.X)
        end
    end)
end

-- HOME
newPage("Trang chủ")
table.insert(Pages["Trang chủ"], function()
    label("HNT AURORA")
    label("Phiên bản: 1.0")
    label("Người chơi: " .. Player.Name)
    label("Trạng thái: Sẵn sàng")
end)

-- PVP
newPage("PvP")
table.insert(Pages["PvP"], function()
    label("CẤU HÌNH PVP")
    label("Các công cụ PvP có thể được kết nối với hệ thống chiến đấu phía server.")
end)

-- FARM
newPage("Farm")
table.insert(Pages["Farm"], function()
    label("AUTO FARM")
    toggle("FARM", "Farm")
    toggle("Tự động nhận nhiệm vụ", "AutoQuest")
    toggle("Tự động trang bị", "AutoEquip")
    toggle("Tự động tấn công", "AutoAttack")
    slider("Độ cao bay", "FlyHeight", 5, 150)
    slider("Tốc độ đánh", "AttackSpeed", 1, 10)
    slider("Phạm vi đánh", "AttackRange", 5, 100)
    label("Trạng thái: " .. (Config.Farm and "Đang bật" or "Đang tắt"))
end)

-- TELEPORT
newPage("Dịch chuyển")
table.insert(Pages["Dịch chuyển"], function()
    label("DỊCH CHUYỂN")
    label("Điểm dịch chuyển cần được đăng ký trong game.")
end)

-- DISPLAY
newPage("Hiển thị")
table.insert(Pages["Hiển thị"], function()
    label("HIỂN THỊ")
    toggle("Hiện Avatar nổi", "AvatarVisible")
end)

-- SETTINGS
newPage("Cài đặt")
table.insert(Pages["Cài đặt"], function()
    label("CÀI ĐẶT")
    label("Cấu hình được lưu khi executor hỗ trợ readfile/writefile.")
    local reset = create("TextButton", {
        Size = UDim2.new(1, -8, 0, 40),
        BackgroundColor3 = PANEL,
        TextColor3 = WHITE,
        Text = "Lưu cấu hình"
    }, Content)
    reset.MouseButton1Click:Connect(saveConfig)
end)

-- FLOATING AVATAR
local Avatar = create("TextButton", {
    Name = "HNTAvatar",
    Position = UDim2.new(0, 15, 0.5, 0),
    Size = UDim2.fromOffset(55, 55),
    BackgroundColor3 = PANEL,
    Text = "HNT",
    TextColor3 = GREEN,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    Visible = Config.AvatarVisible
}, Gui)

create("UICorner", {CornerRadius = UDim.new(1, 0)}, Avatar)
create("UIStroke", {Color = GREEN, Thickness = 2}, Avatar)

Avatar.MouseButton1Click:Connect(function()
    Dashboard.Visible = not Dashboard.Visible
end)

tab("Trang chủ")
tab("PvP")
tab("Farm")
tab("Dịch chuyển")
tab("Hiển thị")
tab("Cài đặt")

openPage("Trang chủ")

-- CONFIG SAVE ON CLOSE
Gui.Destroying:Connect(saveConfig)

print("[HNT AURORA] Loaded successfully.")
