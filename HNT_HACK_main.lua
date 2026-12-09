
-- HNT AURORA | PRIVATE GAME TEST BUILD
-- LocalScript / Delta-compatible UI
-- Assumptions:
-- Workspace.Enemies
-- Workspace.QuestNPCs (models with ProximityPrompt)
-- Client-side movement and Tool activation may be restricted by the game server.

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--==================================================
-- CONFIG
--==================================================

local CONFIG = {
    EnemyFolder = "Enemies",
    QuestFolder = "QuestNPCs",

    FlyHeight = 12,
    AttackSpeed = 0.35,
    AttackRange = 12,
    FlySpeed = 65,

    Farm = false,
    Avatar = true
}

local CONFIG_FILE = "HNT_AURORA_CONFIG.json"

local function loadConfig()
    if type(readfile) ~= "function" or type(isfile) ~= "function" then
        return
    end

    local ok, result = pcall(function()
        if isfile(CONFIG_FILE) then
            return game:GetService("HttpService"):JSONDecode(readfile(CONFIG_FILE))
        end
    end)

    if ok and type(result) == "table" then
        for key, value in pairs(result) do
            if CONFIG[key] ~= nil and key ~= "EnemyFolder" and key ~= "QuestFolder" then
                CONFIG[key] = value
            end
        end
    end
end

local function saveConfig()
    if type(writefile) ~= "function" then return end

    pcall(function()
        local data = {
            FlyHeight = CONFIG.FlyHeight,
            AttackSpeed = CONFIG.AttackSpeed,
            AttackRange = CONFIG.AttackRange,
            FlySpeed = CONFIG.FlySpeed,
            Avatar = CONFIG.Avatar
        }

        writefile(
            CONFIG_FILE,
            game:GetService("HttpService"):JSONEncode(data)
        )
    end)
end

loadConfig()

--==================================================
-- CLEAN OLD GUI
--==================================================

local old = playerGui:FindFirstChild("HNTAurora")
if old then old:Destroy() end

local C = {
    bg = Color3.fromRGB(8, 15, 24),
    panel = Color3.fromRGB(15, 29, 41),
    card = Color3.fromRGB(20, 39, 51),
    green = Color3.fromRGB(0, 255, 170),
    blue = Color3.fromRGB(0, 190, 255),
    white = Color3.fromRGB(230, 245, 255),
    gray = Color3.fromRGB(110, 130, 145),
    red = Color3.fromRGB(255, 85, 95)
}

local state = {
    farm = CONFIG.Farm,
    avatar = CONFIG.Avatar,
    page = "Trang chủ",
    status = "Đang chờ",
    target = "Chưa có",
    running = true
}

local function make(class, props, parent)
    local obj = Instance.new(class)
    for k, v in pairs(props) do
        obj[k] = v
    end
    obj.Parent = parent
    return obj
end

local gui = make("ScreenGui", {
    Name = "HNTAurora",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling
}, playerGui)

local main = make("Frame", {
    Name = "Dashboard",
    Size = UDim2.fromScale(0.75, 0.68),
    Position = UDim2.fromScale(0.125, 0.16),
    BackgroundColor3 = C.bg,
    BorderSizePixel = 0
}, gui)

make("UICorner", {CornerRadius = UDim.new(0, 14)}, main)
make("UIStroke", {Color = C.blue, Thickness = 1.5}, main)

--==================================================
-- HEADER
--==================================================

local title = make("TextLabel", {
    Size = UDim2.new(1, -55, 0, 42),
    Position = UDim2.fromOffset(12, 3),
    BackgroundTransparency = 1,
    Text = "HNT  •  AURORA",
    TextColor3 = C.green,
    TextSize = 18,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, main)

local close = make("TextButton", {
    Size = UDim2.fromOffset(34, 30),
    Position = UDim2.new(1, -42, 0, 7),
    BackgroundColor3 = C.card,
    Text = "×",
    TextColor3 = C.red,
    TextSize = 23,
    Font = Enum.Font.GothamBold
}, main)

make("UICorner", {CornerRadius = UDim.new(0, 7)}, close)

local search = make("TextBox", {
    Size = UDim2.new(1, -20, 0, 32),
    Position = UDim2.fromOffset(10, 48),
    BackgroundColor3 = C.panel,
    TextColor3 = C.white,
    PlaceholderColor3 = C.gray,
    PlaceholderText = "Tìm chức năng...",
    Text = "",
    ClearTextOnFocus = false,
    TextSize = 13,
    Font = Enum.Font.Gotham
}, main)

make("UICorner", {CornerRadius = UDim.new(0, 7)}, search)

--==================================================
-- SIDEBAR AND CONTENT
--==================================================

local sidebar = make("ScrollingFrame", {
    Position = UDim2.fromOffset(10, 88),
    Size = UDim2.new(0.28, -10, 1, -98),
    BackgroundTransparency = 1,
    BorderSizePixel = 0,
    ScrollBarThickness = 2,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
}, main)

make("UIListLayout", {
    Padding = UDim.new(0, 6),
    SortOrder = Enum.SortOrder.LayoutOrder
}, sidebar)

local content = make("ScrollingFrame", {
    Position = UDim2.new(0.28, 5, 0, 88),
    Size = UDim2.new(0.72, -15, 1, -98),
    BackgroundColor3 = C.panel,
    BorderSizePixel = 0,
    ScrollBarThickness = 3,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new()
}, main)

make("UICorner", {CornerRadius = UDim.new(0, 10)}, content)

local layout = make("UIListLayout", {
    Padding = UDim.new(0, 8),
    SortOrder = Enum.SortOrder.LayoutOrder
}, content)

make("UIPadding", {
    PaddingTop = UDim.new(0, 10),
    PaddingLeft = UDim.new(0, 10),
    PaddingRight = UDim.new(0, 10),
    PaddingBottom = UDim.new(0, 10)
}, content)

local pageLabel = make("TextLabel", {
    Size = UDim2.new(1, 0, 0, 30),
    BackgroundTransparency = 1,
    Text = "Trang chủ",
    TextColor3 = C.green,
    TextSize = 16,
    Font = Enum.Font.GothamBold,
    TextXAlignment = Enum.TextXAlignment.Left
}, content)

local function clearPage()
    for _, obj in ipairs(content:GetChildren()) do
        if obj ~= layout and obj ~= pageLabel then
            if not obj:IsA("UIPadding") then
                obj:Destroy()
            end
        end
    end
end

local function label(text)
    return make("TextLabel", {
        Size = UDim2.new(1, 0, 0, 34),
        BackgroundColor3 = C.bg,
        Text = text,
        TextColor3 = C.white,
        TextSize = 13,
        Font = Enum.Font.Gotham,
        TextWrapped = true,
        LayoutOrder = 10
    }, content)
end

local function button(text, callback)
    local b = make("TextButton", {
        Size = UDim2.new(1, 0, 0, 38),
        BackgroundColor3 = C.bg,
        Text = text,
        TextColor3 = C.white,
        TextSize = 13,
        Font = Enum.Font.GothamSemibold,
        LayoutOrder = 10
    }, content)

    make("UICorner", {CornerRadius = UDim.new(0, 7)}, b)
    b.Activated:Connect(callback)
    return b
end

--==================================================
-- CHARACTER HELPERS
--==================================================

local function character()
    return player.Character
end

local function root()
    local ch = character()
    return ch and ch:FindFirstChild("HumanoidRootPart")
end

local function humanoid()
    local ch = character()
    return ch and ch:FindFirstChildOfClass("Humanoid")
end

local function getFolder(name)
    return workspace:FindFirstChild(name)
end

local function nearestModel(folderName)
    local folder = getFolder(folderName)
    local r = root()

    if not folder or not r then return nil end

    local best, bestDistance = nil, math.huge

    for _, model in ipairs(folder:GetChildren()) do
        local h = model:FindFirstChildOfClass("Humanoid")
        local nr = model:FindFirstChild("HumanoidRootPart")

        if h and nr and h.Health > 0 then
            local distance = (nr.Position - r.Position).Magnitude

            if distance < bestDistance then
                best = model
                bestDistance = distance
            end
        end
    end

    return best
end

local function equipTool()
    local ch = character()
    local h = humanoid()
    if not ch or not h then return end

    if ch:FindFirstChildOfClass("Tool") then return end

    local backpack = player:FindFirstChildOfClass("Backpack")
    if not backpack then return end

    local tool = backpack:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function()
            h:EquipTool(tool)
        end)
    end
end

local function attack()
    local ch = character()
    if not ch then return end

    local tool = ch:FindFirstChildOfClass("Tool")
    if tool then
        pcall(function()
            tool:Activate()
        end)
    end
end

--==================================================
-- MOVEMENT
--==================================================

local function moveToPosition(position)
    local r = root()
    if not r then return end

    local direction = position - r.Position
    if direction.Magnitude < 3 then return end

    local velocity = Instance.new("BodyVelocity")
    velocity.Name = "HNT_FlyVelocity"
    velocity.MaxForce = Vector3.new(1e6, 1e6, 1e6)
    velocity.Velocity = direction.Unit * CONFIG.FlySpeed
    velocity.Parent = r

    local gyro = Instance.new("BodyGyro")
    gyro.Name = "HNT_FlyGyro"
    gyro.MaxTorque = Vector3.new(1e6, 1e6, 1e6)
    gyro.P = 10000
    gyro.CFrame = CFrame.lookAt(r.Position, position)
    gyro.Parent = r

    local start = os.clock()

    while state.farm and r.Parent and os.clock() - start < 3 do
        local remaining = position - r.Position

        if remaining.Magnitude < 4 then break end

        velocity.Velocity = remaining.Unit * CONFIG.FlySpeed
        gyro.CFrame = CFrame.lookAt(r.Position, position)

        RunService.Heartbeat:Wait()
    end

    velocity:Destroy()
    gyro:Destroy()
end

local function stopMovement()
    local r = root()
    if not r then return end

    for _, obj in ipairs(r:GetChildren()) do
        if obj.Name == "HNT_FlyVelocity" or obj.Name == "HNT_FlyGyro" then
            obj:Destroy()
        end
    end

    local h = humanoid()
    if h then
        h:Move(Vector3.zero, false)
    end
end

--==================================================
-- QUEST HELPERS
--==================================================

local function findQuestPrompt()
    local folder = getFolder(CONFIG.QuestFolder)
    if not folder then return nil end

    local r = root()
    if not r then return nil end

    local bestPrompt, bestDistance = nil, math.huge

    for _, obj in ipairs(folder:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            local parent = obj.Parent
            local part = parent:IsA("BasePart") and parent
                or parent:FindFirstChildWhichIsA("BasePart")

            if part then
                local distance = (part.Position - r.Position).Magnitude

                if distance < bestDistance then
                    bestPrompt = obj
                    bestDistance = distance
                end
            end
        end
    end

    return bestPrompt
end

local function getPromptPosition(prompt)
    if not prompt then return nil end

    local parent = prompt.Parent
    if parent:IsA("BasePart") then
        return parent.Position
    end

    local part = parent:FindFirstChildWhichIsA("BasePart")
    return part and part.Position
end

local function receiveQuest()
    local prompt = findQuestPrompt()
    if not prompt then
        state.status = "Không tìm thấy NPC nhiệm vụ"
        return false
    end

    local position = getPromptPosition(prompt)
    local r = root()

    if not position or not r then return false end

    if (position - r.Position).Magnitude > prompt.MaxActivationDistance then
        state.status = "Đang đến NPC nhiệm vụ"
        moveToPosition(position)
        return false
    end

    state.status = "Đang tương tác NPC nhiệm vụ"

    pcall(function()
        prompt:InputHoldBegin()
        task.wait(math.max(prompt.HoldDuration, 0.2))
        prompt:InputHoldEnd()
    end)

    task.wait(1)
    return true
end

--==================================================
-- FARM LOOP
--==================================================

local lastAttack = 0
local lastQuest = 0

task.spawn(function()
    while state.running do
        task.wait(0.15)

        if not state.farm then
            continue
        end

        local npc = nearestModel(CONFIG.EnemyFolder)

        if not npc then
            state.target = "Chưa có"
            state.status = "Đang tìm nhiệm vụ"

            if os.clock() - lastQuest > 4 then
                lastQuest = os.clock()
                receiveQuest()
            end

            continue
        end

        local nr = npc:FindFirstChild("HumanoidRootPart")
        local enemyHumanoid = npc:FindFirstChildOfClass("Humanoid")
        local r = root()

        if not nr or not enemyHumanoid or not r then
            continue
        end

        state.target = npc.Name

        equipTool()

        local attackPosition = nr.Position + Vector3.new(
            0,
            CONFIG.FlyHeight,
            CONFIG.AttackRange * 0.5
        )

        local distance = (nr.Position - r.Position).Magnitude

        if distance > CONFIG.AttackRange then
            state.status = "Đang bay đến: " .. npc.Name
            moveToPosition(attackPosition)
        else
            state.status = "Đang tấn công: " .. npc.Name

            if os.clock() - lastAttack >= CONFIG.AttackSpeed then
                lastAttack = os.clock()
                attack()
            end
        end
    end
end)

--==================================================
-- SLIDER
--==================================================

local function slider(text, minValue, maxValue, getValue, setValue)
    local holder = make("Frame", {
        Size = UDim2.new(1, 0, 0, 58),
        BackgroundColor3 = C.bg,
        LayoutOrder = 10
    }, content)

    local name = make("TextLabel", {
        Size = UDim2.new(1, -10, 0, 24),
        Position = UDim2.fromOffset(5, 0),
        BackgroundTransparency = 1,
        TextColor3 = C.white,
        TextSize = 12,
        Text = text .. ": " .. tostring(getValue()),
        Font = Enum.Font.Gotham
    }, holder)

    local bar = make("TextButton", {
        Size = UDim2.new(1, -20, 0, 10),
        Position = UDim2.fromOffset(10, 35),
        BackgroundColor3 = C.gray,
        Text = "",
        AutoButtonColor = false
    }, holder)

    make("UICorner", {CornerRadius = UDim.new(1, 0)}, bar)

    local fill = make("Frame", {
        Size = UDim2.new(
            (getValue() - minValue) / (maxValue - minValue), 0, 1, 0
        ),
        BackgroundColor3 = C.green,
        BorderSizePixel = 0
    }, bar)

    make("UICorner", {CornerRadius = UDim.new(1, 0)}, fill)

    local dragging = false

    local function update(input)
        local ratio = math.clamp(
            (input.Position.X - bar.AbsolutePosition.X) / bar.AbsoluteSize.X,
            0,
            1
        )

        local value = minValue + (maxValue - minValue) * ratio
        value = math.floor(value * 100) / 100

        setValue(value)
        fill.Size = UDim2.new(ratio, 0, 1, 0)
        name.Text = text .. ": " .. tostring(value)
    end

    bar.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            update(input)
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and (
            input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseMovement
        ) then
            update(input)
        end
    end)

    UIS.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
            saveConfig()
        end
    end)
end

--==================================================
-- FARM SWITCH
--==================================================

local function farmSwitch()
    local holder = make("Frame", {
        Size = UDim2.new(1, 0, 0, 55),
        BackgroundColor3 = C.bg,
        LayoutOrder = 10
    }, content)

    make("TextLabel", {
        Size = UDim2.new(0.55, 0, 1, 0),
        Position = UDim2.fromOffset(8, 0),
        BackgroundTransparency = 1,
        Text = "AUTO FARM",
        TextColor3 = C.white,
        TextSize = 13,
        Font = Enum.Font.GothamBold,
        TextXAlignment = Enum.TextXAlignment.Left
    }, holder)

    local toggle = make("TextButton", {
        Size = UDim2.fromOffset(66, 28),
        Position = UDim2.new(1, -78, 0.5, -14),
        BackgroundColor3 = state.farm and C.green or C.gray,
        Text = "",
        AutoButtonColor = false
    }, holder)

    make("UICorner", {CornerRadius = UDim.new(1, 0)}, toggle)

    local knob = make("Frame", {
        Size = UDim2.fromOffset(22, 22),
        Position = state.farm and UDim2.new(1, -25, 0, 3)
            or UDim2.fromOffset(3, 3),
        BackgroundColor3 = Color3.new(1, 1, 1)
    }, toggle)

    make("UICorner", {CornerRadius = UDim.new(1, 0)}, knob)

    toggle.Activated:Connect(function()
        state.farm = not state.farm
        CONFIG.Farm = state.farm

        toggle.BackgroundColor3 = state.farm and C.green or C.gray
        knob.Position = state.farm and UDim2.new(1, -25, 0, 3)
            or UDim2.fromOffset(3, 3)

        if not state.farm then
            state.status = "Đã dừng"
            state.target = "Chưa có"
            stopMovement()
        else
            state.status = "Đang khởi động"
        end

        saveConfig()
    end)
end

--==================================================
-- PAGES
--==================================================

local tabs = {
    "Trang chủ",
    "PvP",
    "Farm",
    "Dịch chuyển",
    "Hiển thị",
    "Cài đặt"
}

local tabButtons = {}

local function showPage(name)
    state.page = name
    pageLabel.Text = name
    clearPage()

    if name == "Trang chủ" then
        label("HNT AURORA • PRIVATE GAME")
        label("Người chơi: " .. player.Name)
        label("Trạng thái: " .. state.status)
        label("Mục tiêu: " .. state.target)

        button("Làm mới thông tin", function()
            showPage("Trang chủ")
        end)

    elseif name == "Farm" then
        label("AUTO FARM • AUTO QUEST • AUTO EQUIP")
        label("NPC quái: Workspace." .. CONFIG.EnemyFolder)
        label("NPC nhiệm vụ: Workspace." .. CONFIG.QuestFolder)

        farmSwitch()

        label("Trạng thái: " .. state.status)
        label("Mục tiêu hiện tại: " .. state.target)

        slider("Độ cao bay", 3, 40,
            function() return CONFIG.FlyHeight end,
            function(v) CONFIG.FlyHeight = v end
        )

        slider("Tốc độ đánh (giây)", 0.2, 2,
            function() return CONFIG.AttackSpeed end,
            function(v) CONFIG.AttackSpeed = v end
        )

        slider("Phạm vi tiếp cận", 5, 35,
            function() return CONFIG.AttackRange end,
            function(v) CONFIG.AttackRange = v end
        )

        slider("Tốc độ bay", 20, 120,
            function() return CONFIG.FlySpeed end,
            function(v) CONFIG.FlySpeed = v end
        )

        button("Dừng FARM", function()
            state.farm = false
            CONFIG.Farm = false
            stopMovement()
            showPage("Farm")
        end)

    elseif name == "PvP" then
        label("PVP • PLAYER MONITOR")
        label("Thông tin người chơi trong máy chủ.")

        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player then
                local ch = p.Character
                local h = ch and ch:FindFirstChildOfClass("Humanoid")
                label(p.Name .. " | Máu: " ..
                    tostring(h and math.floor(h.Health) or 0))
            end
        end

    elseif name == "Dịch chuyển" then
        label("DỊCH CHUYỂN")

        button("Về điểm hồi sinh", function()
            local spawn = workspace:FindFirstChildWhichIsA(
                "SpawnLocation", true
            )

            local ch = character()
            if ch and spawn then
                ch:PivotTo(spawn.CFrame + Vector3.new(0, 4, 0))
            end
        end)

    elseif name == "Hiển thị" then
        label("HIỂN THỊ")

        button("Ẩn / hiện Dashboard", function()
            main.Visible = not main.Visible
        end)

        button("Ẩn / hiện Avatar nổi", function()
            state.avatar = not state.avatar
            CONFIG.Avatar = state.avatar
            saveConfig()
            showPage("Hiển thị")
        end)

        label("Avatar nổi: " .. (state.avatar and "Bật" or "Tắt"))

    elseif name == "Cài đặt" then
        label("CÀI ĐẶT")

        button("Lưu cấu hình", function()
            saveConfig()
            state.status = "Đã yêu cầu lưu cấu hình"
            showPage("Cài đặt")
        end)

        button("Đặt lại vị trí Dashboard", function()
            main.Position = UDim2.fromScale(0.125, 0.16)
        end)

        button("Đóng Dashboard", function()
            main.Visible = false
        end)

        label("Lưu cấu hình cần executor hỗ trợ readfile/writefile.")
    end
end

--==================================================
-- TABS
--==================================================

for _, name in ipairs(tabs) do
    local b = make("TextButton", {
        Size = UDim2.new(1, -4, 0, 38),
        BackgroundColor3 = C.card,
        Text = name,
        TextColor3 = C.white,
        TextSize = 12,
        Font = Enum.Font.GothamSemibold
    }, sidebar)

    make("UICorner", {CornerRadius = UDim.new(0, 7)}, b)
    tabButtons[#tabButtons + 1] = b

    b.Activated:Connect(function()
        showPage(name)
    end)
end

search:GetPropertyChangedSignal("Text"):Connect(function()
    local q = string.lower(search.Text)

    for i, b in ipairs(tabButtons) do
        b.Visible = q == "" or string.find(
            string.lower(tabs[i]), q, 1, true
        ) ~= nil
    end
end)

--==================================================
-- DRAG DASHBOARD
--==================================================

local dragging = false
local dragStart
local startPosition

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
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
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        dragging = false
    end
end)

--==================================================
-- FLOATING AVATAR
--==================================================

local avatar = make("TextButton", {
    Name = "HNTAvatar",
    Size = UDim2.fromOffset(52, 52),
    Position = UDim2.new(0, 15, 0.5, 0),
    BackgroundColor3 = C.card,
    Text = "HNT",
    TextColor3 = C.green,
    TextSize = 15,
    Font = Enum.Font.GothamBold,
    Visible = state.avatar
}, gui)

make("UICorner", {CornerRadius = UDim.new(1, 0)}, avatar)
make("UIStroke", {Color = C.blue, Thickness = 2}, avatar)

avatar.Activated:Connect(function()
    main.Visible = not main.Visible
end)

-- Drag avatar without using drag to toggle it.
local avatarDragging = false
local avatarStart
local avatarPosition

avatar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        avatarDragging = true
        avatarStart = input.Position
        avatarPosition = avatar.Position
    end
end)

UIS.InputChanged:Connect(function(input)
    if avatarDragging and (
        input.UserInputType == Enum.UserInputType.Touch
        or input.UserInputType == Enum.UserInputType.MouseMovement
    ) then
        local delta = input.Position - avatarStart
        avatar.Position = UDim2.new(
            avatarPosition.X.Scale,
            avatarPosition.X.Offset + delta.X,
            avatarPosition.Y.Scale,
            avatarPosition.Y.Offset + delta.Y
        )
    end
end)

UIS.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch
    or input.UserInputType == Enum.UserInputType.MouseButton1 then
        avatarDragging = false
    end
end)

close.Activated:Connect(function()
    main.Visible = false
end)

--==================================================
-- LIVE UI REFRESH
--==================================================

task.spawn(function()
    while gui.Parent and state.running do
        task.wait(1)

        avatar.Visible = state.avatar

        if state.page == "Farm" and main.Visible then
            showPage("Farm")
        elseif state.page == "Trang chủ" and main.Visible then
            showPage("Trang chủ")
        end
    end
end)

gui.Destroying:Connect(function()
    state.running = false
    state.farm = false
    stopMovement()
end)

showPage("Trang chủ")
