-- HNT HACK | UI Prototype v0.5
-- Giao dien tieng Viet. Chi co cac chuc nang giao dien/quan sat an toan.
-- Cac muc Auto Farm, Auto Quest, Auto Raid, Walk on Water, Speed va Teleport
-- duoc de o trang thai "Chua tich hop"; script khong tu dong tan cong,
-- khong goi remote cua game va khong vuot co che bao ve.

local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("HNTHACK_UI")
if old then old:Destroy() end

local theme = {
    bg = Color3.fromRGB(9, 18, 27),
    panel = Color3.fromRGB(15, 31, 42),
    card = Color3.fromRGB(20, 43, 55),
    accent = Color3.fromRGB(64, 220, 190),
    text = Color3.fromRGB(224, 255, 255),
    muted = Color3.fromRGB(140, 178, 188),
    off = Color3.fromRGB(65, 82, 91),
    good = Color3.fromRGB(55, 190, 145)
}

local gui = Instance.new("ScreenGui")
gui.Name = "HNTHACK_UI"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = playerGui

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = obj
end

local function stroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color or theme.accent
    s.Thickness = thickness or 1
    s.Transparency = 0.35
    s.Parent = obj
end

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props or {}) do obj[k] = v end
    obj.Parent = parent
    return obj
end

local scale = make("UIScale", {Scale = 1}, gui)
local frame = make("Frame", {
    Name = "Main", AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromOffset(560, 560),
    BackgroundColor3 = theme.bg, BorderSizePixel = 0
}, gui)
corner(frame, 16)
stroke(frame, theme.accent, 1.5)

local function resize()
    local camera = workspace.CurrentCamera
    if not camera then return end
    local v = camera.ViewportSize
    local side = math.floor(math.min(v.X * 0.78, v.Y * 0.78, 620))
    side = math.max(300, side)
    frame.Size = UDim2.fromOffset(side, side)
    scale.Scale = math.min(1, v.X / (side + 24), v.Y / (side + 24))
end
resize()
if workspace.CurrentCamera then
    workspace.CurrentCamera:GetPropertyChangedSignal("ViewportSize"):Connect(resize)
end

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = theme.panel,
    BorderSizePixel = 0
}, frame)
corner(top, 16)
local title = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(16, 5),
    Size = UDim2.new(1, -80, 0, 26), Font = Enum.Font.GothamBold,
    Text = "HNT HACK", TextColor3 = theme.text, TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left
}, top)
local subtitle = make("TextLabel", {
    BackgroundTransparency = 1, Position = UDim2.fromOffset(17, 30),
    Size = UDim2.new(1, -90, 0, 16), Font = Enum.Font.Gotham,
    Text = "BETA v0.5  •  GIAO DIEN", TextColor3 = theme.muted,
    TextSize = 9, TextXAlignment = Enum.TextXAlignment.Left
}, top)
local hide = make("TextButton", {
    AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0),
    Size = UDim2.fromOffset(32, 30), Text = "—", Font = Enum.Font.GothamBold,
    TextSize = 20, TextColor3 = theme.text, BackgroundColor3 = theme.card,
    BorderSizePixel = 0
}, top)
corner(hide, 8)

local sidebar = make("Frame", {
    Position = UDim2.fromOffset(10, 64), Size = UDim2.new(0, 112, 1, -74),
    BackgroundColor3 = theme.panel, BorderSizePixel = 0
}, frame)
corner(sidebar, 12)

local content = make("Frame", {
    Position = UDim2.fromOffset(132, 64), Size = UDim2.new(1, -142, 1, -74),
    BackgroundTransparency = 1
}, frame)

local search = make("TextBox", {
    Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = theme.panel,
    BorderSizePixel = 0, PlaceholderText = "Tim tinh nang...",
    PlaceholderColor3 = theme.muted, Text = "", TextColor3 = theme.text,
    Font = Enum.Font.Gotham, TextSize = 12, ClearTextOnFocus = false
}, content)
corner(search, 9)

local scroll = make("ScrollingFrame", {
    Position = UDim2.fromOffset(0, 42), Size = UDim2.new(1, 0, 1, -42),
    BackgroundTransparency = 1, BorderSizePixel = 0,
    ScrollBarThickness = 3, ScrollBarImageColor3 = theme.accent,
    CanvasSize = UDim2.new()
}, content)
local grid = make("UIGridLayout", {
    CellPadding = UDim2.fromOffset(8, 8),
    CellSize = UDim2.new(0.5, -4, 0, 92),
    SortOrder = Enum.SortOrder.LayoutOrder
}, scroll)
grid:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
    scroll.CanvasSize = UDim2.fromOffset(0, grid.AbsoluteContentSize.Y + 8)
end)
content:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
    local width = content.AbsoluteSize.X
    if width < 330 then
        grid.CellSize = UDim2.new(1, -2, 0, 82)
    else
        grid.CellSize = UDim2.new(0.5, -4, 0, 92)
    end
end)

local tabNames = {"Trang chủ", "PvP", "Farm", "Dịch chuyển", "Hiển thị", "Cài đặt"}
local currentTab = "Trang chủ"
local buttons = {}
local features = {}
local selectedTarget = nil
local savedOriginal = {}
local pixelMode = false

local function clearCards()
    for _, child in ipairs(scroll:GetChildren()) do
        if child:IsA("Frame") then child:Destroy() end
    end
    features = {}
end

local function notify(text)
    subtitle.Text = text
    task.delay(2.5, function()
        if subtitle and subtitle.Parent then
            subtitle.Text = "BETA v0.5  •  GIAO DIEN"
        end
    end)
end

local function addCard(name, description, kind, callback)
    local card = make("Frame", {
        BackgroundColor3 = theme.card, BorderSizePixel = 0,
        LayoutOrder = #features + 1
    }, scroll)
    corner(card, 11)
    stroke(card, theme.accent, 0.7)
    local label = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 8),
        Size = UDim2.new(1, -20, 0, 24), Font = Enum.Font.GothamBold,
        Text = name, TextColor3 = theme.text, TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left
    }, card)
    local desc = make("TextLabel", {
        BackgroundTransparency = 1, Position = UDim2.fromOffset(10, 34),
        Size = UDim2.new(1, -20, 0, 30), Font = Enum.Font.Gotham,
        Text = description, TextColor3 = theme.muted, TextSize = 9,
        TextWrapped = true, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top
    }, card)
    local action = make("TextButton", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -8, 1, -7),
        Size = UDim2.fromOffset(76, 23), BackgroundColor3 = theme.off,
        BorderSizePixel = 0, Text = kind == "toggle" and "TAT" or "MO",
        TextColor3 = theme.text, Font = Enum.Font.GothamBold, TextSize = 9
    }, card)
    corner(action, 7)
    local entry = {card = card, name = string.lower(name), button = action}
    table.insert(features, entry)
    if kind == "toggle" then
        local active = false
        action.MouseButton1Click:Connect(function()
            active = not active
            action.Text = active and "BAT" or "TAT"
            action.BackgroundColor3 = active and theme.good or theme.off
            if callback then callback(active) end
        end)
    else
        action.MouseButton1Click:Connect(function()
            if callback then callback() end
        end)
    end
    return card
end

local function addInfo(name, description)
    addCard(name, description, "info", function() notify(description) end)
end

local function buildHome()
    addInfo("Chao mung", "HNT HACK - giao dien tuy chinh cho Blox Fruits.")
    addInfo("Trang thai", "Day la ban UI prototype; cac muc chua tich hop khong tu dong tac dong vao game.")
    addInfo("Huong dan", "Chon tab ben trai de xem cac nhom tinh nang.")
end

local function buildPvP()
    addInfo("Chon muc tieu", "Chon nguoi choi trong danh sach ben duoi de xem thong tin.")
    for _, p in ipairs(Players:GetPlayers()) do
        if p ~= player then
            addCard("Nguoi choi: " .. p.Name, "Nhan de chon muc tieu quan sat.", "info", function()
                selectedTarget = p
                notify("Da chon: " .. p.Name)
            end)
        end
    end
    addCard("Thong tin muc tieu", "Ten / mau / khoang cach duoc cap nhat khi chon muc tieu.", "info", function()
        if not selectedTarget or not selectedTarget.Parent then
            notify("Chua chon muc tieu")
            return
        end
        local ch = selectedTarget.Character
        local hum = ch and ch:FindFirstChildOfClass("Humanoid")
        local a = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
        local b = ch and ch:FindFirstChild("HumanoidRootPart")
        local dist = (a and b) and math.floor((a.Position - b.Position).Magnitude) or -1
        notify(selectedTarget.Name .. " | HP: " .. (hum and math.floor(hum.Health) or "?") .. " | Khoang cach: " .. (dist >= 0 and dist or "?"))
    end)
    addInfo("ESP nguoi choi", "Khong bat ESP xuyen tuong trong ban prototype.")
    addInfo("Cooldown", "Muc hien thi thong tin cooldown chua duoc ket noi voi game.")
end

local function buildFarm()
    local names = {"Auto Farm", "Auto Quest", "Auto Level", "Auto Mastery", "Auto Farm Ruong", "Auto Sea Event", "Auto Raid"}
    for _, n in ipairs(names) do
        addInfo(n, "Chua tich hop - chi la muc giao dien, khong tu dong farm.")
    end
    addInfo("Dieu chinh", "Toc do / tam danh / di tren nuoc chua duoc kich hoat.")
end

local function buildTeleport()
    addInfo("Dich chuyen", "Khong thuc hien teleport exploit. Hay su dung he thong di chuyen hop le trong game.")
    for _, n in ipairs({"First Sea", "Second Sea", "Third Sea"}) do
        addInfo(n, "Danh sach khu vuc se duoc bo sung trong ban giao dien tiep theo.")
    end
end

local function buildDisplay()
    addInfo("ESP nguoi choi", "Tuy chon hien thi chua duoc tich hop.")
    addInfo("ESP NPC", "Tuy chon hien thi chua duoc tich hop.")
    addInfo("ESP trai ac quy", "Tuy chon hien thi chua duoc tich hop.")
    addInfo("ESP ruong", "Tuy chon hien thi chua duoc tich hop.")
    addInfo("Khoang cach", "Tuy chon hien thi chua duoc tich hop.")
end

local function setEffects(enabledCount)
    for _, obj in ipairs(Lighting:GetDescendants()) do
        if obj:IsA("BloomEffect") or obj:IsA("BlurEffect") or
           obj:IsA("ColorCorrectionEffect") or obj:IsA("SunRaysEffect") or
           obj:IsA("DepthOfFieldEffect") then
            if savedOriginal[obj] == nil then savedOriginal[obj] = obj.Enabled end
            obj.Enabled = not enabledCount
        end
    end
end

local function restoreEffects()
    for obj, value in pairs(savedOriginal) do
        if obj and obj.Parent then obj.Enabled = value end
    end
    table.clear(savedOriginal)
end

local function setPixel()
    pixelMode = not pixelMode
    for _, obj in ipairs(gui:GetDescendants()) do
        if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
            obj.Font = pixelMode and Enum.Font.Arcade or Enum.Font.Gotham
        end
    end
    notify(pixelMode and "Da bat font Pixel" or "Da khoi phuc font")
end

local function buildSettings()
    addCard("Xoa hieu ung", "Tat cac hieu ung hau ky trong Lighting.", "button", function()
        setEffects(true); notify("Da tat hieu ung hau ky")
    end)
    addCard("Khoi phuc hieu ung", "Khoi phuc trang thai hieu ung da luu.", "button", function()
        restoreEffects(); notify("Da khoi phuc hieu ung")
    end)
    addCard("Font chu Pixel", "Chuyen font giao dien sang Arcade.", "button", setPixel)
    addCard("Luu cau hinh", "Luu tam thoi trong phien hien tai.", "button", function()
        notify("Cau hinh UI dang duoc giu trong phien nay")
    end)
    addCard("Dat lai giao dien", "Khoi phuc tab va bo loc tim kiem.", "button", function()
        search.Text = ""
        notify("Da dat lai bo loc")
    end)
    addInfo("Tu dong luu", "Luu file lau dai phu thuoc API filesystem cua moi executor; chua bat trong ban nay.")
end

local builders = {
    ["Trang chủ"] = buildHome, ["PvP"] = buildPvP, ["Farm"] = buildFarm,
    ["Dịch chuyển"] = buildTeleport, ["Hiển thị"] = buildDisplay,
    ["Cài đặt"] = buildSettings
}

local function showTab(name)
    currentTab = name
    clearCards()
    search.Text = ""
    builders[name]()
    for tabName, button in pairs(buttons) do
        button.BackgroundColor3 = tabName == name and theme.accent or theme.card
        button.TextColor3 = tabName == name and theme.bg or theme.text
    end
end

for i, name in ipairs(tabNames) do
    local b = make("TextButton", {
        Position = UDim2.fromOffset(7, 8 + (i - 1) * 43),
        Size = UDim2.new(1, -14, 0, 36), BackgroundColor3 = theme.card,
        BorderSizePixel = 0, Text = name, TextColor3 = theme.text,
        Font = Enum.Font.GothamBold, TextSize = 10
    }, sidebar)
    corner(b, 8)
    buttons[name] = b
    b.MouseButton1Click:Connect(function() showTab(name) end)
end

search:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(search.Text)
    for _, entry in ipairs(features) do
        entry.card.Visible = (q == "") or string.find(entry.name, q, 1, true) ~= nil
    end
end)

-- Nut bong de mo lai menu
local bubble = make("TextButton", {
    Name = "HNTBubble", AnchorPoint = Vector2.new(0, 0),
    Position = UDim2.new(0, 18, 0.45, 0), Size = UDim2.fromOffset(52, 52),
    BackgroundColor3 = theme.panel, BorderSizePixel = 0,
    Text = "HNT", TextColor3 = theme.text, Font = Enum.Font.GothamBold,
    TextSize = 13, Visible = false
}, gui)
corner(bubble, 26)
stroke(bubble, theme.accent, 2)

hide.MouseButton1Click:Connect(function()
    frame.Visible = false
    bubble.Visible = true
end)
bubble.MouseButton1Click:Connect(function()
    frame.Visible = true
    bubble.Visible = false
end)

-- Keo tha bang chuot hoac cam ung
local function makeDraggable(handle, target)
    local dragging, startInput, startPos
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or
           input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            startInput = input.Position
            startPos = target.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then dragging = false end
            end)
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or
                         input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - startInput
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                                        startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)
end
makeDraggable(top, frame)
makeDraggable(bubble, bubble)

showTab("Trang chủ")
print("HNT HACK UI Prototype v0.5 loaded")
