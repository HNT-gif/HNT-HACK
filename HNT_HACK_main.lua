
-- HNT AURORA ADMIN DASHBOARD
-- Single-file client interface
-- Compatible with Roblox Studio / authorized admin environments

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local Player = Players.LocalPlayer

local CONFIG = {
    Background = Color3.fromRGB(9, 17, 27),
    Card = Color3.fromRGB(16, 31, 42),
    Green = Color3.fromRGB(0, 255, 170),
    Blue = Color3.fromRGB(0, 190, 255),
    Text = Color3.fromRGB(224, 255, 255),
    Size = UDim2.fromScale(0.5, 0.5)
}

local Tabs = {
    "Trang chủ",
    "PvP",
    "Farm",
    "Dịch chuyển",
    "Hiển thị",
    "Cài đặt"
}

local function create(class, properties, parent)
    local obj = Instance.new(class)
    for key, value in pairs(properties) do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local gui = create("ScreenGui", {
    Name = "HNTAurora",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, Player:WaitForChild("PlayerGui"))

local main = create("Frame", {
    Name = "Dashboard",
    Size = CONFIG.Size,
    Position = UDim2.fromScale(0.25, 0.25),
    BackgroundColor3 = CONFIG.Background,
    BorderSizePixel = 0
}, gui)

create("UICorner", {
    CornerRadius = UDim.new(0, 14)
}, main)

create("UIStroke", {
    Color = CONFIG.Blue,
    Transparency = 0.25,
    Thickness = 1.5
}, main)

local title = create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 42),
    Position = UDim2.fromOffset(10, 5),
    BackgroundTransparency = 1,
    Text = "HNT  •  AURORA ADMIN",
    TextColor3 = CONFIG.Text,
    TextSize = 17,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local search = create("TextBox", {
    Size = UDim2.new(1, -20, 0, 34),
    Position = UDim2.fromOffset(10, 52),
    BackgroundColor3 = CONFIG.Card,
    TextColor3 = CONFIG.Text,
    PlaceholderText = "Tìm kiếm...",
    PlaceholderColor3 = CONFIG.Blue,
    Text = "",
    ClearTextOnFocus = false,
    TextSize = 13
}, main)

create("UICorner", {
    CornerRadius = UDim.new(0, 8)
}, search)

local sidebar = create("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 96),
    Size = UDim2.new(0.32, -10, 1, -106),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    CanvasSize = UDim2.fromOffset(0, 0),
    AutomaticCanvasSize = Enum.AutomaticSize.Y
}, main)

create("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder
}, sidebar)

local content = create("Frame", {
    Position = UDim2.new(0.32, 5, 0, 96),
    Size = UDim2.new(0.68, -15, 1, -106),
    BackgroundColor3 = CONFIG.Card,
    BorderSizePixel = 0
}, main)

create("UICorner", {
    CornerRadius = UDim.new(0, 10)
}, content)

local pageTitle = create("TextLabel", {
    Size = UDim2.new(1, -20, 0, 35),
    Position = UDim2.fromOffset(10, 5),
    BackgroundTransparency = 1,
    Text = "Trang chủ",
    TextColor3 = CONFIG.Green,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, content)

local function showPage(name)
    pageTitle.Text = name

    for _, obj in ipairs(content:GetChildren()) do
        if obj.Name == "PageContent" then
            obj:Destroy()
        end
    end

    local info = create("TextLabel", {
        Name = "PageContent",
        Position = UDim2.fromOffset(10, 45),
        Size = UDim2.new(1, -20, 0, 100),
        BackgroundTransparency = 1,
        Text = name .. "\nHNT Aurora Admin Dashboard",
        TextColor3 = CONFIG.Text,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, content)
end

for _, name in ipairs(Tabs) do
    local button = create("TextButton", {
        Size = UDim2.new(1, -5, 0, 37),
        BackgroundColor3 = CONFIG.Card,
        Text = name,
        TextColor3 = CONFIG.Text,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold
    }, sidebar)

    create("UICorner", {
        CornerRadius = UDim.new(0, 8)
    }, button)

    button.Activated:Connect(function()
        showPage(name)
    end)
end

-- Search tabs
search:GetPropertyChangedSignal("Text"):Connect(function()
    local query = string.lower(search.Text)

    for _, button in ipairs(sidebar:GetChildren()) do
        if button:IsA("TextButton") then
            button.Visible =
                query == "" or
                string.find(string.lower(button.Text), query, 1, true) ~= nil
        end
    end
end)

-- Drag dashboard
local dragging = false
local dragStart, startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart

        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

showPage("Trang chủ")
